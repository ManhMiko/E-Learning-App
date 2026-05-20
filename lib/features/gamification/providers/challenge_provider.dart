import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/daily_challenge_model.dart';
import '../../auth/providers/auth_provider.dart';

final dailyChallengesProvider = StreamProvider<List<DailyChallengeModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(_defaultDailyChallenges());

  return FirebaseFirestore.instance
      .collection('user_challenges')
      .doc(user.id)
      .collection('challenges')
      .where('expiresAt', isGreaterThan: DateTime.now())
      .snapshots()
      .asyncMap((snap) async {
    if (snap.docs.isEmpty) {
      return _defaultDailyChallenges();
    }
    return snap.docs.map((doc) => DailyChallengeModel.fromFirestore(doc.id, doc.data())).toList();
  });
});

List<DailyChallengeModel> _defaultDailyChallenges() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = today.add(const Duration(days: 1));

  return [
    DailyChallengeModel(
      id: 'daily_1',
      title: 'Học bài đầu tiên',
      description: 'Hoàn thành một bài học bất kỳ',
      xpReward: 20,
      type: ChallengeType.daily,
      targetCount: 1,
      currentCount: 0,
      isCompleted: false,
      expiresAt: tomorrow,
      createdAt: today,
    ),
    DailyChallengeModel(
      id: 'daily_2',
      title: 'Kiểm tra kiến thức',
      description: 'Làm một bài quiz',
      xpReward: 30,
      type: ChallengeType.daily,
      targetCount: 1,
      currentCount: 0,
      isCompleted: false,
      expiresAt: tomorrow,
      createdAt: today,
    ),
    DailyChallengeModel(
      id: 'daily_3',
      title: 'Tích cực học tập',
      description: 'Hoàn thành 3 bài học trong ngày',
      xpReward: 50,
      type: ChallengeType.daily,
      targetCount: 3,
      currentCount: 0,
      isCompleted: false,
      expiresAt: tomorrow,
      createdAt: today,
    ),
    DailyChallengeModel(
      id: 'weekly_1',
      title: 'Tuần năng suất',
      description: 'Hoàn thành 20 bài học trong tuần',
      xpReward: 200,
      type: ChallengeType.weekly,
      targetCount: 20,
      currentCount: 0,
      isCompleted: false,
      expiresAt: today.add(const Duration(days: 7)),
      createdAt: today,
    ),
  ];
}

class ChallengeNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  ChallengeNotifier(this._ref) : super(const AsyncValue.data(null));

  Future<void> updateProgress(String challengeId, int newCount) async {
    try {
      final user = _ref.read(currentUserProvider);
      if (user == null) return;

      await FirebaseFirestore.instance
          .collection('user_challenges')
          .doc(user.id)
          .collection('challenges')
          .doc(challengeId)
          .update({
        'currentCount': newCount,
        'isCompleted': true,
      });
    } catch (_) {}
  }

  Future<void> claimReward(DailyChallengeModel challenge) async {
    try {
      final user = _ref.read(currentUserProvider);
      if (user == null) return;

      if (!challenge.isCompleted) return;

      await _ref.read(authStateProvider.notifier).updateUserXP(challenge.xpReward);
      await FirebaseFirestore.instance
          .collection('user_challenges')
          .doc(user.id)
          .collection('challenges')
          .doc(challenge.id)
          .update({'isCompleted': true});
    } catch (_) {}
  }
}

final challengeNotifierProvider = StateNotifierProvider<ChallengeNotifier, AsyncValue<void>>((ref) {
  return ChallengeNotifier(ref);
});
