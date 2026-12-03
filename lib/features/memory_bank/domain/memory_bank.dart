/// Memory bank domain: the five categories from personal-memory-bank.html
/// (people/places/events/things/dates) and the item model. Display "meta"
/// (relationship label or formatted date) is derived at render time so it
/// follows the app language; the prototype bakes it into a stored string.
library;

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

const bankCategories = ['person', 'place', 'event', 'thing', 'date'];

/// Legacy English placeholder texts from the prototype. The screens now use
/// the localized amHint* strings instead; these are kept as the fallback
/// data only.
class BankCategoryConfig {
  const BankCategoryConfig({
    required this.category,
    required this.emptyEmoji,
    required this.defaultEmoji,
    required this.namePlaceholder,
    this.descPlaceholder = '',
    this.hasRelationship = false,
    this.hasDate = false,
    this.hasDescription = false,
  });
  final String category, emptyEmoji, defaultEmoji, namePlaceholder,
      descPlaceholder;
  final bool hasRelationship, hasDate, hasDescription;
}

const bankCategoryConfigs = {
  'person': BankCategoryConfig(
    category: 'person',
    emptyEmoji: '👥',
    defaultEmoji: '👤',
    namePlaceholder: 'e.g. Sara',
    hasRelationship: true,
  ),
  'place': BankCategoryConfig(
    category: 'place',
    emptyEmoji: '📍',
    defaultEmoji: '📍',
    namePlaceholder: 'e.g. Home, The Park',
    descPlaceholder: 'A short description of this place...',
    hasDescription: true,
  ),
  'event': BankCategoryConfig(
    category: 'event',
    emptyEmoji: '🎉',
    defaultEmoji: '🎉',
    namePlaceholder: 'e.g. Wedding Anniversary',
    descPlaceholder: 'What happened? Who was there?',
    hasDate: true,
    hasDescription: true,
  ),
  'thing': BankCategoryConfig(
    category: 'thing',
    emptyEmoji: '🎁',
    defaultEmoji: '⭐',
    namePlaceholder: 'e.g. Favorite song, Tea',
    descPlaceholder: 'Why is it special?',
    hasDescription: true,
  ),
  'date': BankCategoryConfig(
    category: 'date',
    emptyEmoji: '📅',
    defaultEmoji: '📅',
    namePlaceholder: 'e.g. Birthday, Wedding Day',
    hasDate: true,
  ),
};

const relationshipKeys = [
  'parent',
  'grandparent',
  'child',
  'sibling',
  'spouse',
  'friend',
  'other',
];

class MemoryItem {
  const MemoryItem({
    required this.id,
    required this.category,
    required this.title,
    this.personId,
    this.relationship,
    this.itemDate,
    this.description,
    this.photoPath,
    this.questions = const [],
    this.local = false,
  });

  final String id;

  /// person | place | event | thing | date (not the prototype's plural
  /// category keys; those only group the UI).
  final String category;
  final String title;
  final String? personId;

  /// Relationship key (parent, spouse, ...) for category person.
  final String? relationship;

  /// ISO yyyy-mm-dd for categories event and date.
  final String? itemDate;
  final String? description;

  /// Remote storage path (`<uid>/memories/<id>.jpg`) or a local file path
  /// when [local] is true.
  final String? photoPath;

  /// Prompts the voice companion asks about this memory (memory_items
  /// .questions). Empty means the companion uses its default question.
  final List<String> questions;

  /// True while the item lives only in the on-device store (offline).
  final bool local;

  /// Demo-mode items point at a bundled asset (`asset:assets/demo/1.jpg`).
  bool get isAsset => photoPath?.startsWith('asset:') ?? false;
  String? get assetPath => isAsset ? photoPath!.substring(6) : null;

  Map<String, dynamic> toLocalJson() => {
        'id': id,
        'person_id': personId,
        'category': category,
        'title': title,
        'relationship': relationship,
        'item_date': itemDate,
        'description': description,
        'photo_path': photoPath,
        'questions': questions,
      };

  static MemoryItem fromJson(Map<String, dynamic> j, {bool local = false}) =>
      MemoryItem(
        id: j['id'] as String? ?? const Uuid().v4(),
        category: j['category'] as String? ?? 'person',
        title: j['title'] as String? ?? '',
        personId: j['person_id'] as String?,
        relationship: j['relationship'] as String?,
        itemDate: j['item_date'] as String?,
        description: j['description'] as String?,
        photoPath: j['photo_path'] as String?,
        questions: ((j['questions'] as List?) ?? const [])
            .map((e) => '$e')
            .where((e) => e.trim().isNotEmpty)
            .toList(),
        local: local,
      );
}

/// Completeness from updateProgress() in personal-memory-bank.html: each
/// category scores 1 with 2+ items, 0.5 with one, 0 empty; percent of five.
int bankCompleteness(Iterable<MemoryItem> items) {
  var score = 0.0;
  for (final c in bankCategories) {
    final n = items.where((i) => i.category == c).length;
    score += n >= 2 ? 1 : n == 1 ? 0.5 : 0;
  }
  return (score / bankCategories.length * 100).round();
}

/// On-device fallback store (offline or Supabase not configured), mirroring
/// the prototype's localStorage bank. One list under `omega_bank_items`;
/// the UI groups by category.
class MemoryBankStore {
  MemoryBankStore(this._prefs);
  final SharedPreferences _prefs;

  static const _key = 'omega_bank_items';

  List<Map<String, dynamic>> load({String? personId}) => [
        for (final j
            in (jsonDecode(_prefs.getString(_key) ?? '[]') as List)
                .cast<Map<String, dynamic>>())
          if (j['person_id'] == personId) j,
      ];

  Future<void> saveItem(Map<String, dynamic> item) async {
    final all =
        (jsonDecode(_prefs.getString(_key) ?? '[]') as List).cast<Map<String, dynamic>>();
    all.add(item);
    await _prefs.setString(_key, jsonEncode(all));
  }

  Future<void> remove(String id) async {
    final all =
        (jsonDecode(_prefs.getString(_key) ?? '[]') as List).cast<Map<String, dynamic>>();
    all.removeWhere((j) => j['id'] == id);
    await _prefs.setString(_key, jsonEncode(all));
  }
}
