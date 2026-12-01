import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/prefs.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../assessment/domain/response_log.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/models.dart';
import 'profile_repository.dart';

/// App-wide profile state: local cache (SharedPreferences, replaces the
/// `omega_*` localStorage keys) written through to Supabase when configured.
class ProfileController extends Notifier<ProfileState> {
  static const _key = 'omega_profile_v1';

  @override
  ProfileState build() {
    final raw = ref.read(sharedPrefsProvider).getString(_key);
    if (raw == null) return const ProfileState();
    try {
      return ProfileState.fromLocalJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const ProfileState();
    }
  }

  ProfileRepository get _repo => ref.read(profileRepositoryProvider);

  void _commit(ProfileState s) {
    state = s;
    ref.read(sharedPrefsProvider).setString(_key, s.encode());
  }

  /// Pull the remote profile after login (no-op in local mode).
  Future<void> syncFromRemote() async {
    final remote = await _repo.load();
    if (remote == null) return;
    _commit(remote.copyWith(
      currentPersonId: state.currentPersonId ??
          (remote.persons.isEmpty ? null : remote.persons.first.id),
    ));
  }

  Future<void> setName(String name) async {
    _commit(state.copyWith(userName: name));
  }

  Future<void> setAccountType(AccountType t) async {
    _commit(state.copyWith(accountType: t));
    await _repo.saveProfile(state);
  }

  /// Self flow: profile-setup.html.
  Future<void> completeSelfProfile({
    required int age,
    required List<String> days,
    required int minutes,
  }) async {
    _commit(state.copyWith(
      age: age,
      days: days,
      dailyMinutes: minutes,
      onboardingComplete: true,
    ));
    await _repo.saveProfile(state);
  }

  /// Caregiver flow: care-profile-setup.html.
  Future<void> addCarePerson(CarePerson person, {File? photo}) async {
    final saved = await _repo.addCarePerson(person, photo: photo);
    _commit(state.copyWith(
      persons: [...state.persons, saved],
      currentPersonId: saved.id,
      onboardingComplete: true,
    ));
    await _repo.saveProfile(state);
  }

  void selectPerson(String id) {
    _commit(state.copyWith(currentPersonId: id, skillScores: const {}, skillResponses: const {}));
  }

  Future<void> recordSkill(String skill, int accuracy,
      {List<ResponseSample> responses = const []}) async {
    _commit(state.copyWith(
      skillScores: {...state.skillScores, skill: accuracy},
      skillResponses: {...state.skillResponses, skill: responses},
    ));
    await _repo.saveAssessmentResult(
      skill: skill,
      accuracy: accuracy,
      personId: state.currentPerson?.id,
      details: {'responses': responses.map((e) => e.toJson()).toList()},
    );
  }

  Future<void> reset() async {
    await ref.read(sharedPrefsProvider).remove(_key);
    state = const ProfileState();
  }
}

final profileProvider =
    NotifierProvider<ProfileController, ProfileState>(ProfileController.new);

/// Which of the three experiences is active (prototype `applyViewMode`).
/// caregiver + memory-care person -> memory; caregiver -> child; else self.
final viewModeProvider = Provider<ViewMode>((ref) {
  final p = ref.watch(profileProvider);
  if (!p.isCaregiver) return ViewMode.self;
  return p.currentPerson?.careMode == CareMode.memory
      ? ViewMode.memory
      : ViewMode.child;
});

/// Keep the auth import used for signOut-driven resets.
final signOutAndResetProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    await ref.read(authProvider.notifier).signOut();
    await ref.read(profileProvider.notifier).reset();
  };
});
