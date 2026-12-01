import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/features/memory_bank/domain/memory_bank.dart';
import 'package:shared_preferences/shared_preferences.dart';

MemoryItem item(String cat, {String id = 'x', String? personId}) => MemoryItem(
    id: id, category: cat, title: 't', personId: personId);

void main() {
  test('completeness follows the prototype rule: 2+ full, 1 half, 0 none', () {
    expect(bankCompleteness(const []), 0);
    // One item in one category: (0.5 / 5) * 100 = 10.
    expect(bankCompleteness([item('person')]), 10);
    // Two items in one category: (1 / 5) * 100 = 20.
    expect(
        bankCompleteness([item('person', id: 'a'), item('person', id: 'b')]),
        20);
    // All five categories with 2+ items: 100.
    expect(
      bankCompleteness([
        for (final c in bankCategories) ...[
          item(c, id: '$c-1'),
          item(c, id: '$c-2'),
        ],
      ]),
      100,
    );
  });

  test('item JSON roundtrips', () {
    const i = MemoryItem(
      id: '1',
      category: 'event',
      title: 'Wedding',
      personId: 'p1',
      itemDate: '2026-01-05',
      description: 'd',
      photoPath: '/tmp/x.jpg',
      local: true,
    );
    final back = MemoryItem.fromJson(i.toLocalJson(), local: true);
    expect(back.id, '1');
    expect(back.category, 'event');
    expect(back.itemDate, '2026-01-05');
    expect(back.local, isTrue);
  });

  test('local store keeps items per subject', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = MemoryBankStore(prefs);
    await store.saveItem(
        item('person', id: 'a', personId: 'kid1').toLocalJson());
    await store
        .saveItem(item('place', id: 'b', personId: null).toLocalJson());
    expect(store.load(personId: 'kid1').length, 1);
    expect(store.load(personId: null).length, 1);
    await store.remove('a');
    expect(store.load(personId: 'kid1'), isEmpty);
  });

  test('category configs cover the five prototype categories', () {
    expect(bankCategoryConfigs.keys.toSet(),
        {'person', 'place', 'event', 'thing', 'date'});
    expect(bankCategoryConfigs['person']!.hasRelationship, isTrue);
    expect(bankCategoryConfigs['event']!.hasDate, isTrue);
    expect(bankCategoryConfigs['date']!.hasDescription, isFalse);
  });
}
