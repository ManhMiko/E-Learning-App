import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/bookmark_model.dart';
import '../../auth/providers/auth_provider.dart';

final bookmarksProvider = StreamProvider<List<BookmarkModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return FirebaseFirestore.instance
      .collection('user_bookmarks')
      .doc(user.id)
      .collection('bookmarks')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((doc) => BookmarkModel.fromFirestore(doc.id, doc.data())).toList());
});

final isBookmarkedProvider = StreamProvider.family<bool, String>((ref, lessonId) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(false);
  return FirebaseFirestore.instance
      .collection('user_bookmarks')
      .doc(user.id)
      .collection('bookmarks')
      .where('lessonId', isEqualTo: lessonId)
      .limit(1)
      .snapshots()
      .map((snap) => snap.docs.isNotEmpty);
});

class BookmarkNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  BookmarkNotifier(this._ref) : super(const AsyncValue.data(null));

  Future<bool> toggleBookmark(String lessonId) async {
    state = const AsyncValue.loading();
    try {
      final user = _ref.read(currentUserProvider);
      if (user == null) throw Exception('Not logged in');
      final ref2 = FirebaseFirestore.instance
          .collection('user_bookmarks')
          .doc(user.id)
          .collection('bookmarks');
      final existing = await ref2.where('lessonId', isEqualTo: lessonId).get();
      if (existing.docs.isNotEmpty) {
        await existing.docs.first.reference.delete();
        state = const AsyncValue.data(null);
        return false;
      } else {
        final docRef = ref2.doc();
        final bookmark = BookmarkModel(
          id: docRef.id,
          oderId: user.id,
          lessonId: lessonId,
          createdAt: DateTime.now(),
        );
        await docRef.set(bookmark.toFirestore());
        state = const AsyncValue.data(null);
        return true;
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

final bookmarkNotifierProvider = StateNotifierProvider<BookmarkNotifier, AsyncValue<void>>((ref) {
  return BookmarkNotifier(ref);
});
