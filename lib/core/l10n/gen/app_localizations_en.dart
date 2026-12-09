// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Omega';

  @override
  String get back => 'Back';

  @override
  String get switchLanguage => 'Switch language';

  @override
  String get langCurrentLabel => 'EN';

  @override
  String get langOtherLabel => 'ع';

  @override
  String get continueLabel => 'Continue';

  @override
  String get years => 'years';

  @override
  String get min => 'min';

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get stubNotice => 'This screen is not ported yet.';

  @override
  String get headingSignup => 'Create your account';

  @override
  String get headingLogin => 'Welcome back';

  @override
  String get subSignup => 'Let\'s start your cognitive journey.';

  @override
  String get subLogin => 'Continue where you left off.';

  @override
  String get tabSignup => 'Sign Up';

  @override
  String get tabLogin => 'Login';

  @override
  String get labelName => 'Full Name';

  @override
  String get labelEmail => 'Email';

  @override
  String get labelPassword => 'Password';

  @override
  String get phName => 'Mohamed Mounir';

  @override
  String get phEmail => 'you@example.com';

  @override
  String get forgot => 'Forgot password?';

  @override
  String get btnSignup => 'Create Account';

  @override
  String get btnLogin => 'Login';

  @override
  String get orText => 'Or continue with';

  @override
  String get footerSignup => 'Already have an account?';

  @override
  String get footerLogin => 'New here?';

  @override
  String get footerLinkSignup => 'Login';

  @override
  String get footerLinkLogin => 'Sign Up';

  @override
  String get errName => 'Please enter your full name';

  @override
  String get errEmail => 'Please enter a valid email';

  @override
  String get errPassword => 'Password must be at least 6 characters';

  @override
  String get showPass => 'Show password';

  @override
  String get hidePass => 'Hide password';

  @override
  String get socialStub => 'Social sign-in is not set up yet.';

  @override
  String get checkEmailConfirm =>
      'Check your email to confirm your account, then log in.';

  @override
  String get resetSent => 'Password reset email sent.';

  @override
  String get enterEmailFirst => 'Enter your email first.';

  @override
  String stepOf3(int n) {
    return 'Step $n of 3';
  }

  @override
  String get atHeading => 'Who is this account for?';

  @override
  String get atSub =>
      'We\'ll tailor the experience to match the right cognitive profile.';

  @override
  String get atMyself => 'Myself';

  @override
  String get atMyselfDesc => 'I\'ll be training on my own.';

  @override
  String get atCaregiver => 'Someone I care for';

  @override
  String get atCaregiverDesc => 'A family member or loved one I support.';

  @override
  String get atInfo =>
      'If you choose \"Someone I care for\", we\'ll help you build a personalized memory bank and cognitive training plan for them.';

  @override
  String get psHeading => 'Let\'s build your profile';

  @override
  String get psSub => 'A few details to shape your personalized training plan.';

  @override
  String get psTitleAge => 'Your Age';

  @override
  String get titleDays => 'Preferred Training Days';

  @override
  String get titleHours => 'Available Time Per Day';

  @override
  String get daySun => 'Sun';

  @override
  String get dayMon => 'Mon';

  @override
  String get dayTue => 'Tue';

  @override
  String get dayWed => 'Wed';

  @override
  String get dayThu => 'Thu';

  @override
  String get dayFri => 'Fri';

  @override
  String get daySat => 'Sat';

  @override
  String get hour1 => 'hour';

  @override
  String get hours => 'hours';

  @override
  String get psInfo =>
      'We use these details to personalize your training schedule and exercise difficulty. Your data is stored privately and securely.';

  @override
  String get errAge => 'Age must be between 6 and 120';

  @override
  String get errDays => 'Please select at least one training day';

  @override
  String get errHours => 'Please select your available time';

  @override
  String get caregiverBadge => 'Caregiver Mode';

  @override
  String get cpHeadingFirst => 'Tell us about them';

  @override
  String get cpSubFirst =>
      'We\'ll create a personalized cognitive experience for the person you care for.';

  @override
  String get cpHeadingAdd => 'Add another person';

  @override
  String get cpSubAdd =>
      'Add a new person to your care circle. Their data is stored separately and securely.';

  @override
  String get cpTitleName => 'Their Name';

  @override
  String get cpTitleRelation => 'Their Relationship to You';

  @override
  String get cpTitleAge => 'Their Age';

  @override
  String get cpTitleGender => 'Gender';

  @override
  String get cpTitleGoal => 'What\'s your main goal?';

  @override
  String get cpPhName => 'Omar';

  @override
  String get relParent => 'Parent';

  @override
  String get relGrandparent => 'Grandparent';

  @override
  String get relChild => 'Child';

  @override
  String get relSibling => 'Sibling';

  @override
  String get relSpouse => 'Spouse';

  @override
  String get relOther => 'Other';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get goalFullName => 'Assess & Train';

  @override
  String get goalFullDesc => 'Cognitive assessment + full training plan';

  @override
  String get goalMemoryName => 'Memory Care';

  @override
  String get goalMemoryDesc => 'Personal memory training via AI conversation';

  @override
  String get cpContinueFirst => 'Continue';

  @override
  String get cpContinueAdd => 'Add Person';

  @override
  String get cpErrName => 'Please enter their name';

  @override
  String get cpErrRelation => 'Please choose the relationship';

  @override
  String get cpErrAge => 'Age must be between 3 and 120';

  @override
  String get cpErrGoal => 'Please choose a goal';

  @override
  String get greetMorning => 'Good Morning';

  @override
  String get greetAfternoon => 'Good Afternoon';

  @override
  String get greetEvening => 'Good Evening';

  @override
  String get heroTag => 'Today\'s Workout';

  @override
  String get heroTitle => 'Cognitive Training';

  @override
  String get heroSub => 'Ready to train your mind?';

  @override
  String get heroRestTitle => 'Rest Day';

  @override
  String get heroRestSub => 'Take a break — you deserve it!';

  @override
  String get heroTotalLabel => 'Total';

  @override
  String get heroTotalUnit => 'min';

  @override
  String get startLabel => 'Start Workout';

  @override
  String get restDayText => 'No sessions today. See you tomorrow!';

  @override
  String heroTagChild(String name) {
    return '$name\'s Workout';
  }

  @override
  String heroTitleChild(String name) {
    return '$name\'s Training';
  }

  @override
  String get heroSubChild => 'Ready to train their mind?';

  @override
  String heroRestSubChild(String name) {
    return 'No training scheduled for $name today.';
  }

  @override
  String restDayTextChild(String name) {
    return 'No sessions for $name today.';
  }

  @override
  String get memHeroTag => 'Memory Care';

  @override
  String get memHeroTitle => 'Memory Conversation';

  @override
  String get memHeroSub =>
      'Have a warm AI conversation about the people and moments you love.';

  @override
  String get memStartLabel => 'Start Conversation';

  @override
  String memHeroTitleChild(String name) {
    return '$name\'s Memory Chat';
  }

  @override
  String get memHeroSubChild =>
      'A gentle AI conversation about their memories.';

  @override
  String get memStartLabelChild => 'Start Chat';

  @override
  String get memRecentTitle => 'Recent Sessions';

  @override
  String get memNoSessions => 'No conversations yet — start your first one!';

  @override
  String get memorySectionTitle => 'Personal Memory';

  @override
  String get progressSectionTitle => 'This Week\'s Progress';

  @override
  String get chartSectionTitle => 'Weekly Trend';

  @override
  String get seeAllText => 'See All';

  @override
  String get memoryEmptyTitle => 'Build Your Memory Bank';

  @override
  String get memoryEmptyText =>
      'Add important people and moments to unlock personalized memory training.';

  @override
  String get memoryEmptyBtn => 'Add First Person';

  @override
  String get quickProgress => 'Progress';

  @override
  String get quickProgressSub => 'Track your gains';

  @override
  String get quickSchedule => 'Schedule';

  @override
  String get quickScheduleSub => 'See your week';

  @override
  String get assessHeroTitle => 'Take Your Assessment';

  @override
  String assessHeroTitleChild(String name) {
    return 'Take $name\'s Assessment';
  }

  @override
  String get assessHeroDesc =>
      'A 10-minute cognitive check to understand your unique strengths and build your personalized training plan.';

  @override
  String get assessBtnLabel => 'Take Your Assessment';

  @override
  String get switcherTitle => 'People I care for';

  @override
  String get switcherSub => 'Switch between the people you support.';

  @override
  String get addPersonSheetLabel => 'Add another person';

  @override
  String get personPendingAssess => 'Assessment needed';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get signOut => 'Sign out';

  @override
  String get skillMemory => 'Memory';

  @override
  String get skillProblem => 'Problem Solving';

  @override
  String get skillVisual => 'Visual Skills';

  @override
  String get skillAttention => 'Attention';

  @override
  String get skillReasoning => 'Reasoning';

  @override
  String get levelBeginner => 'Beginner';

  @override
  String get levelLearning => 'Learning';

  @override
  String get levelIntermediate => 'Intermediate';

  @override
  String get levelAdvanced => 'Advanced';

  @override
  String get levelExpert => 'Expert';

  @override
  String get voiceNotConfigured =>
      'Voice conversation needs Supabase and the gemini-token function. Not available yet.';

  @override
  String get voiceTokenOk =>
      'Voice session token received. Live audio is not implemented yet.';

  @override
  String get chartStub => 'Weekly trend appears once you have a few sessions.';

  @override
  String get aiHeading => 'Let\'s assess your cognitive skills';

  @override
  String get aiSub =>
      'This helps us understand your current performance and build a personalized training plan just for you.';

  @override
  String get aiDuration => 'Takes about 8–10 minutes';

  @override
  String get aiSkillsTitle => 'What we\'ll assess';

  @override
  String get aiInfo =>
      'This isn\'t a test — answer naturally. There are no right or wrong results, only a snapshot of where you are now.';

  @override
  String get aiStart => 'Start Assessment';

  @override
  String get aiHint =>
      'You can pause anytime. Progress is saved automatically.';

  @override
  String get attStartTitle => 'Attention Challenge';

  @override
  String get attStartDesc => 'Test your focus through quick interactive games.';

  @override
  String get attTransGreat => 'Great Job!';

  @override
  String get attTransGreatDesc => 'You did really well on this challenge.';

  @override
  String get attTransEncourage => 'Good Effort!';

  @override
  String get attTransEncourageDesc => 'Every practice makes you stronger.';

  @override
  String get attNext => 'Next';

  @override
  String get attExitMsg => 'Exit? Progress will be lost.';

  @override
  String attScore(int n) {
    return 'Score: $n%';
  }

  @override
  String get asmExitMsg => 'Exit? Progress will be lost.';

  @override
  String get asmNext => 'Next';

  @override
  String get asmConfirm => 'Confirm';

  @override
  String get asmStartChallenge => 'Start Challenge';

  @override
  String get asmExitAction => 'Exit';

  @override
  String get attG3End => 'Last game done!';

  @override
  String get colRed => 'Red';

  @override
  String get colBlue => 'Blue';

  @override
  String get colGreen => 'Green';

  @override
  String get colYellow => 'Yellow';

  @override
  String get memStartTitle => 'Memory Challenge';

  @override
  String get memStartDesc =>
      'Test your visual memory through quick interactive games.';

  @override
  String get memTransGreat => 'Great Job!';

  @override
  String get memTransGreatDesc => 'You did really well.';

  @override
  String get memTransEncourage => 'Good Effort!';

  @override
  String get memTransEncourageDesc => 'Keep practicing to get better.';

  @override
  String get probStartTitle => 'Problem Solving';

  @override
  String get probStartDesc =>
      'Test your logic and planning through 3 mini-puzzles.';

  @override
  String get probTransGreat => 'Brilliant!';

  @override
  String get probTransGreatDesc => 'You solved the puzzles excellently!';

  @override
  String get probTransEncourage => 'Good Effort!';

  @override
  String get probTransEncourageDesc =>
      'Every puzzle makes you smarter. Keep practicing!';

  @override
  String get visStartTitle => 'Visual Challenge';

  @override
  String get visStartDesc => 'Test your visual memory and spatial reasoning.';

  @override
  String get visTransGreat => 'Sharp eyes!';

  @override
  String get visTransGreatDesc => 'You have excellent visual perception!';

  @override
  String get visTransEncourage => 'Good Effort!';

  @override
  String get visTransEncourageDesc =>
      'Visual puzzles need practice. Let\'s keep going!';

  @override
  String get reaStartTitle => 'Reasoning Challenge';

  @override
  String get reaStartDesc => 'Test your logic and deduction skills.';

  @override
  String get reaFinish => 'Finish Assessment';

  @override
  String get reaTransGreat => 'Genius!';

  @override
  String get reaTransGreatDesc => 'Your logic and deduction are excellent!';

  @override
  String get reaTransEncourage => 'Good Effort!';

  @override
  String get reaTransEncourageDesc => 'Reasoning takes practice. Keep going!';

  @override
  String get cmpTitle => 'Assessment Complete!';

  @override
  String get cmpDesc =>
      'You\'ve finished all 5 cognitive challenges. Great job!';

  @override
  String get cmpAiText => 'AI is analyzing your results';

  @override
  String get cmpSection => 'Your Results';

  @override
  String get cmpCount => '5 skills';

  @override
  String get cmpNext => 'See My Cognitive Profile';

  @override
  String get anaTitle => 'Analyzing Your Results';

  @override
  String get anaSubtitle =>
      'Our AI is processing your cognitive data to build your personalized profile.';

  @override
  String get anaProgress => 'Processing';

  @override
  String get anaStep0 => 'Analyzing memory patterns';

  @override
  String get anaStep1 => 'Evaluating attention focus';

  @override
  String get anaStep2 => 'Assessing problem-solving skills';

  @override
  String get anaStep3 => 'Comparing visual recognition';

  @override
  String get anaStep4 => 'Evaluating reasoning abilities';

  @override
  String get profGreet => 'Welcome back,';

  @override
  String get profOverall => 'Your Cognitive Score';

  @override
  String get profSkills => 'All Skills';

  @override
  String get profStrengths => 'Your Strengths';

  @override
  String get profNeeds => 'Needs More Practice';

  @override
  String get profNext => 'See My Training Plan';

  @override
  String get profExcellent => 'Excellent';

  @override
  String get profGood => 'Good';

  @override
  String get profNeedsPractice => 'Needs Practice';

  @override
  String get profTopSkill => 'Top Skill';

  @override
  String get profPriorityFocus => 'Priority Focus';

  @override
  String get profAiSummary => 'AI Summary';

  @override
  String get profAiLocal =>
      'AI notes are unavailable right now. These are your scores only.';

  @override
  String get planBadge => 'AI Generated Plan';

  @override
  String get planTitle => 'We\'ve created a plan for you';

  @override
  String get planDesc =>
      'Based on your assessment, we\'ve prioritized the skills that need the most attention.';

  @override
  String get planSection => 'Your Priorities';

  @override
  String get planNext => 'See Weekly Schedule';

  @override
  String get planPriority => 'Priority';

  @override
  String get planCurrent => 'Current';

  @override
  String get planReasonLow =>
      'This skill is a top focus area. Consistent practice will build it up.';

  @override
  String get planReasonMid =>
      'This skill needs strengthening. Regular sessions will help.';

  @override
  String get planReasonHigh =>
      'This is a strong skill — we\'ll keep it sharp with light training.';

  @override
  String planPerWeek(String n) {
    return '$n / week';
  }

  @override
  String planMin(String n) {
    return '$n min';
  }

  @override
  String get wsPremiumBadge => 'Premium Feature';

  @override
  String get wsPaywallTitle => 'Unlock Your Weekly Schedule';

  @override
  String get wsPaywallDesc =>
      'Get a fully personalized week-by-week training plan built by AI around your life.';

  @override
  String get wsPriceLabel => 'One-time purchase';

  @override
  String get wsPricePeriod => '/ month';

  @override
  String get wsPriceNote => 'Cancel anytime · No recurring fees';

  @override
  String get wsSubscribe => 'Subscribe Now';

  @override
  String get wsSkip => 'Skip for now';

  @override
  String get wsFeature1 => 'Personalized 7-day training plan';

  @override
  String get wsFeature2 => 'Adaptive scheduling around your routine';

  @override
  String get wsFeature3 => 'Rest days automatically optimized';

  @override
  String get wsFeature4 => 'Progress tracking across each week';

  @override
  String get wsUnlockedBadge => 'Premium Unlocked';

  @override
  String get wsHeaderTitle => 'This Week';

  @override
  String get wsHeaderSub => 'Your personalized training schedule.';

  @override
  String get wsSection => 'Weekly Plan';

  @override
  String get wsGoHome => 'Go to Home';

  @override
  String get wsToday => 'Today';

  @override
  String get wsRestDay => 'Rest day';

  @override
  String get wsSessionsLabel => 'Sessions';

  @override
  String get wsMinutesLabel => 'Total Time';

  @override
  String get wsPaymentStub =>
      'The payment screen is not part of this build yet.';

  @override
  String get stSectionAdmin => 'Admin';

  @override
  String get stSectionPeople => 'People I Care For';

  @override
  String get stSectionApp => 'App Settings';

  @override
  String get stSectionAccount => 'Account';

  @override
  String get stLabelName => 'Name';

  @override
  String get stLabelAge => 'Age';

  @override
  String get stNotSet => 'Not set';

  @override
  String get stNoPeople => 'No people added yet';

  @override
  String get stNoPeopleHint => 'Add someone you care for to get started.';

  @override
  String get stAddPersonBtn => 'Add Another Person';

  @override
  String get stLabelLanguage => 'App Language';

  @override
  String get stLabelVoice => 'Voice Mode';

  @override
  String get stLabelVoiceValue => 'Read Personal Memory aloud';

  @override
  String get stLabelFont => 'Font Size';

  @override
  String get stLabelFontValue => 'Adjust text size';

  @override
  String get stLabelNotif => 'Notifications';

  @override
  String get stLabelNotifValue => 'Daily reminders and reports';

  @override
  String get stLabelLogout => 'Log Out';

  @override
  String get stLabelLogoutValue => 'Sign out of your account';

  @override
  String get stLabelDelete => 'Delete Account';

  @override
  String get stLabelDeleteValue => 'Permanently remove all data';

  @override
  String get stEditNameTitle => 'Edit Name';

  @override
  String get stEditNameText => 'Enter your new name.';

  @override
  String get stEditEmailTitle => 'Edit Email';

  @override
  String get stEditEmailText => 'Enter your new email.';

  @override
  String get stEditAgeTitle => 'Edit Age';

  @override
  String get stEditAgeText => 'Enter your age (6-120).';

  @override
  String get stSave => 'Save';

  @override
  String get stCancel => 'Cancel';

  @override
  String get stConfirmDeletePersonTitle => 'Delete this person?';

  @override
  String get stConfirmDeletePersonText =>
      'All their data, memory bank, and training plan will be permanently removed.';

  @override
  String get stConfirmDeletePersonConfirm => 'Delete';

  @override
  String get stConfirmLogoutTitle => 'Log out?';

  @override
  String get stConfirmLogoutText => 'You can sign back in anytime.';

  @override
  String get stConfirmLogoutConfirm => 'Log Out';

  @override
  String get stConfirmDeleteAccountTitle => 'Delete account?';

  @override
  String get stConfirmDeleteAccountText =>
      'This will permanently delete your account and all data. This cannot be undone.';

  @override
  String get stConfirmDeleteAccountConfirm => 'Delete';

  @override
  String get stSaved => 'Saved';

  @override
  String get stLanguageChanged => 'Language changed';

  @override
  String get stPersonDeleted => 'Person deleted';

  @override
  String get stInvalidEmail => 'Invalid email';

  @override
  String get stInvalidAge => 'Age must be 6-120';

  @override
  String cpHeadingEdit(String name) {
    return 'Edit $name';
  }

  @override
  String get cpSubEdit =>
      'Update their information to keep their training personalized.';

  @override
  String get ixSectionTitle => 'How to play';

  @override
  String get ixTipLabel => 'Quick Tip';

  @override
  String get ixStartLabel => 'Start Exercise';

  @override
  String get ixDuration => 'Duration';

  @override
  String get ixRounds => 'Rounds';

  @override
  String get ixMode => 'Mode';

  @override
  String get ixDifficulty => 'Difficulty';

  @override
  String get ixLevel => 'Level';

  @override
  String get ixMin => 'min';

  @override
  String get ixAdaptive => 'Adaptive';

  @override
  String get ixLoadingText => 'All done! Taking you to your summary...';

  @override
  String get ixMemoryBadge => 'Memory Track';

  @override
  String get ixMemoryTitle => 'Sequence Memory';

  @override
  String get ixMemorySub =>
      'Remember the sequence of items in the correct order.';

  @override
  String get ixMemoryRounds => '8 rounds';

  @override
  String get ixMemoryTip =>
      'Take your time. Accuracy is more important than speed here.';

  @override
  String get ixMemoryStep1Title => 'Watch the sequence';

  @override
  String get ixMemoryStep1Hint =>
      'A series of items will appear one by one — pay close attention to their order.';

  @override
  String get ixMemoryStep2Title => 'Repeat the order';

  @override
  String get ixMemoryStep2Hint =>
      'Tap the items in the same order you saw them. Take your time.';

  @override
  String get ixMemoryStep3Title => 'Level up as you go';

  @override
  String get ixMemoryStep3Hint =>
      'Get it right and the sequence grows. Miss and we will adjust.';

  @override
  String get ixAttentionBadge => 'Attention Track';

  @override
  String get ixAttentionTitle => 'Focus & Tap';

  @override
  String get ixAttentionSub =>
      'Tap the correct targets quickly while ignoring the distractors.';

  @override
  String get ixAttentionRounds => '8 rounds';

  @override
  String get ixAttentionTip =>
      'Keep your eyes moving. Do not fixate on one spot.';

  @override
  String get ixAttentionStep1Title => 'Look at the screen';

  @override
  String get ixAttentionStep1Hint =>
      'Shapes will appear in random positions with different colors.';

  @override
  String get ixAttentionStep2Title => 'Tap only the target';

  @override
  String get ixAttentionStep2Hint =>
      'Ignore all other shapes and colors — only the target counts.';

  @override
  String get ixAttentionStep3Title => 'Stay focused';

  @override
  String get ixAttentionStep3Hint =>
      'Speed matters, but accuracy matters more.';

  @override
  String get ixProblemBadge => 'Problem Solving';

  @override
  String get ixProblemTitle => 'Think it Through';

  @override
  String get ixProblemSub =>
      'Solve puzzles and patterns. If you miss, we will help you think.';

  @override
  String get ixProblemRounds => '8 rounds';

  @override
  String get ixProblemTip => 'Think before you tap. Quality over speed.';

  @override
  String get ixProblemStep1Title => 'Read the puzzle';

  @override
  String get ixProblemStep1Hint =>
      'Patterns, logic, and odd-one-out puzzles will appear.';

  @override
  String get ixProblemStep2Title => 'Try your answer';

  @override
  String get ixProblemStep2Hint => 'If wrong, you can try again.';

  @override
  String get ixProblemStep3Title => 'Learn from hints';

  @override
  String get ixProblemStep3Hint =>
      'Two hints are available. After that, we show explanation.';

  @override
  String get ixVisualBadge => 'Visual Track';

  @override
  String get ixVisualTitle => 'Match the Shape';

  @override
  String get ixVisualSub =>
      'Identify the shape that matches the target — even if rotated.';

  @override
  String get ixVisualRounds => '8 rounds';

  @override
  String get ixVisualTip => 'Compare mentally — rotate the shape in your mind.';

  @override
  String get ixVisualStep1Title => 'Look at the target';

  @override
  String get ixVisualStep1Hint => 'A shape appears at the top of the screen.';

  @override
  String get ixVisualStep2Title => 'Find the match';

  @override
  String get ixVisualStep2Hint => 'Choose the option that matches it.';

  @override
  String get ixVisualStep3Title => 'Watch for tricks';

  @override
  String get ixVisualStep3Hint => 'Some options are rotated or mirrored.';

  @override
  String get ixReasoningBadge => 'Reasoning Track';

  @override
  String get ixReasoningTitle => 'Think & Reason';

  @override
  String get ixReasoningSub =>
      'Mix of numerical, language, and conceptual reasoning.';

  @override
  String get ixReasoningRounds => '8 rounds';

  @override
  String get ixReasoningTip =>
      'Read carefully. For patterns, look at the difference between numbers first.';

  @override
  String get ixReasoningStep1Title => 'Solve quick problems';

  @override
  String get ixReasoningStep1Hint =>
      'You\'ll see math, patterns, and word problems.';

  @override
  String get ixReasoningStep2Title => 'Read & remember';

  @override
  String get ixReasoningStep2Hint =>
      'Sometimes you\'ll read a story and answer questions about it.';

  @override
  String get ixReasoningStep3Title => 'Think it through';

  @override
  String get ixReasoningStep3Hint =>
      'Logic puzzles and riddles will test your reasoning.';

  @override
  String get plGetReady => 'Get ready...';

  @override
  String get plYourTurn => 'Your turn!';

  @override
  String get plCorrect => 'Correct!';

  @override
  String get plWrong => 'Oops! Wrong';

  @override
  String get plPickMissing => 'Pick the missing ones';

  @override
  String get plSelectedLabel => 'Selected:';

  @override
  String get plWatch => 'Watch carefully...';

  @override
  String get plCountdownLabel => 'Get ready to start';

  @override
  String get plLevelUpTitle => 'Correct!';

  @override
  String get plLevelUpSub => 'Next question coming up...';

  @override
  String get plGameOverTitle => 'Great effort!';

  @override
  String get plGameOverSub => 'You completed the exercise.';

  @override
  String get plScore => 'Score';

  @override
  String get plCorrectCount => 'Correct';

  @override
  String get plFinishExercise => 'Finish Exercise';

  @override
  String get plVsLastTime => 'vs last time:';

  @override
  String get plNoRecord => 'First time!';

  @override
  String get plQNumber => 'Question';

  @override
  String get plMins => 'min';

  @override
  String get plRedCircles => 'Red Circles';

  @override
  String get plBlueSquares => 'Blue Squares';

  @override
  String get plGreenTriangles => 'Green Triangles';

  @override
  String get plYellowCircles => 'Yellow Circles';

  @override
  String get plPurpleSquares => 'Purple Squares';

  @override
  String get plTypeMath => 'Math';

  @override
  String get plTypePattern => 'Pattern';

  @override
  String get plTypeCompare => 'Comparison';

  @override
  String get plTypeLogic => 'Logic';

  @override
  String get scHeroTitle => 'Session Complete!';

  @override
  String get scHeroDesc =>
      'You finished all your exercises for today. Great job!';

  @override
  String get scStatScoreLabel => 'Total Score';

  @override
  String get scStatExercisesLabel => 'Exercises';

  @override
  String get scStatAccuracyLabel => 'Accuracy';

  @override
  String get scStatTimeLabel => 'Total Time';

  @override
  String get scStatTimeUnit => 'min';

  @override
  String get scSessionCompareTitle => 'Session Improvement';

  @override
  String get scWeeklyCompareTitle => 'vs Last Week';

  @override
  String get scOverallCompareTitle => 'Overall Progress';

  @override
  String get scExercisesSectionTitle => 'Today\'s Exercises';

  @override
  String get scSessBeforeLabel => 'Before Session';

  @override
  String get scSessAfterLabel => 'After Session';

  @override
  String get scWeekLastLabel => 'Last Week';

  @override
  String get scWeekThisLabel => 'This Week';

  @override
  String get scOverallStartLabel => 'Started';

  @override
  String get scOverallNowLabel => 'Now';

  @override
  String get scAiLabel => 'AI Insight';

  @override
  String get scHomeLabel => 'Back to Home';

  @override
  String get scMins => 'min';

  @override
  String get scInsightGreat =>
      'Excellent session! Your accuracy was strong across the board. Keep this rhythm going.';

  @override
  String get scInsightGood =>
      'Solid work today. You\'re making steady progress — consistency is key.';

  @override
  String get scInsightLow =>
      'Every session counts. Focus on accuracy over speed and you\'ll see improvement soon.';

  @override
  String get scInsightImproved =>
      'Great improvement from your last session! Keep it up.';

  @override
  String get scInsightSame => 'Consistent performance — that\'s a good sign.';

  @override
  String scInsightNeedFocus(String skill) {
    return '$skill needs more practice. We\'ll prioritize it next time.';
  }

  @override
  String get plExitConfirm => 'Exit exercise? Your progress will be lost.';

  @override
  String get pgPageTitle => 'Your Progress';

  @override
  String get pgPageSub => 'Track how your cognitive skills evolve over time.';

  @override
  String get pgTab4w => '4 Weeks';

  @override
  String get pgTab8w => '8 Weeks';

  @override
  String get pgTabAll => 'All Time';

  @override
  String get pgStatSessionsLabel => 'Sessions';

  @override
  String get pgStatTimeLabel => 'Total Time';

  @override
  String get pgStatImproveLabel => 'Improvement';

  @override
  String get pgStatStreakLabel => 'Day Streak';

  @override
  String get pgStatTimeUnit => 'min';

  @override
  String get pgChartSectionTitle => 'Weekly Progress';

  @override
  String get pgInsightsSectionTitle => 'Insights';

  @override
  String get pgSkillsSectionTitle => 'Skills Breakdown';

  @override
  String get pgHistorySectionTitle => 'Recent Sessions';

  @override
  String get pgReassessTitle => 'Time to Reassess';

  @override
  String get pgReassessSub =>
      'Let\'s check how your cognitive performance has changed.';

  @override
  String get pgReassessBtn => 'Reassess';

  @override
  String get pgWeekLabel => 'Week';

  @override
  String get pgFirstLabel => 'First';

  @override
  String get pgCurrentLabel => 'Now';

  @override
  String get pgNoHistory => 'No sessions yet';

  @override
  String get pgToday => 'Today';

  @override
  String get pgYesterday => 'Yesterday';

  @override
  String get pgDaysAgo => 'days ago';

  @override
  String get pgExercises => 'ex.';

  @override
  String get pgInsStreak => 'Day Streak';

  @override
  String get pgInsBest => 'Best Week';

  @override
  String get pgInsWeak => 'Needs Focus';

  @override
  String get pgInsImproved => 'Most Improved';

  @override
  String get pdParentBadge => 'Parent Dashboard';

  @override
  String get pdSkillsSectionTitle => 'Cognitive Skills';

  @override
  String get pdScheduleSectionTitle => 'This Week';

  @override
  String get pdStatCompletedLabel => 'Completed';

  @override
  String get pdStatMissedLabel => 'Missed';

  @override
  String get pdStatStreakLabel => 'Streak';

  @override
  String get pdStatAccuracyLabel => 'Accuracy';

  @override
  String get pdStatStreakUnit => 'days';

  @override
  String get pdAiLabel => 'AI Insight for Parents';

  @override
  String get pdYears => 'years';

  @override
  String get pdLevel => 'Level';

  @override
  String get pdToday => 'Today';

  @override
  String get pdDone => 'Done';

  @override
  String get pdMissed => 'Missed';

  @override
  String get pdUpcoming => 'Upcoming';

  @override
  String get pdRest => 'Rest';

  @override
  String get pdNoChild => 'No child profile found';

  @override
  String get pdInsightHigh =>
      'Your child is doing really well! Keep supporting the daily routine.';

  @override
  String get pdInsightMid =>
      'Your child is making steady progress. A little encouragement goes a long way.';

  @override
  String get pdInsightLow =>
      'Your child is getting started. Short, consistent sessions will help build the habit.';

  @override
  String get pdDay0 => 'Sun';

  @override
  String get pdDay1 => 'Mon';

  @override
  String get pdDay2 => 'Tue';

  @override
  String get pdDay3 => 'Wed';

  @override
  String get pdDay4 => 'Thu';

  @override
  String get pdDay5 => 'Fri';

  @override
  String get pdDay6 => 'Sat';

  @override
  String get mbBadgeText => 'Personal Memory Bank';

  @override
  String get mbHeaderTitle => 'Build their memory bank';

  @override
  String get mbHeaderSub =>
      'Add important people, places, and moments. The AI will use these to create personalized memory exercises.';

  @override
  String get mbProgressLabel => 'Completeness';

  @override
  String get mbProgressHint =>
      'Add at least 2 items in each category for best results.';

  @override
  String get mbCatPeople => 'Important People';

  @override
  String get mbCatPlaces => 'Important Places';

  @override
  String get mbCatEvents => 'Important Events';

  @override
  String get mbCatThings => 'Favorite Things';

  @override
  String get mbCatDates => 'Important Dates';

  @override
  String get mbAddPerson => 'Add Person';

  @override
  String get mbAddPlace => 'Add Place';

  @override
  String get mbAddEvent => 'Add Event';

  @override
  String get mbAddThing => 'Add Favorite';

  @override
  String get mbAddDate => 'Add Date';

  @override
  String get mbEmpty => 'Empty';

  @override
  String get mbItemsCount => 'items';

  @override
  String get mbItemCount => 'item';

  @override
  String get mbInfoText =>
      'This information is stored securely and used only to generate personalized memory exercises.';

  @override
  String get mbContinue => 'Continue';

  @override
  String get mbSkip => 'Skip for now';

  @override
  String get amBadgePerson => 'Add Person';

  @override
  String get amTitlePerson => 'New Person';

  @override
  String get amSubPerson => 'Add someone important to their memory bank.';

  @override
  String get amBadgePlace => 'Add Place';

  @override
  String get amTitlePlace => 'New Place';

  @override
  String get amSubPlace => 'Add an important place they know and love.';

  @override
  String get amBadgeEvent => 'Add Event';

  @override
  String get amTitleEvent => 'New Event';

  @override
  String get amSubEvent => 'Add a meaningful moment in their life.';

  @override
  String get amBadgeThing => 'Add Favorite';

  @override
  String get amTitleThing => 'New Favorite';

  @override
  String get amSubThing => 'Add something they love or enjoy.';

  @override
  String get amBadgeDate => 'Add Date';

  @override
  String get amTitleDate => 'New Date';

  @override
  String get amSubDate => 'Add an important date to remember.';

  @override
  String get amPhotoText => 'Add Photo';

  @override
  String get amPhotoHint => 'Optional, a photo makes it memorable';

  @override
  String get amLabelName => 'Name';

  @override
  String get amLabelRelationship => 'Relationship to You';

  @override
  String get amLabelDate => 'Date';

  @override
  String get amLabelDescription => 'Description';

  @override
  String get amOptional => '(optional)';

  @override
  String get amRelParent => 'Parent';

  @override
  String get amRelGrandparent => 'Grandparent';

  @override
  String get amRelChild => 'Child';

  @override
  String get amRelSibling => 'Sibling';

  @override
  String get amRelSpouse => 'Spouse';

  @override
  String get amRelFriend => 'Friend';

  @override
  String get amRelOther => 'Other';

  @override
  String get amSave => 'Save';

  @override
  String get amCancel => 'Cancel';

  @override
  String get amSaved => 'Saved successfully!';

  @override
  String get amErrName => 'Please enter a name';

  @override
  String get amErrRelationship => 'Please select a relationship';

  @override
  String get amPhotoTooLarge => 'Image is too large. Max 2MB.';

  @override
  String get payHeaderTitle => 'Complete Payment';

  @override
  String get payHeaderDesc =>
      'You\'re one step away from unlocking your weekly schedule.';

  @override
  String get paySummaryProductLabel => 'Product';

  @override
  String get paySummaryProductValue => 'Weekly Schedule';

  @override
  String get paySummaryTypeLabel => 'Type';

  @override
  String get paySummaryTypeValue => 'One-time purchase';

  @override
  String get paySummaryTotalLabel => 'Total';

  @override
  String get payMethodsLabel => 'Payment Method';

  @override
  String get payMethodCardName => 'Credit / Debit Card';

  @override
  String get payMethodCardDesc => 'Visa, Mastercard, etc.';

  @override
  String get payMethodAppleName => 'Apple Pay';

  @override
  String get payMethodAppleDesc => 'Fast & secure';

  @override
  String get payMethodPaypalName => 'PayPal';

  @override
  String get payMethodPaypalDesc => 'Use your PayPal account';

  @override
  String get payLabelCardNumber => 'Card Number';

  @override
  String get payLabelCardName => 'Cardholder Name';

  @override
  String get payLabelExpiry => 'Expiry';

  @override
  String get payLabelCvc => 'CVC';

  @override
  String get paySecurityText =>
      'Your payment information is encrypted and secure';

  @override
  String get payPayLabel => 'Pay \$4.99';

  @override
  String get payCancelLabel => 'Cancel';

  @override
  String get paySkipLabel => 'Skip for now';

  @override
  String get paySuccessTitle => 'Payment Successful!';

  @override
  String get paySuccessDesc =>
      'Your weekly schedule is now unlocked. Taking you home...';

  @override
  String get aqTitle => 'Question Bank';

  @override
  String aqSub(int active, int total) {
    return '$active of $total active. The reasoning game reads active rows and falls back to the built-in pool.';
  }

  @override
  String get aqAdd => 'Add Question';

  @override
  String get aqEdit => 'Edit';

  @override
  String get aqDelete => 'Delete';

  @override
  String get aqDeleteConfirm =>
      'Delete this question? It stops appearing in games.';

  @override
  String get aqCancel => 'Cancel';

  @override
  String get aqSave => 'Save';

  @override
  String get aqEmpty =>
      'No questions yet. Add the first one; games use the built-in pool until then.';

  @override
  String get aqActive => 'Active';

  @override
  String get aqInactive => 'Inactive';

  @override
  String get aqActivate => 'Activate';

  @override
  String get aqDeactivate => 'Deactivate';

  @override
  String get aqNotAdmin =>
      'This screen is for admins only. Ask an admin to grant your account the admin role.';

  @override
  String get aqFieldQuestion => 'Question (English)';

  @override
  String get aqFieldQuestionAr => 'Question (Arabic)';

  @override
  String get aqFieldOptions => 'Options (tap the circle to mark the answer)';

  @override
  String get aqOption => 'Option';

  @override
  String get aqAnswerHint => 'The marked option is the correct answer.';

  @override
  String get aqErrText => 'Enter the question text';

  @override
  String get aqErrOptions => 'Fill all four options';

  @override
  String get aqErrAnswer => 'Pick the correct answer';

  @override
  String get aqUntitled => '(no text)';

  @override
  String get aqSettingsLabel => 'Question Bank';

  @override
  String get aqSettingsValue => 'Admins only';

  @override
  String get mpConnecting => 'Connecting...';

  @override
  String get mpSpeaking => 'Talking with you';

  @override
  String get mpYourTurn => 'Your turn, say the name';

  @override
  String get mpListening => 'Listening…';

  @override
  String get mpForgot => 'I don\'t remember';

  @override
  String get mpPlaceholder => 'Type your answer…';

  @override
  String get mpEndTitle => 'Well done!';

  @override
  String get mpEndDesc => 'Your memory worked nicely today. See you soon.';

  @override
  String get mpTime => 'Time';

  @override
  String get mpRec => 'Remembered';

  @override
  String get mpHome => 'Back to Home';

  @override
  String get mpTypeBelow => 'Type your answer below';

  @override
  String get mpPTitle => 'Change companion';

  @override
  String get mpPSub => 'Pick who you want to talk with today';

  @override
  String get mpKid => 'Child';

  @override
  String get mpAdult => 'Adult';

  @override
  String get mpGreetM => 'Good morning';

  @override
  String get mpGreetE => 'Good evening';

  @override
  String get mpEmpty =>
      'Your Memory Bank is still empty. Add your first person and I will be right here.';

  @override
  String get mpListenMsg => 'Listening...';

  @override
  String get mpWaitMsg => 'Waiting for you...';

  @override
  String get mpFreeChat => 'Free Chat';

  @override
  String get mpBye => 'That was a lovely time with you. See you later.';

  @override
  String get mpFriend => 'friend';

  @override
  String get mpHello => 'Hi!';

  @override
  String get mpTap => 'Tap to speak';

  @override
  String get mpThinking => 'Thinking...';

  @override
  String get mpNextImage => 'Next picture';

  @override
  String get mpMicDenied =>
      'Microphone permission is needed for the voice session.';

  @override
  String get mpConnectionClosed => 'The session ended.';

  @override
  String get stChangePhoto => 'Change profile photo';

  @override
  String get stPhotoSaved => 'Profile photo updated';

  @override
  String get stLabelSound => 'Sound effects';

  @override
  String get stLabelSoundValue => 'Tones for assessments and games';

  @override
  String get aqFilterAll => 'All';

  @override
  String get aqNeedsReview => 'Needs review';

  @override
  String get aqRepaired => 'Repaired';

  @override
  String get aqKind => 'Kind';

  @override
  String get aqAge => 'Age group';

  @override
  String get aqDifficulty => 'Difficulty';

  @override
  String get aqPoints => 'Points';

  @override
  String get aqExposure => 'Show (s)';

  @override
  String get aqTimeLimit => 'Time (s)';

  @override
  String get aqHint => 'Hint';

  @override
  String get aqHintAr => 'Hint (AR)';

  @override
  String get aqExplanation => 'Explanation';

  @override
  String get aqExplanationAr => 'Explanation (AR)';

  @override
  String get aqStory => 'Story';

  @override
  String get aqStoryAr => 'Story (AR)';

  @override
  String get aqImageUrl => 'Source link (not shown in the app)';

  @override
  String get aqImageId => 'Picture id (sheet key)';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get googleNeedsSupabase =>
      'Google sign-in needs a Supabase project. Run with SUPABASE_URL and SUPABASE_ANON_KEY.';

  @override
  String get qiLoadFailed => 'Could not load the picture';

  @override
  String get qiRetry => 'Retry';

  @override
  String get qiSemantic => 'Question picture';

  @override
  String get aqImage => 'Picture';

  @override
  String get aqPickImage => 'Choose picture';

  @override
  String get aqReplaceImage => 'Replace picture';

  @override
  String get aqRemoveImage => 'Remove picture';

  @override
  String get aqNeedsImage => 'Needs picture';

  @override
  String aqNeedsImageFilter(String count) {
    return 'Needs picture ($count)';
  }

  @override
  String get aqImageTooBig => 'The picture is over 5 MB.';

  @override
  String get aqImageBadType => 'Use a JPEG, PNG or WebP picture.';

  @override
  String get aqImageUploadFailed =>
      'Could not upload the picture. Check you are signed in as an admin.';

  @override
  String get aqImageNeedsBackend =>
      'Uploading pictures needs a Supabase project.';

  @override
  String get startAnyway => 'Start Anyway';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileCardHint => 'View and edit your profile';

  @override
  String get navHome => 'Home';

  @override
  String get navProgress => 'Progress';

  @override
  String get navSchedule => 'Schedule';

  @override
  String get navSettings => 'Settings';

  @override
  String get baContinue => 'Continue';

  @override
  String get baTimeUp => 'Time is up';

  @override
  String get baCorrect => 'Correct!';

  @override
  String get baWrong => 'Not quite. The right answer is highlighted.';

  @override
  String baMemorize(String n) {
    return 'Look carefully. It disappears in $n seconds.';
  }

  @override
  String get baLoading => 'Loading questions...';

  @override
  String get baUnavailableTitle => 'No questions yet';

  @override
  String get baUnavailableDesc =>
      'There are not enough questions for this part yet. Check your connection and try again, or come back later.';

  @override
  String get baRetry => 'Try again';

  @override
  String get profilePhotoChange => 'Change';

  @override
  String get profilePhotoRemove => 'Remove';

  @override
  String get profilePhotoRemoved => 'Profile photo removed';

  @override
  String get pgTryAgain => 'Not quite, try again!';

  @override
  String get pgHintDifference => 'Look at the difference between each number.';

  @override
  String get pgHintRelation =>
      'Look at how each number relates to the previous one.';

  @override
  String pgHintAdd(String n) {
    return 'Each number increases by $n.';
  }

  @override
  String pgHintMultiply(String n) {
    return 'Each number is multiplied by $n.';
  }

  @override
  String pgExplainAdd(String n, String last, String answer) {
    return 'The sequence increases by $n. $last + $n = $answer.';
  }

  @override
  String pgExplainMultiply(String n, String last, String answer) {
    return 'Each step multiplies by $n. $last × $n = $answer.';
  }

  @override
  String get amHintNamePerson => 'e.g. Sara';

  @override
  String get amHintNamePlace => 'e.g. Home, The Park';

  @override
  String get amHintNameEvent => 'e.g. Wedding Anniversary';

  @override
  String get amHintNameThing => 'e.g. Favorite song, Tea';

  @override
  String get amHintNameDate => 'e.g. Birthday, Wedding Day';

  @override
  String get amHintDescPlace => 'A short description of this place...';

  @override
  String get amHintDescEvent => 'What happened? Who was there?';

  @override
  String get amHintDescThing => 'Why is it special?';

  @override
  String get demoModeTitle => 'Demo mode';

  @override
  String get demoModeSub => 'Companion uses the sample memories and photos';

  @override
  String get mpPickGame => 'Pick a game you like';

  @override
  String get mpEndTitleKid => 'You are a hero!';

  @override
  String get mpEndDescKid => 'You played so well today. See you soon!';

  @override
  String mpEndDescStars(String stars) {
    return 'Your memory worked nicely today and you earned $stars stars. Proud of you. See you next time.';
  }

  @override
  String get mpGames => 'Games';

  @override
  String get mpCorrect => 'Correct';

  @override
  String get mpStars => 'Stars';

  @override
  String get mpLevel => 'Level';

  @override
  String get mpViewed => 'Memories seen';

  @override
  String get ssTitle => 'Sleep & stress check';

  @override
  String get ssIntro => 'Five quick questions about last night and today.';

  @override
  String get ssQDuration => 'How long did you sleep?';

  @override
  String ssHoursValue(String hours) {
    return '$hours hours';
  }

  @override
  String get ssQRegularity => 'How regular is your sleep schedule?';

  @override
  String get ssRegRegular => 'Regular';

  @override
  String get ssRegSlight => 'Slightly irregular';

  @override
  String get ssRegIrregular => 'Irregular';

  @override
  String get ssQCaffeine => 'Did you have caffeine after 4 pm?';

  @override
  String get ssQStress => 'How stressed do you feel right now?';

  @override
  String ssStressValue(String n) {
    return '$n of 10';
  }

  @override
  String get ssQTired => 'Did you wake up tired?';

  @override
  String get ssYes => 'Yes';

  @override
  String get ssNo => 'No';

  @override
  String get ssSubmit => 'Get my report';

  @override
  String get ssFailed =>
      'The AI service is unreachable right now. Check your connection and try again.';

  @override
  String get ssOutOf => 'of 100';

  @override
  String get ssCatHealthy => 'Healthy sleep & low stress';

  @override
  String get ssCatModerate => 'Moderate sleep/stress issues';

  @override
  String get ssCatPoor => 'Poor sleep & high stress';

  @override
  String get ssSummary => 'Summary';

  @override
  String get ssHabits => 'Habits to watch';

  @override
  String get ssTips => 'Try today';

  @override
  String get ssSupplements => 'Suggested supplements';

  @override
  String get ssDone => 'Done';

  @override
  String get ssSettingsLabel => 'Sleep & stress';

  @override
  String get ssSettingsValue => 'Daily check';

  @override
  String get ssEnglishNote => 'The AI report text is in English.';

  @override
  String get aqStudyText => 'Study text (shown while memorising)';

  @override
  String get aqStudyTextAr => 'Study text (AR)';

  @override
  String get memoryDesc => 'Keep them fresh in your mind today.';

  @override
  String get memoryStatsPeople => 'people';

  @override
  String get memoryStatsPlaces => 'places';

  @override
  String get memoryStatsEvents => 'events';

  @override
  String get memoryMore => 'more';

  @override
  String get memoryAddBtn => 'Add';

  @override
  String get memoryManageBtn => 'Manage';

  @override
  String get memoryTrainBtn => 'Train';

  @override
  String get voiceBadge => 'Voice ON';

  @override
  String get addMemoryTitle => 'What would you like to add?';

  @override
  String get addMemorySub => 'Add someone or something you care about.';

  @override
  String get addPersonTitle => 'Add a Person';

  @override
  String get addPersonDesc => 'Family, friend, or someone important';

  @override
  String get addPlaceTitle => 'Add a Place';

  @override
  String get addPlaceDesc => 'Home, mosque, park, etc.';

  @override
  String get addEventTitle => 'Add an Event';

  @override
  String get addEventDesc => 'Birthday, anniversary, or memory';

  @override
  String get memBannerFullTitle => 'Want better results?';

  @override
  String get memBannerFullSub => 'Add more info to your memory bank';

  @override
  String get memBannerTrainTitle => 'Want to train too?';

  @override
  String get memBannerTrainSub =>
      'Start the assessment to build a training plan';

  @override
  String get chartNeedTwoWeeks =>
      'The trend line appears once two different weeks have sessions.';

  @override
  String get personMe => 'Me';

  @override
  String get homeLabelSelf => 'My profile';

  @override
  String get homeLabelCaring => 'Caring for';

  @override
  String greetLine(String greeting, String name) {
    return '$greeting, $name 👋';
  }

  @override
  String get ciTitle => 'How are you doing today?';

  @override
  String ciTitleChild(String name) {
    return 'How is $name doing today?';
  }

  @override
  String get ciSub =>
      'A quick check-in helps us understand your performance context.';

  @override
  String ciSubChild(String name) {
    return 'A quick check-in helps us understand $name\'s context.';
  }

  @override
  String get ciOptional => 'Optional';

  @override
  String get ciSleep => 'Sleep Quality';

  @override
  String get ciSleepSub => 'How did you sleep last night?';

  @override
  String ciSleepChild(String name) {
    return '$name\'s Sleep Quality';
  }

  @override
  String ciSleepSubChild(String name) {
    return 'How did $name sleep last night?';
  }

  @override
  String get ciStress => 'Stress Level';

  @override
  String get ciStressSub => 'How stressed do you feel right now?';

  @override
  String ciStressChild(String name) {
    return '$name\'s Stress Level';
  }

  @override
  String ciStressSubChild(String name) {
    return 'How stressed is $name right now?';
  }

  @override
  String get ciEnergy => 'Energy Level';

  @override
  String get ciEnergySub => 'How energetic do you feel?';

  @override
  String ciEnergyChild(String name) {
    return '$name\'s Energy Level';
  }

  @override
  String ciEnergySubChild(String name) {
    return 'How energetic is $name feeling?';
  }

  @override
  String get ciSleepLow => 'Poor';

  @override
  String get ciSleepMid => 'Okay';

  @override
  String get ciSleepHigh => 'Good';

  @override
  String get ciLow => 'Low';

  @override
  String get ciMid => 'Medium';

  @override
  String get ciHigh => 'High';

  @override
  String get ciContinue => 'Continue';

  @override
  String get ciSkip => 'Skip for now';

  @override
  String get levelUpToast => 'Level Up!';

  @override
  String get wpSettingsLabel => 'Weekly plan';

  @override
  String get wpSettingsValue => 'Training days and time per day';

  @override
  String wpFor(String name) {
    return 'For $name';
  }

  @override
  String get pgDailyChartTitle => 'Daily Progress';

  @override
  String get plProblemTitle => 'What comes next?';

  @override
  String get plAttemptsLabel => 'Attempts';

  @override
  String get plHint1Label => 'Hint 1';

  @override
  String get plHint2Label => 'Hint 2';

  @override
  String get plExplainLabel => 'Explanation';

  @override
  String get plVisualInstr => 'Which option matches the target?';

  @override
  String get plVisualTarget => 'Target';

  @override
  String get stLabelTheme => 'Theme';

  @override
  String get stThemeSystem => 'Auto';

  @override
  String get stThemeLight => 'Light';

  @override
  String get stThemeDark => 'Dark';

  @override
  String get authErrInvalidCredentials => 'Wrong email or password.';

  @override
  String get authErrEmailNotConfirmed =>
      'Confirm your email first. Open the link we sent you, then log in.';

  @override
  String get authErrEmailTaken =>
      'An account already exists for this email. Log in instead.';

  @override
  String get authErrWeakPassword =>
      'That password is too weak. Use at least 6 characters.';

  @override
  String get authErrSamePassword =>
      'That is your current password. Choose a different one.';

  @override
  String get authErrRateLimited =>
      'Too many tries. Wait a minute and try again.';

  @override
  String get authErrNetwork =>
      'No connection to the server. Check your internet and try again.';

  @override
  String get authErrSessionExpired => 'Your session ended. Log in again.';

  @override
  String get headingResetPassword => 'Set a new password';

  @override
  String get subResetPassword =>
      'You are signed in from the reset link. Choose a new password to finish.';

  @override
  String get labelNewPassword => 'New password';

  @override
  String get labelConfirmPassword => 'Confirm password';

  @override
  String get errPasswordMismatch => 'The passwords do not match';

  @override
  String get btnSavePassword => 'Save password';

  @override
  String get passwordUpdated => 'Password updated.';
}
