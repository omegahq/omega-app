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
  /// **'lamiaa elsheikh'**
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

  /// No description provided for @attStartBtn.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get attStartBtn;

  /// No description provided for @attG1Intro.
  ///
  /// In en, this message translates to:
  /// **'Catch the glowing fireflies, avoid the red ones!'**
  String get attG1Intro;

  /// No description provided for @attG1End.
  ///
  /// In en, this message translates to:
  /// **'Time\'s up!'**
  String get attG1End;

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

  /// No description provided for @attG2Intro.
  ///
  /// In en, this message translates to:
  /// **'Collect the gifts, avoid the bombs!'**
  String get attG2Intro;

  /// No description provided for @attG2End.
  ///
  /// In en, this message translates to:
  /// **'The belt stopped!'**
  String get attG2End;

  /// No description provided for @attG3Intro.
  ///
  /// In en, this message translates to:
  /// **'Tap the color of the text, not the word!'**
  String get attG3Intro;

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

  /// No description provided for @memStartBtn.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get memStartBtn;

  /// No description provided for @memR1Look.
  ///
  /// In en, this message translates to:
  /// **'Study the table carefully...'**
  String get memR1Look;

  /// No description provided for @memR1Pick.
  ///
  /// In en, this message translates to:
  /// **'Select the 6 items that were on the table.'**
  String get memR1Pick;

  /// No description provided for @memR2Look.
  ///
  /// In en, this message translates to:
  /// **'Watch the sequence of lanterns...'**
  String get memR2Look;

  /// No description provided for @memR2Pick.
  ///
  /// In en, this message translates to:
  /// **'Tap the lanterns in the exact same order.'**
  String get memR2Pick;

  /// No description provided for @memR3Look.
  ///
  /// In en, this message translates to:
  /// **'Memorize where each item sits on the shelf...'**
  String get memR3Look;

  /// No description provided for @memR3Pick.
  ///
  /// In en, this message translates to:
  /// **'Put each item back in its place.'**
  String get memR3Pick;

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

  /// No description provided for @probG1Desc.
  ///
  /// In en, this message translates to:
  /// **'Solve the 3 puzzles to unlock the chest!'**
  String get probG1Desc;

  /// No description provided for @probG1Q1.
  ///
  /// In en, this message translates to:
  /// **'What comes next? 1, 3, 5, ?'**
  String get probG1Q1;

  /// No description provided for @probG1Q2.
  ///
  /// In en, this message translates to:
  /// **'Which is the odd one out?'**
  String get probG1Q2;

  /// No description provided for @probG1Q3.
  ///
  /// In en, this message translates to:
  /// **'What comes next? 2, 4, 8, 16, ?'**
  String get probG1Q3;

  /// No description provided for @probG1Success.
  ///
  /// In en, this message translates to:
  /// **'Success!'**
  String get probG1Success;

  /// No description provided for @probG2Desc.
  ///
  /// In en, this message translates to:
  /// **'Arrange numbers 1 to 7. (2 blanks to help you!)'**
  String get probG2Desc;

  /// No description provided for @probMoves.
  ///
  /// In en, this message translates to:
  /// **'Moves:'**
  String get probMoves;

  /// No description provided for @probTimeUp.
  ///
  /// In en, this message translates to:
  /// **'Time\'s up!'**
  String get probTimeUp;

  /// No description provided for @probMovesMsg.
  ///
  /// In en, this message translates to:
  /// **'You did it in {moves} moves. It could have been done in {optimal} clicks!'**
  String probMovesMsg(String moves, String optimal);

  /// No description provided for @probG3Desc.
  ///
  /// In en, this message translates to:
  /// **'Reach the target number using the operations.'**
  String get probG3Desc;

  /// No description provided for @probG3Target.
  ///
  /// In en, this message translates to:
  /// **'Target:'**
  String get probG3Target;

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

  /// No description provided for @visG1Desc.
  ///
  /// In en, this message translates to:
  /// **'Find the matching pairs. Every match removes 2 cards!'**
  String get visG1Desc;

  /// No description provided for @visG2Desc.
  ///
  /// In en, this message translates to:
  /// **'Which color completes the pattern?'**
  String get visG2Desc;

  /// No description provided for @visG3Desc.
  ///
  /// In en, this message translates to:
  /// **'Which one is the correct mirror image?'**
  String get visG3Desc;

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

  /// No description provided for @reaG1Desc.
  ///
  /// In en, this message translates to:
  /// **'Complete the analogy.'**
  String get reaG1Desc;

  /// No description provided for @reaG1Q.
  ///
  /// In en, this message translates to:
  /// **'Fish is to Swimming as Bird is to...'**
  String get reaG1Q;

  /// No description provided for @reaG1Opt1.
  ///
  /// In en, this message translates to:
  /// **'Fly'**
  String get reaG1Opt1;

  /// No description provided for @reaG1Opt2.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get reaG1Opt2;

  /// No description provided for @reaG1Opt3.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get reaG1Opt3;

  /// No description provided for @reaG1Opt4.
  ///
  /// In en, this message translates to:
  /// **'Swim'**
  String get reaG1Opt4;

  /// No description provided for @reaG2Desc.
  ///
  /// In en, this message translates to:
  /// **'Find the value of the missing symbol.'**
  String get reaG2Desc;

  /// No description provided for @reaG3Desc.
  ///
  /// In en, this message translates to:
  /// **'Based on the clues, which tower is the TALLEST?'**
  String get reaG3Desc;

  /// No description provided for @reaG3Clue1.
  ///
  /// In en, this message translates to:
  /// **'• Blue is shorter than Red.'**
  String get reaG3Clue1;

  /// No description provided for @reaG3Clue2.
  ///
  /// In en, this message translates to:
  /// **'• Green is taller than Red.'**
  String get reaG3Clue2;

  /// No description provided for @reaG3Clue3.
  ///
  /// In en, this message translates to:
  /// **'• Yellow is shorter than Blue.'**
  String get reaG3Clue3;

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
  /// **'/ lifetime'**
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
