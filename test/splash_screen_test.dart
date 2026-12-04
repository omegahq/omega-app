import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/core/widgets/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  dotsMoveTest();
  themeTests();
  testWidgets('main reads the value the Settings pill saves', (tester) async {
    SharedPreferences.setMockInitialValues({'omega_theme_mode': 'dark'});
    final mode = (await tester.runAsync(savedThemeMode))!;
    expect(mode, 'dark');
    await tester.pumpWidget(OmegaSplash(themeMode: mode));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        const Color(0xFF0B1418));
  });
  testWidgets('no saved value means system', (tester) async {
    SharedPreferences.setMockInitialValues({});
    expect(await tester.runAsync(savedThemeMode), 'system');
  });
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

void themeTests() {
  Future<Color?> bg(WidgetTester t, String mode) async {
    await t.pumpWidget(OmegaSplash(themeMode: mode));
    await t.pump(const Duration(milliseconds: 100));
    return t.widget<Scaffold>(find.byType(Scaffold)).backgroundColor;
  }

  testWidgets('splash is dark when the saved choice is dark', (tester) async {
    expect(await bg(tester, 'dark'), const Color(0xFF0B1418));
  });
  testWidgets('splash stays white when the saved choice is light',
      (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    expect(await bg(tester, 'light'), const Color(0xFFFFFFFF));
  });
  testWidgets('auto follows the system brightness', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    expect(await bg(tester, 'system'), const Color(0xFF0B1418));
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
