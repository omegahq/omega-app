import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/features/home/presentation/home_screen.dart';

void main() {
  test('firstName keeps only the first word', () {
    expect(firstName('Osama Ragab'), 'Osama');
    expect(firstName('  Osama   Ragab '), 'Osama');
    expect(firstName('omar'), 'omar');
    expect(firstName('أسامة رجب'), 'أسامة');
    expect(firstName(''), '');
    expect(firstName('   '), '');
  });
}
