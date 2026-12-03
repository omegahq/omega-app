import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/core/widgets/splash_screen.dart';

void main() {
  dotsMoveTest();
  testWidgets('splash shows the logo and animates without errors',
      (tester) async {
    await tester.pumpWidget(const OmegaSplash());
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

void dotsMoveTest() {
  testWidgets('dots keep moving when the OS asks to remove animations',
      (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(const OmegaSplash());
    await tester.pump(const Duration(milliseconds: 100));
    final dots = find.byWidgetPredicate(
        (w) => w is Container && w.constraints?.maxWidth == 10);
    expect(dots, findsNWidgets(3));
    final a = tester.getTopLeft(dots.first);
    await tester.pump(const Duration(milliseconds: 250));
    final b = tester.getTopLeft(dots.first);
    expect(a, isNot(b));
  });
}
