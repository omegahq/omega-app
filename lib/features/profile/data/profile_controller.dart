import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/prefs.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../assessment/domain/response_log.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/models.dart';
import 'profile_repository.dart';
import '../../demo/data/demo_mode.dart';

/// App-wide profile state: local cache (SharedPreferences, replaces the
/// `omega_*` localStorage keys) written through to Supabase when configured.
class ProfileController extends Notifier<ProfileState> {
  static const _key = 'omega_profile_v1';

  @override
  ProfileState build() {
    final raw = ref.read(sharedPrefsProvider).getString(_key);
    if (raw == null) return const ProfileState();
    try {
      final s = ProfileState.fromLocalJson(jsonDecode(raw) as Map<String, dynamic>);
      // A subject with no local scores may still have results saved remotely.
      if (s.skillScores.isEmpty) Future.microtask(refreshScores);
      return s;
    } catch (_) {
      return const ProfileState();
    }
  }

  /// Moves to another subject (the owner or a care person): parks the
  /// current scores in the stash under the current subject, then loads the
  /// target's parked scores. [next] is the state with the new account type,
  /// person list and current person already applied.
  ProfileState _switched(ProfileState next) {
    final stash = {...state.stash};
    if (state.skillScores.isNotEmpty) {
      stash[state.subjectKey] =
          SubjectScores(state.skillScores, state.skillResponses);
    }
    final target = stash[next.subjectKey];
    return next.copyWith(
      stash: stash,
      skillScores: target?.scores ?? const {},
      skillResponses: target?.responses ?? const {},
    );
  }

  /// Fills the current subject's scores from Supabase when none are held
  /// locally (first run on a new device, or after local data was cleared).
  /// Never overwrites scores that are already there, and drops the answer if
  /// the user switched subject while it was loading.
  Future<void> refreshScores() async {
    final key = state.subjectKey;
    try {
      final remote = await _repo.latestScores(
          personId: key == 'me' ? null : key);
      if (remote == null || remote.isEmpty) return;
      if (state.subjectKey != key || state.skillScores.isNotEmpty) return;
      _commit(state.copyWith(
          skillScores: remote.scores, skillResponses: remote.responses));
    } catch (_) {}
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
    final merged = remote.copyWith(
      currentPersonId: state.currentPersonId ??
          (remote.persons.isEmpty ? null : remote.persons.first.id),
      stash: state.stash,
    );
    // The remote scores belong to the owner. If a care person is on screen,
    // park them under 'me' instead of showing them for that person.
    if (merged.subjectKey == 'me') {
      _commit(merged);
    } else {
      final stash = {...merged.stash};
      if (remote.skillScores.isNotEmpty) {
        stash['me'] = SubjectScores(remote.skillScores, remote.skillResponses);
      }
      final mine = stash[merged.subjectKey];
      _commit(merged.copyWith(
        stash: stash,
        skillScores: mine?.scores ?? const {},
        skillResponses: mine?.responses ?? const {},
      ));
      if (state.skillScores.isEmpty) await refreshScores();
    }
  }

  /// The display name Supabase puts on the Auth user for an OAuth sign-in:
  /// `full_name` from Google, `name` from the others. Empty when there is none.
  /// The users row is the first source; this is the fallback for the case
  /// where the row is missing or has no name yet.
  String _nameFromMetadata(Map<String, dynamic>? meta) {
    if (meta == null) return '';
    for (final key in const ['full_name', 'name']) {
      final v = meta[key];
      if (v is String && v.trim().isNotEmpty) return v.trim();
    }
    return '';
  }

  /// True when the local cache holds neither a name nor an email, which is the
  /// state a new browser, a new device, or a cleared storage starts in.
  bool get _needsIdentity => state.userName.isEmpty && state.email.isEmpty;

  /// Fills the account name and email for a signed-in user whose local cache
  /// has neither, from the users row first and from the Auth user second.
  ///
  /// This exists because the web Google redirect comes back as a full page
  /// reload: the sign-in screen that started the flow is gone, so its
  /// post-OAuth hook never runs, and on web nothing else ever asked the
  /// backend for the profile. The name, the email and the onboarding flag then
  /// have to come from here. Safe to call on every start-up and every sign-in:
  /// it returns at once when the cache already has a name or an email, so a
  /// profile being typed during onboarding is never overwritten.
  Future<void> hydrateIdentity() async {
    if (!_needsIdentity) return;
    await syncFromRemote();
    if (!_needsIdentity) return;
    final user = _repo.authUser;
    if (user == null) return;
    final name = _nameFromMetadata(user.userMetadata);
    final email = user.email ?? '';
    if (name.isEmpty && email.isEmpty) return;
    _commit(state.copyWith(
      userName: name.isEmpty ? state.userName : name,
      email: email.isEmpty ? state.email : email,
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
  Future<void> updateCarePerson(CarePerson person,
      {Uint8List? photo, String? localPath}) async {
    // Editing without picking a new photo keeps the one they already have.
    final old = state.persons.where((p) => p.id == person.id);
    final keep = photo == null && person.photoPath == null && old.isNotEmpty
        ? old.first.photoPath
        : person.photoPath;
    final saved = await _repo.addCarePerson(
        keep == person.photoPath
            ? person
            : CarePerson(
                id: person.id,
                name: person.name,
                relation: person.relation,
                age: person.age,
                gender: person.gender,
                careMode: person.careMode,
                photoPath: keep,
                days: person.days,
                dailyMinutes: person.dailyMinutes,
              ),
        photo: photo,
        localPath: localPath);
    _commit(state.copyWith(
      persons: [
        for (final p in state.persons) p.id == saved.id ? saved : p,
      ],
    ));
  }

  /// Settings > Weekly plan: changes the training days and minutes per day
  /// of whoever is active (the selected care person, or the owner).
  Future<void> updatePlan(
      {required List<String> days, required int minutes}) async {
    final p = state.currentPerson;
    if (p != null) {
      await updateCarePerson(CarePerson(
        id: p.id,
        name: p.name,
        relation: p.relation,
        age: p.age,
        gender: p.gender,
        careMode: p.careMode,
        photoPath: p.photoPath,
        days: days,
        dailyMinutes: minutes,
      ));
      return;
    }
    _commit(state.copyWith(days: days, dailyMinutes: minutes));
    await _repo.saveProfile(state);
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
  Future<void> setAvatar(Uint8List bytes, {String? localPath}) async {
    final path = await _repo.uploadAvatar(bytes);
    _commit(state.copyWith(
      avatarPath: path,
      avatarLocalPath: localPath,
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
  Future<void> addCarePerson(CarePerson person,
      {Uint8List? photo, String? localPath}) async {
    final saved =
        await _repo.addCarePerson(person, photo: photo, localPath: localPath);
    // The owner's scores are parked, not handed to the new person.
    _commit(_switched(state.copyWith(
      persons: [...state.persons, saved],
      currentPersonId: saved.id,
      accountType: AccountType.caregiver,
      onboardingComplete: true,
    )));
    await _repo.saveProfile(state);
  }

  /// Picking a person in the home switcher also switches the account to
  /// caregiver mode, like the prototype's switcher.
  void selectPerson(String id) {
    _commit(_switched(state.copyWith(
        accountType: AccountType.caregiver, currentPersonId: id)));
    if (state.skillScores.isEmpty) refreshScores();
  }

  /// The "Me" row of the switcher: back to the account owner's own view.
  Future<void> selectSelf() async {
    _commit(_switched(state.copyWith(accountType: AccountType.myself)));
    await _repo.saveProfile(state);
    if (state.skillScores.isEmpty) await refreshScores();
  }

  Future<void> recordSkill(String skill, int accuracy,
      {List<ResponseSample> responses = const []}) async {
    // Demo mode never records a score on the real account.
    if (ref.read(demoModeActiveProvider)) return;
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
