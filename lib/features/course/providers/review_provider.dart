import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/review_model.dart';
import '../../auth/providers/auth_provider.dart';

final courseReviewsProvider = StreamProvider.family<List<ReviewModel>, String>((ref, courseId) {
  return FirebaseFirestore.instance
      .collection('reviews')
      .where('courseId', isEqualTo: courseId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((doc) => ReviewModel.fromFirestore(doc.id, doc.data())).toList());
});

final courseAverageRatingProvider = StreamProvider.family<double, String>((ref, courseId) {
  return FirebaseFirestore.instance
      .collection('reviews')
      .where('courseId', isEqualTo: courseId)
      .snapshots()
      .map((snap) {
    if (snap.docs.isEmpty) return 0.0;
    final total = snap.docs.fold<int>(0, (acc, doc) => acc + (doc.data()['rating'] ?? 0) as int);
    return total / snap.docs.length;
  });
});

final userReviewProvider = StreamProvider.family<ReviewModel?, String>((ref, courseId) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(null);
  return FirebaseFirestore.instance
      .collection('reviews')
      .where('courseId', isEqualTo: courseId)
      .where('userId', isEqualTo: user.id)
      .limit(1)
      .snapshots()
      .map((snap) => snap.docs.isNotEmpty ? ReviewModel.fromFirestore(snap.docs.first.id, snap.docs.first.data()) : null);
});

class ReviewNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  ReviewNotifier(this._ref) : super(const AsyncValue.data(null));

  Future<void> submitReview(String courseId, int rating, String? comment) async {
    state = const AsyncValue.loading();
    try {
      final user = _ref.read(currentUserProvider);
      if (user == null) throw Exception('Not logged in');

      final existing = await FirebaseFirestore.instance
          .collection('reviews')
          .where('courseId', isEqualTo: courseId)
          .where('userId', isEqualTo: user.id)
          .get();

      if (existing.docs.isNotEmpty) {
        await existing.docs.first.reference.update({
          'rating': rating,
          'comment': comment,
          'createdAt': DateTime.now().toIso8601String(),
        });
      } else {
        final docRef = FirebaseFirestore.instance.collection('reviews').doc();
        final review = ReviewModel(
          id: docRef.id,
          oderId: user.id,
          courseId: courseId,
          rating: rating,
          comment: comment,
          createdAt: DateTime.now(),
        );
        await docRef.set(review.toFirestore());
      }
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteReview(String reviewId) async {
    state = const AsyncValue.loading();
    try {
      await FirebaseFirestore.instance.collection('reviews').doc(reviewId).delete();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final reviewNotifierProvider = StateNotifierProvider<ReviewNotifier, AsyncValue<void>>((ref) {
  return ReviewNotifier(ref);
});
