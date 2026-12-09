import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/core/widgets/omega_text_field.dart';
import 'package:omega_app/features/auth/data/auth_repository.dart';
import 'package:omega_app/features/auth/data/password_recovery.dart';
import 'package:omega_app/features/auth/presentation/reset_password_screen.dart';
import 'package:omega_app/features/home/presentation/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuth extends AuthRepository {
  _FakeAuth(Ref ref) : super(null, ref);

  final _events = StreamController<AuthChangeEvent>.broadcast();
  String? saved;

  @override
  Stream<AuthChangeEvent> get events => _events.stream;

  @override
  Future<void> updatePassword(String password) async => saved = password;
}

Future<(_FakeAuth, ProviderContainer)> _boot(WidgetTester tester,
    {bool recovery = true}) async {
  tester.view.physicalSize = const Size(750, 1624);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'omega_lang': 'en',
    'omega_local_signed_in': true,
    'omega_profile_v1':
        '{"account_type":"myself","user_name":"Lina","age":30,"onboarding_complete":true}',
  });
  final prefs = await SharedPreferences.getInstance();
  final flag = ValueNotifier<bool>(recovery);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      sharedPrefsProvider.overrideWithValue(prefs),
      authRepositoryProvider.overrideWith((ref) => _FakeAuth(ref)),
      passwordRecoveryFlagProvider.overrideWithValue(flag),
    ],
    child: const OmegaApp(),
  ));
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 500));
  final c = ProviderScope.containerOf(tester.element(find.byType(OmegaApp)));
  return (c.read(authRepositoryProvider) as _FakeAuth, c);
}

void main() {
  // The link signs the user in, so before this screen existed they landed on
  // the home screen with the password they came to change still in place.
  testWidgets('a recovery link opens the set-a-new-password screen',
      (tester) async {
    await _boot(tester);
    expect(find.byType(ResetPasswordScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('without a recovery link the app opens as usual',
      (tester) async {
    await _boot(tester, recovery: false);
    expect(find.byType(ResetPasswordScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('two different passwords are refused before the call',
      (tester) async {
    final (repo, _) = await _boot(tester);
    await tester.enterText(find.byType(OmegaTextField).at(0), 'newpass123');
    await tester.enterText(find.byType(OmegaTextField).at(1), 'newpass124');
    await tester.tap(find.text('Save password'));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('The passwords do not match'), findsOneWidget);
    expect(repo.saved, isNull);
  });

  testWidgets('a matching pair is saved and the flag drops', (tester) async {
    final (repo, c) = await _boot(tester);
    await tester.enterText(find.byType(OmegaTextField).at(0), 'newpass123');
    await tester.enterText(find.byType(OmegaTextField).at(1), 'newpass123');
    await tester.tap(find.text('Save password'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));

    expect(repo.saved, 'newpass123');
    expect(c.read(passwordRecoveryProvider), isFalse);
    expect(find.byType(ResetPasswordScreen), findsNothing);
  });
}
