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
  String get phName => 'lamiaa elsheikh';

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
  String get attStartBtn => 'Start';

  @override
  String get attG1Intro => 'Catch the glowing fireflies, avoid the red ones!';

  @override
  String get attG1End => 'Time\'s up!';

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
  String get attG2Intro => 'Collect the gifts, avoid the bombs!';

  @override
  String get attG2End => 'The belt stopped!';

  @override
  String get attG3Intro => 'Tap the color of the text, not the word!';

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
  String get memStartBtn => 'Start';

  @override
  String get memR1Look => 'Study the table carefully...';

  @override
  String get memR1Pick => 'Select the 6 items that were on the table.';

  @override
  String get memR2Look => 'Watch the sequence of lanterns...';

  @override
  String get memR2Pick => 'Tap the lanterns in the exact same order.';

  @override
  String get memR3Look => 'Memorize where each item sits on the shelf...';

  @override
  String get memR3Pick => 'Put each item back in its place.';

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
  String get probG1Desc => 'Solve the 3 puzzles to unlock the chest!';

  @override
  String get probG1Q1 => 'What comes next? 1, 3, 5, ?';

  @override
  String get probG1Q2 => 'Which is the odd one out?';

  @override
  String get probG1Q3 => 'What comes next? 2, 4, 8, 16, ?';

  @override
  String get probG1Success => 'Success!';

  @override
  String get probG2Desc => 'Arrange numbers 1 to 7. (2 blanks to help you!)';

  @override
  String get probMoves => 'Moves:';

  @override
  String get probTimeUp => 'Time\'s up!';

  @override
  String probMovesMsg(String moves, String optimal) {
    return 'You did it in $moves moves. It could have been done in $optimal clicks!';
  }

  @override
  String get probG3Desc => 'Reach the target number using the operations.';

  @override
  String get probG3Target => 'Target:';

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
  String get visG1Desc =>
      'Find the matching pairs. Every match removes 2 cards!';

  @override
  String get visG2Desc => 'Which color completes the pattern?';

  @override
  String get visG3Desc => 'Which one is the correct mirror image?';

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
  String get reaG1Desc => 'Complete the analogy.';

  @override
  String get reaG1Q => 'Fish is to Swimming as Bird is to...';

  @override
  String get reaG1Opt1 => 'Fly';

  @override
  String get reaG1Opt2 => 'Walk';

  @override
  String get reaG1Opt3 => 'Sleep';

  @override
  String get reaG1Opt4 => 'Swim';

  @override
  String get reaG2Desc => 'Find the value of the missing symbol.';

  @override
  String get reaG3Desc => 'Based on the clues, which tower is the TALLEST?';

  @override
  String get reaG3Clue1 => '• Blue is shorter than Red.';

  @override
  String get reaG3Clue2 => '• Green is taller than Red.';

  @override
  String get reaG3Clue3 => '• Yellow is shorter than Blue.';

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
  String get wsPricePeriod => '/ lifetime';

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
}
