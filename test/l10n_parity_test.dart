import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _arb(String lang) => jsonDecode(
        File('lib/core/l10n/arb/app_$lang.arb').readAsStringSync())
    as Map<String, dynamic>;

void main() {
  final en = _arb('en'), ar = _arb('ar');
  Set<String> keys(Map<String, dynamic> m) =>
      m.keys.where((k) => !k.startsWith('@')).toSet();

  test('Arabic has every English key and nothing extra', () {
    expect(keys(en).difference(keys(ar)), isEmpty);
    expect(keys(ar).difference(keys(en)), isEmpty);
  });

  test('placeholders match between English and Arabic', () {
    final ph = RegExp(r'\{(\w+)\}');
    for (final k in keys(en)) {
      final a = ph.allMatches(en[k] as String).map((m) => m[1]).toSet();
      final b = ph.allMatches(ar[k] as String).map((m) => m[1]).toSet();
      expect(b, a, reason: k);
    }
  });

  test('Arabic values contain Arabic text, except brand names', () {
    const allowed = {
      'langOtherLabel', 'phEmail', 'payMethodAppleName',
      'payMethodPaypalName', 'payLabelCvc',
    };
    final arabic = RegExp(r'[\u0600-\u06FF]');
    for (final k in keys(ar)) {
      if (allowed.contains(k)) continue;
      expect(arabic.hasMatch(ar[k] as String), isTrue, reason: k);
    }
  });
}
