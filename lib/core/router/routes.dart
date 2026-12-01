class Routes {
  const Routes._();
  static const signup = '/signup';
  static const accountType = '/account-type';
  static const profileSetup = '/profile-setup';
  static const careProfileSetup = '/care-profile-setup';
  static const addPerson = '/care-profile-setup/add';
  static const home = '/home';
  static const assessmentIntro = '/assessment';
  static const assessmentMemory = '/assessment/memory';
  static const assessmentAttention = '/assessment/attention';
  static const assessmentProblem = '/assessment/problem';
  static const assessmentVisual = '/assessment/visual';
  static const assessmentReasoning = '/assessment/reasoning';
  static const assessmentComplete = '/assessment-complete';
  static const aiAnalysis = '/ai-analysis';
  static const cognitiveProfile = '/cognitive-profile';
  static const personalizedPlan = '/personalized-plan';
  static const weeklySchedule = '/weekly-schedule';

  /// Set to the payment screen's path once it exists (payment UI is a later
  /// drop; the app has no payment logic).
  static const String? payment = null;

  /// Reachable only when signed out.
  static const publicRoutes = {signup};

  /// Onboarding steps: signed in but profile not finished.
  static const onboardingRoutes = {accountType, profileSetup, careProfileSetup};
}
