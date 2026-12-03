import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/core/theme/app_theme.dart';
import 'package:omega_app/core/theme/omega_tokens.dart';

void main() {
  for (final mode in ViewMode.values) {
    test('inputs are white bordered boxes in $mode', () {
      final th = AppTheme.build(mode, const Locale('en')).inputDecorationTheme;
      expect(th.filled, isTrue);
      expect(th.fillColor, Colors.white);
      for (final b in [th.border, th.enabledBorder]) {
        expect(b, isA<OutlineInputBorder>());
        expect((b! as OutlineInputBorder).borderSide.color, OmegaPalette.border);
        expect((b as OutlineInputBorder).borderSide.width, greaterThan(0));
      }
      final f = th.focusedBorder! as OutlineInputBorder;
      expect(f.borderSide.color, OmegaPalette.primary);
      expect(f.borderSide.width, greaterThan(1.5));
      expect((th.errorBorder! as OutlineInputBorder).borderSide.color,
          OmegaPalette.error);
    });
  }

  testWidgets('a plain TextField renders the themed border', (t) async {
    await t.pumpWidget(MaterialApp(
      theme: AppTheme.build(ViewMode.values.first, const Locale('en')),
      home: const Scaffold(body: TextField()),
    ));
    final box = t.widget<InputDecorator>(find.byType(InputDecorator));
    expect(box.decoration.filled, isTrue);
    expect(box.decoration.enabledBorder, isA<OutlineInputBorder>());
  });
}
