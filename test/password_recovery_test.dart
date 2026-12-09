import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/auth/data/auth_repository.dart';
import 'package:omega_app/features/auth/data/password_recovery.dart';
import 'package:omega_app/features/auth/data/recovery_link.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Stands in for the Supabase client: no backend, events on demand.
class _FakeAuth extends AuthRepository {
  _FakeAuth(Ref ref) : super(null, ref);

  final _events = StreamController<AuthChangeEvent>.broadcast();

  @override
  Stream<AuthChangeEvent> get events => _events.stream;

  @override
  Stream<bool> get changes => const Stream<bool>.empty();

  void emit(AuthChangeEvent event) => _events.add(event);
}

void main() {
  late SharedPreferences prefs;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  ProviderContainer boot() {
    final c = ProviderContainer(overrides: [
      sharedPrefsProvider.overrideWithValue(prefs),
      authRepositoryProvider.overrideWith((ref) => _FakeAuth(ref)),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  test('a recovery event opens the reset screen', () async {
    final c = boot();
    final repo = c.read(authRepositoryProvider) as _FakeAuth;
    expect(c.read(passwordRecoveryProvider), isFalse);

    repo.emit(AuthChangeEvent.passwordRecovery);
    await Future<void>.delayed(Duration.zero);

    expect(c.read(passwordRecoveryProvider), isTrue);
  });

  test('a sign-in does not, and signing out clears it', () async {
    final c = boot();
    final repo = c.read(authRepositoryProvider) as _FakeAuth;
    c.read(passwordRecoveryFlagProvider).value = true;
    expect(c.read(passwordRecoveryProvider), isTrue);

    repo.emit(AuthChangeEvent.signedIn);
    await Future<void>.delayed(Duration.zero);
    expect(c.read(passwordRecoveryProvider), isTrue,
        reason: 'a plain sign-in says nothing about the password');

    repo.emit(AuthChangeEvent.signedOut);
    await Future<void>.delayed(Duration.zero);
    expect(c.read(passwordRecoveryProvider), isFalse);
  });

  test('a start-up that came from a reset link is already on', () {
    final c = boot();
    c.read(passwordRecoveryFlagProvider).value = true;
    expect(c.read(passwordRecoveryProvider), isTrue);
  });

  test('leaving the screen drops the flag and the recorded request', () async {
    await ResetPending.mark(prefs, 'osama@example.com');
    final c = boot();
    c.read(passwordRecoveryFlagProvider).value = true;
    expect(c.read(passwordRecoveryProvider), isTrue);

    c.read(passwordRecoveryProvider.notifier).clear();
    expect(c.read(passwordRecoveryProvider), isFalse);
    await Future<void>.delayed(Duration.zero);

    expect(prefs.getString(ResetPending.key), isNull);
  });
}
