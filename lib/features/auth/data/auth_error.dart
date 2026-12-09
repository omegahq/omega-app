import 'package:supabase_flutter/supabase_flutter.dart';

/// What went wrong in an auth call, in the app's own terms.
///
/// The SDK carries the server's English prose ("Invalid login credentials"),
/// which cannot be shown in an app that also runs in Arabic. The screens map
/// this value to their own copy instead.
enum AuthFailure {
  invalidCredentials,
  emailNotConfirmed,
  emailTaken,
  weakPassword,
  samePassword,
  rateLimited,
  network,
  sessionExpired,
  unknown,
}

/// The failure behind [error].
///
/// The server's error code is checked first. The message text is the fallback
/// for an older server, a proxy in front of it, or a failure raised before any
/// response arrived (a dropped connection has no code).
AuthFailure authFailureOf(Object error) {
  if (error is AuthRetryableFetchException) return AuthFailure.network;
  if (error is AuthException) {
    switch (error.code) {
      case 'invalid_credentials':
      case 'invalid_grant':
        return AuthFailure.invalidCredentials;
      case 'email_not_confirmed':
        return AuthFailure.emailNotConfirmed;
      case 'user_already_exists':
      case 'email_exists':
        return AuthFailure.emailTaken;
      case 'weak_password':
        return AuthFailure.weakPassword;
      case 'same_password':
        return AuthFailure.samePassword;
      case 'over_request_rate_limit':
      case 'over_email_send_rate_limit':
        return AuthFailure.rateLimited;
      case 'session_not_found':
      case 'session_expired':
      case 'refresh_token_not_found':
      case 'refresh_token_already_used':
        return AuthFailure.sessionExpired;
    }
    final m = error.message.toLowerCase();
    if (m.contains('invalid login credentials') ||
        m.contains('invalid grant')) {
      return AuthFailure.invalidCredentials;
    }
    if (m.contains('email not confirmed')) return AuthFailure.emailNotConfirmed;
    if (m.contains('already registered') ||
        m.contains('already exists') ||
        m.contains('already been registered')) {
      return AuthFailure.emailTaken;
    }
    if (m.contains('password should be') || m.contains('weak password')) {
      return AuthFailure.weakPassword;
    }
    if (m.contains('should be different') ||
        m.contains('same password') ||
        m.contains('different from the old')) {
      return AuthFailure.samePassword;
    }
    if (m.contains('rate limit') || m.contains('too many')) {
      return AuthFailure.rateLimited;
    }
    if (m.contains('session missing') || m.contains('auth session missing')) {
      return AuthFailure.sessionExpired;
    }
  }
  // No response at all: a plain socket or http failure, or the SDK's own
  // "AuthRetryableFetchException" text on a wrapped one.
  final text = error.toString().toLowerCase();
  if (text.contains('socketexception') ||
      text.contains('clientexception') ||
      text.contains('failed host lookup') ||
      text.contains('connection closed') ||
      text.contains('connection refused') ||
      text.contains('connection reset') ||
      text.contains('network is unreachable') ||
      text.contains('timed out') ||
      text.contains('authretryablefetch')) {
    return AuthFailure.network;
  }
  return AuthFailure.unknown;
}
