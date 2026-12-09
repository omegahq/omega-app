import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/core/router/return_path.dart';
import 'package:omega_app/features/auth/data/recovery_link.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('the start address', () {
    test('an auth code or token counts as a link back from Supabase', () {
      expect(isAuthLink(Uri.parse('https://app.example/omega-app/?code=abc')),
          isTrue);
      expect(
        isAuthLink(Uri.parse(
            'https://app.example/omega-app/#access_token=t&refresh_token=r&type=recovery')),
        isTrue,
      );
    });

    test('an ordinary address does not', () {
      expect(isAuthLink(Uri.parse('https://app.example/omega-app/')), isFalse);
      expect(isAuthLink(Uri.parse('https://app.example/omega-app/?utm=1')),
          isFalse);
    });
  });

  group('a requested reset', () {
    late SharedPreferences prefs;
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    test('is remembered for the address it was requested for', () async {
      await ResetPending.mark(prefs, ' Osama@Example.com ');
      expect(ResetPending.email(prefs), 'osama@example.com');
    });

    test('is dropped once it has been used', () async {
      await ResetPending.mark(prefs, 'osama@example.com');
      await ResetPending.clear(prefs);
      expect(ResetPending.email(prefs), isNull);
    });

    test('goes stale, so an old request cannot claim a later link', () async {
      final old = DateTime.now()
          .toUtc()
          .subtract(const Duration(hours: 3))
          .toIso8601String();
      await prefs.setString(ResetPending.key, '$old|osama@example.com');
      expect(ResetPending.email(prefs), isNull);
    });

    test('is ignored when the record cannot be read', () async {
      await prefs.setString(ResetPending.key, 'not-a-record');
      expect(ResetPending.email(prefs), isNull);
    });
  });

  group('the page a signed-out visitor was heading for', () {
    test('travels with them to sign-up', () {
      expect(signupWithReturn('/settings'), '/signup?from=%2Fsettings');
    });

    test('comes back when it is a path inside the app', () {
      expect(safeReturnPath('/settings'), '/settings');
      expect(safeReturnPath('/memory-bank/add?type=person'),
          '/memory-bank/add?type=person');
    });

    test('is dropped when it points somewhere else', () {
      expect(safeReturnPath('https://evil.example/x'), isNull);
      expect(safeReturnPath('//evil.example/x'), isNull);
      expect(safeReturnPath('settings'), isNull);
      expect(safeReturnPath(''), isNull);
      expect(safeReturnPath(null), isNull);
    });

    test('never sends the user back to the screens it came from', () {
      expect(safeReturnPath('/signup'), isNull);
      expect(safeReturnPath('/signup?from=%2Fhome'), isNull);
      expect(safeReturnPath('/reset-password'), isNull);
    });
  });
}
