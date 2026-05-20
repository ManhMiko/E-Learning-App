import 'package:cloud_firestore/cloud_firestore.dart';
import '../features/statistics/models/learning_stats_model.dart';

class LearningStatsService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<LearningStats> getLearningStats(String userId) async {
    final userDoc = await _db.collection('users').doc(userId).get();
    if (!userDoc.exists) return LearningStats.empty();

    final data = userDoc.data()!;
    final courseProgressData = data['courseProgress'] as List<dynamic>? ?? [];
    final studyLogsData = data['studyLogs'] as List<dynamic>? ?? [];
    final quizHistoryData = data['quizHistory'] as List<dynamic>? ?? [];

    final courseProgress = courseProgressData.map((e) {
      final map = e as Map<String, dynamic>;
      return CourseProgress(
        courseId: map['courseId'] ?? '',
        courseName: map['courseName'] ?? '',
        totalLessons: (map['totalLessons'] as num?)?.toInt() ?? 0,
        completedLessons: (map['completedLessons'] as num?)?.toInt() ?? 0,
        progressPercent: (map['progressPercent'] as num?)?.toDouble() ?? 0,
        isCompleted: map['isCompleted'] ?? false,
        lastAccessedAt: map['lastAccessedAt'] != null
            ? (map['lastAccessedAt'] as Timestamp).toDate()
            : null,
      );
    }).toList();

    final weeklyStudyMinutes = <String, int>{};
    for (final log in studyLogsData) {
      final map = log as Map<String, dynamic>;
      final date = (map['date'] as Timestamp).toDate();
      final weekKey = _getWeekKey(date);
      weeklyStudyMinutes[weekKey] = (weeklyStudyMinutes[weekKey] ?? 0) +
          ((map['studyMinutes'] as num?)?.toInt() ?? 0);
    }

    final quizHistory = quizHistoryData.map((e) {
      final map = e as Map<String, dynamic>;
      return QuizHistory(
        quizId: map['quizId'] ?? '',
        lessonTitle: map['lessonTitle'] ?? '',
        score: (map['score'] as num?)?.toInt() ?? 0,
        totalQuestions: (map['totalQuestions'] as num?)?.toInt() ?? 0,
        completedAt: (map['completedAt'] as Timestamp).toDate(),
      );
    }).toList();

    final dailyStudyLogs = studyLogsData.map((e) {
      final map = e as Map<String, dynamic>;
      return DailyStudyLog(
        date: (map['date'] as Timestamp).toDate(),
        studyMinutes: (map['studyMinutes'] as num?)?.toInt() ?? 0,
        lessonsCompleted: (map['lessonsCompleted'] as num?)?.toInt() ?? 0,
        xpEarned: (map['xpEarned'] as num?)?.toInt() ?? 0,
      );
    }).toList();

    final totalQuizzes = quizHistory.length;
    final avgScore = totalQuizzes > 0
        ? quizHistory.map((q) => q.scorePercent).reduce((a, b) => a + b) / totalQuizzes
        : 0.0;

    return LearningStats(
      totalCoursesCompleted:
          courseProgress.where((c) => c.isCompleted).length,
      totalLessonsCompleted:
          courseProgress.fold(0, (total, c) => total + c.completedLessons),
      totalQuizzesTaken: totalQuizzes,
      totalXpEarned: (data['xp'] as num?)?.toInt() ?? 0,
      totalStudyMinutes:
          studyLogsData.fold(0, (total, log) => total + ((log['studyMinutes'] as num?)?.toInt() ?? 0)),
      currentStreak: (data['streak'] as num?)?.toInt() ?? 0,
      longestStreak: (data['longestStreak'] as num?)?.toInt() ?? 0,
      averageQuizScore: avgScore,
      weeklyStudyMinutes: weeklyStudyMinutes,
      courseProgress: courseProgress,
      dailyStudyLogs: dailyStudyLogs,
      quizHistory: quizHistory,
    );
  }

  Future<void> logStudyActivity({
    required String userId,
    required int studyMinutes,
    required int lessonsCompleted,
    required int xpEarned,
  }) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    await _db.collection('users').doc(userId).update({
      'studyLogs': FieldValue.arrayUnion([
        {
          'date': Timestamp.fromDate(today),
          'studyMinutes': studyMinutes,
          'lessonsCompleted': lessonsCompleted,
          'xpEarned': xpEarned,
        },
      ]),
    });
  }

  Future<void> addQuizResult({
    required String userId,
    required String quizId,
    required String lessonTitle,
    required int score,
    required int totalQuestions,
  }) async {
    await _db.collection('users').doc(userId).update({
      'quizHistory': FieldValue.arrayUnion([
        {
          'quizId': quizId,
          'lessonTitle': lessonTitle,
          'score': score,
          'totalQuestions': totalQuestions,
          'completedAt': Timestamp.now(),
        },
      ]),
    });
  }

  String _getWeekKey(DateTime date) {
    final startOfWeek = date.subtract(Duration(days: date.weekday - 1));
    return '${startOfWeek.year}-${startOfWeek.month.toString().padLeft(2, '0')}-${startOfWeek.day.toString().padLeft(2, '0')}';
  }
}
