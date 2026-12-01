import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/core/l10n/gen/app_localizations.dart';
import 'package:omega_app/features/exercise/data/questions_repository.dart';
import 'package:omega_app/features/exercise/domain/bank_question.dart';
import 'package:omega_app/features/exercise/presentation/widgets/question_image.dart';

void main() {
  test('imagePath roundtrips and needsImage follows imageId and imagePath', () {
    final q = BankQuestion.fromRow({
      'id': 'a',
      'payload': {
        'text': 't',
        'options': ['a', 'b', 'c', 'd'],
        'imageId': 'scene_x_001',
      },
    });
    expect(q.needsImage, isTrue);
    final withPath = q.copyWith(imagePath: 'scene_x_001.jpg');
    expect(withPath.needsImage, isFalse);
    expect(withPath.toPayload()['imagePath'], 'scene_x_001.jpg');
    expect(BankQuestion.fromRow({'payload': withPath.toPayload()}).imagePath,
        'scene_x_001.jpg');
    expect(q.toPayload()['imagePath'], isNull);
  });

  test('a row built around a picture is served only once it has one', () {
    expect(bankPayloadServable({'text': 't'}), isTrue);
    expect(bankPayloadServable({'imageId': 'x'}), isFalse);
    expect(bankPayloadServable({'imageId': 'x', 'imagePath': 'x.jpg'}), isTrue);
    expect(bankPayloadServable({'imagePath': 'x.jpg'}), isTrue);
    expect(
        bankPayloadServable(
            {'imageId': 'x', 'imagePath': 'x.jpg', 'needsReview': true}),
        isFalse);
  });

  test('image type is read from the file signature', () {
    expect(sniffImageExt([0xFF, 0xD8, 0xFF, 0xE0, 0, 0]), 'jpg');
    expect(sniffImageExt([0x89, 0x50, 0x4E, 0x47, 0x0D]), 'png');
    expect(
        sniffImageExt([0x52, 0x49, 0x46, 0x46, 1, 2, 3, 4, 0x57, 0x45, 0x42, 0x50]),
        'webp');
    expect(sniffImageExt('<!doctype html>'.codeUnits), isNull);
    expect(sniffImageExt(const []), isNull);
  });

  test('local mode has no image url and upload is a no-op', () async {
    final repo = QuestionsRepository(null);
    expect(repo.imageUrl('x.jpg'), isNull);
    expect(await repo.uploadImage('x.jpg', Uint8List(3)), isNull);
  });

  testWidgets('QuestionImage shows the failure state with retry in local mode',
      (tester) async {
    await tester.pumpWidget(ProviderScope(
      child: Localizations(
        locale: const Locale('en'),
        delegates: AppLocalizations.localizationsDelegates,
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: QuestionImage(path: 'x.jpg', height: 120),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Could not load the picture'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
