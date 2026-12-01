import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/supabase_client.dart';
import '../../../core/state/prefs.dart';

enum SignUpOutcome { signedIn, needsEmailConfirmation }

/// Auth boundary. Uses supabase_flutter when configured, otherwise a local
/// stand-in (flag in SharedPreferences) so the UI can be run without a backend.
class AuthRepository {
  AuthRepository(this._client, this._ref);
  final SupabaseClient? _client;
  final Ref _ref;

  static const _localKey = 'omega_local_signed_in';

  bool get isLocalMode => _client == null;

  bool get isSignedIn => _client != null
      ? _client.auth.currentSession != null
      : (_ref.read(sharedPrefsProvider).getBool(_localKey) ?? false);

  /// Emits on every sign-in / sign-out.
  Stream<bool> get changes => _client != null
      ? _client.auth.onAuthStateChange.map((e) => e.session != null)
      : const Stream<bool>.empty();

  String? get userId => _client?.auth.currentUser?.id;

  Future<SignUpOutcome> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final c = _client;
    if (c == null) {
      await _ref.read(sharedPrefsProvider).setBool(_localKey, true);
      return SignUpOutcome.signedIn;
    }
    final res = await c.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': name},
    );
    return res.session != null
        ? SignUpOutcome.signedIn
        : SignUpOutcome.needsEmailConfirmation;
  }

  Future<void> signIn({required String email, required String password}) async {
    final c = _client;
    if (c == null) {
      await _ref.read(sharedPrefsProvider).setBool(_localKey, true);
      return;
    }
    await c.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> resetPassword(String email) async {
    await _client?.auth.resetPasswordForEmail(email);
  }

  Future<void> signOut() async {
    final c = _client;
    if (c == null) {
      await _ref.read(sharedPrefsProvider).setBool(_localKey, false);
      return;
    }
    await c.auth.signOut();
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(supabaseProvider), ref),
);

/// Reactive signed-in flag consumed by the router guard.
class AuthController extends Notifier<bool> {
  @override
  bool build() {
    final repo = ref.read(authRepositoryProvider);
    final sub = repo.changes.listen((v) => state = v);
    ref.onDispose(sub.cancel);
    return repo.isSignedIn;
  }

  void refresh() => state = ref.read(authRepositoryProvider).isSignedIn;

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = false;
  }
}

final authProvider = NotifierProvider<AuthController, bool>(AuthController.new);
