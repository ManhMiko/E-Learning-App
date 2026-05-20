import 'package:equatable/equatable.dart';

class LearningStats extends Equatable {
  final int totalCoursesCompleted;
  final int totalLessonsCompleted;
  final int totalQuizzesTaken;
  final int totalXpEarned;
  final int totalStudyMinutes;
  final int currentStreak;
  final int longestStreak;
  final double averageQuizScore;
  final Map<String, int> weeklyStudyMinutes;
  final List<CourseProgress> courseProgress;
  final List<DailyStudyLog> dailyStudyLogs;
  final List<QuizHistory> quizHistory;

  const LearningStats({
    required this.totalCoursesCompleted,
    required this.totalLessonsCompleted,
    required this.totalQuizzesTaken,
    required this.totalXpEarned,
    required this.totalStudyMinutes,
    required this.currentStreak,
    required this.longestStreak,
    required this.averageQuizScore,
    required this.weeklyStudyMinutes,
    required this.courseProgress,
    required this.dailyStudyLogs,
    required this.quizHistory,
  });

  factory LearningStats.empty() => const LearningStats(
        totalCoursesCompleted: 0,
        totalLessonsCompleted: 0,
        totalQuizzesTaken: 0,
        totalXpEarned: 0,
        totalStudyMinutes: 0,
        currentStreak: 0,
        longestStreak: 0,
        averageQuizScore: 0,
        weeklyStudyMinutes: {},
        courseProgress: [],
        dailyStudyLogs: [],
        quizHistory: [],
      );

  @override
  List<Object?> get props => [
        totalCoursesCompleted,
        totalLessonsCompleted,
        totalQuizzesTaken,
        totalXpEarned,
        totalStudyMinutes,
        currentStreak,
        longestStreak,
        averageQuizScore,
        weeklyStudyMinutes,
        courseProgress,
        dailyStudyLogs,
        quizHistory,
      ];
}

class CourseProgress extends Equatable {
  final String courseId;
  final String courseName;
  final int totalLessons;
  final int completedLessons;
  final double progressPercent;
  final bool isCompleted;
  final DateTime? lastAccessedAt;

  const CourseProgress({
    required this.courseId,
    required this.courseName,
    required this.totalLessons,
    required this.completedLessons,
    required this.progressPercent,
    required this.isCompleted,
    this.lastAccessedAt,
  });

  @override
  List<Object?> get props => [
        courseId,
        courseName,
        totalLessons,
        completedLessons,
        progressPercent,
        isCompleted,
        lastAccessedAt,
      ];
}

class DailyStudyLog extends Equatable {
  final DateTime date;
  final int studyMinutes;
  final int lessonsCompleted;
  final int xpEarned;

  const DailyStudyLog({
    required this.date,
    required this.studyMinutes,
    required this.lessonsCompleted,
    required this.xpEarned,
  });

  @override
  List<Object?> get props => [date, studyMinutes, lessonsCompleted, xpEarned];
}

class QuizHistory extends Equatable {
  final String quizId;
  final String lessonTitle;
  final int score;
  final int totalQuestions;
  final DateTime completedAt;

  const QuizHistory({
    required this.quizId,
    required this.lessonTitle,
    required this.score,
    required this.totalQuestions,
    required this.completedAt,
  });

  double get scorePercent => totalQuestions > 0 ? (score / totalQuestions) * 100 : 0;

  @override
  List<Object?> get props => [quizId, lessonTitle, score, totalQuestions, completedAt];
}
