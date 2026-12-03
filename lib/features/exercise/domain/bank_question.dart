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
    this.studyText = '',
    this.studyTextAr = '',
    this.ageGroup = '',
    this.difficulty = '',
    this.points,
    this.exposureSeconds,
    this.timeLimitSeconds,
    this.imageId = '',
    this.imageUrl = '',
    this.imagePath = '',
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

  /// Text shown only while the study content is up (instead of the question
  /// text, which is shown after it hides). Optional.
  final String studyText, studyTextAr;
  final String ageGroup, difficulty;
  final int? points, exposureSeconds, timeLimitSeconds;
  /// imageId is the sheet's key for the picture, imageUrl the original share
  /// link (not shown in the app), imagePath the object name in the
  /// question-images bucket. Only imagePath is rendered.
  final String imageId, imageUrl, imagePath;
  final String? bankId;

  /// The importer rebuilt this row's options from swapped sheet columns.
  final bool repaired;

  /// The sheet did not say which option is correct; an admin must pick one.
  final bool needsReview;

  /// Payload keys this model does not own, preserved on save.
  final Map<String, dynamic> extra;

  static const _owned = {
    'text', 'textAR', 'options', 'optionsAR', 'answer', 'hint', 'hintAR',
    'explanation', 'explanationAR', 'story', 'storyAR', 'studyText',
    'studyTextAR', 'ageGroup',
    'difficulty', 'points', 'exposureSeconds', 'timeLimitSeconds', 'imageId',
    'imageUrl', 'imagePath', 'bankId', 'repaired', 'needsReview',
  };

  /// The question is built around a picture that is not uploaded yet.
  bool get needsImage => imageId.isNotEmpty && imagePath.isEmpty;

  BankQuestion copyWith({bool? active, int? answer, String? imagePath}) => BankQuestion(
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
        studyText: studyText,
        studyTextAr: studyTextAr,
        ageGroup: ageGroup,
        difficulty: difficulty,
        points: points,
        exposureSeconds: exposureSeconds,
        timeLimitSeconds: timeLimitSeconds,
        imageId: imageId,
        imageUrl: imageUrl,
        imagePath: imagePath ?? this.imagePath,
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
        if (studyText.isNotEmpty) 'studyText': studyText,
        if (studyTextAr.isNotEmpty) 'studyTextAR': studyTextAr,
        'ageGroup': ageGroup,
        'difficulty': difficulty,
        'points': points,
        'exposureSeconds': exposureSeconds,
        'timeLimitSeconds': timeLimitSeconds,
        'imageId': imageId.isEmpty ? null : imageId,
        'imageUrl': imageUrl.isEmpty ? null : imageUrl,
        'imagePath': imagePath.isEmpty ? null : imagePath,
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
      studyText: s('studyText'),
      studyTextAr: s('studyTextAR'),
      ageGroup: s('ageGroup'),
      difficulty: s('difficulty'),
      points: n('points'),
      exposureSeconds: n('exposureSeconds'),
      timeLimitSeconds: n('timeLimitSeconds'),
      imageId: s('imageId'),
      imageUrl: s('imageUrl'),
      imagePath: s('imagePath'),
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

/// Whether a stored payload can be shown to players: a question that is built
/// around a picture (it has an imageId) is only served once the picture is
/// uploaded (it has an imagePath), and a flagged row is never served.
bool bankPayloadServable(Map<String, dynamic> p) {
  if (p['needsReview'] == true) return false;
  final id = p['imageId'];
  final path = p['imagePath'];
  final needs = id is String && id.isNotEmpty;
  final has = path is String && path.isNotEmpty;
  return !needs || has;
}

/// The file extension for the image bytes, from the file signature, or null
/// when they are not JPEG, PNG or WebP (the formats the bucket accepts).
String? sniffImageExt(List<int> b) {
  bool at(int i, List<int> sig) {
    if (b.length < i + sig.length) return false;
    for (var k = 0; k < sig.length; k++) {
      if (b[i + k] != sig[k]) return false;
    }
    return true;
  }

  if (at(0, const [0xFF, 0xD8, 0xFF])) return 'jpg';
  if (at(0, const [0x89, 0x50, 0x4E, 0x47])) return 'png';
  if (at(0, const [0x52, 0x49, 0x46, 0x46]) &&
      at(8, const [0x57, 0x45, 0x42, 0x50])) {
    return 'webp';
  }
  return null;
}

/// Bucket limit, mirrored here so the editor can say so before uploading.
const bankImageMaxBytes = 5 * 1024 * 1024;

