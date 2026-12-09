import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'desktop_oauth.dart';

import '../../../core/network/supabase_client.dart';
import '../../../core/platform/device_files.dart';
import '../../../core/state/prefs.dart';
import 'recovery_link.dart';

enum SignUpOutcome { signedIn, needsEmailConfirmation }

/// Where a web build sends the browser back to after an email link or a Google
/// consent round trip: the page the app is served from.
///
/// [Uri.base.origin] alone loses the path, so a project page such as
/// `https://omegahq.github.io/omega-app/` came back as
/// `https://omegahq.github.io/`, which is not the app. Keep the path and drop
/// the fragment (the go_router route) and the query (a spent `?code=`), so the
/// browser lands on the app itself and the SDK can read the session out of the
/// URL.
///
/// [base] is injectable so this can be tested; the app always uses [Uri.base].
Uri webReturnUrl([Uri? base]) {
  final b = base ?? Uri.base;
  var path = b.path;
  if (path.endsWith('index.html')) {
    path = path.substring(0, path.length - 'index.html'.length);
  }
  if (!path.endsWith('/')) path = '$path/';
  return Uri.parse('${b.origin}$path');
}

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

  /// The raw auth events, for the cases the boolean above cannot express: a
  /// recovery link signs the user in like any other, and only
  /// [AuthChangeEvent.passwordRecovery] tells the app to ask for a new
  /// password instead of continuing.
  Stream<AuthChangeEvent> get events => _client != null
      ? _client.auth.onAuthStateChange.map((e) => e.event)
      : const Stream<AuthChangeEvent>.empty();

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
      // Web: the confirmation link comes back to the app's own page, not to
      // the project's Site URL, so it also works when the site is opened at a
      // different address. Native keeps the project default.
      emailRedirectTo: kIsWeb ? webReturnUrl().toString() : null,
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
      // Come back to the page that served the app rather than the project's
      // Site URL, so sign-in also works when the web build is opened at a
      // different address (localhost while testing, a tunnel in use, or the
      // GitHub Pages sub-path). That URL has to be in the project's redirect
      // allow list; see docs/ci.md and docs/self-hosting-supabase.md.
      await c.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: webReturnUrl().toString(),
      );
      return false;
    }
    if (isLinuxHost || isWindowsHost) {
      await runDesktopGoogle(c);
      return true;
    }
    await c.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: mobileRedirect,
      authScreenLaunchMode: LaunchMode.externalApplication,
    );
    return false;
  }

  /// Sends a reset link, and records the request for [email] on this device so
  /// the link can be recognised as a reset when it comes back (see
  /// [ResetPending]).
  Future<void> resetPassword(String email) async {
    final c = _client;
    if (c == null) return;
    await ResetPending.mark(_ref.read(sharedPrefsProvider), email);
    await c.auth.resetPasswordForEmail(email, redirectTo: _resetRedirect());
  }

  /// Where a recovery link lands. Web and mobile return to the app itself, the
  /// same reason as sign-up: a link that opens the project's Site URL cannot
  /// finish the reset. Linux and Windows keep the project default, because the
  /// loopback listener only exists for Google sign-in.
  String? _resetRedirect() {
    if (kIsWeb) return webReturnUrl().toString();
    if (isLinuxHost || isWindowsHost) return null;
    return mobileRedirect;
  }

  /// Sets a new password for the signed-in user, which is what the reset
  /// screen does after a recovery link.
  Future<void> updatePassword(String password) async {
    final c = _client;
    if (c == null) throw const AuthException('local-mode');
    await c.auth.updateUser(UserAttributes(password: password));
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
