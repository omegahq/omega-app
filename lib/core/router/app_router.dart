import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/ai_analysis/presentation/ai_analysis_screen.dart';
import '../widgets/app_shell.dart';
import '../../features/ai_analysis/presentation/assessment_complete_screen.dart';
import '../../features/ai_analysis/presentation/cognitive_profile_screen.dart';
import '../../features/ai_analysis/presentation/personalized_plan_screen.dart';
import '../../features/ai_analysis/presentation/sleep_stress_screen.dart';
import '../../features/assessment/presentation/assessment_intro_screen.dart';
import '../../features/schedule/presentation/weekly_schedule_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/assessment/presentation/bank_assessment_screen.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/data/password_recovery.dart';
import '../../features/auth/presentation/reset_password_screen.dart';
import '../../features/exercise/presentation/exercise_instructions_screen.dart';
import '../../features/exercise/presentation/exercise_play_screen.dart';
import '../../features/exercise/presentation/session_complete_screen.dart';
import '../../features/auth/presentation/signup_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/onboarding/presentation/account_type_screen.dart';
import '../../features/onboarding/presentation/care_profile_setup_screen.dart';
import '../../features/onboarding/presentation/profile_setup_screen.dart';
import '../../features/profile/data/profile_controller.dart';
import '../../features/profile/domain/models.dart';
import '../../features/progress/presentation/parent_dashboard_screen.dart';
import '../../features/progress/presentation/progress_screen.dart';
import '../../features/memory_bank/presentation/add_memory_item_screen.dart';
import '../../features/memory_bank/presentation/memory_bank_screen.dart';
import '../../features/payment/presentation/payment_screen.dart';
import '../../features/exercise/presentation/admin_questions_screen.dart';
import '../../features/voice_agent/presentation/memory_play_screen.dart';
import 'return_path.dart';
import 'routes.dart';

/// Bridges Riverpod state changes to go_router's refreshListenable.
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen<bool>(authProvider, (_, __) => notifyListeners());
    ref.listen<ProfileState>(profileProvider, (_, __) => notifyListeners());
    ref.listen<bool>(passwordRecoveryProvider, (_, __) => notifyListeners());
  }
}

/// Flow: signup -> account-type -> (profile-setup | care-profile-setup) -> home.
///
/// Guards:
///  - a recovery link: only /reset-password, because the link signs the user
///    in and the password still has to be set
///  - signed out: everything redirects to /signup, carrying the page the link
///    asked for so sign-in can return to it
///  - signed in, onboarding incomplete: only onboarding routes allowed; the
///    step is derived from what the profile already has
///  - signed in + complete: /signup and onboarding routes redirect to /home
///    (except /care-profile-setup/add, which is the "add another person" flow)
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);

  String? redirect(BuildContext context, GoRouterState state) {
    final signedIn = ref.read(authProvider);
    final profile = ref.read(profileProvider);
    final loc = state.matchedLocation;

    // A reset link is a signed-in session with a password still to choose, so
    // it is checked before the signed-in rules below.
    if (ref.read(passwordRecoveryProvider)) {
      return loc == Routes.resetPassword ? null : Routes.resetPassword;
    }

    if (!signedIn) {
      // Keep the destination: the visitor may have followed a link to a page
      // inside the app, and signing in should land there, not on the home tab.
      return Routes.publicRoutes.contains(loc)
          ? null
          : signupWithReturn(state.uri.toString());
    }
    if (!profile.onboardingComplete) {
      if (Routes.onboardingRoutes.contains(loc)) return null;
      return switch (profile.accountType) {
        null => Routes.accountType,
        AccountType.myself => Routes.profileSetup,
        AccountType.caregiver => Routes.careProfileSetup,
      };
    }
    if (loc == '/' ||
        Routes.publicRoutes.contains(loc) ||
        Routes.onboardingRoutes.contains(loc)) {
      return Routes.home;
    }
    return null;
  }

  final router = GoRouter(
    initialLocation: Routes.signup,
    refreshListenable: refresh,
    redirect: redirect,
    routes: [
      GoRoute(path: '/', redirect: (_, __) => Routes.signup),
      GoRoute(path: Routes.signup, builder: (_, __) => const SignupScreen()),
      GoRoute(
          path: Routes.resetPassword,
          builder: (_, __) => const ResetPasswordScreen()),
      GoRoute(
          path: Routes.accountType,
          builder: (_, __) => const AccountTypeScreen()),
      GoRoute(
          path: Routes.profileSetup,
          builder: (_, __) => const ProfileSetupScreen()),
      GoRoute(
        path: Routes.careProfileSetup,
        builder: (_, __) => const CareProfileSetupScreen(),
        routes: [
          GoRoute(
            path: 'add',
            builder: (_, __) =>
                const CareProfileSetupScreen(addingAnother: true),
          ),
          GoRoute(
            path: 'edit',
            builder: (_, state) =>
                CareProfileSetupScreen(editing: state.extra as CarePerson?),
          ),
        ],
      ),
      GoRoute(path: Routes.profile, builder: (_, __) => const ProfileScreen()),
      GoRoute(
          path: Routes.exerciseInstructions,
          builder: (_, __) => const ExerciseInstructionsScreen()),
      GoRoute(
          path: Routes.exercisePlay,
          builder: (_, __) => const ExercisePlayScreen()),
      GoRoute(
          path: Routes.sessionComplete,
          builder: (_, __) => const SessionCompleteScreen()),
      GoRoute(
          path: Routes.assessmentComplete,
          builder: (_, __) => const AssessmentCompleteScreen()),
      GoRoute(
          path: Routes.aiAnalysis,
          builder: (_, __) => const AiAnalysisScreen()),
      GoRoute(
          path: Routes.sleepStress,
          builder: (_, __) => const SleepStressScreen()),
      GoRoute(
          path: Routes.cognitiveProfile,
          builder: (_, __) => const CognitiveProfileScreen()),
      // The four tabs share the bottom navigation bar.
      ShellRoute(
        builder: (_, state, child) =>
            AppShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(path: Routes.home, builder: (_, __) => const HomeScreen()),
          GoRoute(
              path: Routes.progress,
              builder: (_, __) => const ProgressScreen()),
          GoRoute(
              path: Routes.weeklySchedule,
              builder: (_, __) => const WeeklyScheduleScreen()),
          GoRoute(
              path: Routes.settings,
              builder: (_, __) => const SettingsScreen()),
        ],
      ),
      GoRoute(
          path: Routes.parentDashboard,
          builder: (_, __) => const ParentDashboardScreen()),
      GoRoute(
          path: Routes.memoryBank,
          builder: (_, __) => const MemoryBankScreen()),
      GoRoute(
          path: Routes.memoryBankAdd,
          builder: (_, state) => AddMemoryItemScreen(
              type: state.uri.queryParameters['type'] ?? 'person')),
      GoRoute(
          path: Routes.payment, builder: (_, __) => const PaymentScreen()),
      GoRoute(
          path: Routes.adminQuestions,
          builder: (_, __) => const AdminQuestionsScreen()),
      GoRoute(
          path: Routes.memoryPlay,
          builder: (_, __) => const MemoryPlayScreen()),
      GoRoute(
          path: Routes.personalizedPlan,
          builder: (_, __) => const PersonalizedPlanScreen()),
      GoRoute(
        path: Routes.assessmentIntro,
        builder: (_, __) => const AssessmentIntroScreen(),
        routes: [
          GoRoute(
            path: 'memory',
            builder: (_, __) => const AssessmentGate(skill: 'memory'),
          ),
          GoRoute(
            path: 'attention',
            builder: (_, __) => const AssessmentGate(skill: 'attention'),
          ),
          GoRoute(
            path: 'problem',
            builder: (_, __) => const AssessmentGate(skill: 'problem'),
          ),
          GoRoute(
            path: 'visual',
            builder: (_, __) => const AssessmentGate(skill: 'visual'),
          ),
          GoRoute(
            path: 'reasoning',
            builder: (_, __) => const AssessmentGate(skill: 'reasoning'),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
