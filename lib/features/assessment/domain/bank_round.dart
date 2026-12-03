/// Pure rules for turning question-bank rows into one assessment round.
library;

import 'dart:math';

import '../../exercise/domain/bank_question.dart';

/// Questions asked per skill when the bank drives the assessment.
const bankRoundSize = 6;

/// A skill needs at least this many eligible rows to run from the bank.
/// Below it the assessment falls back to the built-in content.
const bankRoundMin = 3;

/// One assessment skill and the bank kind that feeds it.
class BankSkill {
  const BankSkill(this.skill, this.kind, this.next);
  final String skill;
  final String kind;

  /// Route opened after the result card.
  final String next;
}

const bankSkills = <String, BankSkill>{
  'memory': BankSkill('memory', 'assessment-memory', '/assessment/attention'),
  'attention':
      BankSkill('attention', 'assessment-attention', '/assessment/problem'),
  'problem': BankSkill('problem', 'assessment-problem', '/assessment/visual'),
  'visual': BankSkill('visual', 'assessment-visual', '/assessment/reasoning'),
  'reasoning':
      BankSkill('reasoning', 'assessment-reasoning', '/assessment-complete'),
};

/// The bank's age group for an age in years: child up to 12 (the same cut the
/// result avatars use), teen 13 to 17, adult 18 and over. Null when the age
/// is unknown, which means "do not filter".
String? ageGroupFor(int? age) {
  if (age == null || age <= 0) return null;
  if (age <= 12) return 'child';
  if (age <= 17) return 'teen';
  return 'adult';
}

/// Rows that can be asked: valid, servable (picture uploaded when needed) and
/// in the person's age group. Rows with no age group suit everyone.
List<BankQuestion> eligibleRows(List<BankQuestion> rows, String? ageGroup) {
  return [
    for (final q in rows)
      if (!q.needsReview &&
          q.validate() == null &&
          bankPayloadServable(q.toPayload()) &&
          (ageGroup == null || q.ageGroup.isEmpty || q.ageGroup == ageGroup))
        q,
  ];
}

/// Picks up to [count] questions, spread over easy, medium and hard
/// (round-robin over shuffled buckets) so a round is not all one level.
/// Authored option order is kept: the answer index refers to it.
List<BankQuestion> pickRound(List<BankQuestion> eligible,
    {int count = bankRoundSize, Random? rng}) {
  final r = rng ?? Random();
  final buckets = <String, List<BankQuestion>>{
    for (final d in [...bankDifficulties, '']) d: <BankQuestion>[],
  };
  for (final q in eligible) {
    (buckets[bankDifficulties.contains(q.difficulty) ? q.difficulty : '']!)
        .add(q);
  }
  for (final b in buckets.values) {
    b.shuffle(r);
  }
  final order = [...bankDifficulties, ''];
  final out = <BankQuestion>[];
  var i = 0;
  while (out.length < count && buckets.values.any((b) => b.isNotEmpty)) {
    final b = buckets[order[i % order.length]]!;
    if (b.isNotEmpty) out.add(b.removeLast());
    i++;
  }
  return out;
}

/// Study content is what a memory question shows first and then hides:
/// the picture, the story and the study text.
bool hasStudyContent(BankQuestion q) =>
    q.imagePath.isNotEmpty ||
    q.story.trim().isNotEmpty ||
    q.studyText.trim().isNotEmpty;

/// Seconds the study content stays up, or 0 when the question is asked
/// straight away.
int studySeconds(BankQuestion q) {
  final s = q.exposureSeconds ?? 0;
  return s > 0 && hasStudyContent(q) ? s : 0;
}
