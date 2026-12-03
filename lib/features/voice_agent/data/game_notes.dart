import '../domain/session_games.dart';

/// Notes the app sends to the companion during a game, copied from
/// personal-memory-play.html (`launchGame`). They are Egyptian Arabic and
/// bracketed, so the companion treats them as app notes and does not read
/// them aloud. The app judges the taps; the companion only reacts.
class GameNotes {
  GameNotes(this.persona);
  final Persona persona;

  bool get _adult => persona == Persona.adult;
  String get _who => _adult ? 'اليوزر' : 'الطفل';

  static const _noTag = 'متستخدمش أي تاج. متقرأش الأقواس.]';
  static const _judge =
      ' التطبيق هو اللي بيصحّح الدوس على الشاشة، فمتقولش "صح" أو "غلط" من عندك أبدًا. '
      'لو جاوب بصوته قارن بالإجابة السرية بس: لو طابقت قوله إن الأفضل يدوس على الشاشة، '
      'ولو متطابقتش قوله "قربت" وشجعه يدوس. متستخدمش أي تاج. ';

  String _secret(Game g) =>
      g.answerText.isEmpty ? '' : ' الإجابة الصحيحة (سر، متقوليهاش): ${g.answerText}.';

  /// Sent when a game that is not vanish appears.
  String launch(Game g) =>
      '[ظهرت على الشاشة لعبة: ${g.question} ${g.show}.${_secret(g)} '
      'قول جملة قصيرة جدًا تدعوه يجاوب بالدوس على الشاشة. متقولش الإجابة.$_judge'
      'متقرأش الأقواس.]';

  /// Vanish: while the items are on screen.
  String vanishPreview(Game g) =>
      '[لعبة الذاكرة: الحاجات ظاهرة ${(g.hold / 1000).round()} ثواني. '
      'قول "بص كويس وافتكر!" بس. $_noTag';

  /// Vanish: after the item disappeared.
  String vanishAsk(Game g) =>
      '[الحاجة اختفت من الشاشة. اسأله بجملة قصيرة: إيه اللي اختفى؟${_secret(g)}$_judge'
      'متقرأش الأقواس.]';

  String correct({required bool first, required bool levelUp}) {
    final f = first ? ' من أول مرة' : '';
    final u = levelUp ? ' ووصل لمستوى أصعب' : '';
    return _adult
        ? '[$_who حل اللعبة صح$f$u. علّق بجملة دافية ومتحمسة قصيرة، وبعدين اسأله سؤال فضولي '
            'بسيط عن حياته أو عن حاجة فاكرها، وقوله لو عايز لعبة تانية يختار من تحت. $_noTag'
        : '[$_who حل اللعبة صح$f$u. احتفل معاه بجملة قصيرة جدًا، وبعدين اسأله: '
            'تحب لعبة تانية؟ اختار من تحت. $_noTag';
  }

  String failed(Game g) => _adult
      ? '[$_who مقدرش يحلها المرة دي ومفيش مشكلة خالص. طمّنه بلطف جدًا وقوله الإجابة '
          '(${g.answerText})، وبعدين اسأله سؤال فضولي بسيط واقترح يجرب لعبة تانية من تحت. $_noTag'
      : '[$_who مقدرش يحلها المرة دي ومفيش مشكلة خالص. طمّنه بلطف جدًا وقوله الإجابة '
          '(${g.answerText})، وبعدين اسأله: تحب نجرب لعبة تانية؟ اختار من تحت. $_noTag';

  /// First wrong tap.
  String wrongTap() => _adult
      ? '[اليوزر اختار غلط. شجعه بجملة قصيرة ودافية وادّيله تلميح بسيط من غير ما تقول '
          'الإجابة. $_noTag'
      : '[الطفل اختار غلط. قوله "قربت جدًا! جرب تاني، أنت تقدر!" وادّيله تلميح بسيط من '
          'غير ما تقول الإجابة. $_noTag';
}
