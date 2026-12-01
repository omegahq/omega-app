import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/router/app_router.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/profile/data/profile_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _profile =
    '{"account_type":"myself","user_name":"L","age":30,"onboarding_complete":true}';

Future<ProviderContainer> _boot(WidgetTester tester, String path) async {
  tester.view.physicalSize = const Size(750, 1624);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(
      {'omega_local_signed_in': true, 'omega_profile_v1': _profile});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    child: const OmegaApp(),
  ));
  await tester.pumpAndSettle();
  final c = ProviderScope.containerOf(tester.element(find.byType(OmegaApp)));
  c.read(routerProvider).go(path);
  // go_router 18 mounts the pushed page offstage for a frame; a second pump
  // brings it onstage.
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 400));
  return c;
}

void main() {
  testWidgets('reasoning: all-correct run scores 100 and is recorded',
      (tester) async {
    final c = await _boot(tester, '/assessment/reasoning');
    await tester.tap(find.text('ابدأ التحدي'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.textContaining('يطير'));
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('11'));
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('?').last);
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump();
    expect(c.read(profileProvider).skillScores['reasoning'], 100);
    final rs = c.read(profileProvider).skillResponses['reasoning']!;
    expect(rs.length, 3);
    expect(rs.every((e) => e.correct && e.ms > 0), isTrue);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('إنهاء التقييم'), findsOneWidget);
    expect(find.textContaining('(100%)'), findsOneWidget);
  });

  testWidgets('problem: chest puzzle unlocks and moves to the slider',
      (tester) async {
    await _boot(tester, '/assessment/problem');
    await tester.tap(find.text('ابدأ التحدي'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('7'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('🥕').last);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('32'));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('الحركات: 0'), findsOneWidget);
    // let the 60s timer expire so no timers leak
    await tester.pump(const Duration(seconds: 61));
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('visual: starts on the memory-match game', (tester) async {
    await _boot(tester, '/assessment/visual');
    await tester.tap(find.text('ابدأ التحدي'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('لاقي الكروت المتطابقة. كل تطابق بيشيل كارتين!'),
        findsOneWidget);
  });

  testWidgets('memory: start screen then the study table', (tester) async {
    await _boot(tester, '/assessment/memory');
    expect(find.text('تحدي الذاكرة'), findsOneWidget);
    await tester.tap(find.text('ابدأ'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('بص على الطاولة كويس...'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('اختار الـ6 حاجات اللي كانوا على الطاولة.'), findsOneWidget);
  });
}
