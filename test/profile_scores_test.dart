import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/profile/data/profile_controller.dart';
import 'package:omega_app/features/profile/domain/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container(Map<String, dynamic> profile) async {
  SharedPreferences.setMockInitialValues(
      {'omega_profile_v1': jsonEncode(profile)});
  final sp = await SharedPreferences.getInstance();
  final c = ProviderContainer(
      overrides: [sharedPrefsProvider.overrideWithValue(sp)]);
  addTearDown(c.dispose);
  return c;
}

const _mine = {
  'memory': 80,
  'attention': 70,
  'problem': 60,
  'visual': 50,
  'reasoning': 40,
};

CarePerson _person(String id, String name) => CarePerson(
    id: id,
    name: name,
    relation: 'child',
    age: 9,
    gender: 'male',
    careMode: CareMode.full);

void main() {
  test('adding a person parks the owner\'s scores instead of handing them over',
      () async {
    final c = await _container({
      'account_type': 'myself',
      'user_name': 'Osama',
      'age': 22,
      'onboarding_complete': true,
      'skill_scores': _mine,
    });
    final n = c.read(profileProvider.notifier);
    expect(c.read(profileProvider).assessmentDone, isTrue);

    await n.addCarePerson(_person('p1', 'omar'));
    var s = c.read(profileProvider);
    expect(s.currentPerson?.id, 'p1');
    expect(s.skillScores, isEmpty, reason: 'omar has not been assessed');
    expect(s.assessmentDone, isFalse);
    expect(s.stash['me']?.scores, _mine);

    // owner comes back with their own scores
    await n.selectSelf();
    s = c.read(profileProvider);
    expect(s.accountType, AccountType.myself);
    expect(s.skillScores, _mine);
    expect(s.assessmentDone, isTrue);
  });

  test('each subject keeps its own scores across switches and restarts',
      () async {
    final c = await _container({
      'account_type': 'myself',
      'user_name': 'Osama',
      'onboarding_complete': true,
      'skill_scores': _mine,
    });
    final n = c.read(profileProvider.notifier);
    await n.addCarePerson(_person('p1', 'omar'));
    await n.recordSkill('memory', 33);
    expect(c.read(profileProvider).skillScores, {'memory': 33});

    await n.selectSelf();
    expect(c.read(profileProvider).skillScores, _mine);
    n.selectPerson('p1');
    expect(c.read(profileProvider).skillScores, {'memory': 33});

    // the stash is saved: a fresh controller on the same prefs sees it
    final sp = c.read(sharedPrefsProvider);
    final c2 = ProviderContainer(
        overrides: [sharedPrefsProvider.overrideWithValue(sp)]);
    addTearDown(c2.dispose);
    final s2 = c2.read(profileProvider);
    expect(s2.currentPerson?.id, 'p1');
    expect(s2.skillScores, {'memory': 33});
    expect(s2.stash['me']?.scores, _mine);
  });

  test('editing a person without a new photo keeps their photo', () async {
    final c = await _container({
      'account_type': 'caregiver',
      'user_name': 'Osama',
      'onboarding_complete': true,
      'persons': [
        {
          'id': 'p1',
          'name': 'omar',
          'relation': 'child',
          'age': 9,
          'gender': 'male',
          'care_mode': 'full',
          'photo_path': '/data/omar.jpg',
          'training_days': <String>[],
          'daily_minutes': 30,
        }
      ],
      'current_person_id': 'p1',
    });
    await c.read(profileProvider.notifier).updateCarePerson(_person('p1', 'Omar'));
    final p = c.read(profileProvider).persons.single;
    expect(p.name, 'Omar');
    expect(p.photoPath, '/data/omar.jpg');
  });

  test('no Supabase: a picked photo path is kept on the person', () async {
    final c = await _container({
      'account_type': 'myself',
      'user_name': 'Osama',
      'onboarding_complete': true,
    });
    final f = File('${Directory.systemTemp.path}/omar_test.jpg')
      ..writeAsBytesSync([1, 2, 3]);
    await c.read(profileProvider.notifier).addCarePerson(
        _person('p1', 'omar'),
        photo: f.readAsBytesSync(),
        localPath: f.path);
    expect(c.read(profileProvider).persons.single.photoPath, f.path);
    f.deleteSync();
  });
}
