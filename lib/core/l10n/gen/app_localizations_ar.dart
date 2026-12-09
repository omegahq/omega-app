// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'أوميجا';

  @override
  String get back => 'رجوع';

  @override
  String get switchLanguage => 'تبديل اللغة';

  @override
  String get langCurrentLabel => 'ع';

  @override
  String get langOtherLabel => 'EN';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get years => 'سنة';

  @override
  String get min => 'دقيقة';

  @override
  String get genericError => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get stubNotice => 'هذه الشاشة لم تُنقل بعد.';

  @override
  String get headingSignup => 'أنشئ حسابك';

  @override
  String get headingLogin => 'مرحبًا بعودتك';

  @override
  String get subSignup => 'هيا نبدأ رحلتك الذهنية.';

  @override
  String get subLogin => 'أكمل من حيث توقفت.';

  @override
  String get tabSignup => 'حساب جديد';

  @override
  String get tabLogin => 'دخول';

  @override
  String get labelName => 'الاسم بالكامل';

  @override
  String get labelEmail => 'البريد الإلكتروني';

  @override
  String get labelPassword => 'كلمة المرور';

  @override
  String get phName => 'محمد منير';

  @override
  String get phEmail => 'you@example.com';

  @override
  String get forgot => 'نسيت كلمة المرور؟';

  @override
  String get btnSignup => 'إنشاء الحساب';

  @override
  String get btnLogin => 'دخول';

  @override
  String get orText => 'أو تابع باستخدام';

  @override
  String get footerSignup => 'لديك حساب بالفعل؟';

  @override
  String get footerLogin => 'مستخدم جديد؟';

  @override
  String get footerLinkSignup => 'دخول';

  @override
  String get footerLinkLogin => 'إنشاء حساب';

  @override
  String get errName => 'الرجاء إدخال الاسم بالكامل';

  @override
  String get errEmail => 'الرجاء إدخال بريد إلكتروني صحيح';

  @override
  String get errPassword => 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';

  @override
  String get showPass => 'إظهار كلمة المرور';

  @override
  String get hidePass => 'إخفاء كلمة المرور';

  @override
  String get socialStub => 'تسجيل الدخول الاجتماعي غير مفعّل بعد.';

  @override
  String get checkEmailConfirm => 'تحقق من بريدك لتأكيد الحساب ثم سجّل الدخول.';

  @override
  String get resetSent => 'تم إرسال رسالة إعادة تعيين كلمة المرور.';

  @override
  String get enterEmailFirst => 'أدخل بريدك الإلكتروني أولًا.';

  @override
  String stepOf3(int n) {
    return 'الخطوة $n من 3';
  }

  @override
  String get atHeading => 'لمن هذا الحساب؟';

  @override
  String get atSub => 'سنقوم بتخصيص التجربة لتتناسب مع الملف الذهني المناسب.';

  @override
  String get atMyself => 'لنفسي';

  @override
  String get atMyselfDesc => 'سأتدرب بنفسي.';

  @override
  String get atCaregiver => 'شخص أعتني به';

  @override
  String get atCaregiverDesc => 'فرد من العائلة أو شخص عزيز أدعمه.';

  @override
  String get atInfo =>
      'إذا اخترت \"شخص أعتني به\"، سنساعدك على بناء بنك ذكريات شخصي وخطة تدريب ذهني مخصصة له.';

  @override
  String get psHeading => 'هيا نبني ملفك';

  @override
  String get psSub => 'بعض التفاصيل لتشكيل خطة التدريب المخصصة لك.';

  @override
  String get psTitleAge => 'عمرك';

  @override
  String get titleDays => 'أيام التدريب المفضلة';

  @override
  String get titleHours => 'الوقت المتاح يوميًا';

  @override
  String get daySun => 'أحد';

  @override
  String get dayMon => 'اثنين';

  @override
  String get dayTue => 'ثلاثاء';

  @override
  String get dayWed => 'أربعاء';

  @override
  String get dayThu => 'خميس';

  @override
  String get dayFri => 'جمعة';

  @override
  String get daySat => 'سبت';

  @override
  String get hour1 => 'ساعة';

  @override
  String get hours => 'ساعات';

  @override
  String get psInfo =>
      'نستخدم هذه التفاصيل لتخصيص جدول تدريبك وصعوبة التمارين. بياناتك محفوظة بشكل خاص وآمن.';

  @override
  String get errAge => 'العمر يجب أن يكون بين 6 و 120';

  @override
  String get errDays => 'الرجاء اختيار يوم تدريب واحد على الأقل';

  @override
  String get errHours => 'الرجاء اختيار الوقت المتاح';

  @override
  String get caregiverBadge => 'وضع الرعاية';

  @override
  String get cpHeadingFirst => 'أخبرنا عنهم';

  @override
  String get cpSubFirst =>
      'سنقوم بإنشاء تجربة ذهنية مخصصة للشخص الذي تعتني به.';

  @override
  String get cpHeadingAdd => 'أضف شخصًا آخر';

  @override
  String get cpSubAdd =>
      'أضف شخصًا جديدًا لدائرة رعايتك. بياناتهم محفوظة بشكل منفصل وآمن.';

  @override
  String get cpTitleName => 'اسمهم';

  @override
  String get cpTitleRelation => 'علاقتهم بك';

  @override
  String get cpTitleAge => 'عمرهم';

  @override
  String get cpTitleGender => 'الجنس';

  @override
  String get cpTitleGoal => 'ما هو هدفك الأساسي؟';

  @override
  String get cpPhName => 'عمر';

  @override
  String get relParent => 'والد/والدة';

  @override
  String get relGrandparent => 'جد/جدة';

  @override
  String get relChild => 'ابن/ابنة';

  @override
  String get relSibling => 'أخ/أخت';

  @override
  String get relSpouse => 'زوج/زوجة';

  @override
  String get relOther => 'أخرى';

  @override
  String get genderMale => 'ذكر';

  @override
  String get genderFemale => 'أنثى';

  @override
  String get goalFullName => 'التقييم والتدريب';

  @override
  String get goalFullDesc => 'تقييم ذهني + خطة تدريب كاملة';

  @override
  String get goalMemoryName => 'رعاية الذاكرة';

  @override
  String get goalMemoryDesc => 'تدريب الذاكرة الشخصية عبر محادثة ذكية';

  @override
  String get cpContinueFirst => 'متابعة';

  @override
  String get cpContinueAdd => 'إضافة الشخص';

  @override
  String get cpErrName => 'الرجاء إدخال اسمهم';

  @override
  String get cpErrRelation => 'الرجاء اختيار العلاقة';

  @override
  String get cpErrAge => 'العمر يجب أن يكون بين 3 و 120';

  @override
  String get cpErrGoal => 'الرجاء اختيار هدف';

  @override
  String get greetMorning => 'صباح الخير';

  @override
  String get greetAfternoon => 'مساء الخير';

  @override
  String get greetEvening => 'مساء الخير';

  @override
  String get heroTag => 'تمرين اليوم';

  @override
  String get heroTitle => 'التدريب الذهني';

  @override
  String get heroSub => 'جاهز لتدريب عقلك؟';

  @override
  String get heroRestTitle => 'يوم راحة';

  @override
  String get heroRestSub => 'خذ استراحة — تستحقها!';

  @override
  String get heroTotalLabel => 'الإجمالي';

  @override
  String get heroTotalUnit => 'دقيقة';

  @override
  String get startLabel => 'ابدأ التمرين';

  @override
  String get restDayText => 'لا توجد جلسات اليوم. نراك غدًا!';

  @override
  String heroTagChild(String name) {
    return 'تمرين $name';
  }

  @override
  String heroTitleChild(String name) {
    return 'تدريب $name';
  }

  @override
  String get heroSubChild => 'جاهز لتدريب عقله؟';

  @override
  String heroRestSubChild(String name) {
    return 'لا يوجد تدريب مجدول لـ $name اليوم.';
  }

  @override
  String restDayTextChild(String name) {
    return 'لا توجد جلسات لـ $name اليوم.';
  }

  @override
  String get memHeroTag => 'رعاية الذاكرة';

  @override
  String get memHeroTitle => 'محادثة الذاكرة';

  @override
  String get memHeroSub =>
      'أجرِ محادثة دافئة مع الذكاء الاصطناعي عن الأشخاص واللحظات التي تحبها.';

  @override
  String get memStartLabel => 'ابدأ المحادثة';

  @override
  String memHeroTitleChild(String name) {
    return 'محادثة ذاكرة $name';
  }

  @override
  String get memHeroSubChild => 'محادثة ذكية لطيفة عن ذكرياتهم.';

  @override
  String get memStartLabelChild => 'ابدأ المحادثة';

  @override
  String get memRecentTitle => 'الجلسات الأخيرة';

  @override
  String get memNoSessions => 'لا توجد محادثات بعد — ابدأ أول واحدة!';

  @override
  String get memorySectionTitle => 'الذاكرة الشخصية';

  @override
  String get progressSectionTitle => 'تقدم هذا الأسبوع';

  @override
  String get chartSectionTitle => 'الاتجاه الأسبوعي';

  @override
  String get seeAllText => 'عرض الكل';

  @override
  String get memoryEmptyTitle => 'ابنِ بنك الذكريات';

  @override
  String get memoryEmptyText =>
      'أضف أشخاصًا ولحظات مهمة لفتح تدريب الذاكرة المخصص.';

  @override
  String get memoryEmptyBtn => 'أضف أول شخص';

  @override
  String get quickProgress => 'التقدم';

  @override
  String get quickProgressSub => 'تابع التطور';

  @override
  String get quickSchedule => 'الجدول';

  @override
  String get quickScheduleSub => 'شاهد الأسبوع';

  @override
  String get assessHeroTitle => 'ابدأ تقييمك';

  @override
  String assessHeroTitleChild(String name) {
    return 'ابدأ تقييم $name';
  }

  @override
  String get assessHeroDesc =>
      'فحص ذهني سريع (10 دقائق) لفهم نقاط قوتك وبناء خطة تدريب مخصصة لك.';

  @override
  String get assessBtnLabel => 'ابدأ التقييم';

  @override
  String get switcherTitle => 'الأشخاص الذين أعتني بهم';

  @override
  String get switcherSub => 'بدّل بين الأشخاص الذين تدعمهم.';

  @override
  String get addPersonSheetLabel => 'أضف شخصًا آخر';

  @override
  String get personPendingAssess => 'يحتاج تقييم';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get skillMemory => 'الذاكرة';

  @override
  String get skillProblem => 'حل المشكلات';

  @override
  String get skillVisual => 'المهارات البصرية';

  @override
  String get skillAttention => 'الانتباه';

  @override
  String get skillReasoning => 'الاستدلال';

  @override
  String get levelBeginner => 'مبتدئ';

  @override
  String get levelLearning => 'متعلم';

  @override
  String get levelIntermediate => 'متوسط';

  @override
  String get levelAdvanced => 'متقدم';

  @override
  String get levelExpert => 'خبير';

  @override
  String get voiceNotConfigured =>
      'محادثة الصوت تحتاج إعداد Supabase ودالة gemini-token. غير متاحة بعد.';

  @override
  String get voiceTokenOk =>
      'تم استلام رمز الجلسة الصوتية. البث الصوتي المباشر لم يُنفّذ بعد.';

  @override
  String get chartStub => 'يظهر الاتجاه الأسبوعي بعد عدة جلسات.';

  @override
  String get aiHeading => 'هيا نقيّم مهاراتك الذهنية';

  @override
  String get aiSub =>
      'هذا يساعدنا على فهم أدائك الحالي وبناء خطة تدريب مخصصة لك.';

  @override
  String get aiDuration => 'يستغرق حوالي 8–10 دقائق';

  @override
  String get aiSkillsTitle => 'ما سنقوم بتقييمه';

  @override
  String get aiInfo =>
      'هذا ليس اختبارًا — أجب بشكل طبيعي. لا توجد نتائج صحيحة أو خاطئة، فقط صورة لوضعك الحالي.';

  @override
  String get aiStart => 'ابدأ التقييم';

  @override
  String get aiHint => 'يمكنك الإيقاف في أي وقت. يتم حفظ تقدمك تلقائيًا.';

  @override
  String get attStartTitle => 'تحدي الانتباه';

  @override
  String get attStartDesc => 'اختبر تركيزك من خلال ألعاب تفاعلية سريعة.';

  @override
  String get attTransGreat => 'شغل عالي!';

  @override
  String get attTransGreatDesc => 'أداءك كان ممتاز في التحدي ده.';

  @override
  String get attTransEncourage => 'محاولة جيدة!';

  @override
  String get attTransEncourageDesc => 'كل تدريب بيخليك أقوى.';

  @override
  String get attNext => 'التالي';

  @override
  String get attExitMsg => 'هل تريد الخروج؟ ستفقد تقدمك.';

  @override
  String attScore(int n) {
    return 'النتيجة: $n%';
  }

  @override
  String get asmExitMsg => 'هل تريد الخروج؟ ستفقد تقدمك.';

  @override
  String get asmNext => 'التالي';

  @override
  String get asmConfirm => 'تأكيد';

  @override
  String get asmStartChallenge => 'ابدأ التحدي';

  @override
  String get asmExitAction => 'خروج';

  @override
  String get attG3End => 'خلصت آخر لعبة!';

  @override
  String get colRed => 'أحمر';

  @override
  String get colBlue => 'أزرق';

  @override
  String get colGreen => 'أخضر';

  @override
  String get colYellow => 'أصفر';

  @override
  String get memStartTitle => 'تحدي الذاكرة';

  @override
  String get memStartDesc =>
      'اختبر ذاكرتك البصرية من خلال ألعاب تفاعلية سريعة.';

  @override
  String get memTransGreat => 'شغل عالي!';

  @override
  String get memTransGreatDesc => 'أداءك كان ممتاز.';

  @override
  String get memTransEncourage => 'محاولة جيدة!';

  @override
  String get memTransEncourageDesc => 'استمر في التدريب.';

  @override
  String get probStartTitle => 'حل المشكلات';

  @override
  String get probStartDesc => 'اختبر منطقك وتخطيطك من خلال 3 ألعاب.';

  @override
  String get probTransGreat => 'عبقري!';

  @override
  String get probTransGreatDesc => 'حليت الألعاب بامتياز!';

  @override
  String get probTransEncourage => 'محاولة جيدة!';

  @override
  String get probTransEncourageDesc => 'كل لعبة بتخليك أذكى. استمر في التدريب!';

  @override
  String get visStartTitle => 'التحدي البصري';

  @override
  String get visStartDesc => 'اختبر ذاكرتك البصرية وقدرتك على التخيل.';

  @override
  String get visTransGreat => 'عيون حادة!';

  @override
  String get visTransGreatDesc => 'إدراكك البصري ممتاز!';

  @override
  String get visTransEncourage => 'محاولة جيدة!';

  @override
  String get visTransEncourageDesc => 'الألغاز البصرية محتاجة تدريب. يلا نكمل!';

  @override
  String get reaStartTitle => 'تحدي الاستدلال';

  @override
  String get reaStartDesc => 'اختبر منطقك وقدرتك على الاستنتاج.';

  @override
  String get reaFinish => 'إنهاء التقييم';

  @override
  String get reaTransGreat => 'عبقري!';

  @override
  String get reaTransGreatDesc => 'استدلالك ومنطقك ممتازين!';

  @override
  String get reaTransEncourage => 'محاولة جيدة!';

  @override
  String get reaTransEncourageDesc => 'الاستدلال محتاج تدريب. يلا نكمل!';

  @override
  String get cmpTitle => 'اكتمل التقييم!';

  @override
  String get cmpDesc => 'أتممت جميع التحديات الذهنية الخمسة. عمل رائع!';

  @override
  String get cmpAiText => 'الذكاء الاصطناعي يحلل نتائجك';

  @override
  String get cmpSection => 'نتائجك';

  @override
  String get cmpCount => '5 مهارات';

  @override
  String get cmpNext => 'شاهد ملفك الذهني';

  @override
  String get anaTitle => 'نحلل نتائجك';

  @override
  String get anaSubtitle =>
      'الذكاء الاصطناعي يعالج بياناتك الذهنية لبناء ملفك المخصص.';

  @override
  String get anaProgress => 'جاري المعالجة';

  @override
  String get anaStep0 => 'تحليل أنماط الذاكرة';

  @override
  String get anaStep1 => 'تقييم تركيز الانتباه';

  @override
  String get anaStep2 => 'تقييم مهارات حل المشكلات';

  @override
  String get anaStep3 => 'مقارنة التمييز البصري';

  @override
  String get anaStep4 => 'تقييم قدرات الاستدلال';

  @override
  String get profGreet => 'أهلًا بعودتك،';

  @override
  String get profOverall => 'نتيجتك الذهنية';

  @override
  String get profSkills => 'كل المهارات';

  @override
  String get profStrengths => 'نقاط قوتك';

  @override
  String get profNeeds => 'تحتاج مزيدًا من التدريب';

  @override
  String get profNext => 'شاهد خطة التدريب';

  @override
  String get profExcellent => 'ممتاز';

  @override
  String get profGood => 'جيد';

  @override
  String get profNeedsPractice => 'يحتاج تدريب';

  @override
  String get profTopSkill => 'أقوى مهارة';

  @override
  String get profPriorityFocus => 'أولوية التركيز';

  @override
  String get profAiSummary => 'ملخص الذكاء الاصطناعي';

  @override
  String get profAiLocal =>
      'ملاحظات الذكاء الاصطناعي غير متاحة حاليًا. هذه نتائجك فقط.';

  @override
  String get planBadge => 'خطة من الذكاء الاصطناعي';

  @override
  String get planTitle => 'أنشأنا خطة مخصصة لك';

  @override
  String get planDesc =>
      'بناءً على تقييمك، رتبنا المهارات التي تحتاج أكبر قدر من الاهتمام.';

  @override
  String get planSection => 'أولوياتك';

  @override
  String get planNext => 'شاهد الجدول الأسبوعي';

  @override
  String get planPriority => 'أولوية';

  @override
  String get planCurrent => 'الحالي';

  @override
  String get planReasonLow =>
      'هذه المهارة هي أكبر أولوية. التدريب المنتظم سيرفعها.';

  @override
  String get planReasonMid =>
      'هذه المهارة تحتاج تقوية. الجلسات المنتظمة ستساعد.';

  @override
  String get planReasonHigh => 'هذه مهارة قوية — سنحافظ عليها بتدريب خفيف.';

  @override
  String planPerWeek(String n) {
    return '$n / أسبوع';
  }

  @override
  String planMin(String n) {
    return '$n دقيقة';
  }

  @override
  String get wsPremiumBadge => 'ميزة مميزة';

  @override
  String get wsPaywallTitle => 'افتح جدولك الأسبوعي';

  @override
  String get wsPaywallDesc =>
      'احصل على خطة تدريب أسبوعية مخصصة بالكامل، يبنيها الذكاء الاصطناعي حسب حياتك.';

  @override
  String get wsPriceLabel => 'دفعة واحدة';

  @override
  String get wsPricePeriod => '/ شهريًا';

  @override
  String get wsPriceNote => 'يمكنك الإلغاء في أي وقت · بدون رسوم متكررة';

  @override
  String get wsSubscribe => 'اشترك الآن';

  @override
  String get wsSkip => 'تخطي الآن';

  @override
  String get wsFeature1 => 'خطة تدريب مخصصة لمدة 7 أيام';

  @override
  String get wsFeature2 => 'جدولة تتكيف مع روتينك اليومي';

  @override
  String get wsFeature3 => 'أيام راحة محسّنة تلقائيًا';

  @override
  String get wsFeature4 => 'متابعة التقدم خلال كل أسبوع';

  @override
  String get wsUnlockedBadge => 'مميز · مفتوح';

  @override
  String get wsHeaderTitle => 'هذا الأسبوع';

  @override
  String get wsHeaderSub => 'جدولك التدريبي المخصص.';

  @override
  String get wsSection => 'الخطة الأسبوعية';

  @override
  String get wsGoHome => 'الذهاب للرئيسية';

  @override
  String get wsToday => 'اليوم';

  @override
  String get wsRestDay => 'يوم راحة';

  @override
  String get wsSessionsLabel => 'الجلسات';

  @override
  String get wsMinutesLabel => 'الوقت الإجمالي';

  @override
  String get wsPaymentStub => 'شاشة الدفع غير متاحة في هذه النسخة بعد.';

  @override
  String get stSectionAdmin => 'المسؤول';

  @override
  String get stSectionPeople => 'الأشخاص الذين أعتني بهم';

  @override
  String get stSectionApp => 'إعدادات التطبيق';

  @override
  String get stSectionAccount => 'الحساب';

  @override
  String get stLabelName => 'الاسم';

  @override
  String get stLabelAge => 'العمر';

  @override
  String get stNotSet => 'غير محدد';

  @override
  String get stNoPeople => 'لم تتم إضافة أشخاص بعد';

  @override
  String get stNoPeopleHint => 'أضف شخصًا تعتني به للبدء.';

  @override
  String get stAddPersonBtn => 'إضافة شخص آخر';

  @override
  String get stLabelLanguage => 'لغة التطبيق';

  @override
  String get stLabelVoice => 'وضع الصوت';

  @override
  String get stLabelVoiceValue => 'قراءة الذاكرة الشخصية بصوت';

  @override
  String get stLabelFont => 'حجم الخط';

  @override
  String get stLabelFontValue => 'ضبط حجم النص';

  @override
  String get stLabelNotif => 'الإشعارات';

  @override
  String get stLabelNotifValue => 'تذكيرات وتقارير يومية';

  @override
  String get stLabelLogout => 'تسجيل الخروج';

  @override
  String get stLabelLogoutValue => 'تسجيل الخروج من حسابك';

  @override
  String get stLabelDelete => 'حذف الحساب';

  @override
  String get stLabelDeleteValue => 'حذف كل البيانات نهائيًا';

  @override
  String get stEditNameTitle => 'تعديل الاسم';

  @override
  String get stEditNameText => 'أدخل اسمك الجديد.';

  @override
  String get stEditEmailTitle => 'تعديل البريد';

  @override
  String get stEditEmailText => 'أدخل بريدك الإلكتروني الجديد.';

  @override
  String get stEditAgeTitle => 'تعديل العمر';

  @override
  String get stEditAgeText => 'أدخل عمرك (6-120).';

  @override
  String get stSave => 'حفظ';

  @override
  String get stCancel => 'إلغاء';

  @override
  String get stConfirmDeletePersonTitle => 'حذف هذا الشخص؟';

  @override
  String get stConfirmDeletePersonText =>
      'سيتم حذف كل بياناتهم وبنك ذكرياتهم وخطة تدريبهم نهائيًا.';

  @override
  String get stConfirmDeletePersonConfirm => 'حذف';

  @override
  String get stConfirmLogoutTitle => 'تسجيل الخروج؟';

  @override
  String get stConfirmLogoutText => 'يمكنك الدخول مرة أخرى في أي وقت.';

  @override
  String get stConfirmLogoutConfirm => 'خروج';

  @override
  String get stConfirmDeleteAccountTitle => 'حذف الحساب؟';

  @override
  String get stConfirmDeleteAccountText =>
      'سيتم حذف حسابك وكل بياناتك نهائيًا. لا يمكن التراجع.';

  @override
  String get stConfirmDeleteAccountConfirm => 'حذف';

  @override
  String get stSaved => 'تم الحفظ';

  @override
  String get stLanguageChanged => 'تم تغيير اللغة';

  @override
  String get stPersonDeleted => 'تم حذف الشخص';

  @override
  String get stInvalidEmail => 'بريد إلكتروني غير صحيح';

  @override
  String get stInvalidAge => 'العمر يجب أن يكون بين 6 و 120';

  @override
  String cpHeadingEdit(String name) {
    return 'تعديل $name';
  }

  @override
  String get cpSubEdit => 'حدّث بياناتهم للحفاظ على تخصيص تدريبهم.';

  @override
  String get ixSectionTitle => 'كيف تلعب';

  @override
  String get ixTipLabel => 'نصيحة سريعة';

  @override
  String get ixStartLabel => 'ابدأ التمرين';

  @override
  String get ixDuration => 'المدة';

  @override
  String get ixRounds => 'الجولات';

  @override
  String get ixMode => 'الوضع';

  @override
  String get ixDifficulty => 'الصعوبة';

  @override
  String get ixLevel => 'المستوى';

  @override
  String get ixMin => 'دقيقة';

  @override
  String get ixAdaptive => 'تكيفي';

  @override
  String get ixLoadingText => 'اكتمل كل شيء! جاري تحويلك للملخص...';

  @override
  String get ixMemoryBadge => 'مسار الذاكرة';

  @override
  String get ixMemoryTitle => 'ذاكرة التسلسل';

  @override
  String get ixMemorySub => 'تذكر ترتيب العناصر بالشكل الصحيح.';

  @override
  String get ixMemoryRounds => '8 جولات';

  @override
  String get ixMemoryTip => 'خذ وقتك. الدقة أهم من السرعة هنا.';

  @override
  String get ixMemoryStep1Title => 'شاهد التسلسل';

  @override
  String get ixMemoryStep1Hint => 'ستظهر سلسلة من العناصر واحدًا تلو الآخر.';

  @override
  String get ixMemoryStep2Title => 'كرر الترتيب';

  @override
  String get ixMemoryStep2Hint => 'اضغط على العناصر بنفس الترتيب.';

  @override
  String get ixMemoryStep3Title => 'ارتفع مستواك';

  @override
  String get ixMemoryStep3Hint => 'إذا أصبت، يطول التسلسل.';

  @override
  String get ixAttentionBadge => 'مسار الانتباه';

  @override
  String get ixAttentionTitle => 'التركيز واللمس';

  @override
  String get ixAttentionSub => 'اضغط على الأهداف الصحيحة بسرعة.';

  @override
  String get ixAttentionRounds => '8 جولات';

  @override
  String get ixAttentionTip => 'حرّك عينيك باستمرار.';

  @override
  String get ixAttentionStep1Title => 'انظر للشاشة';

  @override
  String get ixAttentionStep1Hint => 'ستظهر أشكال بأماكن وألوان مختلفة.';

  @override
  String get ixAttentionStep2Title => 'اضغط الهدف فقط';

  @override
  String get ixAttentionStep2Hint => 'تجاهل باقي الأشكال.';

  @override
  String get ixAttentionStep3Title => 'ابقَ مركزًا';

  @override
  String get ixAttentionStep3Hint => 'السرعة مهمة، لكن الدقة أهم.';

  @override
  String get ixProblemBadge => 'حل المشكلات';

  @override
  String get ixProblemTitle => 'فكّر جيدًا';

  @override
  String get ixProblemSub => 'حل الألغاز والأنماط.';

  @override
  String get ixProblemRounds => '8 جولات';

  @override
  String get ixProblemTip => 'فكّر قبل أن تضغط.';

  @override
  String get ixProblemStep1Title => 'اقرأ اللغز';

  @override
  String get ixProblemStep1Hint => 'ستظهر أنماط وألغاز منطقية.';

  @override
  String get ixProblemStep2Title => 'جرّب إجابتك';

  @override
  String get ixProblemStep2Hint => 'لو أخطأت، تقدر تجرب تاني.';

  @override
  String get ixProblemStep3Title => 'تعلم من التلميحات';

  @override
  String get ixProblemStep3Hint => 'تلميحان متاحان.';

  @override
  String get ixVisualBadge => 'المسار البصري';

  @override
  String get ixVisualTitle => 'طابق الشكل';

  @override
  String get ixVisualSub => 'حدد الشكل المطابق للهدف.';

  @override
  String get ixVisualRounds => '8 جولات';

  @override
  String get ixVisualTip => 'قارن ذهنيًا.';

  @override
  String get ixVisualStep1Title => 'انظر للهدف';

  @override
  String get ixVisualStep1Hint => 'يظهر شكل في أعلى الشاشة.';

  @override
  String get ixVisualStep2Title => 'ابحث عن المطابق';

  @override
  String get ixVisualStep2Hint => 'اختر الخيار المطابق.';

  @override
  String get ixVisualStep3Title => 'احترس من الحيل';

  @override
  String get ixVisualStep3Hint => 'بعض الخيارات مدوّرة.';

  @override
  String get ixReasoningBadge => 'مسار الاستدلال';

  @override
  String get ixReasoningTitle => 'فكّر واستنتج';

  @override
  String get ixReasoningSub => 'مزيج من التفكير الرقمي واللغوي والمفاهيمي.';

  @override
  String get ixReasoningRounds => '8 جولات';

  @override
  String get ixReasoningTip =>
      'اقرأ بعناية. للأنماط، انظر للفرق بين الأرقام أولًا.';

  @override
  String get ixReasoningStep1Title => 'حل مسائل سريعة';

  @override
  String get ixReasoningStep1Hint => 'سترى حسابات وأنماط ومسائل كلامية.';

  @override
  String get ixReasoningStep2Title => 'اقرأ وتذكر';

  @override
  String get ixReasoningStep2Hint => 'أحيانًا ستقرأ قصة وتجيب أسئلة عنها.';

  @override
  String get ixReasoningStep3Title => 'فكّر بعمق';

  @override
  String get ixReasoningStep3Hint => 'ألغاز منطقية ستختبر استدلالك.';

  @override
  String get plGetReady => 'استعد...';

  @override
  String get plYourTurn => 'دورك!';

  @override
  String get plCorrect => 'صحيح!';

  @override
  String get plWrong => 'خطأ';

  @override
  String get plPickMissing => 'اختر الناقص';

  @override
  String get plSelectedLabel => 'المحدد:';

  @override
  String get plWatch => 'شاهد بعناية...';

  @override
  String get plCountdownLabel => 'استعد للبدء';

  @override
  String get plLevelUpTitle => 'صحيح!';

  @override
  String get plLevelUpSub => 'السؤال التالي قادم...';

  @override
  String get plGameOverTitle => 'مجهود رائع!';

  @override
  String get plGameOverSub => 'أتممت التمرين.';

  @override
  String get plScore => 'النقاط';

  @override
  String get plCorrectCount => 'صحيح';

  @override
  String get plFinishExercise => 'إنهاء التمرين';

  @override
  String get plVsLastTime => 'مقارنة بآخر مرة:';

  @override
  String get plNoRecord => 'أول مرة!';

  @override
  String get plQNumber => 'سؤال';

  @override
  String get plMins => 'دقيقة';

  @override
  String get plRedCircles => 'الدوائر الحمراء';

  @override
  String get plBlueSquares => 'المربعات الزرقاء';

  @override
  String get plGreenTriangles => 'المثلثات الخضراء';

  @override
  String get plYellowCircles => 'الدوائر الصفراء';

  @override
  String get plPurpleSquares => 'المربعات البنفسجية';

  @override
  String get plTypeMath => 'حساب';

  @override
  String get plTypePattern => 'نمط';

  @override
  String get plTypeCompare => 'مقارنة';

  @override
  String get plTypeLogic => 'منطق';

  @override
  String get scHeroTitle => 'اكتملت الجلسة!';

  @override
  String get scHeroDesc => 'أتممت كل تمارينك لهذا اليوم. عمل رائع!';

  @override
  String get scStatScoreLabel => 'النقاط';

  @override
  String get scStatExercisesLabel => 'التمارين';

  @override
  String get scStatAccuracyLabel => 'الدقة';

  @override
  String get scStatTimeLabel => 'الوقت';

  @override
  String get scStatTimeUnit => 'دقيقة';

  @override
  String get scSessionCompareTitle => 'تحسن الجلسة';

  @override
  String get scWeeklyCompareTitle => 'مقارنة بالأسبوع الماضي';

  @override
  String get scOverallCompareTitle => 'التقدم الكلي';

  @override
  String get scExercisesSectionTitle => 'تمارين اليوم';

  @override
  String get scSessBeforeLabel => 'قبل الجلسة';

  @override
  String get scSessAfterLabel => 'بعد الجلسة';

  @override
  String get scWeekLastLabel => 'الأسبوع الماضي';

  @override
  String get scWeekThisLabel => 'هذا الأسبوع';

  @override
  String get scOverallStartLabel => 'البداية';

  @override
  String get scOverallNowLabel => 'الآن';

  @override
  String get scAiLabel => 'رؤية الذكاء الاصطناعي';

  @override
  String get scHomeLabel => 'العودة للرئيسية';

  @override
  String get scMins => 'دقيقة';

  @override
  String get scInsightGreat =>
      'جلسة ممتازة! دقتك كانت قوية في كل التمارين. حافظ على هذا الإيقاع.';

  @override
  String get scInsightGood =>
      'عمل جيد اليوم. تقدمك مطرد — الاستمرارية هي المفتاح.';

  @override
  String get scInsightLow =>
      'كل جلسة مهمة. ركز على الدقة أكثر من السرعة وسترى تحسنًا قريبًا.';

  @override
  String get scInsightImproved => 'تحسن رائع عن جلستك السابقة! واصل.';

  @override
  String get scInsightSame => 'أداء ثابت — هذه علامة جيدة.';

  @override
  String scInsightNeedFocus(String skill) {
    return '$skill يحتاج مزيدًا من التدريب. سنمنحه الأولوية في المرة القادمة.';
  }

  @override
  String get plExitConfirm => 'هل تريد الخروج من التمرين؟ ستفقد تقدمك.';

  @override
  String get pgPageTitle => 'تقدمك';

  @override
  String get pgPageSub => 'تابع كيف تتطور مهاراتك الذهنية مع الوقت.';

  @override
  String get pgTab4w => '4 أسابيع';

  @override
  String get pgTab8w => '8 أسابيع';

  @override
  String get pgTabAll => 'كل الوقت';

  @override
  String get pgStatSessionsLabel => 'الجلسات';

  @override
  String get pgStatTimeLabel => 'الوقت الإجمالي';

  @override
  String get pgStatImproveLabel => 'التحسن';

  @override
  String get pgStatStreakLabel => 'أيام متتالية';

  @override
  String get pgStatTimeUnit => 'دقيقة';

  @override
  String get pgChartSectionTitle => 'التقدم الأسبوعي';

  @override
  String get pgInsightsSectionTitle => 'رؤى';

  @override
  String get pgSkillsSectionTitle => 'تفصيل المهارات';

  @override
  String get pgHistorySectionTitle => 'الجلسات الأخيرة';

  @override
  String get pgReassessTitle => 'وقت إعادة التقييم';

  @override
  String get pgReassessSub => 'هيا نرى كيف تغير أدائك الذهني.';

  @override
  String get pgReassessBtn => 'أعد التقييم';

  @override
  String get pgWeekLabel => 'أسبوع';

  @override
  String get pgFirstLabel => 'البداية';

  @override
  String get pgCurrentLabel => 'الآن';

  @override
  String get pgNoHistory => 'لا توجد جلسات بعد';

  @override
  String get pgToday => 'اليوم';

  @override
  String get pgYesterday => 'أمس';

  @override
  String get pgDaysAgo => 'أيام مضت';

  @override
  String get pgExercises => 'تمرين';

  @override
  String get pgInsStreak => 'أيام متتالية';

  @override
  String get pgInsBest => 'أفضل أسبوع';

  @override
  String get pgInsWeak => 'تحتاج تركيز';

  @override
  String get pgInsImproved => 'الأكثر تحسنًا';

  @override
  String get pdParentBadge => 'لوحة ولي الأمر';

  @override
  String get pdSkillsSectionTitle => 'المهارات الذهنية';

  @override
  String get pdScheduleSectionTitle => 'هذا الأسبوع';

  @override
  String get pdStatCompletedLabel => 'مكتملة';

  @override
  String get pdStatMissedLabel => 'مفقودة';

  @override
  String get pdStatStreakLabel => 'السلسلة';

  @override
  String get pdStatAccuracyLabel => 'الدقة';

  @override
  String get pdStatStreakUnit => 'أيام';

  @override
  String get pdAiLabel => 'رؤية الذكاء الاصطناعي للوالدين';

  @override
  String get pdYears => 'سنة';

  @override
  String get pdLevel => 'المستوى';

  @override
  String get pdToday => 'اليوم';

  @override
  String get pdDone => 'مكتمل';

  @override
  String get pdMissed => 'مفقود';

  @override
  String get pdUpcoming => 'قادم';

  @override
  String get pdRest => 'راحة';

  @override
  String get pdNoChild => 'لا يوجد ملف طفل';

  @override
  String get pdInsightHigh =>
      'طفلك يؤدي بشكل رائع! استمر في دعم الروتين اليومي.';

  @override
  String get pdInsightMid =>
      'طفلك يحرز تقدمًا مطردًا. القليل من التشجيع يساعد كثيرًا.';

  @override
  String get pdInsightLow =>
      'طفلك في البداية. الجلسات القصيرة المنتظمة ستساعد في بناء العادة.';

  @override
  String get pdDay0 => 'أحد';

  @override
  String get pdDay1 => 'اثنين';

  @override
  String get pdDay2 => 'ثلاثاء';

  @override
  String get pdDay3 => 'أربعاء';

  @override
  String get pdDay4 => 'خميس';

  @override
  String get pdDay5 => 'جمعة';

  @override
  String get pdDay6 => 'سبت';

  @override
  String get mbBadgeText => 'بنك الذكريات الشخصي';

  @override
  String get mbHeaderTitle => 'ابنِ بنك ذكرياتهم';

  @override
  String get mbHeaderSub =>
      'أضف أشخاصًا وأماكن ولحظات مهمة. سيستخدم الذكاء الاصطناعي هذه البيانات لإنشاء تمارين ذاكرة مخصصة.';

  @override
  String get mbProgressLabel => 'نسبة الامتلاء';

  @override
  String get mbProgressHint =>
      'أضف عنصرين على الأقل في كل فئة للحصول على أفضل النتائج.';

  @override
  String get mbCatPeople => 'أشخاص مهمون';

  @override
  String get mbCatPlaces => 'أماكن مهمة';

  @override
  String get mbCatEvents => 'مناسبات مهمة';

  @override
  String get mbCatThings => 'أشياء مفضلة';

  @override
  String get mbCatDates => 'تواريخ مهمة';

  @override
  String get mbAddPerson => 'إضافة شخص';

  @override
  String get mbAddPlace => 'إضافة مكان';

  @override
  String get mbAddEvent => 'إضافة مناسبة';

  @override
  String get mbAddThing => 'إضافة مفضل';

  @override
  String get mbAddDate => 'إضافة تاريخ';

  @override
  String get mbEmpty => 'فارغ';

  @override
  String get mbItemsCount => 'عناصر';

  @override
  String get mbItemCount => 'عنصر';

  @override
  String get mbInfoText =>
      'يتم تخزين هذه المعلومات بشكل آمن وتُستخدم فقط لإنشاء تمارين ذاكرة مخصصة.';

  @override
  String get mbContinue => 'متابعة';

  @override
  String get mbSkip => 'تخطي الآن';

  @override
  String get amBadgePerson => 'إضافة شخص';

  @override
  String get amTitlePerson => 'شخص جديد';

  @override
  String get amSubPerson => 'أضف شخصًا مهمًا إلى بنك ذكرياتهم.';

  @override
  String get amBadgePlace => 'إضافة مكان';

  @override
  String get amTitlePlace => 'مكان جديد';

  @override
  String get amSubPlace => 'أضف مكانًا مهمًا يعرفونه ويحبونه.';

  @override
  String get amBadgeEvent => 'إضافة مناسبة';

  @override
  String get amTitleEvent => 'مناسبة جديدة';

  @override
  String get amSubEvent => 'أضف لحظة مهمة في حياتهم.';

  @override
  String get amBadgeThing => 'إضافة مفضل';

  @override
  String get amTitleThing => 'مفضل جديد';

  @override
  String get amSubThing => 'أضف شيئًا يحبونه.';

  @override
  String get amBadgeDate => 'إضافة تاريخ';

  @override
  String get amTitleDate => 'تاريخ جديد';

  @override
  String get amSubDate => 'أضف تاريخًا مهمًا للتذكر.';

  @override
  String get amPhotoText => 'إضافة صورة';

  @override
  String get amPhotoHint => 'اختياري، الصورة تجعله لا يُنسى';

  @override
  String get amLabelName => 'الاسم';

  @override
  String get amLabelRelationship => 'العلاقة بك';

  @override
  String get amLabelDate => 'التاريخ';

  @override
  String get amLabelDescription => 'الوصف';

  @override
  String get amOptional => '(اختياري)';

  @override
  String get amRelParent => 'والد/والدة';

  @override
  String get amRelGrandparent => 'جد/جدة';

  @override
  String get amRelChild => 'ابن/ابنة';

  @override
  String get amRelSibling => 'أخ/أخت';

  @override
  String get amRelSpouse => 'زوج/زوجة';

  @override
  String get amRelFriend => 'صديق';

  @override
  String get amRelOther => 'أخرى';

  @override
  String get amSave => 'حفظ';

  @override
  String get amCancel => 'إلغاء';

  @override
  String get amSaved => 'تم الحفظ بنجاح!';

  @override
  String get amErrName => 'الرجاء إدخال الاسم';

  @override
  String get amErrRelationship => 'الرجاء اختيار العلاقة';

  @override
  String get amPhotoTooLarge => 'الصورة كبيرة. الحد الأقصى 2 ميجا.';

  @override
  String get payHeaderTitle => 'أكمل الدفع';

  @override
  String get payHeaderDesc => 'أنت على بعد خطوة واحدة من فتح جدولك الأسبوعي.';

  @override
  String get paySummaryProductLabel => 'المنتج';

  @override
  String get paySummaryProductValue => 'الجدول الأسبوعي';

  @override
  String get paySummaryTypeLabel => 'النوع';

  @override
  String get paySummaryTypeValue => 'دفعة واحدة';

  @override
  String get paySummaryTotalLabel => 'الإجمالي';

  @override
  String get payMethodsLabel => 'طريقة الدفع';

  @override
  String get payMethodCardName => 'بطاقة ائتمان / خصم';

  @override
  String get payMethodCardDesc => 'فيزا، ماستركارد، إلخ.';

  @override
  String get payMethodAppleName => 'Apple Pay';

  @override
  String get payMethodAppleDesc => 'سريع وآمن';

  @override
  String get payMethodPaypalName => 'PayPal';

  @override
  String get payMethodPaypalDesc => 'استخدم حساب PayPal';

  @override
  String get payLabelCardNumber => 'رقم البطاقة';

  @override
  String get payLabelCardName => 'اسم حامل البطاقة';

  @override
  String get payLabelExpiry => 'تاريخ الانتهاء';

  @override
  String get payLabelCvc => 'CVC';

  @override
  String get paySecurityText => 'معلومات الدفع الخاصة بك مشفرة وآمنة';

  @override
  String get payPayLabel => 'ادفع \$4.99';

  @override
  String get payCancelLabel => 'إلغاء';

  @override
  String get paySkipLabel => 'تخطي الآن';

  @override
  String get paySuccessTitle => 'تم الدفع بنجاح!';

  @override
  String get paySuccessDesc => 'تم فتح جدولك الأسبوعي. جاري تحويلك للرئيسية...';

  @override
  String get aqTitle => 'بنك الأسئلة';

  @override
  String aqSub(int active, int total) {
    return '$active من $total نشط. تستخدم لعبة الاستدلال الأسئلة النشطة وترجع للأسئلة المدمجة عند الحاجة.';
  }

  @override
  String get aqAdd => 'إضافة سؤال';

  @override
  String get aqEdit => 'تعديل';

  @override
  String get aqDelete => 'حذف';

  @override
  String get aqDeleteConfirm => 'حذف هذا السؤال؟ لن يظهر في الألعاب.';

  @override
  String get aqCancel => 'إلغاء';

  @override
  String get aqSave => 'حفظ';

  @override
  String get aqEmpty =>
      'لا توجد أسئلة بعد. أضف أول سؤال، وتستخدم الألعاب الأسئلة المدمجة حتى ذلك الحين.';

  @override
  String get aqActive => 'نشط';

  @override
  String get aqInactive => 'غير نشط';

  @override
  String get aqActivate => 'تنشيط';

  @override
  String get aqDeactivate => 'إيقاف';

  @override
  String get aqNotAdmin =>
      'هذه الشاشة للمسؤولين فقط. اطلب من المسؤول منح حسابك صلاحية المسؤول.';

  @override
  String get aqFieldQuestion => 'السؤال (إنجليزي)';

  @override
  String get aqFieldQuestionAr => 'السؤال (عربي)';

  @override
  String get aqFieldOptions => 'الخيارات (اضغط الدائرة لتحديد الإجابة)';

  @override
  String get aqOption => 'خيار';

  @override
  String get aqAnswerHint => 'الخيار المحدد هو الإجابة الصحيحة.';

  @override
  String get aqErrText => 'أدخل نص السؤال';

  @override
  String get aqErrOptions => 'املأ الخيارات الأربعة';

  @override
  String get aqErrAnswer => 'اختر الإجابة الصحيحة';

  @override
  String get aqUntitled => '(بدون نص)';

  @override
  String get aqSettingsLabel => 'بنك الأسئلة';

  @override
  String get aqSettingsValue => 'للمسؤولين فقط';

  @override
  String get mpConnecting => 'لحظة…';

  @override
  String get mpSpeaking => 'بكلمك دلوقتي';

  @override
  String get mpYourTurn => 'دورك، قول الاسم';

  @override
  String get mpListening => 'سامعك…';

  @override
  String get mpForgot => 'مش فاكر';

  @override
  String get mpPlaceholder => 'اكتب ردك هنا…';

  @override
  String get mpEndTitle => 'برافو عليك!';

  @override
  String get mpEndDesc => 'ذاكرتك اشتغلت حلو النهاردة. أشوفك قريب.';

  @override
  String get mpTime => 'المدة';

  @override
  String get mpRec => 'افتكرت';

  @override
  String get mpHome => 'رجوع للرئيسية';

  @override
  String get mpTypeBelow => 'اكتب ردك تحت';

  @override
  String get mpPTitle => 'غيّر صاحبك';

  @override
  String get mpPSub => 'اختار اللي تحب تكلمه النهاردة';

  @override
  String get mpKid => 'طفل';

  @override
  String get mpAdult => 'بالغ';

  @override
  String get mpGreetM => 'صباح الخير';

  @override
  String get mpGreetE => 'مساء الخير';

  @override
  String get mpEmpty => 'بنك الذكريات لسه فاضي. ضيف أول شخص وأنا معاك.';

  @override
  String get mpListenMsg => 'سامعك...';

  @override
  String get mpWaitMsg => 'مستنيك...';

  @override
  String get mpFreeChat => 'دردشة مفتوحة';

  @override
  String get mpBye => 'كان وقت حلو معاك. نكمل بعدين.';

  @override
  String get mpFriend => 'يا صديقي';

  @override
  String get mpHello => 'أهلاً!';

  @override
  String get mpTap => 'دوس للتحدث';

  @override
  String get mpThinking => 'بيفكر...';

  @override
  String get mpNextImage => 'الصورة التالية';

  @override
  String get mpMicDenied => 'محتاجين إذن المايك لجلسة الصوت.';

  @override
  String get mpConnectionClosed => 'الجلسة خلصت.';

  @override
  String get stChangePhoto => 'تغيير صورة الملف الشخصي';

  @override
  String get stPhotoSaved => 'تم تحديث صورة الملف الشخصي';

  @override
  String get stLabelSound => 'المؤثرات الصوتية';

  @override
  String get stLabelSoundValue => 'أصوات للتقييمات والألعاب';

  @override
  String get aqFilterAll => 'الكل';

  @override
  String get aqNeedsReview => 'يحتاج مراجعة';

  @override
  String get aqRepaired => 'تم إصلاحه';

  @override
  String get aqKind => 'النوع';

  @override
  String get aqAge => 'الفئة العمرية';

  @override
  String get aqDifficulty => 'الصعوبة';

  @override
  String get aqPoints => 'النقاط';

  @override
  String get aqExposure => 'العرض (ث)';

  @override
  String get aqTimeLimit => 'الوقت (ث)';

  @override
  String get aqHint => 'تلميح';

  @override
  String get aqHintAr => 'تلميح (عربي)';

  @override
  String get aqExplanation => 'الشرح';

  @override
  String get aqExplanationAr => 'الشرح (عربي)';

  @override
  String get aqStory => 'القصة';

  @override
  String get aqStoryAr => 'القصة (عربي)';

  @override
  String get aqImageUrl => 'رابط المصدر (لا يظهر في التطبيق)';

  @override
  String get aqImageId => 'معرّف الصورة (مفتاح الجدول)';

  @override
  String get continueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get googleNeedsSupabase =>
      'تسجيل الدخول عبر Google يحتاج مشروع Supabase. شغّل التطبيق مع SUPABASE_URL و SUPABASE_ANON_KEY.';

  @override
  String get qiLoadFailed => 'تعذر تحميل الصورة';

  @override
  String get qiRetry => 'إعادة المحاولة';

  @override
  String get qiSemantic => 'صورة السؤال';

  @override
  String get aqImage => 'الصورة';

  @override
  String get aqPickImage => 'اختيار صورة';

  @override
  String get aqReplaceImage => 'استبدال الصورة';

  @override
  String get aqRemoveImage => 'إزالة الصورة';

  @override
  String get aqNeedsImage => 'يحتاج صورة';

  @override
  String aqNeedsImageFilter(String count) {
    return 'يحتاج صورة ($count)';
  }

  @override
  String get aqImageTooBig => 'حجم الصورة أكبر من 5 ميجابايت.';

  @override
  String get aqImageBadType => 'استخدم صورة بصيغة JPEG أو PNG أو WebP.';

  @override
  String get aqImageUploadFailed => 'تعذر رفع الصورة. تأكد أنك مسجل كمشرف.';

  @override
  String get aqImageNeedsBackend => 'رفع الصور يحتاج مشروع Supabase.';

  @override
  String get startAnyway => 'ابدأ على أي حال';

  @override
  String get profileTitle => 'الملف الشخصي';

  @override
  String get profileCardHint => 'عرض وتعديل ملفك الشخصي';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navProgress => 'التقدم';

  @override
  String get navSchedule => 'الجدول';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get baContinue => 'متابعة';

  @override
  String get baTimeUp => 'انتهى الوقت';

  @override
  String get baCorrect => 'إجابة صحيحة!';

  @override
  String get baWrong => 'ليست صحيحة. الإجابة الصحيحة مظللة.';

  @override
  String baMemorize(String n) {
    return 'ركّز جيدًا. سيختفي بعد $n ثانية.';
  }

  @override
  String get baLoading => 'جارٍ تحميل الأسئلة...';

  @override
  String get baUnavailableTitle => 'لا توجد أسئلة بعد';

  @override
  String get baUnavailableDesc =>
      'لا توجد أسئلة كافية لهذا الجزء بعد. تحقق من الاتصال وحاول مجددًا، أو عد لاحقًا.';

  @override
  String get baRetry => 'حاول مجددًا';

  @override
  String get profilePhotoChange => 'تغيير';

  @override
  String get profilePhotoRemove => 'إزالة';

  @override
  String get profilePhotoRemoved => 'تمت إزالة صورة الملف الشخصي';

  @override
  String get pgTryAgain => 'ليس تمامًا، حاول مرة أخرى!';

  @override
  String get pgHintDifference => 'انظر إلى الفرق بين كل رقم والذي يليه.';

  @override
  String get pgHintRelation => 'انظر كيف يرتبط كل رقم بالرقم الذي قبله.';

  @override
  String pgHintAdd(String n) {
    return 'كل رقم يزيد بمقدار $n.';
  }

  @override
  String pgHintMultiply(String n) {
    return 'كل رقم يُضرب في $n.';
  }

  @override
  String pgExplainAdd(String n, String last, String answer) {
    return 'المتتالية تزيد بمقدار $n. $last + $n = $answer.';
  }

  @override
  String pgExplainMultiply(String n, String last, String answer) {
    return 'كل خطوة تضرب في $n. $last × $n = $answer.';
  }

  @override
  String get amHintNamePerson => 'مثال: سارة';

  @override
  String get amHintNamePlace => 'مثال: المنزل، الحديقة';

  @override
  String get amHintNameEvent => 'مثال: ذكرى الزواج';

  @override
  String get amHintNameThing => 'مثال: أغنية مفضلة، الشاي';

  @override
  String get amHintNameDate => 'مثال: عيد الميلاد، يوم الزفاف';

  @override
  String get amHintDescPlace => 'وصف قصير لهذا المكان...';

  @override
  String get amHintDescEvent => 'ماذا حدث؟ من كان هناك؟';

  @override
  String get amHintDescThing => 'لماذا هو مميز؟';

  @override
  String get demoModeTitle => 'وضع العرض التجريبي';

  @override
  String get demoModeSub => 'المرافق يستخدم الذكريات والصور التجريبية';

  @override
  String get mpPickGame => 'اختار اللعبة اللي تعجبك';

  @override
  String get mpEndTitleKid => 'يا بطل يا شاطر!';

  @override
  String get mpEndDescKid => 'لعبت حلو أوي النهاردة. نتقابل قريب!';

  @override
  String mpEndDescStars(String stars) {
    return 'ذاكرتك اشتغلت حلو النهاردة وجمعت $stars نجوم ⭐ فخور بيك، ونكمل المرة الجاية.';
  }

  @override
  String get mpGames => 'ألعاب';

  @override
  String get mpCorrect => 'إجابات صح';

  @override
  String get mpStars => 'نجوم';

  @override
  String get mpLevel => 'المستوى';

  @override
  String get mpViewed => 'ذكريات اتشافت';

  @override
  String get ssTitle => 'فحص النوم والتوتر';

  @override
  String get ssIntro => 'خمس أسئلة سريعة عن الليلة الماضية واليوم.';

  @override
  String get ssQDuration => 'كم ساعة نمت؟';

  @override
  String ssHoursValue(String hours) {
    return '$hours ساعة';
  }

  @override
  String get ssQRegularity => 'هل مواعيد نومك منتظمة؟';

  @override
  String get ssRegRegular => 'منتظمة';

  @override
  String get ssRegSlight => 'غير منتظمة قليلاً';

  @override
  String get ssRegIrregular => 'غير منتظمة';

  @override
  String get ssQCaffeine => 'هل شربت كافيين بعد الساعة 4 عصراً؟';

  @override
  String get ssQStress => 'ما مستوى توترك الآن؟';

  @override
  String ssStressValue(String n) {
    return '$n من 10';
  }

  @override
  String get ssQTired => 'هل استيقظت متعباً؟';

  @override
  String get ssYes => 'نعم';

  @override
  String get ssNo => 'لا';

  @override
  String get ssSubmit => 'اعرض التقرير';

  @override
  String get ssFailed =>
      'خدمة الذكاء الاصطناعي غير متاحة الآن. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get ssOutOf => 'من 100';

  @override
  String get ssCatHealthy => 'نوم صحي وتوتر منخفض';

  @override
  String get ssCatModerate => 'مشاكل متوسطة في النوم أو التوتر';

  @override
  String get ssCatPoor => 'نوم ضعيف وتوتر مرتفع';

  @override
  String get ssSummary => 'الملخص';

  @override
  String get ssHabits => 'عادات انتبه لها';

  @override
  String get ssTips => 'جرب اليوم';

  @override
  String get ssSupplements => 'مكملات مقترحة';

  @override
  String get ssDone => 'تم';

  @override
  String get ssSettingsLabel => 'النوم والتوتر';

  @override
  String get ssSettingsValue => 'الفحص اليومي';

  @override
  String get ssEnglishNote =>
      'نص التقرير يأتي من خدمة الذكاء الاصطناعي بالإنجليزية.';

  @override
  String get aqStudyText => 'نص الحفظ (يظهر أثناء الحفظ)';

  @override
  String get aqStudyTextAr => 'نص الحفظ (عربي)';

  @override
  String get memoryDesc => 'حافظ عليهم في ذاكرتك اليوم.';

  @override
  String get memoryStatsPeople => 'أشخاص';

  @override
  String get memoryStatsPlaces => 'أماكن';

  @override
  String get memoryStatsEvents => 'أحداث';

  @override
  String get memoryMore => 'المزيد';

  @override
  String get memoryAddBtn => 'إضافة';

  @override
  String get memoryManageBtn => 'إدارة';

  @override
  String get memoryTrainBtn => 'تدريب';

  @override
  String get voiceBadge => 'الصوت مفعّل';

  @override
  String get addMemoryTitle => 'ماذا تريد أن تضيف؟';

  @override
  String get addMemorySub => 'أضف شخصًا أو شيئًا تهتم به.';

  @override
  String get addPersonTitle => 'أضف شخصًا';

  @override
  String get addPersonDesc => 'عائلة، صديق، أو شخص مهم';

  @override
  String get addPlaceTitle => 'أضف مكانًا';

  @override
  String get addPlaceDesc => 'المنزل، المسجد، الحديقة، إلخ.';

  @override
  String get addEventTitle => 'أضف حدثًا';

  @override
  String get addEventDesc => 'عيد ميلاد، ذكرى، أو لحظة';

  @override
  String get memBannerFullTitle => 'عايز تحسّن نتايجك؟';

  @override
  String get memBannerFullSub => 'ضيف معلومات أكتر لبنك الذاكرة';

  @override
  String get memBannerTrainTitle => 'عايز تدرّب كمان؟';

  @override
  String get memBannerTrainSub => 'ابدأ التقييم الأولي وابني خطة تدريب';

  @override
  String get chartNeedTwoWeeks =>
      'يظهر خط التقدم عندما يكون لديك جلسات في أسبوعين مختلفين.';

  @override
  String get personMe => 'أنا';

  @override
  String get homeLabelSelf => 'حسابي';

  @override
  String get homeLabelCaring => 'بتهتم بـ';

  @override
  String greetLine(String greeting, String name) {
    return '$greeting يا $name 👋';
  }

  @override
  String get ciTitle => 'إيه أحوالك النهاردة؟';

  @override
  String ciTitleChild(String name) {
    return 'إيه أحوال $name النهاردة؟';
  }

  @override
  String get ciSub => 'فحص سريع يساعدنا على فهم سياق أدائك.';

  @override
  String ciSubChild(String name) {
    return 'فحص سريع يساعدنا على فهم حالة $name.';
  }

  @override
  String get ciOptional => 'اختياري';

  @override
  String get ciSleep => 'جودة النوم';

  @override
  String get ciSleepSub => 'كيف نمت الليلة الماضية؟';

  @override
  String ciSleepChild(String name) {
    return 'جودة نوم $name';
  }

  @override
  String ciSleepSubChild(String name) {
    return 'كيف نام $name الليلة الماضية؟';
  }

  @override
  String get ciStress => 'مستوى التوتر';

  @override
  String get ciStressSub => 'ما مستوى التوتر لديك الآن؟';

  @override
  String ciStressChild(String name) {
    return 'مستوى توتر $name';
  }

  @override
  String ciStressSubChild(String name) {
    return 'ما مستوى التوتر لدى $name الآن؟';
  }

  @override
  String get ciEnergy => 'مستوى الطاقة';

  @override
  String get ciEnergySub => 'ما مستوى طاقتك الآن؟';

  @override
  String ciEnergyChild(String name) {
    return 'مستوى طاقة $name';
  }

  @override
  String ciEnergySubChild(String name) {
    return 'ما مستوى طاقة $name الآن؟';
  }

  @override
  String get ciSleepLow => 'ضعيف';

  @override
  String get ciSleepMid => 'متوسط';

  @override
  String get ciSleepHigh => 'جيد';

  @override
  String get ciLow => 'منخفض';

  @override
  String get ciMid => 'متوسط';

  @override
  String get ciHigh => 'مرتفع';

  @override
  String get ciContinue => 'متابعة';

  @override
  String get ciSkip => 'تخطي الآن';

  @override
  String get levelUpToast => 'ترقية مستوى!';

  @override
  String get wpSettingsLabel => 'الخطة الأسبوعية';

  @override
  String get wpSettingsValue => 'أيام التدريب والوقت اليومي';

  @override
  String wpFor(String name) {
    return 'لـ $name';
  }

  @override
  String get pgDailyChartTitle => 'التقدم اليومي';

  @override
  String get plProblemTitle => 'ما العدد التالي؟';

  @override
  String get plAttemptsLabel => 'المحاولات';

  @override
  String get plHint1Label => 'تلميح ١';

  @override
  String get plHint2Label => 'تلميح ٢';

  @override
  String get plExplainLabel => 'الشرح';

  @override
  String get plVisualInstr => 'أي خيار يطابق الهدف؟';

  @override
  String get plVisualTarget => 'الهدف';

  @override
  String get stLabelTheme => 'المظهر';

  @override
  String get stThemeSystem => 'تلقائي';

  @override
  String get stThemeLight => 'فاتح';

  @override
  String get stThemeDark => 'داكن';

  @override
  String get authErrInvalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get authErrEmailNotConfirmed =>
      'أكّد بريدك أولًا. افتح الرابط الذي أرسلناه ثم سجّل الدخول.';

  @override
  String get authErrEmailTaken =>
      'يوجد حساب بهذا البريد بالفعل. سجّل الدخول بدلًا من ذلك.';

  @override
  String get authErrWeakPassword =>
      'كلمة المرور ضعيفة. استخدم ٦ أحرف على الأقل.';

  @override
  String get authErrSamePassword =>
      'هذه كلمة المرور الحالية. اختر كلمة مختلفة.';

  @override
  String get authErrRateLimited =>
      'محاولات كثيرة. انتظر دقيقة ثم حاول مرة أخرى.';

  @override
  String get authErrNetwork =>
      'لا يوجد اتصال بالخادم. تحقق من الإنترنت وحاول مرة أخرى.';

  @override
  String get authErrSessionExpired => 'انتهت الجلسة. سجّل الدخول من جديد.';

  @override
  String get headingResetPassword => 'عيّن كلمة مرور جديدة';

  @override
  String get subResetPassword =>
      'أنت مسجّل الدخول من رابط الاستعادة. اختر كلمة مرور جديدة لإكمال العملية.';

  @override
  String get labelNewPassword => 'كلمة المرور الجديدة';

  @override
  String get labelConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get errPasswordMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get btnSavePassword => 'حفظ كلمة المرور';

  @override
  String get passwordUpdated => 'تم تحديث كلمة المرور.';
}
