import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/core/widgets/splash_screen.dart';

void main() {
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
