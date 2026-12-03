import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/features/exercise/presentation/widgets/exercise_illustration.dart';

void main() {
  testWidgets('every skill has an illustration that paints', (t) async {
    await t.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Wrap(children: [
          for (final s in ['memory', 'attention', 'problem', 'visual', 'reasoning'])
            ExerciseIllustration(s),
        ]),
      ),
    ));
    await t.pump(const Duration(milliseconds: 500));
    for (final s in ['memory', 'attention', 'problem', 'visual', 'reasoning']) {
      expect(find.byKey(Key('illus_$s')), findsOneWidget);
    }
    expect(t.takeException(), isNull);
  });

  for (final skill in ['memory', 'attention', 'problem', 'visual', 'reasoning']) {
    testWidgets('the $skill shapes move over time', (t) async {
      final key = Key('illus_boundary_$skill');
      await t.pumpWidget(MaterialApp(
        home: Scaffold(body: Center(child: ExerciseIllustration(skill))),
      ));
      Future<List<int>> frame() async {
        late List<int> bytes;
        await t.runAsync(() async {
          final b = t.renderObject(find.byKey(key)) as RenderRepaintBoundary;
          final img = await b.toImage();
          bytes = (await img.toByteData(format: ui.ImageByteFormat.rawRgba))!
              .buffer
              .asUint8List();
        });
        return bytes;
      }

      await t.pump(const Duration(milliseconds: 700));
      final a = await frame();
      await t.pump(const Duration(milliseconds: 800));
      final b = await frame();
      expect(a, isNot(equals(b)));
    });
  }
}
