import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/ai_tutor/presentation/ai_tutor_screen.dart';
import '../../features/assessment/presentation/level_assessment_screen.dart';
import '../../features/assessment/presentation/preferences_setup_screen.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/onboarding_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/challenge_30d/presentation/challenge_30d_screen.dart';
import '../../features/dashboard/presentation/main_shell_screen.dart';
import '../../features/pronunciation/presentation/pronunciation_history_screen.dart';
import '../../features/pronunciation/presentation/pronunciation_practice_screen.dart';
import '../../features/quiz/presentation/daily_quiz_screen.dart';
import '../../features/speaking_challenge/presentation/one_minute_speaking_screen.dart';
import '../../features/srs/presentation/srs_revision_screen.dart';
import '../../features/vocabulary/presentation/daily_words_screen.dart';
import '../../features/vocabulary/presentation/word_detail_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authControllerProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final loc = state.matchedLocation;

      switch (authState.status) {
        case AuthStatus.initial:
          return loc == '/splash' ? null : '/splash';
        case AuthStatus.onboarding:
          return loc == '/onboarding' ? null : '/onboarding';
        case AuthStatus.unauthenticated:
          const allowed = ['/login', '/register', '/forgot-password'];
          return allowed.contains(loc) ? null : '/login';
        case AuthStatus.needsPreferences:
          const allowed = ['/preferences', '/assessment'];
          return allowed.contains(loc) ? null : '/preferences';
        case AuthStatus.authenticated:
          const guestOnly = [
            '/splash',
            '/onboarding',
            '/login',
            '/register',
            '/forgot-password',
            '/preferences',
            '/assessment',
          ];
          return guestOnly.contains(loc) ? '/home' : null;
      }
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
      GoRoute(
        path: '/preferences',
        builder: (context, state) => const PreferencesSetupScreen(),
      ),
      GoRoute(
        path: '/assessment',
        builder: (context, state) => const LevelAssessmentScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const MainShellScreen(),
      ),
      GoRoute(
        path: '/daily-words',
        builder: (context, state) => const DailyWordsScreen(),
      ),
      GoRoute(
        path: '/word/:wordId',
        builder: (context, state) => WordDetailScreen(
          wordId: state.pathParameters['wordId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/pronunciation',
        builder: (context, state) => PronunciationPracticeScreen(
          initialText: state.uri.queryParameters['text'],
        ),
      ),
      GoRoute(
        path: '/pronunciation/history',
        builder: (context, state) => const PronunciationHistoryScreen(),
      ),
      GoRoute(
        path: '/ai-tutor',
        builder: (context, state) => const AiTutorScreen(),
      ),
      GoRoute(
        path: '/one-minute-speaking',
        builder: (context, state) => const OneMinuteSpeakingScreen(),
      ),
      GoRoute(
        path: '/quiz',
        builder: (context, state) => const DailyQuizScreen(),
      ),
      GoRoute(
        path: '/srs',
        builder: (context, state) => const SRSRevisionScreen(),
      ),
      GoRoute(
        path: '/challenge-30d',
        builder: (context, state) => const Challenge30DScreen(),
      ),
    ],
  );
});
