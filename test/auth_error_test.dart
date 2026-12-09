import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/features/auth/data/auth_error.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The sign-in screen used to print the server's English prose in an app that
/// also runs in Arabic. These are the cases it now has its own copy for.
void main() {
  test('a wrong password is the credentials case', () {
    expect(
      authFailureOf(const AuthException('Invalid login credentials',
          statusCode: '400', code: 'invalid_credentials')),
      AuthFailure.invalidCredentials,
    );
  });

  test('an unconfirmed email is not mistaken for a wrong password', () {
    expect(
      authFailureOf(const AuthException('Email not confirmed',
          statusCode: '400', code: 'email_not_confirmed')),
      AuthFailure.emailNotConfirmed,
    );
  });

  test('the error code wins over the message text', () {
    expect(
      authFailureOf(const AuthException('Something the server wrote',
          code: 'user_already_exists')),
      AuthFailure.emailTaken,
    );
    expect(
      authFailureOf(const AuthException('Password is too short',
          code: 'weak_password')),
      AuthFailure.weakPassword,
    );
    expect(
      authFailureOf(
          const AuthException('Email rate limit exceeded', code: 'over_email_send_rate_limit')),
      AuthFailure.rateLimited,
    );
  });

  test('a message without a code still maps', () {
    expect(authFailureOf(const AuthException('Invalid login credentials')),
        AuthFailure.invalidCredentials);
    expect(authFailureOf(const AuthException('User already registered')),
        AuthFailure.emailTaken);
    expect(authFailureOf(const AuthException('Email not confirmed')),
        AuthFailure.emailNotConfirmed);
  });

  test('a dropped connection is the network case, not a generic error', () {
    expect(
      authFailureOf(AuthRetryableFetchException(
          message: 'SocketException: Failed host lookup')),
      AuthFailure.network,
    );
    expect(authFailureOf(Exception('SocketException: Connection refused')),
        AuthFailure.network);
    expect(authFailureOf(Exception('ClientException: Connection closed')),
        AuthFailure.network);
  });

  test('an expired session is its own case', () {
    expect(
      authFailureOf(
          const AuthException('Auth session missing!', code: 'session_not_found')),
      AuthFailure.sessionExpired,
    );
  });

  test('anything else falls back to the generic line', () {
    expect(authFailureOf(StateError('boom')), AuthFailure.unknown);
  });
}
