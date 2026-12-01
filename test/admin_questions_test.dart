import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/features/exercise/data/questions_repository.dart';
import 'package:omega_app/features/exercise/domain/bank_question.dart';

void main() {
  test('row roundtrips through the payload shape the game reads', () {
    const q = BankQuestion(
      id: 'q1',
      text: 'Which shape comes next?',
      textAr: 'أي شكل يأتي بعد ذلك؟',
      options: ['Circle', 'Square', 'Triangle', 'Star'],
      optionsAr: ['دائرة', 'مربع', 'مثلث', 'نجمة'],
      answer: 2,
    );
    final back = BankQuestion.fromRow({
      'id': 'q1',
      'kind': 'reasoning-logic',
      'active': true,
      'payload': q.toPayload(),
    });
    expect(back.text, q.text);
    expect(back.options, q.options);
    expect(back.optionsAr, q.optionsAr);
    expect(back.answer, 2);
    expect(back.active, isTrue);
  });

  test('short option lists are padded to four, missing keys default', () {
    final q = BankQuestion.fromRow({
      'id': 'q2',
      'payload': {'text': 't', 'options': ['a', 'b']},
    });
    expect(q.options.length, 4);
    expect(q.options[0], 'a');
    expect(q.options[2], '');
    expect(q.answer, 0);
    expect(q.active, isTrue);
  });

  test('validation catches empty text, empty options and bad answer', () {
    expect(const BankQuestion().validate(), 'text');
    expect(
        const BankQuestion(
                text: 't', options: ['a', '', 'c', 'd'])
            .validate(),
        'options');
    expect(
        const BankQuestion(
                text: 't', options: ['a', 'b', 'c', 'd'], answer: 7)
            .validate(),
        'answer');
    expect(
        const BankQuestion(text: 't', options: ['a', 'b', 'c', 'd'])
            .validate(),
        isNull);
  });

  test('admin methods no-op without a Supabase client', () async {
    final repo = QuestionsRepository(null);
    expect(await repo.listAll(), isEmpty);
    await repo.insert(kind: 'reasoning-logic', payload: const {});
    await repo.updateRow('x', active: false);
    await repo.deleteRow('x');
    expect(await repo.active('reasoning-logic'), isEmpty);
  });

  test('bank metadata roundtrips and unknown keys survive an edit', () {
    final row = {
      'id': 'q9',
      'kind': 'assessment-memory',
      'active': false,
      'payload': {
        'text': 'Which was shown?',
        'options': ['A', 'B', 'C', 'D'],
        'answer': 3,
        'hint': 'h',
        'story': 's',
        'ageGroup': 'child',
        'difficulty': 'hard',
        'points': 5,
        'exposureSeconds': 4,
        'timeLimitSeconds': 20,
        'bankId': '017',
        'repaired': true,
        'futureKey': {'x': 1},
      },
    };
    final q = BankQuestion.fromRow(row);
    expect(q.kind, 'assessment-memory');
    expect(q.active, isFalse);
    expect(q.points, 5);
    expect(q.repaired, isTrue);
    final out = q.toPayload();
    expect(out['futureKey'], {'x': 1});
    expect(out['bankId'], '017');
    expect(out['exposureSeconds'], 4);
    expect(out['repaired'], true);
    expect(out['imageUrl'], isNull);
  });

  test('needsReview stays until the row validates, then clears', () {
    final flagged = BankQuestion.fromRow({
      'payload': {
        'text': 't',
        'options': ['a', 'b', 'c', 'd'],
        'answer': 0,
        'needsReview': true,
      },
    });
    expect(flagged.needsReview, isTrue);
    expect(flagged.toPayload().containsKey('needsReview'), isFalse);
    final bad = BankQuestion.fromRow({
      'payload': {'text': 't', 'options': ['a', '', 'c', 'd'], 'needsReview': true},
    });
    expect(bad.toPayload()['needsReview'], true);
  });

  test('every bank kind has an editor entry', () {
    expect(bankKinds, contains('assessment-reasoning'));
    expect(bankKinds.length, 6);
  });
}
