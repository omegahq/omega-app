/// Admin question-bank model: one row of the `questions` table, any kind.
///
/// The payload shape is the same for every kind (see the seed migration
/// 20261201000006): the five keys the reasoning game reads (text, textAR,
/// options, optionsAR, answer) plus bank metadata. Keys this model does not
/// know are kept in [extra] and written back on save, so editing a row never
/// drops data a newer seed added.
library;

/// Kinds the editor offers. 'reasoning-logic' is the admin-authored kind the
/// reasoning game has always read; the assessment-* kinds come from the bank.
const bankKinds = <String>[
  'reasoning-logic',
  'assessment-attention',
  'assessment-memory',
  'assessment-problem',
  'assessment-visual',
  'assessment-reasoning',
];

const bankAgeGroups = <String>['child', 'teen', 'adult'];
const bankDifficulties = <String>['easy', 'medium', 'hard'];

class BankQuestion {
  const BankQuestion({
    this.id,
    this.kind = 'reasoning-logic',
    this.active = true,
    this.text = '',
    this.textAr = '',
    this.options = const ['', '', '', ''],
    this.optionsAr = const ['', '', '', ''],
    this.answer = 0,
    this.hint = '',
    this.hintAr = '',
    this.explanation = '',
    this.explanationAr = '',
    this.story = '',
    this.storyAr = '',
    this.ageGroup = '',
    this.difficulty = '',
    this.points,
    this.exposureSeconds,
    this.timeLimitSeconds,
    this.imageId = '',
    this.imageUrl = '',
    this.bankId,
    this.repaired = false,
    this.needsReview = false,
    this.extra = const {},
  });

  final String? id;
  final String kind;
  final bool active;
  final String text, textAr;
  final List<String> options, optionsAr;

  /// Index into options (0-based), as the game expects.
  final int answer;
  final String hint, hintAr, explanation, explanationAr, story, storyAr;
  final String ageGroup, difficulty;
  final int? points, exposureSeconds, timeLimitSeconds;
  final String imageId, imageUrl;
  final String? bankId;

  /// The importer rebuilt this row's options from swapped sheet columns.
  final bool repaired;

  /// The sheet did not say which option is correct; an admin must pick one.
  final bool needsReview;

  /// Payload keys this model does not own, preserved on save.
  final Map<String, dynamic> extra;

  static const _owned = {
    'text', 'textAR', 'options', 'optionsAR', 'answer', 'hint', 'hintAR',
    'explanation', 'explanationAR', 'story', 'storyAR', 'ageGroup',
    'difficulty', 'points', 'exposureSeconds', 'timeLimitSeconds', 'imageId',
    'imageUrl', 'bankId', 'repaired', 'needsReview',
  };

  BankQuestion copyWith({bool? active, int? answer}) => BankQuestion(
        id: id,
        kind: kind,
        active: active ?? this.active,
        text: text,
        textAr: textAr,
        options: options,
        optionsAr: optionsAr,
        answer: answer ?? this.answer,
        hint: hint,
        hintAr: hintAr,
        explanation: explanation,
        explanationAr: explanationAr,
        story: story,
        storyAr: storyAr,
        ageGroup: ageGroup,
        difficulty: difficulty,
        points: points,
        exposureSeconds: exposureSeconds,
        timeLimitSeconds: timeLimitSeconds,
        imageId: imageId,
        imageUrl: imageUrl,
        bankId: bankId,
        repaired: repaired,
        needsReview: needsReview,
        extra: extra,
      );

  Map<String, dynamic> toPayload() => {
        ...extra,
        'text': text,
        'textAR': textAr,
        'options': options,
        'optionsAR': optionsAr,
        'answer': answer,
        'hint': hint,
        'hintAR': hintAr,
        'explanation': explanation,
        'explanationAR': explanationAr,
        'story': story,
        'storyAR': storyAr,
        'ageGroup': ageGroup,
        'difficulty': difficulty,
        'points': points,
        'exposureSeconds': exposureSeconds,
        'timeLimitSeconds': timeLimitSeconds,
        'imageId': imageId.isEmpty ? null : imageId,
        'imageUrl': imageUrl.isEmpty ? null : imageUrl,
        if (bankId != null) 'bankId': bankId,
        if (repaired) 'repaired': true,
        // Saving a validated row resolves the review flag.
        if (needsReview && validate() != null) 'needsReview': true,
      };

  static BankQuestion fromRow(Map<String, dynamic> row) {
    final p = Map<String, dynamic>.from(row['payload'] as Map? ?? {});
    List<String> list(String key) =>
        ((p[key] as List?) ?? const []).map((e) => '$e').toList();
    List<String> four(List<String> l) =>
        l.length == 4 ? l : [...l, '', '', '', ''].sublist(0, 4);
    String s(String key) => (p[key] as String?) ?? '';
    int? n(String key) => (p[key] as num?)?.toInt();
    return BankQuestion(
      id: row['id'] as String?,
      kind: row['kind'] as String? ?? 'reasoning-logic',
      active: row['active'] as bool? ?? true,
      text: s('text'),
      textAr: s('textAR'),
      options: four(list('options')),
      optionsAr: four(list('optionsAR')),
      answer: n('answer') ?? 0,
      hint: s('hint'),
      hintAr: s('hintAR'),
      explanation: s('explanation'),
      explanationAr: s('explanationAR'),
      story: s('story'),
      storyAr: s('storyAR'),
      ageGroup: s('ageGroup'),
      difficulty: s('difficulty'),
      points: n('points'),
      exposureSeconds: n('exposureSeconds'),
      timeLimitSeconds: n('timeLimitSeconds'),
      imageId: s('imageId'),
      imageUrl: s('imageUrl'),
      bankId: p['bankId'] as String?,
      repaired: p['repaired'] == true,
      needsReview: p['needsReview'] == true,
      extra: {
        for (final e in p.entries)
          if (!_owned.contains(e.key)) e.key: e.value,
      },
    );
  }

  /// Same validation the editor applies before saving. Arabic text and
  /// options are optional (the games fall back to English); English is not.
  String? validate() {
    if (text.trim().isEmpty) return 'text';
    if (options.any((o) => o.trim().isEmpty)) return 'options';
    if (answer < 0 || answer > 3) return 'answer';
    return null;
  }
}
