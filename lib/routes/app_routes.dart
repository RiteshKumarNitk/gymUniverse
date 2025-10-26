import 'package:go_router/go_router.dart';
import 'package:matrixgym/modules/splash/splash_page.dart';
import 'package:matrixgym/modules/intro/intro_page.dart';
import 'package:matrixgym/modules/auth/login_page.dart';
import 'package:matrixgym/modules/auth/signup_page.dart';
import 'package:matrixgym/modules/auth/forgot_password_page.dart';
import 'package:matrixgym/modules/auth/reset_password_page.dart';
import 'package:matrixgym/modules/dashboard/views/dashboard_page.dart';
import 'package:matrixgym/modules/exercise/views/calorie_calculator_page.dart';
import 'package:matrixgym/modules/exercise/views/workout_planner_page.dart';
import 'package:matrixgym/modules/exercise/views/progress_tracker_page.dart';


final GoRouter router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SplashPage()),
    GoRoute(path: '/intro', builder: (context, state) => const IntroPage()),
    GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
    GoRoute(path: '/signup', builder: (_, __) => const SignUpPage()),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordPage(),
    ),
    GoRoute(
      path: '/reset-password',
      builder: (context, state) => const ResetPasswordPage(),
    ),

    // ✅ FIX: Dashboard route no longer needs to process userData.
    GoRoute(
      path: '/dashboard',
      builder: (context, state) {
        // No longer need to extract 'extra'
        // final userData = state.extra as Map<String, dynamic>? ?? {};
        return const DashboardPage(); // Call the constructor without userData
      },
    ),

    // ✅ Exercise section routes
    GoRoute(
      path: '/calorie-calculator',
      builder: (_, __) => const CalorieCalculatorPage(),
    ),
    GoRoute(
      path: '/workout-planner',
      builder: (_, __) => const WorkoutPlannerPage(),
    ),
    GoRoute(
      path: '/progress-tracker',
      builder: (_, __) => const ProgressTrackerPage(),
    ),
  ],
);
