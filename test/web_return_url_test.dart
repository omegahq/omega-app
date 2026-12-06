import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/features/auth/data/auth_repository.dart';

/// The web build sends this URL to Supabase as the return address for Google
/// sign-in, email confirmation and password recovery, so it has to be the page
/// the app is served from, not the bare origin.
void main() {
  test('keeps a project page path', () {
    expect(
      webReturnUrl(Uri.parse('https://omegahq.github.io/omega-app/'))
          .toString(),
      'https://omegahq.github.io/omega-app/',
    );
  });

  test('adds the trailing slash a bare path lacks', () {
    expect(
      webReturnUrl(Uri.parse('https://omegahq.github.io/omega-app')).toString(),
      'https://omegahq.github.io/omega-app/',
    );
  });

  test('drops the route fragment', () {
    expect(
      webReturnUrl(
        Uri.parse('https://omegahq.github.io/omega-app/#/settings'),
      ).toString(),
      'https://omegahq.github.io/omega-app/',
    );
  });

  test('drops a spent query', () {
    expect(
      webReturnUrl(
        Uri.parse('https://omegahq.github.io/omega-app/?code=abc123'),
      ).toString(),
      'https://omegahq.github.io/omega-app/',
    );
  });

  test('drops index.html from the address', () {
    expect(
      webReturnUrl(
        Uri.parse('https://omegahq.github.io/omega-app/index.html'),
      ).toString(),
      'https://omegahq.github.io/omega-app/',
    );
  });

  test('a root-served build stays at the origin', () {
    expect(
      webReturnUrl(Uri.parse('http://localhost:3000/')).toString(),
      'http://localhost:3000/',
    );
    expect(
      webReturnUrl(Uri.parse('http://localhost:3000/#/home')).toString(),
      'http://localhost:3000/',
    );
  });
}
