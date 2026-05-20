class AppConstants {
  // App Info
  static const String appName = 'E-Learning';
  static const String appVersion = '1.0.0';

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String coursesCollection = 'courses';
  static const String lessonsCollection = 'lessons';
  static const String quizzesCollection = 'quizzes';
  static const String chatHistoryCollection = 'chat_history';
  static const String notificationsCollection = 'notifications';

  // XP System
  static const int xpPerLesson = 20;
  static const int xpPerQuiz = 30;
  static const int xpPerPerfectQuiz = 50;
  static const int xpPerStreak = 10;
  static const int xpPerCourseComplete = 100;

  // Level thresholds (XP needed to reach each level)
  static List<int> get levelThresholds {
    final List<int> thresholds = [0, 100];
    for (int i = 2; i < 50; i++) {
      thresholds.add(thresholds[i - 1] + (i * 100));
    }
    return thresholds;
  }

  // Streak
  static const int streakBonusDay7 = 50;
  static const int streakBonusDay30 = 200;

  // Gemini API
  static const String geminiApiKey = 'AIzaSyB-MPd6yh7xN8MWw0DPK2B_IdfxSXQMfLI';

  // Cloudinary (for file uploads)
  static const String cloudinaryCloudName = 'default';
  static const String cloudinaryUploadPreset = 'elearning_unsigned';

  // Pagination
  static const int pageSize = 20;

  // Cache
  static const Duration cacheDuration = Duration(hours: 1);

  // Animation
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 500);
}
