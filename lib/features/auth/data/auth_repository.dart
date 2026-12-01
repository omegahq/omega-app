import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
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

  /// Deep link the OS routes back to the app after Google consent on
  /// Android, iOS and macOS. Must be listed in Supabase Auth > URL
  /// Configuration > Redirect URLs, and match the intent filter / URL scheme
  /// in AndroidManifest.xml and Info.plist.
  static const mobileRedirect = 'com.omega.omegaapp://login-callback/';

  /// Loopback port for Linux / Windows, where there is no deep link scheme.
  /// Add http://127.0.0.1:53682/** to the Supabase Redirect URLs.
  static const desktopPort = 53682;
  static const desktopRedirect = 'http://127.0.0.1:$desktopPort/';

  /// Google sign-in through Supabase's OAuth flow (PKCE). Returns true when
  /// the session is already established on return (desktop loopback); false
  /// when the browser was launched and the session arrives later through
  /// [changes] (web and mobile deep link). Local mode has no Google.
  Future<bool> signInWithGoogle() async {
    final c = _client;
    if (c == null) throw const AuthException('local-mode');
    if (kIsWeb) {
      await c.auth.signInWithOAuth(OAuthProvider.google);
      return false;
    }
    if (Platform.isLinux || Platform.isWindows) {
      await _desktopGoogle(c);
      return true;
    }
    await c.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: mobileRedirect,
      authScreenLaunchMode: LaunchMode.externalApplication,
    );
    return false;
  }

  Future<void> _desktopGoogle(SupabaseClient c) async {
    final server = await HttpServer.bind(
        InternetAddress.loopbackIPv4, desktopPort);
    try {
      final done = Completer<Uri>();
      final sub = server.listen((req) async {
        req.response
          ..statusCode = 200
          ..headers.contentType = ContentType.html
          ..write('<html><body style="font-family:sans-serif;'
              'text-align:center;padding-top:80px">'
              'Signed in. You can close this tab and return to Omega.'
              '</body></html>');
        await req.response.close();
        if (!done.isCompleted &&
            (req.uri.queryParameters.containsKey('code') ||
                req.uri.queryParameters.containsKey('error'))) {
          done.complete(req.uri);
        }
      });
      await c.auth.signInWithOAuth(OAuthProvider.google,
          redirectTo: desktopRedirect);
      final uri = await done.future.timeout(const Duration(minutes: 3));
      await sub.cancel();
      final err = uri.queryParameters['error_description'] ??
          uri.queryParameters['error'];
      if (err != null) throw AuthException(err);
      await c.auth.exchangeCodeForSession(uri.queryParameters['code']!);
    } finally {
      await server.close(force: true);
    }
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
