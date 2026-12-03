import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_repository.dart';

/// Opens the system browser, serves the loopback redirect and exchanges the
/// code for a session.
Future<void> runDesktopGoogle(SupabaseClient c) async {
  final server =
      await HttpServer.bind(InternetAddress.loopbackIPv4, AuthRepository.desktopPort);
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
        redirectTo: AuthRepository.desktopRedirect);
    final uri = await done.future.timeout(const Duration(minutes: 3));
    await sub.cancel();
    final err =
        uri.queryParameters['error_description'] ?? uri.queryParameters['error'];
    if (err != null) throw AuthException(err);
    await c.auth.exchangeCodeForSession(uri.queryParameters['code']!);
  } finally {
    await server.close(force: true);
  }
}
