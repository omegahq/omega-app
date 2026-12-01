/// Admin question-bank model. The app currently consumes kind
/// 'reasoning-logic' (payload {text, textAR, options[], optionsAR[], answer})
/// in the reasoning game; the table accepts other kinds for future games, and
/// this editor covers the reasoning-logic shape (the only one with a consumer).
library;

class ReasoningQuestion {
  const ReasoningQuestion({
    this.id,
    this.kind = 'reasoning-logic',
    this.active = true,
    this.text = '',
    this.textAr = '',
    this.options = const ['', '', '', ''],
    this.optionsAr = const ['', '', '', ''],
    this.answer = 0,
  });

  final String? id;
  final String kind;
  final bool active;
  final String text, textAr;
  final List<String> options, optionsAr;

  /// Index into options (0-based), as the game expects.
  final int answer;

  Map<String, dynamic> toPayload() => {
        'text': text,
        'textAR': textAr,
        'options': options,
        'optionsAR': optionsAr,
        'answer': answer,
      };

  static ReasoningQuestion fromRow(Map<String, dynamic> row) {
    final p = Map<String, dynamic>.from(row['payload'] as Map? ?? {});
    List<String> list(String key) =>
        ((p[key] as List?) ?? const []).map((e) => '$e').toList();
    final opts = list('options');
    final optsAr = list('optionsAR');
    return ReasoningQuestion(
      id: row['id'] as String?,
      kind: row['kind'] as String? ?? 'reasoning-logic',
      active: row['active'] as bool? ?? true,
      text: p['text'] as String? ?? '',
      textAr: p['textAR'] as String? ?? '',
      options: opts.length == 4 ? opts : [...opts, '', '', '', ''].sublist(0, 4),
      optionsAr:
          optsAr.length == 4 ? optsAr : [...optsAr, '', '', '', ''].sublist(0, 4),
      answer: (p['answer'] as num?)?.toInt() ?? 0,
    );
  }

  /// Same validation the editor applies before saving.
  String? validate() {
    if (text.trim().isEmpty) return 'text';
    if (options.any((o) => o.trim().isEmpty)) return 'options';
    if (answer < 0 || answer > 3) return 'answer';
    return null;
  }
}
