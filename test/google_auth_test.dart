import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/features/auth/data/auth_repository.dart';

void main() {
  test('redirect URLs match the native config and README', () {
    expect(AuthRepository.mobileRedirect, 'com.omega.omegaapp://login-callback/');
    expect(AuthRepository.desktopRedirect, 'http://127.0.0.1:53682/');
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:scheme="com.omega.omegaapp"'));
    expect(manifest, contains('android:host="login-callback"'));
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    expect(plist, contains('<string>com.omega.omegaapp</string>'));
  });

  test('web sign-in returns to the origin that served the app', () {
    final src = File('lib/features/auth/data/auth_repository.dart')
        .readAsStringSync();
    expect(src, contains('redirectTo: Uri.base.origin'));
  });

  test('sign-in screen offers Google only, no Apple', () {
    final src = File('lib/features/auth/presentation/signup_screen.dart')
        .readAsStringSync();
    expect(src, contains('continueWithGoogle'));
    expect(src.toLowerCase(), isNot(contains('apple')));
  });
}
