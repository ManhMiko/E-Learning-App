import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/course_model.dart';
import '../../../core/constants/app_constants.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/course_provider.dart';

// Search & filter providers
final searchQueryProvider = StateProvider<String>((ref) => '');

final selectedCategoryProvider = StateProvider<String?>((ref) => null);

final selectedDifficultyProvider = StateProvider<String?>((ref) => null);

final priceFilterProvider = StateProvider<String?>((ref) => null); // 'all', 'free', 'premium'

final sortByProvider = StateProvider<String>((ref) => 'popular'); // 'popular', 'newest', 'xp'

final filteredCoursesProvider = Provider<AsyncValue<List<Course>>>((ref) {
  final coursesAsync = ref.watch(coursesProvider);
  final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
  final selectedCategory = ref.watch(selectedCategoryProvider);
  final priceFilter = ref.watch(priceFilterProvider);
  final sortBy = ref.watch(sortByProvider);

  return coursesAsync.whenData((courses) {
    var filtered = courses.where((course) {
      if (searchQuery.isNotEmpty) {
        final matchesSearch = course.title.toLowerCase().contains(searchQuery) ||
            course.description.toLowerCase().contains(searchQuery) ||
            course.instructorName.toLowerCase().contains(searchQuery) ||
            course.category.toLowerCase().contains(searchQuery);
        if (!matchesSearch) return false;
      }

      if (selectedCategory != null && course.category != selectedCategory) return false;
      if (priceFilter == 'free' && course.isPremium) return false;
      if (priceFilter == 'premium' && !course.isPremium) return false;
      return true;
    }).toList();

    switch (sortBy) {
      case 'newest':
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'xp':
        filtered.sort((a, b) => b.xpReward.compareTo(a.xpReward));
        break;
      case 'popular':
      default:
        filtered.sort((a, b) => b.totalLessons.compareTo(a.totalLessons));
    }

    return filtered;
  });
});

final availableCategoriesProvider = Provider<List<String>>((ref) {
  final coursesAsync = ref.watch(coursesProvider);
  return coursesAsync.when(
    data: (courses) => courses.map((c) => c.category).toSet().toList()..sort(),
    loading: () => [],
    error: (_, __) => [],
  );
});

// Enrollment providers
final isEnrolledProvider = StreamProvider.family<bool, String>((ref, courseId) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(false);
  return FirebaseFirestore.instance
      .collection('enrollments')
      .doc(user.id)
      .collection('courses')
      .doc(courseId)
      .snapshots()
      .map((doc) => doc.exists);
});

final enrolledCoursesProvider = StreamProvider<List<String>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return FirebaseFirestore.instance
      .collection('enrollments')
      .doc(user.id)
      .collection('courses')
      .snapshots()
      .map((snap) => snap.docs.map((doc) => doc.id).toList());
});

final courseProgressProvider = StreamProvider.family<double, String>((ref, courseId) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(0.0);
  return FirebaseFirestore.instance
      .collection('user_progress')
      .doc(user.id)
      .collection('completed_lessons')
      .where('courseId', isEqualTo: courseId)
      .snapshots()
      .map((snap) {
    return snap.docs.length.toDouble();
  });
});

class EnrollmentNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  EnrollmentNotifier(this._ref) : super(const AsyncValue.data(null));

  Future<bool> enrollInCourse(String courseId) async {
    state = const AsyncValue.loading();
    try {
      final user = _ref.read(currentUserProvider);
      if (user == null) throw Exception('Not logged in');

      await FirebaseFirestore.instance
          .collection('enrollments')
          .doc(user.id)
          .collection('courses')
          .doc(courseId)
          .set({
        'enrolledAt': DateTime.now().toIso8601String(),
        'courseId': courseId,
      });
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<void> unenrollFromCourse(String courseId) async {
    state = const AsyncValue.loading();
    try {
      final user = _ref.read(currentUserProvider);
      if (user == null) return;
      await FirebaseFirestore.instance
          .collection('enrollments')
          .doc(user.id)
          .collection('courses')
          .doc(courseId)
          .delete();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final enrollmentNotifierProvider = StateNotifierProvider<EnrollmentNotifier, AsyncValue<void>>((ref) {
  return EnrollmentNotifier(ref);
});

// Continue learning provider
final continueLearningProvider = FutureProvider<List<Course>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];

  final enrolledSnap = await FirebaseFirestore.instance
      .collection('enrollments')
      .doc(user.id)
      .collection('courses')
      .get();

  if (enrolledSnap.docs.isEmpty) return [];

  final enrolledIds = enrolledSnap.docs.map((doc) => doc.id).toList();
  final courseSnaps = await Future.wait(
    enrolledIds.map((id) => FirebaseFirestore.instance.collection(AppConstants.coursesCollection).doc(id).get()),
  );

  return courseSnaps
      .where((snap) => snap.exists)
      .map((snap) => Course.fromFirestore(snap.id, snap.data()!))
      .toList();
});
