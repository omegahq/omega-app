import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/router/app_router.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:omega_app/core/widgets/profile_avatar.dart';
import 'package:omega_app/features/profile/data/profile_controller.dart';
import 'package:omega_app/features/profile/presentation/profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _boot(WidgetTester tester, {String extra = ''}) async {
  tester.view.physicalSize = const Size(750, 2400);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'omega_local_signed_in': true,
    'sleep_stress_prompt_date': SleepStressPromptGate.stamp(DateTime.now()),
    'omega_daily_checkin_date_me': SleepStressPromptGate.stamp(DateTime.now()),
    'omega_profile_v1':
        '{"account_type":"myself","user_name":"Lina","age":30,"onboarding_complete":true$extra}',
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

  testWidgets('tapping the photo on the profile screen opens Change / Remove',
      (tester) async {
    await _boot(tester, extra: ',"avatar_local_path":"/nonexistent/x.jpg"');
    final c = ProviderScope.containerOf(tester.element(find.byType(OmegaApp)));
    c.read(routerProvider).go('/profile');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byType(ProfileAvatar).first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('photo-change')), findsOneWidget);
    expect(find.byKey(const ValueKey('photo-remove')), findsOneWidget);
    // Remove clears the photo from the profile
    await tester.tap(find.byKey(const ValueKey('photo-remove')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    final p = c.read(profileProvider);
    expect(p.avatarPath, isNull);
    expect(p.avatarLocalPath, isNull);
    expect(find.byKey(const ValueKey('photo-remove')), findsNothing);
  });

  testWidgets('Remove is disabled when there is no photo', (tester) async {
    await _boot(tester);
    final c = ProviderScope.containerOf(tester.element(find.byType(OmegaApp)));
    c.read(routerProvider).go('/profile');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byType(ProfileAvatar).first);
    await tester.pump(const Duration(milliseconds: 300));
    final btn = tester.widget<OutlinedButton>(find.byKey(const ValueKey('photo-remove')));
    expect(btn.onPressed, isNull);
    expect(find.byKey(const ValueKey('photo-change')), findsOneWidget);
  });
}
