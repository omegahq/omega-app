import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Omega'**
  String get appName;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @switchLanguage.
  ///
  /// In en, this message translates to:
  /// **'Switch language'**
  String get switchLanguage;

  /// No description provided for @langCurrentLabel.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get langCurrentLabel;

  /// No description provided for @langOtherLabel.
  ///
  /// In en, this message translates to:
  /// **'ع'**
  String get langOtherLabel;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @years.
  ///
  /// In en, this message translates to:
  /// **'years'**
  String get years;

  /// No description provided for @min.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get min;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get genericError;

  /// No description provided for @stubNotice.
  ///
  /// In en, this message translates to:
  /// **'This screen is not ported yet.'**
  String get stubNotice;

  /// No description provided for @headingSignup.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get headingSignup;

  /// No description provided for @headingLogin.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get headingLogin;

  /// No description provided for @subSignup.
  ///
  /// In en, this message translates to:
  /// **'Let\'s start your cognitive journey.'**
  String get subSignup;

  /// No description provided for @subLogin.
  ///
  /// In en, this message translates to:
  /// **'Continue where you left off.'**
  String get subLogin;

  /// No description provided for @tabSignup.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get tabSignup;

  /// No description provided for @tabLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get tabLogin;

  /// No description provided for @labelName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get labelName;

  /// No description provided for @labelEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get labelEmail;

  /// No description provided for @labelPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get labelPassword;

  /// No description provided for @phName.
  ///
  /// In en, this message translates to:
  /// **'Mohamed Mounir'**
  String get phName;

  /// No description provided for @phEmail.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get phEmail;

  /// No description provided for @forgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgot;

  /// No description provided for @btnSignup.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get btnSignup;

  /// No description provided for @btnLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get btnLogin;

  /// No description provided for @orText.
  ///
  /// In en, this message translates to:
  /// **'Or continue with'**
  String get orText;

  /// No description provided for @footerSignup.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get footerSignup;

  /// No description provided for @footerLogin.
  ///
  /// In en, this message translates to:
  /// **'New here?'**
  String get footerLogin;

  /// No description provided for @footerLinkSignup.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get footerLinkSignup;

  /// No description provided for @footerLinkLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get footerLinkLogin;

  /// No description provided for @errName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name'**
  String get errName;

  /// No description provided for @errEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get errEmail;

  /// No description provided for @errPassword.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get errPassword;

  /// No description provided for @showPass.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPass;

  /// No description provided for @hidePass.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePass;

  /// No description provided for @socialStub.
  ///
  /// In en, this message translates to:
  /// **'Social sign-in is not set up yet.'**
  String get socialStub;

  /// No description provided for @checkEmailConfirm.
  ///
  /// In en, this message translates to:
  /// **'Check your email to confirm your account, then log in.'**
  String get checkEmailConfirm;

  /// No description provided for @resetSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset email sent.'**
  String get resetSent;

  /// No description provided for @enterEmailFirst.
  ///
  /// In en, this message translates to:
  /// **'Enter your email first.'**
  String get enterEmailFirst;

  /// No description provided for @stepOf3.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of 3'**
  String stepOf3(int n);

  /// No description provided for @atHeading.
  ///
  /// In en, this message translates to:
  /// **'Who is this account for?'**
  String get atHeading;

  /// No description provided for @atSub.
  ///
  /// In en, this message translates to:
  /// **'We\'ll tailor the experience to match the right cognitive profile.'**
  String get atSub;

  /// No description provided for @atMyself.
  ///
  /// In en, this message translates to:
  /// **'Myself'**
  String get atMyself;

  /// No description provided for @atMyselfDesc.
  ///
  /// In en, this message translates to:
  /// **'I\'ll be training on my own.'**
  String get atMyselfDesc;

  /// No description provided for @atCaregiver.
  ///
  /// In en, this message translates to:
  /// **'Someone I care for'**
  String get atCaregiver;

  /// No description provided for @atCaregiverDesc.
  ///
  /// In en, this message translates to:
  /// **'A family member or loved one I support.'**
  String get atCaregiverDesc;

  /// No description provided for @atInfo.
  ///
  /// In en, this message translates to:
  /// **'If you choose \"Someone I care for\", we\'ll help you build a personalized memory bank and cognitive training plan for them.'**
  String get atInfo;

  /// No description provided for @psHeading.
  ///
  /// In en, this message translates to:
  /// **'Let\'s build your profile'**
  String get psHeading;

  /// No description provided for @psSub.
  ///
  /// In en, this message translates to:
  /// **'A few details to shape your personalized training plan.'**
  String get psSub;

  /// No description provided for @psTitleAge.
  ///
  /// In en, this message translates to:
  /// **'Your Age'**
  String get psTitleAge;

  /// No description provided for @titleDays.
  ///
  /// In en, this message translates to:
  /// **'Preferred Training Days'**
  String get titleDays;

  /// No description provided for @titleHours.
  ///
  /// In en, this message translates to:
  /// **'Available Time Per Day'**
  String get titleHours;

  /// No description provided for @daySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get daySun;

  /// No description provided for @dayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get dayMon;

  /// No description provided for @dayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get dayTue;

  /// No description provided for @dayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get dayWed;

  /// No description provided for @dayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get dayThu;

  /// No description provided for @dayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get dayFri;

  /// No description provided for @daySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get daySat;

  /// No description provided for @hour1.
  ///
  /// In en, this message translates to:
  /// **'hour'**
  String get hour1;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get hours;

  /// No description provided for @psInfo.
  ///
  /// In en, this message translates to:
  /// **'We use these details to personalize your training schedule and exercise difficulty. Your data is stored privately and securely.'**
  String get psInfo;

  /// No description provided for @errAge.
  ///
  /// In en, this message translates to:
  /// **'Age must be between 6 and 120'**
  String get errAge;

  /// No description provided for @errDays.
  ///
  /// In en, this message translates to:
  /// **'Please select at least one training day'**
  String get errDays;

  /// No description provided for @errHours.
  ///
  /// In en, this message translates to:
  /// **'Please select your available time'**
  String get errHours;

  /// No description provided for @caregiverBadge.
  ///
  /// In en, this message translates to:
  /// **'Caregiver Mode'**
  String get caregiverBadge;

  /// No description provided for @cpHeadingFirst.
  ///
  /// In en, this message translates to:
  /// **'Tell us about them'**
  String get cpHeadingFirst;

  /// No description provided for @cpSubFirst.
  ///
  /// In en, this message translates to:
  /// **'We\'ll create a personalized cognitive experience for the person you care for.'**
  String get cpSubFirst;

  /// No description provided for @cpHeadingAdd.
  ///
  /// In en, this message translates to:
  /// **'Add another person'**
  String get cpHeadingAdd;

  /// No description provided for @cpSubAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a new person to your care circle. Their data is stored separately and securely.'**
  String get cpSubAdd;

  /// No description provided for @cpTitleName.
  ///
  /// In en, this message translates to:
  /// **'Their Name'**
  String get cpTitleName;

  /// No description provided for @cpTitleRelation.
  ///
  /// In en, this message translates to:
  /// **'Their Relationship to You'**
  String get cpTitleRelation;

  /// No description provided for @cpTitleAge.
  ///
  /// In en, this message translates to:
  /// **'Their Age'**
  String get cpTitleAge;

  /// No description provided for @cpTitleGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get cpTitleGender;

  /// No description provided for @cpTitleGoal.
  ///
  /// In en, this message translates to:
  /// **'What\'s your main goal?'**
  String get cpTitleGoal;

  /// No description provided for @cpPhName.
  ///
  /// In en, this message translates to:
  /// **'Omar'**
  String get cpPhName;

  /// No description provided for @relParent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get relParent;

  /// No description provided for @relGrandparent.
  ///
  /// In en, this message translates to:
  /// **'Grandparent'**
  String get relGrandparent;

  /// No description provided for @relChild.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get relChild;

  /// No description provided for @relSibling.
  ///
  /// In en, this message translates to:
  /// **'Sibling'**
  String get relSibling;

  /// No description provided for @relSpouse.
  ///
  /// In en, this message translates to:
  /// **'Spouse'**
  String get relSpouse;

  /// No description provided for @relOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get relOther;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @goalFullName.
  ///
  /// In en, this message translates to:
  /// **'Assess & Train'**
  String get goalFullName;

  /// No description provided for @goalFullDesc.
  ///
  /// In en, this message translates to:
  /// **'Cognitive assessment + full training plan'**
  String get goalFullDesc;

  /// No description provided for @goalMemoryName.
  ///
  /// In en, this message translates to:
  /// **'Memory Care'**
  String get goalMemoryName;

  /// No description provided for @goalMemoryDesc.
  ///
  /// In en, this message translates to:
  /// **'Personal memory training via AI conversation'**
  String get goalMemoryDesc;

  /// No description provided for @cpContinueFirst.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get cpContinueFirst;

  /// No description provided for @cpContinueAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Person'**
  String get cpContinueAdd;

  /// No description provided for @cpErrName.
  ///
  /// In en, this message translates to:
  /// **'Please enter their name'**
  String get cpErrName;

  /// No description provided for @cpErrRelation.
  ///
  /// In en, this message translates to:
  /// **'Please choose the relationship'**
  String get cpErrRelation;

  /// No description provided for @cpErrAge.
  ///
  /// In en, this message translates to:
  /// **'Age must be between 3 and 120'**
  String get cpErrAge;

  /// No description provided for @cpErrGoal.
  ///
  /// In en, this message translates to:
  /// **'Please choose a goal'**
  String get cpErrGoal;

  /// No description provided for @greetMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get greetMorning;

  /// No description provided for @greetAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get greetAfternoon;

  /// No description provided for @greetEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get greetEvening;

  /// No description provided for @heroTag.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Workout'**
  String get heroTag;

  /// No description provided for @heroTitle.
  ///
  /// In en, this message translates to:
  /// **'Cognitive Training'**
  String get heroTitle;

  /// No description provided for @heroSub.
  ///
  /// In en, this message translates to:
  /// **'Ready to train your mind?'**
  String get heroSub;

  /// No description provided for @heroRestTitle.
  ///
  /// In en, this message translates to:
  /// **'Rest Day'**
  String get heroRestTitle;

  /// No description provided for @heroRestSub.
  ///
  /// In en, this message translates to:
  /// **'Take a break — you deserve it!'**
  String get heroRestSub;

  /// No description provided for @heroTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get heroTotalLabel;

  /// No description provided for @heroTotalUnit.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get heroTotalUnit;

  /// No description provided for @startLabel.
  ///
  /// In en, this message translates to:
  /// **'Start Workout'**
  String get startLabel;

  /// No description provided for @restDayText.
  ///
  /// In en, this message translates to:
  /// **'No sessions today. See you tomorrow!'**
  String get restDayText;

  /// No description provided for @heroTagChild.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s Workout'**
  String heroTagChild(String name);

  /// No description provided for @heroTitleChild.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s Training'**
  String heroTitleChild(String name);

  /// No description provided for @heroSubChild.
  ///
  /// In en, this message translates to:
  /// **'Ready to train their mind?'**
  String get heroSubChild;

  /// No description provided for @heroRestSubChild.
  ///
  /// In en, this message translates to:
  /// **'No training scheduled for {name} today.'**
  String heroRestSubChild(String name);

  /// No description provided for @restDayTextChild.
  ///
  /// In en, this message translates to:
  /// **'No sessions for {name} today.'**
  String restDayTextChild(String name);

  /// No description provided for @memHeroTag.
  ///
  /// In en, this message translates to:
  /// **'Memory Care'**
  String get memHeroTag;

  /// No description provided for @memHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Memory Conversation'**
  String get memHeroTitle;

  /// No description provided for @memHeroSub.
  ///
  /// In en, this message translates to:
  /// **'Have a warm AI conversation about the people and moments you love.'**
  String get memHeroSub;

  /// No description provided for @memStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Start Conversation'**
  String get memStartLabel;

  /// No description provided for @memHeroTitleChild.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s Memory Chat'**
  String memHeroTitleChild(String name);

  /// No description provided for @memHeroSubChild.
  ///
  /// In en, this message translates to:
  /// **'A gentle AI conversation about their memories.'**
  String get memHeroSubChild;

  /// No description provided for @memStartLabelChild.
  ///
  /// In en, this message translates to:
  /// **'Start Chat'**
  String get memStartLabelChild;

  /// No description provided for @memRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent Sessions'**
  String get memRecentTitle;

  /// No description provided for @memNoSessions.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet — start your first one!'**
  String get memNoSessions;

  /// No description provided for @memorySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal Memory'**
  String get memorySectionTitle;

  /// No description provided for @progressSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'This Week\'s Progress'**
  String get progressSectionTitle;

  /// No description provided for @chartSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly Trend'**
  String get chartSectionTitle;

  /// No description provided for @seeAllText.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAllText;

  /// No description provided for @memoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Build Your Memory Bank'**
  String get memoryEmptyTitle;

  /// No description provided for @memoryEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Add important people and moments to unlock personalized memory training.'**
  String get memoryEmptyText;

  /// No description provided for @memoryEmptyBtn.
  ///
  /// In en, this message translates to:
  /// **'Add First Person'**
  String get memoryEmptyBtn;

  /// No description provided for @quickProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get quickProgress;

  /// No description provided for @quickProgressSub.
  ///
  /// In en, this message translates to:
  /// **'Track your gains'**
  String get quickProgressSub;

  /// No description provided for @quickSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get quickSchedule;

  /// No description provided for @quickScheduleSub.
  ///
  /// In en, this message translates to:
  /// **'See your week'**
  String get quickScheduleSub;

  /// No description provided for @assessHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Take Your Assessment'**
  String get assessHeroTitle;

  /// No description provided for @assessHeroTitleChild.
  ///
  /// In en, this message translates to:
  /// **'Take {name}\'s Assessment'**
  String assessHeroTitleChild(String name);

  /// No description provided for @assessHeroDesc.
  ///
  /// In en, this message translates to:
  /// **'A 10-minute cognitive check to understand your unique strengths and build your personalized training plan.'**
  String get assessHeroDesc;

  /// No description provided for @assessBtnLabel.
  ///
  /// In en, this message translates to:
  /// **'Take Your Assessment'**
  String get assessBtnLabel;

  /// No description provided for @switcherTitle.
  ///
  /// In en, this message translates to:
  /// **'People I care for'**
  String get switcherTitle;

  /// No description provided for @switcherSub.
  ///
  /// In en, this message translates to:
  /// **'Switch between the people you support.'**
  String get switcherSub;

  /// No description provided for @addPersonSheetLabel.
  ///
  /// In en, this message translates to:
  /// **'Add another person'**
  String get addPersonSheetLabel;

  /// No description provided for @personPendingAssess.
  ///
  /// In en, this message translates to:
  /// **'Assessment needed'**
  String get personPendingAssess;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @skillMemory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get skillMemory;

  /// No description provided for @skillProblem.
  ///
  /// In en, this message translates to:
  /// **'Problem Solving'**
  String get skillProblem;

  /// No description provided for @skillVisual.
  ///
  /// In en, this message translates to:
  /// **'Visual Skills'**
  String get skillVisual;

  /// No description provided for @skillAttention.
  ///
  /// In en, this message translates to:
  /// **'Attention'**
  String get skillAttention;

  /// No description provided for @skillReasoning.
  ///
  /// In en, this message translates to:
  /// **'Reasoning'**
  String get skillReasoning;

  /// No description provided for @levelBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get levelBeginner;

  /// No description provided for @levelLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get levelLearning;

  /// No description provided for @levelIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get levelIntermediate;

  /// No description provided for @levelAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get levelAdvanced;

  /// No description provided for @levelExpert.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get levelExpert;

  /// No description provided for @voiceNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Voice conversation needs Supabase and the gemini-token function. Not available yet.'**
  String get voiceNotConfigured;

  /// No description provided for @voiceTokenOk.
  ///
  /// In en, this message translates to:
  /// **'Voice session token received. Live audio is not implemented yet.'**
  String get voiceTokenOk;

  /// No description provided for @chartStub.
  ///
  /// In en, this message translates to:
  /// **'Weekly trend appears once you have a few sessions.'**
  String get chartStub;

  /// No description provided for @aiHeading.
  ///
  /// In en, this message translates to:
  /// **'Let\'s assess your cognitive skills'**
  String get aiHeading;

  /// No description provided for @aiSub.
  ///
  /// In en, this message translates to:
  /// **'This helps us understand your current performance and build a personalized training plan just for you.'**
  String get aiSub;

  /// No description provided for @aiDuration.
  ///
  /// In en, this message translates to:
  /// **'Takes about 8–10 minutes'**
  String get aiDuration;

  /// No description provided for @aiSkillsTitle.
  ///
  /// In en, this message translates to:
  /// **'What we\'ll assess'**
  String get aiSkillsTitle;

  /// No description provided for @aiInfo.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t a test — answer naturally. There are no right or wrong results, only a snapshot of where you are now.'**
  String get aiInfo;

  /// No description provided for @aiStart.
  ///
  /// In en, this message translates to:
  /// **'Start Assessment'**
  String get aiStart;

  /// No description provided for @aiHint.
  ///
  /// In en, this message translates to:
  /// **'You can pause anytime. Progress is saved automatically.'**
  String get aiHint;

  /// No description provided for @attStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Attention Challenge'**
  String get attStartTitle;

  /// No description provided for @attStartDesc.
  ///
  /// In en, this message translates to:
  /// **'Test your focus through quick interactive games.'**
  String get attStartDesc;

  /// No description provided for @attTransGreat.
  ///
  /// In en, this message translates to:
  /// **'Great Job!'**
  String get attTransGreat;

  /// No description provided for @attTransGreatDesc.
  ///
  /// In en, this message translates to:
  /// **'You did really well on this challenge.'**
  String get attTransGreatDesc;

  /// No description provided for @attTransEncourage.
  ///
  /// In en, this message translates to:
  /// **'Good Effort!'**
  String get attTransEncourage;

  /// No description provided for @attTransEncourageDesc.
  ///
  /// In en, this message translates to:
  /// **'Every practice makes you stronger.'**
  String get attTransEncourageDesc;

  /// No description provided for @attNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get attNext;

  /// No description provided for @attExitMsg.
  ///
  /// In en, this message translates to:
  /// **'Exit? Progress will be lost.'**
  String get attExitMsg;

  /// No description provided for @attScore.
  ///
  /// In en, this message translates to:
  /// **'Score: {n}%'**
  String attScore(int n);

  /// No description provided for @asmExitMsg.
  ///
  /// In en, this message translates to:
  /// **'Exit? Progress will be lost.'**
  String get asmExitMsg;

  /// No description provided for @asmNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get asmNext;

  /// No description provided for @asmConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get asmConfirm;

  /// No description provided for @asmStartChallenge.
  ///
  /// In en, this message translates to:
  /// **'Start Challenge'**
  String get asmStartChallenge;

  /// No description provided for @asmExitAction.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get asmExitAction;

  /// No description provided for @attG3End.
  ///
  /// In en, this message translates to:
  /// **'Last game done!'**
  String get attG3End;

  /// No description provided for @colRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get colRed;

  /// No description provided for @colBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colBlue;

  /// No description provided for @colGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get colGreen;

  /// No description provided for @colYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get colYellow;

  /// No description provided for @memStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Memory Challenge'**
  String get memStartTitle;

  /// No description provided for @memStartDesc.
  ///
  /// In en, this message translates to:
  /// **'Test your visual memory through quick interactive games.'**
  String get memStartDesc;

  /// No description provided for @memTransGreat.
  ///
  /// In en, this message translates to:
  /// **'Great Job!'**
  String get memTransGreat;

  /// No description provided for @memTransGreatDesc.
  ///
  /// In en, this message translates to:
  /// **'You did really well.'**
  String get memTransGreatDesc;

  /// No description provided for @memTransEncourage.
  ///
  /// In en, this message translates to:
  /// **'Good Effort!'**
  String get memTransEncourage;

  /// No description provided for @memTransEncourageDesc.
  ///
  /// In en, this message translates to:
  /// **'Keep practicing to get better.'**
  String get memTransEncourageDesc;

  /// No description provided for @probStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Problem Solving'**
  String get probStartTitle;

  /// No description provided for @probStartDesc.
  ///
  /// In en, this message translates to:
  /// **'Test your logic and planning through 3 mini-puzzles.'**
  String get probStartDesc;

  /// No description provided for @probTransGreat.
  ///
  /// In en, this message translates to:
  /// **'Brilliant!'**
  String get probTransGreat;

  /// No description provided for @probTransGreatDesc.
  ///
  /// In en, this message translates to:
  /// **'You solved the puzzles excellently!'**
  String get probTransGreatDesc;

  /// No description provided for @probTransEncourage.
  ///
  /// In en, this message translates to:
  /// **'Good Effort!'**
  String get probTransEncourage;

  /// No description provided for @probTransEncourageDesc.
  ///
  /// In en, this message translates to:
  /// **'Every puzzle makes you smarter. Keep practicing!'**
  String get probTransEncourageDesc;

  /// No description provided for @visStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Visual Challenge'**
  String get visStartTitle;

  /// No description provided for @visStartDesc.
  ///
  /// In en, this message translates to:
  /// **'Test your visual memory and spatial reasoning.'**
  String get visStartDesc;

  /// No description provided for @visTransGreat.
  ///
  /// In en, this message translates to:
  /// **'Sharp eyes!'**
  String get visTransGreat;

  /// No description provided for @visTransGreatDesc.
  ///
  /// In en, this message translates to:
  /// **'You have excellent visual perception!'**
  String get visTransGreatDesc;

  /// No description provided for @visTransEncourage.
  ///
  /// In en, this message translates to:
  /// **'Good Effort!'**
  String get visTransEncourage;

  /// No description provided for @visTransEncourageDesc.
  ///
  /// In en, this message translates to:
  /// **'Visual puzzles need practice. Let\'s keep going!'**
  String get visTransEncourageDesc;

  /// No description provided for @reaStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Reasoning Challenge'**
  String get reaStartTitle;

  /// No description provided for @reaStartDesc.
  ///
  /// In en, this message translates to:
  /// **'Test your logic and deduction skills.'**
  String get reaStartDesc;

  /// No description provided for @reaFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish Assessment'**
  String get reaFinish;

  /// No description provided for @reaTransGreat.
  ///
  /// In en, this message translates to:
  /// **'Genius!'**
  String get reaTransGreat;

  /// No description provided for @reaTransGreatDesc.
  ///
  /// In en, this message translates to:
  /// **'Your logic and deduction are excellent!'**
  String get reaTransGreatDesc;

  /// No description provided for @reaTransEncourage.
  ///
  /// In en, this message translates to:
  /// **'Good Effort!'**
  String get reaTransEncourage;

  /// No description provided for @reaTransEncourageDesc.
  ///
  /// In en, this message translates to:
  /// **'Reasoning takes practice. Keep going!'**
  String get reaTransEncourageDesc;

  /// No description provided for @cmpTitle.
  ///
  /// In en, this message translates to:
  /// **'Assessment Complete!'**
  String get cmpTitle;

  /// No description provided for @cmpDesc.
  ///
  /// In en, this message translates to:
  /// **'You\'ve finished all 5 cognitive challenges. Great job!'**
  String get cmpDesc;

  /// No description provided for @cmpAiText.
  ///
  /// In en, this message translates to:
  /// **'AI is analyzing your results'**
  String get cmpAiText;

  /// No description provided for @cmpSection.
  ///
  /// In en, this message translates to:
  /// **'Your Results'**
  String get cmpSection;

  /// No description provided for @cmpCount.
  ///
  /// In en, this message translates to:
  /// **'5 skills'**
  String get cmpCount;

  /// No description provided for @cmpNext.
  ///
  /// In en, this message translates to:
  /// **'See My Cognitive Profile'**
  String get cmpNext;

  /// No description provided for @anaTitle.
  ///
  /// In en, this message translates to:
  /// **'Analyzing Your Results'**
  String get anaTitle;

  /// No description provided for @anaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Our AI is processing your cognitive data to build your personalized profile.'**
  String get anaSubtitle;

  /// No description provided for @anaProgress.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get anaProgress;

  /// No description provided for @anaStep0.
  ///
  /// In en, this message translates to:
  /// **'Analyzing memory patterns'**
  String get anaStep0;

  /// No description provided for @anaStep1.
  ///
  /// In en, this message translates to:
  /// **'Evaluating attention focus'**
  String get anaStep1;

  /// No description provided for @anaStep2.
  ///
  /// In en, this message translates to:
  /// **'Assessing problem-solving skills'**
  String get anaStep2;

  /// No description provided for @anaStep3.
  ///
  /// In en, this message translates to:
  /// **'Comparing visual recognition'**
  String get anaStep3;

  /// No description provided for @anaStep4.
  ///
  /// In en, this message translates to:
  /// **'Evaluating reasoning abilities'**
  String get anaStep4;

  /// No description provided for @profGreet.
  ///
  /// In en, this message translates to:
  /// **'Welcome back,'**
  String get profGreet;

  /// No description provided for @profOverall.
  ///
  /// In en, this message translates to:
  /// **'Your Cognitive Score'**
  String get profOverall;

  /// No description provided for @profSkills.
  ///
  /// In en, this message translates to:
  /// **'All Skills'**
  String get profSkills;

  /// No description provided for @profStrengths.
  ///
  /// In en, this message translates to:
  /// **'Your Strengths'**
  String get profStrengths;

  /// No description provided for @profNeeds.
  ///
  /// In en, this message translates to:
  /// **'Needs More Practice'**
  String get profNeeds;

  /// No description provided for @profNext.
  ///
  /// In en, this message translates to:
  /// **'See My Training Plan'**
  String get profNext;

  /// No description provided for @profExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get profExcellent;

  /// No description provided for @profGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get profGood;

  /// No description provided for @profNeedsPractice.
  ///
  /// In en, this message translates to:
  /// **'Needs Practice'**
  String get profNeedsPractice;

  /// No description provided for @profTopSkill.
  ///
  /// In en, this message translates to:
  /// **'Top Skill'**
  String get profTopSkill;

  /// No description provided for @profPriorityFocus.
  ///
  /// In en, this message translates to:
  /// **'Priority Focus'**
  String get profPriorityFocus;

  /// No description provided for @profAiSummary.
  ///
  /// In en, this message translates to:
  /// **'AI Summary'**
  String get profAiSummary;

  /// No description provided for @profAiLocal.
  ///
  /// In en, this message translates to:
  /// **'AI notes are unavailable right now. These are your scores only.'**
  String get profAiLocal;

  /// No description provided for @planBadge.
  ///
  /// In en, this message translates to:
  /// **'AI Generated Plan'**
  String get planBadge;

  /// No description provided for @planTitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ve created a plan for you'**
  String get planTitle;

  /// No description provided for @planDesc.
  ///
  /// In en, this message translates to:
  /// **'Based on your assessment, we\'ve prioritized the skills that need the most attention.'**
  String get planDesc;

  /// No description provided for @planSection.
  ///
  /// In en, this message translates to:
  /// **'Your Priorities'**
  String get planSection;

  /// No description provided for @planNext.
  ///
  /// In en, this message translates to:
  /// **'See Weekly Schedule'**
  String get planNext;

  /// No description provided for @planPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get planPriority;

  /// No description provided for @planCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get planCurrent;

  /// No description provided for @planReasonLow.
  ///
  /// In en, this message translates to:
  /// **'This skill is a top focus area. Consistent practice will build it up.'**
  String get planReasonLow;

  /// No description provided for @planReasonMid.
  ///
  /// In en, this message translates to:
  /// **'This skill needs strengthening. Regular sessions will help.'**
  String get planReasonMid;

  /// No description provided for @planReasonHigh.
  ///
  /// In en, this message translates to:
  /// **'This is a strong skill — we\'ll keep it sharp with light training.'**
  String get planReasonHigh;

  /// No description provided for @planPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{n} / week'**
  String planPerWeek(String n);

  /// No description provided for @planMin.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String planMin(String n);

  /// No description provided for @wsPremiumBadge.
  ///
  /// In en, this message translates to:
  /// **'Premium Feature'**
  String get wsPremiumBadge;

  /// No description provided for @wsPaywallTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock Your Weekly Schedule'**
  String get wsPaywallTitle;

  /// No description provided for @wsPaywallDesc.
  ///
  /// In en, this message translates to:
  /// **'Get a fully personalized week-by-week training plan built by AI around your life.'**
  String get wsPaywallDesc;

  /// No description provided for @wsPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'One-time purchase'**
  String get wsPriceLabel;

  /// No description provided for @wsPricePeriod.
  ///
  /// In en, this message translates to:
  /// **'/ month'**
  String get wsPricePeriod;

  /// No description provided for @wsPriceNote.
  ///
  /// In en, this message translates to:
  /// **'Cancel anytime · No recurring fees'**
  String get wsPriceNote;

  /// No description provided for @wsSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe Now'**
  String get wsSubscribe;

  /// No description provided for @wsSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get wsSkip;

  /// No description provided for @wsFeature1.
  ///
  /// In en, this message translates to:
  /// **'Personalized 7-day training plan'**
  String get wsFeature1;

  /// No description provided for @wsFeature2.
  ///
  /// In en, this message translates to:
  /// **'Adaptive scheduling around your routine'**
  String get wsFeature2;

  /// No description provided for @wsFeature3.
  ///
  /// In en, this message translates to:
  /// **'Rest days automatically optimized'**
  String get wsFeature3;

  /// No description provided for @wsFeature4.
  ///
  /// In en, this message translates to:
  /// **'Progress tracking across each week'**
  String get wsFeature4;

  /// No description provided for @wsUnlockedBadge.
  ///
  /// In en, this message translates to:
  /// **'Premium Unlocked'**
  String get wsUnlockedBadge;

  /// No description provided for @wsHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get wsHeaderTitle;

  /// No description provided for @wsHeaderSub.
  ///
  /// In en, this message translates to:
  /// **'Your personalized training schedule.'**
  String get wsHeaderSub;

  /// No description provided for @wsSection.
  ///
  /// In en, this message translates to:
  /// **'Weekly Plan'**
  String get wsSection;

  /// No description provided for @wsGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get wsGoHome;

  /// No description provided for @wsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get wsToday;

  /// No description provided for @wsRestDay.
  ///
  /// In en, this message translates to:
  /// **'Rest day'**
  String get wsRestDay;

  /// No description provided for @wsSessionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get wsSessionsLabel;

  /// No description provided for @wsMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Time'**
  String get wsMinutesLabel;

  /// No description provided for @wsPaymentStub.
  ///
  /// In en, this message translates to:
  /// **'The payment screen is not part of this build yet.'**
  String get wsPaymentStub;

  /// No description provided for @stSectionAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get stSectionAdmin;

  /// No description provided for @stSectionPeople.
  ///
  /// In en, this message translates to:
  /// **'People I Care For'**
  String get stSectionPeople;

  /// No description provided for @stSectionApp.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get stSectionApp;

  /// No description provided for @stSectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get stSectionAccount;

  /// No description provided for @stLabelName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get stLabelName;

  /// No description provided for @stLabelAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get stLabelAge;

  /// No description provided for @stNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get stNotSet;

  /// No description provided for @stNoPeople.
  ///
  /// In en, this message translates to:
  /// **'No people added yet'**
  String get stNoPeople;

  /// No description provided for @stNoPeopleHint.
  ///
  /// In en, this message translates to:
  /// **'Add someone you care for to get started.'**
  String get stNoPeopleHint;

  /// No description provided for @stAddPersonBtn.
  ///
  /// In en, this message translates to:
  /// **'Add Another Person'**
  String get stAddPersonBtn;

  /// No description provided for @stLabelLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get stLabelLanguage;

  /// No description provided for @stLabelVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice Mode'**
  String get stLabelVoice;

  /// No description provided for @stLabelVoiceValue.
  ///
  /// In en, this message translates to:
  /// **'Read Personal Memory aloud'**
  String get stLabelVoiceValue;

  /// No description provided for @stLabelFont.
  ///
  /// In en, this message translates to:
  /// **'Font Size'**
  String get stLabelFont;

  /// No description provided for @stLabelFontValue.
  ///
  /// In en, this message translates to:
  /// **'Adjust text size'**
  String get stLabelFontValue;

  /// No description provided for @stLabelNotif.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get stLabelNotif;

  /// No description provided for @stLabelNotifValue.
  ///
  /// In en, this message translates to:
  /// **'Daily reminders and reports'**
  String get stLabelNotifValue;

  /// No description provided for @stLabelLogout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get stLabelLogout;

  /// No description provided for @stLabelLogoutValue.
  ///
  /// In en, this message translates to:
  /// **'Sign out of your account'**
  String get stLabelLogoutValue;

  /// No description provided for @stLabelDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get stLabelDelete;

  /// No description provided for @stLabelDeleteValue.
  ///
  /// In en, this message translates to:
  /// **'Permanently remove all data'**
  String get stLabelDeleteValue;

  /// No description provided for @stEditNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Name'**
  String get stEditNameTitle;

  /// No description provided for @stEditNameText.
  ///
  /// In en, this message translates to:
  /// **'Enter your new name.'**
  String get stEditNameText;

  /// No description provided for @stEditEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Email'**
  String get stEditEmailTitle;

  /// No description provided for @stEditEmailText.
  ///
  /// In en, this message translates to:
  /// **'Enter your new email.'**
  String get stEditEmailText;

  /// No description provided for @stEditAgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Age'**
  String get stEditAgeTitle;

  /// No description provided for @stEditAgeText.
  ///
  /// In en, this message translates to:
  /// **'Enter your age (6-120).'**
  String get stEditAgeText;

  /// No description provided for @stSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get stSave;

  /// No description provided for @stCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get stCancel;

  /// No description provided for @stConfirmDeletePersonTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this person?'**
  String get stConfirmDeletePersonTitle;

  /// No description provided for @stConfirmDeletePersonText.
  ///
  /// In en, this message translates to:
  /// **'All their data, memory bank, and training plan will be permanently removed.'**
  String get stConfirmDeletePersonText;

  /// No description provided for @stConfirmDeletePersonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get stConfirmDeletePersonConfirm;

  /// No description provided for @stConfirmLogoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get stConfirmLogoutTitle;

  /// No description provided for @stConfirmLogoutText.
  ///
  /// In en, this message translates to:
  /// **'You can sign back in anytime.'**
  String get stConfirmLogoutText;

  /// No description provided for @stConfirmLogoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get stConfirmLogoutConfirm;

  /// No description provided for @stConfirmDeleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get stConfirmDeleteAccountTitle;

  /// No description provided for @stConfirmDeleteAccountText.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete your account and all data. This cannot be undone.'**
  String get stConfirmDeleteAccountText;

  /// No description provided for @stConfirmDeleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get stConfirmDeleteAccountConfirm;

  /// No description provided for @stSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get stSaved;

  /// No description provided for @stLanguageChanged.
  ///
  /// In en, this message translates to:
  /// **'Language changed'**
  String get stLanguageChanged;

  /// No description provided for @stPersonDeleted.
  ///
  /// In en, this message translates to:
  /// **'Person deleted'**
  String get stPersonDeleted;

  /// No description provided for @stInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email'**
  String get stInvalidEmail;

  /// No description provided for @stInvalidAge.
  ///
  /// In en, this message translates to:
  /// **'Age must be 6-120'**
  String get stInvalidAge;

  /// No description provided for @cpHeadingEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String cpHeadingEdit(String name);

  /// No description provided for @cpSubEdit.
  ///
  /// In en, this message translates to:
  /// **'Update their information to keep their training personalized.'**
  String get cpSubEdit;

  /// No description provided for @ixSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get ixSectionTitle;

  /// No description provided for @ixTipLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick Tip'**
  String get ixTipLabel;

  /// No description provided for @ixStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Start Exercise'**
  String get ixStartLabel;

  /// No description provided for @ixDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get ixDuration;

  /// No description provided for @ixRounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds'**
  String get ixRounds;

  /// No description provided for @ixMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get ixMode;

  /// No description provided for @ixDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get ixDifficulty;

  /// No description provided for @ixLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get ixLevel;

  /// No description provided for @ixMin.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get ixMin;

  /// No description provided for @ixAdaptive.
  ///
  /// In en, this message translates to:
  /// **'Adaptive'**
  String get ixAdaptive;

  /// No description provided for @ixLoadingText.
  ///
  /// In en, this message translates to:
  /// **'All done! Taking you to your summary...'**
  String get ixLoadingText;

  /// No description provided for @ixMemoryBadge.
  ///
  /// In en, this message translates to:
  /// **'Memory Track'**
  String get ixMemoryBadge;

  /// No description provided for @ixMemoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Sequence Memory'**
  String get ixMemoryTitle;

  /// No description provided for @ixMemorySub.
  ///
  /// In en, this message translates to:
  /// **'Remember the sequence of items in the correct order.'**
  String get ixMemorySub;

  /// No description provided for @ixMemoryRounds.
  ///
  /// In en, this message translates to:
  /// **'8 rounds'**
  String get ixMemoryRounds;

  /// No description provided for @ixMemoryTip.
  ///
  /// In en, this message translates to:
  /// **'Take your time. Accuracy is more important than speed here.'**
  String get ixMemoryTip;

  /// No description provided for @ixMemoryStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Watch the sequence'**
  String get ixMemoryStep1Title;

  /// No description provided for @ixMemoryStep1Hint.
  ///
  /// In en, this message translates to:
  /// **'A series of items will appear one by one — pay close attention to their order.'**
  String get ixMemoryStep1Hint;

  /// No description provided for @ixMemoryStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Repeat the order'**
  String get ixMemoryStep2Title;

  /// No description provided for @ixMemoryStep2Hint.
  ///
  /// In en, this message translates to:
  /// **'Tap the items in the same order you saw them. Take your time.'**
  String get ixMemoryStep2Hint;

  /// No description provided for @ixMemoryStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Level up as you go'**
  String get ixMemoryStep3Title;

  /// No description provided for @ixMemoryStep3Hint.
  ///
  /// In en, this message translates to:
  /// **'Get it right and the sequence grows. Miss and we will adjust.'**
  String get ixMemoryStep3Hint;

  /// No description provided for @ixAttentionBadge.
  ///
  /// In en, this message translates to:
  /// **'Attention Track'**
  String get ixAttentionBadge;

  /// No description provided for @ixAttentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Focus & Tap'**
  String get ixAttentionTitle;

  /// No description provided for @ixAttentionSub.
  ///
  /// In en, this message translates to:
  /// **'Tap the correct targets quickly while ignoring the distractors.'**
  String get ixAttentionSub;

  /// No description provided for @ixAttentionRounds.
  ///
  /// In en, this message translates to:
  /// **'8 rounds'**
  String get ixAttentionRounds;

  /// No description provided for @ixAttentionTip.
  ///
  /// In en, this message translates to:
  /// **'Keep your eyes moving. Do not fixate on one spot.'**
  String get ixAttentionTip;

  /// No description provided for @ixAttentionStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Look at the screen'**
  String get ixAttentionStep1Title;

  /// No description provided for @ixAttentionStep1Hint.
  ///
  /// In en, this message translates to:
  /// **'Shapes will appear in random positions with different colors.'**
  String get ixAttentionStep1Hint;

  /// No description provided for @ixAttentionStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Tap only the target'**
  String get ixAttentionStep2Title;

  /// No description provided for @ixAttentionStep2Hint.
  ///
  /// In en, this message translates to:
  /// **'Ignore all other shapes and colors — only the target counts.'**
  String get ixAttentionStep2Hint;

  /// No description provided for @ixAttentionStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Stay focused'**
  String get ixAttentionStep3Title;

  /// No description provided for @ixAttentionStep3Hint.
  ///
  /// In en, this message translates to:
  /// **'Speed matters, but accuracy matters more.'**
  String get ixAttentionStep3Hint;

  /// No description provided for @ixProblemBadge.
  ///
  /// In en, this message translates to:
  /// **'Problem Solving'**
  String get ixProblemBadge;

  /// No description provided for @ixProblemTitle.
  ///
  /// In en, this message translates to:
  /// **'Think it Through'**
  String get ixProblemTitle;

  /// No description provided for @ixProblemSub.
  ///
  /// In en, this message translates to:
  /// **'Solve puzzles and patterns. If you miss, we will help you think.'**
  String get ixProblemSub;

  /// No description provided for @ixProblemRounds.
  ///
  /// In en, this message translates to:
  /// **'8 rounds'**
  String get ixProblemRounds;

  /// No description provided for @ixProblemTip.
  ///
  /// In en, this message translates to:
  /// **'Think before you tap. Quality over speed.'**
  String get ixProblemTip;

  /// No description provided for @ixProblemStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Read the puzzle'**
  String get ixProblemStep1Title;

  /// No description provided for @ixProblemStep1Hint.
  ///
  /// In en, this message translates to:
  /// **'Patterns, logic, and odd-one-out puzzles will appear.'**
  String get ixProblemStep1Hint;

  /// No description provided for @ixProblemStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Try your answer'**
  String get ixProblemStep2Title;

  /// No description provided for @ixProblemStep2Hint.
  ///
  /// In en, this message translates to:
  /// **'If wrong, you can try again.'**
  String get ixProblemStep2Hint;

  /// No description provided for @ixProblemStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Learn from hints'**
  String get ixProblemStep3Title;

  /// No description provided for @ixProblemStep3Hint.
  ///
  /// In en, this message translates to:
  /// **'Two hints are available. After that, we show explanation.'**
  String get ixProblemStep3Hint;

  /// No description provided for @ixVisualBadge.
  ///
  /// In en, this message translates to:
  /// **'Visual Track'**
  String get ixVisualBadge;

  /// No description provided for @ixVisualTitle.
  ///
  /// In en, this message translates to:
  /// **'Match the Shape'**
  String get ixVisualTitle;

  /// No description provided for @ixVisualSub.
  ///
  /// In en, this message translates to:
  /// **'Identify the shape that matches the target — even if rotated.'**
  String get ixVisualSub;

  /// No description provided for @ixVisualRounds.
  ///
  /// In en, this message translates to:
  /// **'8 rounds'**
  String get ixVisualRounds;

  /// No description provided for @ixVisualTip.
  ///
  /// In en, this message translates to:
  /// **'Compare mentally — rotate the shape in your mind.'**
  String get ixVisualTip;

  /// No description provided for @ixVisualStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Look at the target'**
  String get ixVisualStep1Title;

  /// No description provided for @ixVisualStep1Hint.
  ///
  /// In en, this message translates to:
  /// **'A shape appears at the top of the screen.'**
  String get ixVisualStep1Hint;

  /// No description provided for @ixVisualStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Find the match'**
  String get ixVisualStep2Title;

  /// No description provided for @ixVisualStep2Hint.
  ///
  /// In en, this message translates to:
  /// **'Choose the option that matches it.'**
  String get ixVisualStep2Hint;

  /// No description provided for @ixVisualStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Watch for tricks'**
  String get ixVisualStep3Title;

  /// No description provided for @ixVisualStep3Hint.
  ///
  /// In en, this message translates to:
  /// **'Some options are rotated or mirrored.'**
  String get ixVisualStep3Hint;

  /// No description provided for @ixReasoningBadge.
  ///
  /// In en, this message translates to:
  /// **'Reasoning Track'**
  String get ixReasoningBadge;

  /// No description provided for @ixReasoningTitle.
  ///
  /// In en, this message translates to:
  /// **'Think & Reason'**
  String get ixReasoningTitle;

  /// No description provided for @ixReasoningSub.
  ///
  /// In en, this message translates to:
  /// **'Mix of numerical, language, and conceptual reasoning.'**
  String get ixReasoningSub;

  /// No description provided for @ixReasoningRounds.
  ///
  /// In en, this message translates to:
  /// **'8 rounds'**
  String get ixReasoningRounds;

  /// No description provided for @ixReasoningTip.
  ///
  /// In en, this message translates to:
  /// **'Read carefully. For patterns, look at the difference between numbers first.'**
  String get ixReasoningTip;

  /// No description provided for @ixReasoningStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Solve quick problems'**
  String get ixReasoningStep1Title;

  /// No description provided for @ixReasoningStep1Hint.
  ///
  /// In en, this message translates to:
  /// **'You\'ll see math, patterns, and word problems.'**
  String get ixReasoningStep1Hint;

  /// No description provided for @ixReasoningStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Read & remember'**
  String get ixReasoningStep2Title;

  /// No description provided for @ixReasoningStep2Hint.
  ///
  /// In en, this message translates to:
  /// **'Sometimes you\'ll read a story and answer questions about it.'**
  String get ixReasoningStep2Hint;

  /// No description provided for @ixReasoningStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Think it through'**
  String get ixReasoningStep3Title;

  /// No description provided for @ixReasoningStep3Hint.
  ///
  /// In en, this message translates to:
  /// **'Logic puzzles and riddles will test your reasoning.'**
  String get ixReasoningStep3Hint;

  /// No description provided for @plGetReady.
  ///
  /// In en, this message translates to:
  /// **'Get ready...'**
  String get plGetReady;

  /// No description provided for @plYourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn!'**
  String get plYourTurn;

  /// No description provided for @plCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get plCorrect;

  /// No description provided for @plWrong.
  ///
  /// In en, this message translates to:
  /// **'Oops! Wrong'**
  String get plWrong;

  /// No description provided for @plPickMissing.
  ///
  /// In en, this message translates to:
  /// **'Pick the missing ones'**
  String get plPickMissing;

  /// No description provided for @plSelectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Selected:'**
  String get plSelectedLabel;

  /// No description provided for @plWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch carefully...'**
  String get plWatch;

  /// No description provided for @plCountdownLabel.
  ///
  /// In en, this message translates to:
  /// **'Get ready to start'**
  String get plCountdownLabel;

  /// No description provided for @plLevelUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get plLevelUpTitle;

  /// No description provided for @plLevelUpSub.
  ///
  /// In en, this message translates to:
  /// **'Next question coming up...'**
  String get plLevelUpSub;

  /// No description provided for @plGameOverTitle.
  ///
  /// In en, this message translates to:
  /// **'Great effort!'**
  String get plGameOverTitle;

  /// No description provided for @plGameOverSub.
  ///
  /// In en, this message translates to:
  /// **'You completed the exercise.'**
  String get plGameOverSub;

  /// No description provided for @plScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get plScore;

  /// No description provided for @plCorrectCount.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get plCorrectCount;

  /// No description provided for @plFinishExercise.
  ///
  /// In en, this message translates to:
  /// **'Finish Exercise'**
  String get plFinishExercise;

  /// No description provided for @plVsLastTime.
  ///
  /// In en, this message translates to:
  /// **'vs last time:'**
  String get plVsLastTime;

  /// No description provided for @plNoRecord.
  ///
  /// In en, this message translates to:
  /// **'First time!'**
  String get plNoRecord;

  /// No description provided for @plQNumber.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get plQNumber;

  /// No description provided for @plMins.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get plMins;

  /// No description provided for @plRedCircles.
  ///
  /// In en, this message translates to:
  /// **'Red Circles'**
  String get plRedCircles;

  /// No description provided for @plBlueSquares.
  ///
  /// In en, this message translates to:
  /// **'Blue Squares'**
  String get plBlueSquares;

  /// No description provided for @plGreenTriangles.
  ///
  /// In en, this message translates to:
  /// **'Green Triangles'**
  String get plGreenTriangles;

  /// No description provided for @plYellowCircles.
  ///
  /// In en, this message translates to:
  /// **'Yellow Circles'**
  String get plYellowCircles;

  /// No description provided for @plPurpleSquares.
  ///
  /// In en, this message translates to:
  /// **'Purple Squares'**
  String get plPurpleSquares;

  /// No description provided for @plTypeMath.
  ///
  /// In en, this message translates to:
  /// **'Math'**
  String get plTypeMath;

  /// No description provided for @plTypePattern.
  ///
  /// In en, this message translates to:
  /// **'Pattern'**
  String get plTypePattern;

  /// No description provided for @plTypeCompare.
  ///
  /// In en, this message translates to:
  /// **'Comparison'**
  String get plTypeCompare;

  /// No description provided for @plTypeLogic.
  ///
  /// In en, this message translates to:
  /// **'Logic'**
  String get plTypeLogic;

  /// No description provided for @scHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Session Complete!'**
  String get scHeroTitle;

  /// No description provided for @scHeroDesc.
  ///
  /// In en, this message translates to:
  /// **'You finished all your exercises for today. Great job!'**
  String get scHeroDesc;

  /// No description provided for @scStatScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Score'**
  String get scStatScoreLabel;

  /// No description provided for @scStatExercisesLabel.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get scStatExercisesLabel;

  /// No description provided for @scStatAccuracyLabel.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get scStatAccuracyLabel;

  /// No description provided for @scStatTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Time'**
  String get scStatTimeLabel;

  /// No description provided for @scStatTimeUnit.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get scStatTimeUnit;

  /// No description provided for @scSessionCompareTitle.
  ///
  /// In en, this message translates to:
  /// **'Session Improvement'**
  String get scSessionCompareTitle;

  /// No description provided for @scWeeklyCompareTitle.
  ///
  /// In en, this message translates to:
  /// **'vs Last Week'**
  String get scWeeklyCompareTitle;

  /// No description provided for @scOverallCompareTitle.
  ///
  /// In en, this message translates to:
  /// **'Overall Progress'**
  String get scOverallCompareTitle;

  /// No description provided for @scExercisesSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Exercises'**
  String get scExercisesSectionTitle;

  /// No description provided for @scSessBeforeLabel.
  ///
  /// In en, this message translates to:
  /// **'Before Session'**
  String get scSessBeforeLabel;

  /// No description provided for @scSessAfterLabel.
  ///
  /// In en, this message translates to:
  /// **'After Session'**
  String get scSessAfterLabel;

  /// No description provided for @scWeekLastLabel.
  ///
  /// In en, this message translates to:
  /// **'Last Week'**
  String get scWeekLastLabel;

  /// No description provided for @scWeekThisLabel.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get scWeekThisLabel;

  /// No description provided for @scOverallStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get scOverallStartLabel;

  /// No description provided for @scOverallNowLabel.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get scOverallNowLabel;

  /// No description provided for @scAiLabel.
  ///
  /// In en, this message translates to:
  /// **'AI Insight'**
  String get scAiLabel;

  /// No description provided for @scHomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get scHomeLabel;

  /// No description provided for @scMins.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get scMins;

  /// No description provided for @scInsightGreat.
  ///
  /// In en, this message translates to:
  /// **'Excellent session! Your accuracy was strong across the board. Keep this rhythm going.'**
  String get scInsightGreat;

  /// No description provided for @scInsightGood.
  ///
  /// In en, this message translates to:
  /// **'Solid work today. You\'re making steady progress — consistency is key.'**
  String get scInsightGood;

  /// No description provided for @scInsightLow.
  ///
  /// In en, this message translates to:
  /// **'Every session counts. Focus on accuracy over speed and you\'ll see improvement soon.'**
  String get scInsightLow;

  /// No description provided for @scInsightImproved.
  ///
  /// In en, this message translates to:
  /// **'Great improvement from your last session! Keep it up.'**
  String get scInsightImproved;

  /// No description provided for @scInsightSame.
  ///
  /// In en, this message translates to:
  /// **'Consistent performance — that\'s a good sign.'**
  String get scInsightSame;

  /// No description provided for @scInsightNeedFocus.
  ///
  /// In en, this message translates to:
  /// **'{skill} needs more practice. We\'ll prioritize it next time.'**
  String scInsightNeedFocus(String skill);

  /// No description provided for @plExitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Exit exercise? Your progress will be lost.'**
  String get plExitConfirm;

  /// No description provided for @pgPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Progress'**
  String get pgPageTitle;

  /// No description provided for @pgPageSub.
  ///
  /// In en, this message translates to:
  /// **'Track how your cognitive skills evolve over time.'**
  String get pgPageSub;

  /// No description provided for @pgTab4w.
  ///
  /// In en, this message translates to:
  /// **'4 Weeks'**
  String get pgTab4w;

  /// No description provided for @pgTab8w.
  ///
  /// In en, this message translates to:
  /// **'8 Weeks'**
  String get pgTab8w;

  /// No description provided for @pgTabAll.
  ///
  /// In en, this message translates to:
  /// **'All Time'**
  String get pgTabAll;

  /// No description provided for @pgStatSessionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get pgStatSessionsLabel;

  /// No description provided for @pgStatTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Time'**
  String get pgStatTimeLabel;

  /// No description provided for @pgStatImproveLabel.
  ///
  /// In en, this message translates to:
  /// **'Improvement'**
  String get pgStatImproveLabel;

  /// No description provided for @pgStatStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'Day Streak'**
  String get pgStatStreakLabel;

  /// No description provided for @pgStatTimeUnit.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get pgStatTimeUnit;

  /// No description provided for @pgChartSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly Progress'**
  String get pgChartSectionTitle;

  /// No description provided for @pgInsightsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get pgInsightsSectionTitle;

  /// No description provided for @pgSkillsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Skills Breakdown'**
  String get pgSkillsSectionTitle;

  /// No description provided for @pgHistorySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent Sessions'**
  String get pgHistorySectionTitle;

  /// No description provided for @pgReassessTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to Reassess'**
  String get pgReassessTitle;

  /// No description provided for @pgReassessSub.
  ///
  /// In en, this message translates to:
  /// **'Let\'s check how your cognitive performance has changed.'**
  String get pgReassessSub;

  /// No description provided for @pgReassessBtn.
  ///
  /// In en, this message translates to:
  /// **'Reassess'**
  String get pgReassessBtn;

  /// No description provided for @pgWeekLabel.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get pgWeekLabel;

  /// No description provided for @pgFirstLabel.
  ///
  /// In en, this message translates to:
  /// **'First'**
  String get pgFirstLabel;

  /// No description provided for @pgCurrentLabel.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get pgCurrentLabel;

  /// No description provided for @pgNoHistory.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet'**
  String get pgNoHistory;

  /// No description provided for @pgToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get pgToday;

  /// No description provided for @pgYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get pgYesterday;

  /// No description provided for @pgDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'days ago'**
  String get pgDaysAgo;

  /// No description provided for @pgExercises.
  ///
  /// In en, this message translates to:
  /// **'ex.'**
  String get pgExercises;

  /// No description provided for @pgInsStreak.
  ///
  /// In en, this message translates to:
  /// **'Day Streak'**
  String get pgInsStreak;

  /// No description provided for @pgInsBest.
  ///
  /// In en, this message translates to:
  /// **'Best Week'**
  String get pgInsBest;

  /// No description provided for @pgInsWeak.
  ///
  /// In en, this message translates to:
  /// **'Needs Focus'**
  String get pgInsWeak;

  /// No description provided for @pgInsImproved.
  ///
  /// In en, this message translates to:
  /// **'Most Improved'**
  String get pgInsImproved;

  /// No description provided for @pdParentBadge.
  ///
  /// In en, this message translates to:
  /// **'Parent Dashboard'**
  String get pdParentBadge;

  /// No description provided for @pdSkillsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Cognitive Skills'**
  String get pdSkillsSectionTitle;

  /// No description provided for @pdScheduleSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get pdScheduleSectionTitle;

  /// No description provided for @pdStatCompletedLabel.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get pdStatCompletedLabel;

  /// No description provided for @pdStatMissedLabel.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get pdStatMissedLabel;

  /// No description provided for @pdStatStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get pdStatStreakLabel;

  /// No description provided for @pdStatAccuracyLabel.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get pdStatAccuracyLabel;

  /// No description provided for @pdStatStreakUnit.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get pdStatStreakUnit;

  /// No description provided for @pdAiLabel.
  ///
  /// In en, this message translates to:
  /// **'AI Insight for Parents'**
  String get pdAiLabel;

  /// No description provided for @pdYears.
  ///
  /// In en, this message translates to:
  /// **'years'**
  String get pdYears;

  /// No description provided for @pdLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get pdLevel;

  /// No description provided for @pdToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get pdToday;

  /// No description provided for @pdDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get pdDone;

  /// No description provided for @pdMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get pdMissed;

  /// No description provided for @pdUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get pdUpcoming;

  /// No description provided for @pdRest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get pdRest;

  /// No description provided for @pdNoChild.
  ///
  /// In en, this message translates to:
  /// **'No child profile found'**
  String get pdNoChild;

  /// No description provided for @pdInsightHigh.
  ///
  /// In en, this message translates to:
  /// **'Your child is doing really well! Keep supporting the daily routine.'**
  String get pdInsightHigh;

  /// No description provided for @pdInsightMid.
  ///
  /// In en, this message translates to:
  /// **'Your child is making steady progress. A little encouragement goes a long way.'**
  String get pdInsightMid;

  /// No description provided for @pdInsightLow.
  ///
  /// In en, this message translates to:
  /// **'Your child is getting started. Short, consistent sessions will help build the habit.'**
  String get pdInsightLow;

  /// No description provided for @pdDay0.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get pdDay0;

  /// No description provided for @pdDay1.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get pdDay1;

  /// No description provided for @pdDay2.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get pdDay2;

  /// No description provided for @pdDay3.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get pdDay3;

  /// No description provided for @pdDay4.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get pdDay4;

  /// No description provided for @pdDay5.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get pdDay5;

  /// No description provided for @pdDay6.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get pdDay6;

  /// No description provided for @mbBadgeText.
  ///
  /// In en, this message translates to:
  /// **'Personal Memory Bank'**
  String get mbBadgeText;

  /// No description provided for @mbHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Build their memory bank'**
  String get mbHeaderTitle;

  /// No description provided for @mbHeaderSub.
  ///
  /// In en, this message translates to:
  /// **'Add important people, places, and moments. The AI will use these to create personalized memory exercises.'**
  String get mbHeaderSub;

  /// No description provided for @mbProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Completeness'**
  String get mbProgressLabel;

  /// No description provided for @mbProgressHint.
  ///
  /// In en, this message translates to:
  /// **'Add at least 2 items in each category for best results.'**
  String get mbProgressHint;

  /// No description provided for @mbCatPeople.
  ///
  /// In en, this message translates to:
  /// **'Important People'**
  String get mbCatPeople;

  /// No description provided for @mbCatPlaces.
  ///
  /// In en, this message translates to:
  /// **'Important Places'**
  String get mbCatPlaces;

  /// No description provided for @mbCatEvents.
  ///
  /// In en, this message translates to:
  /// **'Important Events'**
  String get mbCatEvents;

  /// No description provided for @mbCatThings.
  ///
  /// In en, this message translates to:
  /// **'Favorite Things'**
  String get mbCatThings;

  /// No description provided for @mbCatDates.
  ///
  /// In en, this message translates to:
  /// **'Important Dates'**
  String get mbCatDates;

  /// No description provided for @mbAddPerson.
  ///
  /// In en, this message translates to:
  /// **'Add Person'**
  String get mbAddPerson;

  /// No description provided for @mbAddPlace.
  ///
  /// In en, this message translates to:
  /// **'Add Place'**
  String get mbAddPlace;

  /// No description provided for @mbAddEvent.
  ///
  /// In en, this message translates to:
  /// **'Add Event'**
  String get mbAddEvent;

  /// No description provided for @mbAddThing.
  ///
  /// In en, this message translates to:
  /// **'Add Favorite'**
  String get mbAddThing;

  /// No description provided for @mbAddDate.
  ///
  /// In en, this message translates to:
  /// **'Add Date'**
  String get mbAddDate;

  /// No description provided for @mbEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get mbEmpty;

  /// No description provided for @mbItemsCount.
  ///
  /// In en, this message translates to:
  /// **'items'**
  String get mbItemsCount;

  /// No description provided for @mbItemCount.
  ///
  /// In en, this message translates to:
  /// **'item'**
  String get mbItemCount;

  /// No description provided for @mbInfoText.
  ///
  /// In en, this message translates to:
  /// **'This information is stored securely and used only to generate personalized memory exercises.'**
  String get mbInfoText;

  /// No description provided for @mbContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get mbContinue;

  /// No description provided for @mbSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get mbSkip;

  /// No description provided for @amBadgePerson.
  ///
  /// In en, this message translates to:
  /// **'Add Person'**
  String get amBadgePerson;

  /// No description provided for @amTitlePerson.
  ///
  /// In en, this message translates to:
  /// **'New Person'**
  String get amTitlePerson;

  /// No description provided for @amSubPerson.
  ///
  /// In en, this message translates to:
  /// **'Add someone important to their memory bank.'**
  String get amSubPerson;

  /// No description provided for @amBadgePlace.
  ///
  /// In en, this message translates to:
  /// **'Add Place'**
  String get amBadgePlace;

  /// No description provided for @amTitlePlace.
  ///
  /// In en, this message translates to:
  /// **'New Place'**
  String get amTitlePlace;

  /// No description provided for @amSubPlace.
  ///
  /// In en, this message translates to:
  /// **'Add an important place they know and love.'**
  String get amSubPlace;

  /// No description provided for @amBadgeEvent.
  ///
  /// In en, this message translates to:
  /// **'Add Event'**
  String get amBadgeEvent;

  /// No description provided for @amTitleEvent.
  ///
  /// In en, this message translates to:
  /// **'New Event'**
  String get amTitleEvent;

  /// No description provided for @amSubEvent.
  ///
  /// In en, this message translates to:
  /// **'Add a meaningful moment in their life.'**
  String get amSubEvent;

  /// No description provided for @amBadgeThing.
  ///
  /// In en, this message translates to:
  /// **'Add Favorite'**
  String get amBadgeThing;

  /// No description provided for @amTitleThing.
  ///
  /// In en, this message translates to:
  /// **'New Favorite'**
  String get amTitleThing;

  /// No description provided for @amSubThing.
  ///
  /// In en, this message translates to:
  /// **'Add something they love or enjoy.'**
  String get amSubThing;

  /// No description provided for @amBadgeDate.
  ///
  /// In en, this message translates to:
  /// **'Add Date'**
  String get amBadgeDate;

  /// No description provided for @amTitleDate.
  ///
  /// In en, this message translates to:
  /// **'New Date'**
  String get amTitleDate;

  /// No description provided for @amSubDate.
  ///
  /// In en, this message translates to:
  /// **'Add an important date to remember.'**
  String get amSubDate;

  /// No description provided for @amPhotoText.
  ///
  /// In en, this message translates to:
  /// **'Add Photo'**
  String get amPhotoText;

  /// No description provided for @amPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Optional, a photo makes it memorable'**
  String get amPhotoHint;

  /// No description provided for @amLabelName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get amLabelName;

  /// No description provided for @amLabelRelationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship to You'**
  String get amLabelRelationship;

  /// No description provided for @amLabelDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get amLabelDate;

  /// No description provided for @amLabelDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get amLabelDescription;

  /// No description provided for @amOptional.
  ///
  /// In en, this message translates to:
  /// **'(optional)'**
  String get amOptional;

  /// No description provided for @amRelParent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get amRelParent;

  /// No description provided for @amRelGrandparent.
  ///
  /// In en, this message translates to:
  /// **'Grandparent'**
  String get amRelGrandparent;

  /// No description provided for @amRelChild.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get amRelChild;

  /// No description provided for @amRelSibling.
  ///
  /// In en, this message translates to:
  /// **'Sibling'**
  String get amRelSibling;

  /// No description provided for @amRelSpouse.
  ///
  /// In en, this message translates to:
  /// **'Spouse'**
  String get amRelSpouse;

  /// No description provided for @amRelFriend.
  ///
  /// In en, this message translates to:
  /// **'Friend'**
  String get amRelFriend;

  /// No description provided for @amRelOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get amRelOther;

  /// No description provided for @amSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get amSave;

  /// No description provided for @amCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get amCancel;

  /// No description provided for @amSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved successfully!'**
  String get amSaved;

  /// No description provided for @amErrName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name'**
  String get amErrName;

  /// No description provided for @amErrRelationship.
  ///
  /// In en, this message translates to:
  /// **'Please select a relationship'**
  String get amErrRelationship;

  /// No description provided for @amPhotoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Image is too large. Max 2MB.'**
  String get amPhotoTooLarge;

  /// No description provided for @payHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete Payment'**
  String get payHeaderTitle;

  /// No description provided for @payHeaderDesc.
  ///
  /// In en, this message translates to:
  /// **'You\'re one step away from unlocking your weekly schedule.'**
  String get payHeaderDesc;

  /// No description provided for @paySummaryProductLabel.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get paySummaryProductLabel;

  /// No description provided for @paySummaryProductValue.
  ///
  /// In en, this message translates to:
  /// **'Weekly Schedule'**
  String get paySummaryProductValue;

  /// No description provided for @paySummaryTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get paySummaryTypeLabel;

  /// No description provided for @paySummaryTypeValue.
  ///
  /// In en, this message translates to:
  /// **'One-time purchase'**
  String get paySummaryTypeValue;

  /// No description provided for @paySummaryTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get paySummaryTotalLabel;

  /// No description provided for @payMethodsLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get payMethodsLabel;

  /// No description provided for @payMethodCardName.
  ///
  /// In en, this message translates to:
  /// **'Credit / Debit Card'**
  String get payMethodCardName;

  /// No description provided for @payMethodCardDesc.
  ///
  /// In en, this message translates to:
  /// **'Visa, Mastercard, etc.'**
  String get payMethodCardDesc;

  /// No description provided for @payMethodAppleName.
  ///
  /// In en, this message translates to:
  /// **'Apple Pay'**
  String get payMethodAppleName;

  /// No description provided for @payMethodAppleDesc.
  ///
  /// In en, this message translates to:
  /// **'Fast & secure'**
  String get payMethodAppleDesc;

  /// No description provided for @payMethodPaypalName.
  ///
  /// In en, this message translates to:
  /// **'PayPal'**
  String get payMethodPaypalName;

  /// No description provided for @payMethodPaypalDesc.
  ///
  /// In en, this message translates to:
  /// **'Use your PayPal account'**
  String get payMethodPaypalDesc;

  /// No description provided for @payLabelCardNumber.
  ///
  /// In en, this message translates to:
  /// **'Card Number'**
  String get payLabelCardNumber;

  /// No description provided for @payLabelCardName.
  ///
  /// In en, this message translates to:
  /// **'Cardholder Name'**
  String get payLabelCardName;

  /// No description provided for @payLabelExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry'**
  String get payLabelExpiry;

  /// No description provided for @payLabelCvc.
  ///
  /// In en, this message translates to:
  /// **'CVC'**
  String get payLabelCvc;

  /// No description provided for @paySecurityText.
  ///
  /// In en, this message translates to:
  /// **'Your payment information is encrypted and secure'**
  String get paySecurityText;

  /// No description provided for @payPayLabel.
  ///
  /// In en, this message translates to:
  /// **'Pay \$4.99'**
  String get payPayLabel;

  /// No description provided for @payCancelLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get payCancelLabel;

  /// No description provided for @paySkipLabel.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get paySkipLabel;

  /// No description provided for @paySuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Successful!'**
  String get paySuccessTitle;

  /// No description provided for @paySuccessDesc.
  ///
  /// In en, this message translates to:
  /// **'Your weekly schedule is now unlocked. Taking you home...'**
  String get paySuccessDesc;

  /// No description provided for @aqTitle.
  ///
  /// In en, this message translates to:
  /// **'Question Bank'**
  String get aqTitle;

  /// No description provided for @aqSub.
  ///
  /// In en, this message translates to:
  /// **'{active} of {total} active. The reasoning game reads active rows and falls back to the built-in pool.'**
  String aqSub(int active, int total);

  /// No description provided for @aqAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Question'**
  String get aqAdd;

  /// No description provided for @aqEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get aqEdit;

  /// No description provided for @aqDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get aqDelete;

  /// No description provided for @aqDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this question? It stops appearing in games.'**
  String get aqDeleteConfirm;

  /// No description provided for @aqCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get aqCancel;

  /// No description provided for @aqSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get aqSave;

  /// No description provided for @aqEmpty.
  ///
  /// In en, this message translates to:
  /// **'No questions yet. Add the first one; games use the built-in pool until then.'**
  String get aqEmpty;

  /// No description provided for @aqActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get aqActive;

  /// No description provided for @aqInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get aqInactive;

  /// No description provided for @aqActivate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get aqActivate;

  /// No description provided for @aqDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get aqDeactivate;

  /// No description provided for @aqNotAdmin.
  ///
  /// In en, this message translates to:
  /// **'This screen is for admins only. Ask an admin to grant your account the admin role.'**
  String get aqNotAdmin;

  /// No description provided for @aqFieldQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question (English)'**
  String get aqFieldQuestion;

  /// No description provided for @aqFieldQuestionAr.
  ///
  /// In en, this message translates to:
  /// **'Question (Arabic)'**
  String get aqFieldQuestionAr;

  /// No description provided for @aqFieldOptions.
  ///
  /// In en, this message translates to:
  /// **'Options (tap the circle to mark the answer)'**
  String get aqFieldOptions;

  /// No description provided for @aqOption.
  ///
  /// In en, this message translates to:
  /// **'Option'**
  String get aqOption;

  /// No description provided for @aqAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'The marked option is the correct answer.'**
  String get aqAnswerHint;

  /// No description provided for @aqErrText.
  ///
  /// In en, this message translates to:
  /// **'Enter the question text'**
  String get aqErrText;

  /// No description provided for @aqErrOptions.
  ///
  /// In en, this message translates to:
  /// **'Fill all four options'**
  String get aqErrOptions;

  /// No description provided for @aqErrAnswer.
  ///
  /// In en, this message translates to:
  /// **'Pick the correct answer'**
  String get aqErrAnswer;

  /// No description provided for @aqUntitled.
  ///
  /// In en, this message translates to:
  /// **'(no text)'**
  String get aqUntitled;

  /// No description provided for @aqSettingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Question Bank'**
  String get aqSettingsLabel;

  /// No description provided for @aqSettingsValue.
  ///
  /// In en, this message translates to:
  /// **'Admins only'**
  String get aqSettingsValue;

  /// No description provided for @mpConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get mpConnecting;

  /// No description provided for @mpSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Talking with you'**
  String get mpSpeaking;

  /// No description provided for @mpYourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn, say the name'**
  String get mpYourTurn;

  /// No description provided for @mpListening.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get mpListening;

  /// No description provided for @mpForgot.
  ///
  /// In en, this message translates to:
  /// **'I don\'t remember'**
  String get mpForgot;

  /// No description provided for @mpPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Type your answer…'**
  String get mpPlaceholder;

  /// No description provided for @mpEndTitle.
  ///
  /// In en, this message translates to:
  /// **'Well done!'**
  String get mpEndTitle;

  /// No description provided for @mpEndDesc.
  ///
  /// In en, this message translates to:
  /// **'Your memory worked nicely today. See you soon.'**
  String get mpEndDesc;

  /// No description provided for @mpTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get mpTime;

  /// No description provided for @mpRec.
  ///
  /// In en, this message translates to:
  /// **'Remembered'**
  String get mpRec;

  /// No description provided for @mpHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get mpHome;

  /// No description provided for @mpTypeBelow.
  ///
  /// In en, this message translates to:
  /// **'Type your answer below'**
  String get mpTypeBelow;

  /// No description provided for @mpPTitle.
  ///
  /// In en, this message translates to:
  /// **'Change companion'**
  String get mpPTitle;

  /// No description provided for @mpPSub.
  ///
  /// In en, this message translates to:
  /// **'Pick who you want to talk with today'**
  String get mpPSub;

  /// No description provided for @mpKid.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get mpKid;

  /// No description provided for @mpAdult.
  ///
  /// In en, this message translates to:
  /// **'Adult'**
  String get mpAdult;

  /// No description provided for @mpGreetM.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get mpGreetM;

  /// No description provided for @mpGreetE.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get mpGreetE;

  /// No description provided for @mpEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your Memory Bank is still empty. Add your first person and I will be right here.'**
  String get mpEmpty;

  /// No description provided for @mpListenMsg.
  ///
  /// In en, this message translates to:
  /// **'Listening...'**
  String get mpListenMsg;

  /// No description provided for @mpWaitMsg.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you...'**
  String get mpWaitMsg;

  /// No description provided for @mpFreeChat.
  ///
  /// In en, this message translates to:
  /// **'Free Chat'**
  String get mpFreeChat;

  /// No description provided for @mpBye.
  ///
  /// In en, this message translates to:
  /// **'That was a lovely time with you. See you later.'**
  String get mpBye;

  /// No description provided for @mpFriend.
  ///
  /// In en, this message translates to:
  /// **'friend'**
  String get mpFriend;

  /// No description provided for @mpHello.
  ///
  /// In en, this message translates to:
  /// **'Hi!'**
  String get mpHello;

  /// No description provided for @mpTap.
  ///
  /// In en, this message translates to:
  /// **'Tap to speak'**
  String get mpTap;

  /// No description provided for @mpThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking...'**
  String get mpThinking;

  /// No description provided for @mpNextImage.
  ///
  /// In en, this message translates to:
  /// **'Next picture'**
  String get mpNextImage;

  /// No description provided for @mpMicDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is needed for the voice session.'**
  String get mpMicDenied;

  /// No description provided for @mpConnectionClosed.
  ///
  /// In en, this message translates to:
  /// **'The session ended.'**
  String get mpConnectionClosed;

  /// No description provided for @stChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change profile photo'**
  String get stChangePhoto;

  /// No description provided for @stPhotoSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated'**
  String get stPhotoSaved;

  /// No description provided for @stLabelSound.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get stLabelSound;

  /// No description provided for @stLabelSoundValue.
  ///
  /// In en, this message translates to:
  /// **'Tones for assessments and games'**
  String get stLabelSoundValue;

  /// No description provided for @aqFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get aqFilterAll;

  /// No description provided for @aqNeedsReview.
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get aqNeedsReview;

  /// No description provided for @aqRepaired.
  ///
  /// In en, this message translates to:
  /// **'Repaired'**
  String get aqRepaired;

  /// No description provided for @aqKind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get aqKind;

  /// No description provided for @aqAge.
  ///
  /// In en, this message translates to:
  /// **'Age group'**
  String get aqAge;

  /// No description provided for @aqDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get aqDifficulty;

  /// No description provided for @aqPoints.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get aqPoints;

  /// No description provided for @aqExposure.
  ///
  /// In en, this message translates to:
  /// **'Show (s)'**
  String get aqExposure;

  /// No description provided for @aqTimeLimit.
  ///
  /// In en, this message translates to:
  /// **'Time (s)'**
  String get aqTimeLimit;

  /// No description provided for @aqHint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get aqHint;

  /// No description provided for @aqHintAr.
  ///
  /// In en, this message translates to:
  /// **'Hint (AR)'**
  String get aqHintAr;

  /// No description provided for @aqExplanation.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get aqExplanation;

  /// No description provided for @aqExplanationAr.
  ///
  /// In en, this message translates to:
  /// **'Explanation (AR)'**
  String get aqExplanationAr;

  /// No description provided for @aqStory.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get aqStory;

  /// No description provided for @aqStoryAr.
  ///
  /// In en, this message translates to:
  /// **'Story (AR)'**
  String get aqStoryAr;

  /// No description provided for @aqImageUrl.
  ///
  /// In en, this message translates to:
  /// **'Source link (not shown in the app)'**
  String get aqImageUrl;

  /// No description provided for @aqImageId.
  ///
  /// In en, this message translates to:
  /// **'Picture id (sheet key)'**
  String get aqImageId;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @googleNeedsSupabase.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in needs a Supabase project. Run with SUPABASE_URL and SUPABASE_ANON_KEY.'**
  String get googleNeedsSupabase;

  /// No description provided for @qiLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the picture'**
  String get qiLoadFailed;

  /// No description provided for @qiRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get qiRetry;

  /// No description provided for @qiSemantic.
  ///
  /// In en, this message translates to:
  /// **'Question picture'**
  String get qiSemantic;

  /// No description provided for @aqImage.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get aqImage;

  /// No description provided for @aqPickImage.
  ///
  /// In en, this message translates to:
  /// **'Choose picture'**
  String get aqPickImage;

  /// No description provided for @aqReplaceImage.
  ///
  /// In en, this message translates to:
  /// **'Replace picture'**
  String get aqReplaceImage;

  /// No description provided for @aqRemoveImage.
  ///
  /// In en, this message translates to:
  /// **'Remove picture'**
  String get aqRemoveImage;

  /// No description provided for @aqNeedsImage.
  ///
  /// In en, this message translates to:
  /// **'Needs picture'**
  String get aqNeedsImage;

  /// No description provided for @aqNeedsImageFilter.
  ///
  /// In en, this message translates to:
  /// **'Needs picture ({count})'**
  String aqNeedsImageFilter(String count);

  /// No description provided for @aqImageTooBig.
  ///
  /// In en, this message translates to:
  /// **'The picture is over 5 MB.'**
  String get aqImageTooBig;

  /// No description provided for @aqImageBadType.
  ///
  /// In en, this message translates to:
  /// **'Use a JPEG, PNG or WebP picture.'**
  String get aqImageBadType;

  /// No description provided for @aqImageUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not upload the picture. Check you are signed in as an admin.'**
  String get aqImageUploadFailed;

  /// No description provided for @aqImageNeedsBackend.
  ///
  /// In en, this message translates to:
  /// **'Uploading pictures needs a Supabase project.'**
  String get aqImageNeedsBackend;

  /// No description provided for @startAnyway.
  ///
  /// In en, this message translates to:
  /// **'Start Anyway'**
  String get startAnyway;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileCardHint.
  ///
  /// In en, this message translates to:
  /// **'View and edit your profile'**
  String get profileCardHint;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get navProgress;

  /// No description provided for @navSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get navSchedule;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @baContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get baContinue;

  /// No description provided for @baTimeUp.
  ///
  /// In en, this message translates to:
  /// **'Time is up'**
  String get baTimeUp;

  /// No description provided for @baCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get baCorrect;

  /// No description provided for @baWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite. The right answer is highlighted.'**
  String get baWrong;

  /// No description provided for @baMemorize.
  ///
  /// In en, this message translates to:
  /// **'Look carefully. It disappears in {n} seconds.'**
  String baMemorize(String n);

  /// No description provided for @baLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading questions...'**
  String get baLoading;

  /// No description provided for @baUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'No questions yet'**
  String get baUnavailableTitle;

  /// No description provided for @baUnavailableDesc.
  ///
  /// In en, this message translates to:
  /// **'There are not enough questions for this part yet. Check your connection and try again, or come back later.'**
  String get baUnavailableDesc;

  /// No description provided for @baRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get baRetry;

  /// No description provided for @profilePhotoChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get profilePhotoChange;

  /// No description provided for @profilePhotoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get profilePhotoRemove;

  /// No description provided for @profilePhotoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Profile photo removed'**
  String get profilePhotoRemoved;

  /// No description provided for @pgTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Not quite, try again!'**
  String get pgTryAgain;

  /// No description provided for @pgHintDifference.
  ///
  /// In en, this message translates to:
  /// **'Look at the difference between each number.'**
  String get pgHintDifference;

  /// No description provided for @pgHintRelation.
  ///
  /// In en, this message translates to:
  /// **'Look at how each number relates to the previous one.'**
  String get pgHintRelation;

  /// No description provided for @pgHintAdd.
  ///
  /// In en, this message translates to:
  /// **'Each number increases by {n}.'**
  String pgHintAdd(String n);

  /// No description provided for @pgHintMultiply.
  ///
  /// In en, this message translates to:
  /// **'Each number is multiplied by {n}.'**
  String pgHintMultiply(String n);

  /// No description provided for @pgExplainAdd.
  ///
  /// In en, this message translates to:
  /// **'The sequence increases by {n}. {last} + {n} = {answer}.'**
  String pgExplainAdd(String n, String last, String answer);

  /// No description provided for @pgExplainMultiply.
  ///
  /// In en, this message translates to:
  /// **'Each step multiplies by {n}. {last} × {n} = {answer}.'**
  String pgExplainMultiply(String n, String last, String answer);

  /// No description provided for @amHintNamePerson.
  ///
  /// In en, this message translates to:
  /// **'e.g. Sara'**
  String get amHintNamePerson;

  /// No description provided for @amHintNamePlace.
  ///
  /// In en, this message translates to:
  /// **'e.g. Home, The Park'**
  String get amHintNamePlace;

  /// No description provided for @amHintNameEvent.
  ///
  /// In en, this message translates to:
  /// **'e.g. Wedding Anniversary'**
  String get amHintNameEvent;

  /// No description provided for @amHintNameThing.
  ///
  /// In en, this message translates to:
  /// **'e.g. Favorite song, Tea'**
  String get amHintNameThing;

  /// No description provided for @amHintNameDate.
  ///
  /// In en, this message translates to:
  /// **'e.g. Birthday, Wedding Day'**
  String get amHintNameDate;

  /// No description provided for @amHintDescPlace.
  ///
  /// In en, this message translates to:
  /// **'A short description of this place...'**
  String get amHintDescPlace;

  /// No description provided for @amHintDescEvent.
  ///
  /// In en, this message translates to:
  /// **'What happened? Who was there?'**
  String get amHintDescEvent;

  /// No description provided for @amHintDescThing.
  ///
  /// In en, this message translates to:
  /// **'Why is it special?'**
  String get amHintDescThing;

  /// No description provided for @demoModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Demo mode'**
  String get demoModeTitle;

  /// No description provided for @demoModeSub.
  ///
  /// In en, this message translates to:
  /// **'Companion uses the sample memories and photos'**
  String get demoModeSub;

  /// No description provided for @mpPickGame.
  ///
  /// In en, this message translates to:
  /// **'Pick a game you like'**
  String get mpPickGame;

  /// No description provided for @mpEndTitleKid.
  ///
  /// In en, this message translates to:
  /// **'You are a hero!'**
  String get mpEndTitleKid;

  /// No description provided for @mpEndDescKid.
  ///
  /// In en, this message translates to:
  /// **'You played so well today. See you soon!'**
  String get mpEndDescKid;

  /// No description provided for @mpEndDescStars.
  ///
  /// In en, this message translates to:
  /// **'Your memory worked nicely today and you earned {stars} stars. Proud of you. See you next time.'**
  String mpEndDescStars(String stars);

  /// No description provided for @mpGames.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get mpGames;

  /// No description provided for @mpCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get mpCorrect;

  /// No description provided for @mpStars.
  ///
  /// In en, this message translates to:
  /// **'Stars'**
  String get mpStars;

  /// No description provided for @mpLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get mpLevel;

  /// No description provided for @mpViewed.
  ///
  /// In en, this message translates to:
  /// **'Memories seen'**
  String get mpViewed;

  /// No description provided for @ssTitle.
  ///
  /// In en, this message translates to:
  /// **'Sleep & stress check'**
  String get ssTitle;

  /// No description provided for @ssIntro.
  ///
  /// In en, this message translates to:
  /// **'Five quick questions about last night and today.'**
  String get ssIntro;

  /// No description provided for @ssQDuration.
  ///
  /// In en, this message translates to:
  /// **'How long did you sleep?'**
  String get ssQDuration;

  /// No description provided for @ssHoursValue.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours'**
  String ssHoursValue(String hours);

  /// No description provided for @ssQRegularity.
  ///
  /// In en, this message translates to:
  /// **'How regular is your sleep schedule?'**
  String get ssQRegularity;

  /// No description provided for @ssRegRegular.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get ssRegRegular;

  /// No description provided for @ssRegSlight.
  ///
  /// In en, this message translates to:
  /// **'Slightly irregular'**
  String get ssRegSlight;

  /// No description provided for @ssRegIrregular.
  ///
  /// In en, this message translates to:
  /// **'Irregular'**
  String get ssRegIrregular;

  /// No description provided for @ssQCaffeine.
  ///
  /// In en, this message translates to:
  /// **'Did you have caffeine after 4 pm?'**
  String get ssQCaffeine;

  /// No description provided for @ssQStress.
  ///
  /// In en, this message translates to:
  /// **'How stressed do you feel right now?'**
  String get ssQStress;

  /// No description provided for @ssStressValue.
  ///
  /// In en, this message translates to:
  /// **'{n} of 10'**
  String ssStressValue(String n);

  /// No description provided for @ssQTired.
  ///
  /// In en, this message translates to:
  /// **'Did you wake up tired?'**
  String get ssQTired;

  /// No description provided for @ssYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get ssYes;

  /// No description provided for @ssNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get ssNo;

  /// No description provided for @ssSubmit.
  ///
  /// In en, this message translates to:
  /// **'Get my report'**
  String get ssSubmit;

  /// No description provided for @ssFailed.
  ///
  /// In en, this message translates to:
  /// **'The AI service is unreachable right now. Check your connection and try again.'**
  String get ssFailed;

  /// No description provided for @ssOutOf.
  ///
  /// In en, this message translates to:
  /// **'of 100'**
  String get ssOutOf;

  /// No description provided for @ssCatHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy sleep & low stress'**
  String get ssCatHealthy;

  /// No description provided for @ssCatModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate sleep/stress issues'**
  String get ssCatModerate;

  /// No description provided for @ssCatPoor.
  ///
  /// In en, this message translates to:
  /// **'Poor sleep & high stress'**
  String get ssCatPoor;

  /// No description provided for @ssSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get ssSummary;

  /// No description provided for @ssHabits.
  ///
  /// In en, this message translates to:
  /// **'Habits to watch'**
  String get ssHabits;

  /// No description provided for @ssTips.
  ///
  /// In en, this message translates to:
  /// **'Try today'**
  String get ssTips;

  /// No description provided for @ssSupplements.
  ///
  /// In en, this message translates to:
  /// **'Suggested supplements'**
  String get ssSupplements;

  /// No description provided for @ssDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get ssDone;

  /// No description provided for @ssSettingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Sleep & stress'**
  String get ssSettingsLabel;

  /// No description provided for @ssSettingsValue.
  ///
  /// In en, this message translates to:
  /// **'Daily check'**
  String get ssSettingsValue;

  /// No description provided for @ssEnglishNote.
  ///
  /// In en, this message translates to:
  /// **'The AI report text is in English.'**
  String get ssEnglishNote;

  /// No description provided for @aqStudyText.
  ///
  /// In en, this message translates to:
  /// **'Study text (shown while memorising)'**
  String get aqStudyText;

  /// No description provided for @aqStudyTextAr.
  ///
  /// In en, this message translates to:
  /// **'Study text (AR)'**
  String get aqStudyTextAr;

  /// No description provided for @memoryDesc.
  ///
  /// In en, this message translates to:
  /// **'Keep them fresh in your mind today.'**
  String get memoryDesc;

  /// No description provided for @memoryStatsPeople.
  ///
  /// In en, this message translates to:
  /// **'people'**
  String get memoryStatsPeople;

  /// No description provided for @memoryStatsPlaces.
  ///
  /// In en, this message translates to:
  /// **'places'**
  String get memoryStatsPlaces;

  /// No description provided for @memoryStatsEvents.
  ///
  /// In en, this message translates to:
  /// **'events'**
  String get memoryStatsEvents;

  /// No description provided for @memoryMore.
  ///
  /// In en, this message translates to:
  /// **'more'**
  String get memoryMore;

  /// No description provided for @memoryAddBtn.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get memoryAddBtn;

  /// No description provided for @memoryManageBtn.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get memoryManageBtn;

  /// No description provided for @memoryTrainBtn.
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get memoryTrainBtn;

  /// No description provided for @voiceBadge.
  ///
  /// In en, this message translates to:
  /// **'Voice ON'**
  String get voiceBadge;

  /// No description provided for @addMemoryTitle.
  ///
  /// In en, this message translates to:
  /// **'What would you like to add?'**
  String get addMemoryTitle;

  /// No description provided for @addMemorySub.
  ///
  /// In en, this message translates to:
  /// **'Add someone or something you care about.'**
  String get addMemorySub;

  /// No description provided for @addPersonTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a Person'**
  String get addPersonTitle;

  /// No description provided for @addPersonDesc.
  ///
  /// In en, this message translates to:
  /// **'Family, friend, or someone important'**
  String get addPersonDesc;

  /// No description provided for @addPlaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a Place'**
  String get addPlaceTitle;

  /// No description provided for @addPlaceDesc.
  ///
  /// In en, this message translates to:
  /// **'Home, mosque, park, etc.'**
  String get addPlaceDesc;

  /// No description provided for @addEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Add an Event'**
  String get addEventTitle;

  /// No description provided for @addEventDesc.
  ///
  /// In en, this message translates to:
  /// **'Birthday, anniversary, or memory'**
  String get addEventDesc;

  /// No description provided for @memBannerFullTitle.
  ///
  /// In en, this message translates to:
  /// **'Want better results?'**
  String get memBannerFullTitle;

  /// No description provided for @memBannerFullSub.
  ///
  /// In en, this message translates to:
  /// **'Add more info to your memory bank'**
  String get memBannerFullSub;

  /// No description provided for @memBannerTrainTitle.
  ///
  /// In en, this message translates to:
  /// **'Want to train too?'**
  String get memBannerTrainTitle;

  /// No description provided for @memBannerTrainSub.
  ///
  /// In en, this message translates to:
  /// **'Start the assessment to build a training plan'**
  String get memBannerTrainSub;

  /// No description provided for @chartNeedTwoWeeks.
  ///
  /// In en, this message translates to:
  /// **'The trend line appears once two different weeks have sessions.'**
  String get chartNeedTwoWeeks;

  /// No description provided for @personMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get personMe;

  /// No description provided for @homeLabelSelf.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get homeLabelSelf;

  /// No description provided for @homeLabelCaring.
  ///
  /// In en, this message translates to:
  /// **'Caring for'**
  String get homeLabelCaring;

  /// No description provided for @greetLine.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name} 👋'**
  String greetLine(String greeting, String name);

  /// No description provided for @ciTitle.
  ///
  /// In en, this message translates to:
  /// **'How are you doing today?'**
  String get ciTitle;

  /// No description provided for @ciTitleChild.
  ///
  /// In en, this message translates to:
  /// **'How is {name} doing today?'**
  String ciTitleChild(String name);

  /// No description provided for @ciSub.
  ///
  /// In en, this message translates to:
  /// **'A quick check-in helps us understand your performance context.'**
  String get ciSub;

  /// No description provided for @ciSubChild.
  ///
  /// In en, this message translates to:
  /// **'A quick check-in helps us understand {name}\'s context.'**
  String ciSubChild(String name);

  /// No description provided for @ciOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get ciOptional;

  /// No description provided for @ciSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep Quality'**
  String get ciSleep;

  /// No description provided for @ciSleepSub.
  ///
  /// In en, this message translates to:
  /// **'How did you sleep last night?'**
  String get ciSleepSub;

  /// No description provided for @ciSleepChild.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s Sleep Quality'**
  String ciSleepChild(String name);

  /// No description provided for @ciSleepSubChild.
  ///
  /// In en, this message translates to:
  /// **'How did {name} sleep last night?'**
  String ciSleepSubChild(String name);

  /// No description provided for @ciStress.
  ///
  /// In en, this message translates to:
  /// **'Stress Level'**
  String get ciStress;

  /// No description provided for @ciStressSub.
  ///
  /// In en, this message translates to:
  /// **'How stressed do you feel right now?'**
  String get ciStressSub;

  /// No description provided for @ciStressChild.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s Stress Level'**
  String ciStressChild(String name);

  /// No description provided for @ciStressSubChild.
  ///
  /// In en, this message translates to:
  /// **'How stressed is {name} right now?'**
  String ciStressSubChild(String name);

  /// No description provided for @ciEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy Level'**
  String get ciEnergy;

  /// No description provided for @ciEnergySub.
  ///
  /// In en, this message translates to:
  /// **'How energetic do you feel?'**
  String get ciEnergySub;

  /// No description provided for @ciEnergyChild.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s Energy Level'**
  String ciEnergyChild(String name);

  /// No description provided for @ciEnergySubChild.
  ///
  /// In en, this message translates to:
  /// **'How energetic is {name} feeling?'**
  String ciEnergySubChild(String name);

  /// No description provided for @ciSleepLow.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get ciSleepLow;

  /// No description provided for @ciSleepMid.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get ciSleepMid;

  /// No description provided for @ciSleepHigh.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get ciSleepHigh;

  /// No description provided for @ciLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get ciLow;

  /// No description provided for @ciMid.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get ciMid;

  /// No description provided for @ciHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get ciHigh;

  /// No description provided for @ciContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get ciContinue;

  /// No description provided for @ciSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get ciSkip;

  /// No description provided for @levelUpToast.
  ///
  /// In en, this message translates to:
  /// **'Level Up!'**
  String get levelUpToast;

  /// No description provided for @wpSettingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Weekly plan'**
  String get wpSettingsLabel;

  /// No description provided for @wpSettingsValue.
  ///
  /// In en, this message translates to:
  /// **'Training days and time per day'**
  String get wpSettingsValue;

  /// No description provided for @wpFor.
  ///
  /// In en, this message translates to:
  /// **'For {name}'**
  String wpFor(String name);

  /// No description provided for @pgDailyChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Progress'**
  String get pgDailyChartTitle;

  /// No description provided for @plProblemTitle.
  ///
  /// In en, this message translates to:
  /// **'What comes next?'**
  String get plProblemTitle;

  /// No description provided for @plAttemptsLabel.
  ///
  /// In en, this message translates to:
  /// **'Attempts'**
  String get plAttemptsLabel;

  /// No description provided for @plHint1Label.
  ///
  /// In en, this message translates to:
  /// **'Hint 1'**
  String get plHint1Label;

  /// No description provided for @plHint2Label.
  ///
  /// In en, this message translates to:
  /// **'Hint 2'**
  String get plHint2Label;

  /// No description provided for @plExplainLabel.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get plExplainLabel;

  /// No description provided for @plVisualInstr.
  ///
  /// In en, this message translates to:
  /// **'Which option matches the target?'**
  String get plVisualInstr;

  /// No description provided for @plVisualTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get plVisualTarget;

  /// No description provided for @stLabelTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get stLabelTheme;

  /// No description provided for @stThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get stThemeSystem;

  /// No description provided for @stThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get stThemeLight;

  /// No description provided for @stThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get stThemeDark;

  /// No description provided for @authErrInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get authErrInvalidCredentials;

  /// No description provided for @authErrEmailNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email first. Open the link we sent you, then log in.'**
  String get authErrEmailNotConfirmed;

  /// No description provided for @authErrEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'An account already exists for this email. Log in instead.'**
  String get authErrEmailTaken;

  /// No description provided for @authErrWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'That password is too weak. Use at least 6 characters.'**
  String get authErrWeakPassword;

  /// No description provided for @authErrSamePassword.
  ///
  /// In en, this message translates to:
  /// **'That is your current password. Choose a different one.'**
  String get authErrSamePassword;

  /// No description provided for @authErrRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a minute and try again.'**
  String get authErrRateLimited;

  /// No description provided for @authErrNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection to the server. Check your internet and try again.'**
  String get authErrNetwork;

  /// No description provided for @authErrSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session ended. Log in again.'**
  String get authErrSessionExpired;

  /// No description provided for @headingResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Set a new password'**
  String get headingResetPassword;

  /// No description provided for @subResetPassword.
  ///
  /// In en, this message translates to:
  /// **'You are signed in from the reset link. Choose a new password to finish.'**
  String get subResetPassword;

  /// No description provided for @labelNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get labelNewPassword;

  /// No description provided for @labelConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get labelConfirmPassword;

  /// No description provided for @errPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match'**
  String get errPasswordMismatch;

  /// No description provided for @btnSavePassword.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get btnSavePassword;

  /// No description provided for @passwordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated.'**
  String get passwordUpdated;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
