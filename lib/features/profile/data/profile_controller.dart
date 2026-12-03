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

  /// Keeps the account email in state (and therefore on the users row).
  Future<void> setEmail(String email) async {
    _commit(state.copyWith(email: email));
  }

  /// profile-settings.html admin rows. Email is local-only (Supabase Auth
  /// owns the canonical email); name/age also persist to `profiles`.
  Future<void> updateAdmin({String? name, String? email, int? age}) async {
    _commit(state.copyWith(
      userName: name,
      email: email,
      age: age,
    ));
    if (name != null || age != null) await _repo.saveProfile(state);
  }

  /// Updates an existing care person (edit mode of care-profile-setup.html).
  Future<void> updateCarePerson(CarePerson person, {File? photo}) async {
    final saved = await _repo.addCarePerson(person, photo: photo);
    _commit(state.copyWith(
      persons: [
        for (final p in state.persons) p.id == saved.id ? saved : p,
      ],
    ));
  }

  /// Removes a care person; switches the current person like the prototype.
  Future<void> removeCarePerson(String id) async {
    final persons = state.persons.where((p) => p.id != id).toList();
    final wasCurrent = state.currentPersonId == id;
    _commit(state.copyWith(
      persons: persons,
      currentPersonId:
          wasCurrent && persons.isNotEmpty ? persons.first.id : null,
      clearCurrentPerson: wasCurrent && persons.isEmpty,
    ));
    await _repo.deleteCarePerson(id);
  }

  /// Profile photo: uploads to the avatars bucket when Supabase is
  /// configured, and always keeps the picked file's device path so the photo
  /// shows immediately (and offline).
  Future<void> setAvatar(File file) async {
    final path = await _repo.uploadAvatar(file);
    _commit(state.copyWith(
      avatarPath: path,
      avatarLocalPath: file.path,
    ));
    if (path != null) await _repo.saveProfile(state);
  }

  /// Removes the profile photo (local copy, stored object and the profile's
  /// avatar path), back to the initial on the brand gradient.
  Future<void> removeAvatar() async {
    _commit(state.copyWith(clearAvatar: true));
    await _repo.deleteAvatar();
    await _repo.saveProfile(state);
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
      accountType: AccountType.caregiver,
      onboardingComplete: true,
    ));
    await _repo.saveProfile(state);
  }

  /// Picking a person in the home switcher also switches the account to
  /// caregiver mode, like the prototype's switcher.
  void selectPerson(String id) {
    _commit(state.copyWith(
        accountType: AccountType.caregiver,
        currentPersonId: id,
        skillScores: const {},
        skillResponses: const {}));
  }

  /// The "Me" row of the switcher: back to the account owner's own view.
  Future<void> selectSelf() async {
    _commit(state.copyWith(
        accountType: AccountType.myself,
        skillScores: const {},
        skillResponses: const {}));
    await _repo.saveProfile(state);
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

  /// profile-settings.html delete-account: wipes every `omega_` pref except
  /// language/font, clears the local profile and signs out. Remote account
  /// deletion needs a Supabase admin call and is not implemented.
  Future<void> deleteAccountData() async {
    final prefs = ref.read(sharedPrefsProvider);
    for (final k in prefs.getKeys().toList()) {
      if (k.startsWith('omega_') &&
          k != 'omega_lang' &&
          k != 'omega_font_size') {
        await prefs.remove(k);
      }
    }
    state = const ProfileState();
    await ref.read(authProvider.notifier).signOut();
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
