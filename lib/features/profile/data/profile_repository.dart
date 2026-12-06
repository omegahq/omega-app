
import 'package:flutter/foundation.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import '../../../core/network/supabase_client.dart';
import '../../assessment/domain/response_log.dart';
import '../domain/models.dart';

/// Remote persistence for profile, care persons, schedule and results.
/// Every method is a no-op in local mode; the local cache lives in
/// [ProfileController].
class ProfileRepository {
  ProfileRepository(this._client);
  final SupabaseClient? _client;

  String? get _uid => _client?.auth.currentUser?.id;

  /// The signed-in Auth user, or null in local mode and when signed out.
  User? get authUser => _client?.auth.currentUser;

  /// Loads the remote profile; returns null when not configured / no row.
  Future<ProfileState?> load() async {
    final c = _client;
    final uid = _uid;
    if (c == null || uid == null) return null;

    final p = await c.from('users').select().eq('id', uid).maybeSingle();
    if (p == null) return null;
    final persons = await c.from('care_persons').select().eq('owner_id', uid);
    final results = await c
        .from('assessment_results')
        .select('skill, accuracy, details, created_at')
        .eq('owner_id', uid)
        .isFilter('person_id', null)
        .order('created_at');

    final scores = <String, int>{};
    final responses = <String, List<ResponseSample>>{};
    for (final r in results) {
      scores[r['skill'] as String] = (r['accuracy'] as num).toInt();
      final d = r['details'];
      final list = d is Map ? d['responses'] : null;
      responses[r['skill'] as String] = list is List
          ? list
              .map((e) =>
                  ResponseSample.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList()
          : <ResponseSample>[];
    }
    return ProfileState(
      accountType: p['account_type'] == 'caregiver'
          ? AccountType.caregiver
          : p['account_type'] == 'myself'
              ? AccountType.myself
              : null,
      userName: (p['full_name'] as String?) ?? '',
      email: (p['email'] as String?) ?? c.auth.currentUser?.email ?? '',
      avatarPath: p['avatar_path'] as String?,
      age: (p['age'] as num?)?.toInt(),
      days: ((p['training_days'] as List?) ?? const []).cast<String>(),
      dailyMinutes: (p['daily_minutes'] as num?)?.toInt(),
      onboardingComplete: (p['onboarding_complete'] as bool?) ?? false,
      role: (p['role'] as String?) ?? 'user',
      persons: persons.map((e) => CarePerson.fromJson(e)).toList(),
      skillScores: scores,
      skillResponses: responses,
    );
  }

  /// Latest result per skill for one subject (the owner when [personId] is
  /// null), read from assessment_results. Null when Supabase is not
  /// configured or nobody is signed in.
  Future<SubjectScores?> latestScores({String? personId}) async {
    final c = _client;
    final uid = _uid;
    if (c == null || uid == null) return null;
    var q = c
        .from('assessment_results')
        .select('skill, accuracy, details, created_at')
        .eq('owner_id', uid);
    q = personId == null
        ? q.isFilter('person_id', null)
        : q.eq('person_id', personId);
    final rows = await q.order('created_at');
    final scores = <String, int>{};
    final responses = <String, List<ResponseSample>>{};
    for (final r in rows) {
      final skill = r['skill'] as String;
      scores[skill] = (r['accuracy'] as num).toInt();
      final d = r['details'];
      final list = d is Map ? d['responses'] : null;
      responses[skill] = list is List
          ? list
              .map((e) =>
                  ResponseSample.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList()
          : <ResponseSample>[];
    }
    return SubjectScores(scores, responses);
  }

  /// Last profile sync error (debug-visible), so a failed write is not silent.
  String? lastSaveError;

  /// Writes the profile row. Local state is the source of truth for the UI, so
  /// a remote hiccup must not break onboarding: failures are logged and the
  /// local commit stands. Update-then-insert rather than upsert, so the
  /// statement PostgREST runs matches the row that exists.
  Future<void> saveProfile(ProfileState s) async {
    final c = _client;
    final uid = _uid;
    if (c == null || uid == null) return;
    final row = {
      'full_name': s.userName,
      'email': s.email.isNotEmpty ? s.email : _client?.auth.currentUser?.email,
      'account_type': s.accountType?.name,
      'age': s.age,
      'training_days': s.days,
      'daily_minutes': s.dailyMinutes,
      'onboarding_complete': s.onboardingComplete,
      'avatar_path': s.avatarPath,
    };
    try {
      final updated =
          await c.from('users').update(row).eq('id', uid).select('id');
      if ((updated as List).isEmpty) {
        await c.from('users').insert({'id': uid, ...row});
      }
      lastSaveError = null;
    } catch (e) {
      debugPrint('users save failed: $e');
      lastSaveError = '$e';
    }
  }

  /// Uploads the profile photo to the private `avatars` bucket under
  /// `<uid>/avatar.jpg` (RLS: each user writes only their own folder) and
  /// returns the storage path, or null when not configured / on failure.
  Future<String?> uploadAvatar(Uint8List bytes) async {
    final c = _client;
    final uid = _uid;
    if (c == null || uid == null) return null;
    final path = '$uid/avatar.jpg';
    try {
      await c.storage.from(Env.avatarBucket).uploadBinary(
            path,
            bytes,
            fileOptions: const FileOptions(upsert: true),
          );
      return path;
    } catch (e) {
      debugPrint('avatar upload failed: $e');
      return null;
    }
  }

  /// Deletes the stored profile photo. Best effort: a failure is logged and
  /// the caller still clears the profile, so the app never shows a photo the
  /// user removed.
  Future<void> deleteAvatar() async {
    final c = _client;
    final uid = _uid;
    if (c == null || uid == null) return;
    try {
      await c.storage.from(Env.avatarBucket).remove(['$uid/avatar.jpg']);
    } catch (e) {
      debugPrint('avatar delete failed: $e');
    }
  }

  /// Short-lived URL for the private avatar object.
  Future<String?> signedAvatarUrl(String path) async {
    final c = _client;
    if (c == null) return null;
    try {
      return await c.storage.from(Env.avatarBucket).createSignedUrl(path, 3600);
    } catch (_) {
      return null;
    }
  }

  Future<CarePerson> addCarePerson(CarePerson p,
      {Uint8List? photo, String? localPath}) async {
    final c = _client;
    final uid = _uid;
    // Without Supabase the picked file stays on the device and its path is the
    // person's photo, so each person keeps their own picture offline too.
    if (c == null || uid == null) {
      return photo == null
          ? p
          : CarePerson(
              id: p.id,
              name: p.name,
              relation: p.relation,
              age: p.age,
              gender: p.gender,
              careMode: p.careMode,
              photoPath: localPath,
              days: p.days,
              dailyMinutes: p.dailyMinutes,
            );
    }
    String? path = p.photoPath;
    if (photo != null) {
      path = '$uid/persons/${p.id}.jpg';
      await c.storage.from(Env.memoryBucket).uploadBinary(
            path,
            photo,
            fileOptions: const FileOptions(upsert: true),
          );
    }
    final row = {...p.toJson(), 'owner_id': uid, 'photo_path': path};
    await c.from('care_persons').upsert(row);
    return CarePerson.fromJson(row);
  }

  Future<void> deleteCarePerson(String id) async {
    final c = _client;
    final uid = _uid;
    if (c == null || uid == null) return;
    await c.from('care_persons').delete().eq('id', id).eq('owner_id', uid);
  }

  /// Scores from the previous assessment run (per skill, the accuracy that
  /// was current before the latest result). Feeds the AI report's
  /// before/after comparison; null when a skill has only one run.
  Future<Map<String, int>> previousScores({String? personId}) async {
    final c = _client;
    final uid = _uid;
    if (c == null || uid == null) return const {};
    var q = c
        .from('assessment_results')
        .select('skill, accuracy, created_at')
        .eq('owner_id', uid);
    q = personId == null
        ? q.isFilter('person_id', null)
        : q.eq('person_id', personId);
    final rows = await q.order('created_at', ascending: false);
    final seen = <String>{};
    final prev = <String, int>{};
    for (final r in rows) {
      final skill = r['skill'] as String;
      if (seen.contains(skill)) {
        prev.putIfAbsent(skill, () => (r['accuracy'] as num).toInt());
      } else {
        seen.add(skill);
      }
    }
    return prev;
  }

  Future<void> saveAssessmentResult({
    required String skill,
    required int accuracy,
    String? personId,
    Map<String, dynamic>? details,
  }) async {
    final c = _client;
    final uid = _uid;
    if (c == null || uid == null) return;
    await c.from('assessment_results').insert({
      'owner_id': uid,
      'person_id': personId,
      'skill': skill,
      'accuracy': accuracy,
      'details': details ?? {},
    });
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(supabaseProvider)),
);
