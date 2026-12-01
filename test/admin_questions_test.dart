import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/features/exercise/data/questions_repository.dart';
import 'package:omega_app/features/exercise/domain/reasoning_question.dart';

void main() {
  test('row roundtrips through the payload shape the game reads', () {
    const q = ReasoningQuestion(
      id: 'q1',
      text: 'Which shape comes next?',
      textAr: 'أي شكل يأتي بعد ذلك؟',
      options: ['Circle', 'Square', 'Triangle', 'Star'],
      optionsAr: ['دائرة', 'مربع', 'مثلث', 'نجمة'],
      answer: 2,
    );
    final back = ReasoningQuestion.fromRow({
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
    final q = ReasoningQuestion.fromRow({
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
    expect(const ReasoningQuestion().validate(), 'text');
    expect(
        const ReasoningQuestion(
                text: 't', options: ['a', '', 'c', 'd'])
            .validate(),
        'options');
    expect(
        const ReasoningQuestion(
                text: 't', options: ['a', 'b', 'c', 'd'], answer: 7)
            .validate(),
        'answer');
    expect(
        const ReasoningQuestion(text: 't', options: ['a', 'b', 'c', 'd'])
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
}
