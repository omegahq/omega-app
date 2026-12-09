import 'package:shared_preferences/shared_preferences.dart';

/// What the browser or the OS remembers about a password reset that was asked
/// for on this device.
///
/// A reset link comes back as a signed-in session, exactly like a Google
/// sign-in, so on web the app cannot tell the two apart from the URL alone:
/// both arrive as `?code=`. Recording the request when it is made, and the
/// address it was made for, is what lets the app show the "set a new password"
/// screen instead of dropping the user on the home screen with the old
/// password still in place.
class ResetPending {
  const ResetPending._();

  static const key = 'omega_password_reset_pending';

  /// How long a recorded request stays plausible as the reason for a link.
  static const validFor = Duration(hours: 2);

  /// Records a reset request for [email] made now.
  static Future<void> mark(SharedPreferences prefs, String email) => prefs
      .setString(key, '${DateTime.now().toUtc().toIso8601String()}|${email.trim().toLowerCase()}');

  static Future<void> clear(SharedPreferences prefs) => prefs.remove(key);

  /// The address a recent reset was requested for, or null when there is no
  /// request, it is stale, or it cannot be read.
  static String? email(SharedPreferences prefs, {DateTime? now}) {
    final raw = prefs.getString(key);
    if (raw == null) return null;
    final split = raw.indexOf('|');
    if (split <= 0) return null;
    final at = DateTime.tryParse(raw.substring(0, split));
    final email = raw.substring(split + 1).trim();
    if (at == null || email.isEmpty) return null;
    final age = (now ?? DateTime.now()).toUtc().difference(at);
    if (age.isNegative || age > validFor) return null;
    return email;
  }
}

/// True when [uri] carries an auth code or tokens, which is the address a
/// Supabase email link or a provider consent screen comes back to.
bool isAuthLink(Uri uri) {
  final fragment = Uri.splitQueryString(uri.fragment);
  return uri.queryParameters.containsKey('code') ||
      uri.queryParameters.containsKey('access_token') ||
      fragment.containsKey('code') ||
      fragment.containsKey('access_token');
}
