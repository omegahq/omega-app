class Routes {
  const Routes._();
  static const signup = '/signup';
  static const resetPassword = '/reset-password';
  static const accountType = '/account-type';
  static const profileSetup = '/profile-setup';
  static const careProfileSetup = '/care-profile-setup';
  static const addPerson = '/care-profile-setup/add';
  static const editPerson = '/care-profile-setup/edit';
  static const settings = '/settings';
  static const profile = '/profile';
  static const home = '/home';
  static const assessmentIntro = '/assessment';
  static const assessmentMemory = '/assessment/memory';
  static const assessmentAttention = '/assessment/attention';
  static const assessmentProblem = '/assessment/problem';
  static const assessmentVisual = '/assessment/visual';
  static const assessmentReasoning = '/assessment/reasoning';
  static const assessmentComplete = '/assessment-complete';
  static const aiAnalysis = '/ai-analysis';
  static const sleepStress = '/sleep-stress';
  static const cognitiveProfile = '/cognitive-profile';
  static const personalizedPlan = '/personalized-plan';
  static const weeklySchedule = '/weekly-schedule';
  static const progress = '/progress';
  static const parentDashboard = '/parent-dashboard';
  static const memoryBank = '/memory-bank';
  static const memoryBankAdd = '/memory-bank/add';
  static const exerciseInstructions = '/exercise-instructions';
  static const exercisePlay = '/exercise-play';
  static const sessionComplete = '/session-complete';
  static const payment = '/payment';
  static const adminQuestions = '/admin/questions';
  static const memoryPlay = '/memory-play';

  /// Reachable only when signed out.
  static const publicRoutes = {signup};

  /// Onboarding steps: signed in but profile not finished.
  static const onboardingRoutes = {accountType, profileSetup, careProfileSetup};
}
