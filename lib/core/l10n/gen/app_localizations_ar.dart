// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'أوميغا';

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
  String get phName => 'لمياء الشيخ';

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
  String get attStartBtn => 'ابدأ';

  @override
  String get attG1Intro => 'اصطاد اليراعات المضيئة، وابعد عن الحمرا!';

  @override
  String get attG1End => 'خلص الوقت!';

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
  String get attG2Intro => 'جمع الهدايا، وابعد عن القنابل!';

  @override
  String get attG2End => 'السير وقف!';

  @override
  String get attG3Intro => 'دوس على لون الكلام، مش الكلمة نفسها!';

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
  String get memStartBtn => 'ابدأ';

  @override
  String get memR1Look => 'بص على الطاولة كويس...';

  @override
  String get memR1Pick => 'اختار الـ6 حاجات اللي كانوا على الطاولة.';

  @override
  String get memR2Look => 'بص على ترتيب الفوانيس...';

  @override
  String get memR2Pick => 'دوس على الفوانيس بنفس الترتيب بالظبط.';

  @override
  String get memR3Look => 'احفظ مكان كل حاجة على الرف...';

  @override
  String get memR3Pick => 'رجّع كل حاجة لمكانها.';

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
  String get probG1Desc => 'حل الـ3 ألغاز عشان تفتح الصندوق!';

  @override
  String get probG1Q1 => 'إيه اللي جاي؟ 1, 3, 5, ؟';

  @override
  String get probG1Q2 => 'إيه الحاجة المختلفة؟';

  @override
  String get probG1Q3 => 'إيه اللي جاي؟ 2, 4, 8, 16, ؟';

  @override
  String get probG1Success => 'نجحت!';

  @override
  String get probG2Desc =>
      'رتب الأرقام من 1 لـ 7. (في مربعين فاضيين لمساعدتك!)';

  @override
  String get probMoves => 'الحركات:';

  @override
  String get probTimeUp => 'خلص الوقت!';

  @override
  String probMovesMsg(String moves, String optimal) {
    return 'حليتها في $moves حركة. كان ممكن تتعمل في $optimal كليك!';
  }

  @override
  String get probG3Desc => 'وصل للرقم الهدف باستخدام العمليات الحسابية.';

  @override
  String get probG3Target => 'الهدف:';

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
  String get visG1Desc => 'لاقي الكروت المتطابقة. كل تطابق بيشيل كارتين!';

  @override
  String get visG2Desc => 'أي لون بيكمل النمط؟';

  @override
  String get visG3Desc => 'أي واحدة هي الانعكاس الصحيح في المرآة؟';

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
  String get reaG1Desc => 'كمّل القياس.';

  @override
  String get reaG1Q => 'السمكة تسبح زي العصفور...';

  @override
  String get reaG1Opt1 => 'يطير';

  @override
  String get reaG1Opt2 => 'يمشي';

  @override
  String get reaG1Opt3 => 'ينام';

  @override
  String get reaG1Opt4 => 'يسبح';

  @override
  String get reaG2Desc => 'لاقي قيمة الرمز الناقص.';

  @override
  String get reaG3Desc => 'بناءً على الأدلة، إيه هو أطول برج؟';

  @override
  String get reaG3Clue1 => '• الأزرق أقصر من الأحمر.';

  @override
  String get reaG3Clue2 => '• الأخضر أطول من الأحمر.';

  @override
  String get reaG3Clue3 => '• الأصفر أقصر من الأزرق.';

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
  String get wsPricePeriod => '/ مدى الحياة';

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
}
