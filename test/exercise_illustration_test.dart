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
}
