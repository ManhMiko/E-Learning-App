import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/learning_stats_model.dart';
import '../../../services/learning_stats_service.dart';

final learningStatsServiceProvider = Provider<LearningStatsService>((ref) {
  return LearningStatsService();
});

final learningStatsProvider = FutureProvider.family<LearningStats, String>((ref, userId) async {
  final service = ref.read(learningStatsServiceProvider);
  return service.getLearningStats(userId);
});

final currentUserStatsProvider = FutureProvider<LearningStats>((ref) async {
  throw UnimplementedError('Must be overridden with actual userId');
});
