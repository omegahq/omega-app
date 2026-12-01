import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/profile/presentation/profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _boot(WidgetTester tester) async {
  tester.view.physicalSize = const Size(750, 2400);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'omega_local_signed_in': true,
    'omega_profile_v1':
        '{"account_type":"myself","user_name":"Lina","age":30,"onboarding_complete":true}',
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    child: const OmegaApp(),
  ));
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('tapping the picture on home opens the profile screen',
      (tester) async {
    await _boot(tester);
    await tester.tap(find.text('L').first);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('Lina'), findsWidgets);
  });
}
