import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/onboarding_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/course/screens/course_detail_screen.dart';
import '../../features/course/screens/course_list_screen.dart';
import '../../features/course/screens/bookmarks_screen.dart';
import '../../features/lesson/screens/lesson_screen.dart';
import '../../features/lesson/screens/notes_screen.dart';
import '../../features/quiz/screens/quiz_screen.dart';
import '../../features/quiz/screens/quiz_result_screen.dart';
import '../../features/quiz/screens/quiz_review_screen.dart';
import '../../features/chatbot/screens/chat_screen.dart';
import '../../features/ai_home/screens/ai_home_screen.dart';
import '../../features/ai_quiz/screens/ai_quiz_screen.dart';
import '../../features/ai_exercise/screens/ai_exercise_screen.dart';
import '../../features/ai_study_plan/screens/ai_study_plan_screen.dart';
import '../../features/gamification/screens/profile_screen.dart';
import '../../features/gamification/screens/edit_profile_screen.dart';
import '../../features/gamification/screens/leaderboard_screen.dart';
import '../../features/gamification/screens/challenge_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/statistics/screens/statistics_dashboard_screen.dart';
import '../../features/admin/screens/admin_dashboard_screen.dart';
import '../../features/admin/screens/admin_course_screen.dart';
import '../../features/admin/screens/admin_lesson_screen.dart';
import '../../features/admin/screens/admin_quiz_screen.dart';
import '../../features/admin/screens/admin_login_screen.dart';
import '../../features/admin/screens/admin_user_screen.dart';
import 'app_shell.dart';
import 'splash_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isLoggedIn = authState.user != null;
      final isLoggingIn = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register' ||
          state.matchedLocation == '/forgot-password';

      if (state.matchedLocation == '/splash') return null;

      if (!isLoggedIn && !isLoggingIn) {
        return '/login';
      }

      if (isLoggedIn && isLoggingIn) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomeScreen(),
            ),
          ),
          GoRoute(
            path: '/ai',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AIHomeScreen(),
            ),
          ),
          GoRoute(
            path: '/courses',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: CourseListScreen(),
            ),
          ),
          GoRoute(
            path: '/chat',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ChatScreen(),
            ),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfileScreen(),
            ),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: SettingsScreen(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/ai-quiz',
        builder: (context, state) => const AIQuizScreen(),
      ),
      GoRoute(
        path: '/ai-exercise',
        builder: (context, state) => const AIExerciseScreen(),
      ),
      GoRoute(
        path: '/ai-study-plan',
        builder: (context, state) => const AIStudyPlanScreen(),
      ),
      GoRoute(
        path: '/course/:id',
        builder: (context, state) => CourseDetailScreen(
          courseId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/lesson/:courseId/:lessonId',
        builder: (context, state) => LessonScreen(
          courseId: state.pathParameters['courseId']!,
          lessonId: state.pathParameters['lessonId']!,
        ),
      ),
      GoRoute(
        path: '/quiz/:lessonId',
        builder: (context, state) => QuizScreen(
          lessonId: state.pathParameters['lessonId']!,
        ),
      ),
      GoRoute(
        path: '/quiz-result/:lessonId/:score/:total',
        builder: (context, state) => QuizResultScreen(
          lessonId: state.pathParameters['lessonId']!,
          score: int.parse(state.pathParameters['score']!),
          total: int.parse(state.pathParameters['total']!),
          userAnswers: (state.extra as List<int>?) ?? [],
        ),
      ),
      GoRoute(
        path: '/quiz-review/:lessonId/:score/:total',
        builder: (context, state) {
          final answers = (state.extra as List<int>?) ?? [];
          return QuizReviewScreen(
            lessonId: state.pathParameters['lessonId']!,
            score: int.parse(state.pathParameters['score']!),
            total: int.parse(state.pathParameters['total']!),
            userAnswers: answers,
          );
        },
      ),
      GoRoute(
        path: '/leaderboard',
        builder: (context, state) => const LeaderboardScreen(),
      ),
      GoRoute(
        path: '/challenges',
        builder: (context, state) => const ChallengeScreen(),
      ),
      GoRoute(
        path: '/bookmarks',
        builder: (context, state) => const BookmarksScreen(),
      ),
      GoRoute(
        path: '/notes',
        builder: (context, state) => const NotesScreen(),
      ),
      GoRoute(
        path: '/edit-profile',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/statistics',
        builder: (context, state) => const StatisticsDashboardScreen(),
      ),
      // Admin routes
      GoRoute(
        path: '/admin/login',
        builder: (context, state) => const AdminLoginScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: '/admin/courses',
        builder: (context, state) => const AdminCourseScreen(),
      ),
      GoRoute(
        path: '/admin/lessons',
        builder: (context, state) => const AdminLessonScreen(),
      ),
      GoRoute(
        path: '/admin/quizzes',
        builder: (context, state) => const AdminQuizScreen(),
      ),
      GoRoute(
        path: '/admin/users',
        builder: (context, state) => const AdminUserScreen(),
      ),
    ],
  );
});
