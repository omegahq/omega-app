import '../../assessment/domain/response_log.dart';
import 'dart:convert';

enum AccountType { myself, caregiver }

enum CareMode { full, memory }

class CarePerson {
  const CarePerson({
    required this.id,
    required this.name,
    required this.relation,
    required this.age,
    required this.gender,
    required this.careMode,
    this.photoPath,
    this.days = const [],
    this.dailyMinutes = 30,
  });

  final String id;
  final String name;
  final String relation;
  final int age;
  final String gender;
  final CareMode careMode;
  final String? photoPath;
  final List<String> days;
  final int dailyMinutes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'relation': relation,
        'age': age,
        'gender': gender,
        'care_mode': careMode.name,
        'photo_path': photoPath,
        'training_days': days,
        'daily_minutes': dailyMinutes,
      };

  factory CarePerson.fromJson(Map<String, dynamic> j) => CarePerson(
        id: j['id'] as String,
        name: j['name'] as String,
        relation: (j['relation'] as String?) ?? 'other',
        age: (j['age'] as num?)?.toInt() ?? 0,
        gender: (j['gender'] as String?) ?? 'male',
        careMode: j['care_mode'] == 'memory' ? CareMode.memory : CareMode.full,
        photoPath: j['photo_path'] as String?,
        days: ((j['training_days'] as List?) ?? const []).cast<String>(),
        dailyMinutes: (j['daily_minutes'] as num?)?.toInt() ?? 30,
      );
}

/// Skill keys used by the assessment/training flows.
const skillKeys = ['memory', 'attention', 'problem', 'visual', 'reasoning'];

/// Latest skill scores (and per-question timings) of one subject: the owner
/// ('me') or a care person (their id).
class SubjectScores {
  const SubjectScores(this.scores, this.responses);
  final Map<String, int> scores;
  final Map<String, List<ResponseSample>> responses;

  bool get isEmpty => scores.isEmpty;

  Map<String, dynamic> toJson() => {
        'scores': scores,
        'responses': responses
            .map((k, v) => MapEntry(k, v.map((e) => e.toJson()).toList())),
      };

  factory SubjectScores.fromJson(Map<String, dynamic> j) => SubjectScores(
        ((j['scores'] as Map?) ?? const {})
            .map((k, v) => MapEntry(k as String, (v as num).toInt())),
        ((j['responses'] as Map?) ?? const {}).map((k, v) => MapEntry(
            k as String,
            (v as List)
                .map((e) => ResponseSample.fromJson(
                    Map<String, dynamic>.from(e as Map)))
                .toList())),
      );
}

class ProfileState {
  const ProfileState({
    this.accountType,
    this.userName = '',
    this.age,
    this.days = const [],
    this.dailyMinutes,
    this.persons = const [],
    this.currentPersonId,
    this.onboardingComplete = false,
    this.skillScores = const {},
    this.skillResponses = const {},
    this.stash = const {},
    this.email = '',
    this.role = 'user',
    this.avatarPath,
    this.avatarLocalPath,
  });

  final AccountType? accountType;
  final String userName;
  final int? age;
  final List<String> days;
  final int? dailyMinutes;
  final List<CarePerson> persons;
  final String? currentPersonId;
  final bool onboardingComplete;

  /// Account owner's email (`omega_user_email` in the prototype). Local-only;
  /// Supabase Auth owns the canonical email.
  final String email;

  /// Storage path of the profile photo in the private `avatars` bucket
  /// (`<uid>/avatar.jpg`), or null when the user has not set one.
  final String? avatarPath;

  /// Device path of a photo picked while offline; shown instead of
  /// [avatarPath] and not persisted to the database.
  final String? avatarLocalPath;

  /// 'user' or 'admin' (users.role). Admins get extra functionality such
  /// as managing the question bank. Read-only in the app: users cannot
  /// change their own role (enforced by the users RLS policy).
  final String role;
  bool get isAdmin => role == 'admin';

  /// Latest accuracy (0-100) per skill key for the *current* subject.
  final Map<String, int> skillScores;

  /// Per-question response times of the latest run of each skill.
  final Map<String, List<ResponseSample>> skillResponses;

  /// Scores kept for the subjects that are not on screen right now, keyed by
  /// 'me' or a care person's id. Switching person parks the current scores
  /// here and brings the target's back, so nobody's data is shown for, or
  /// saved to, someone else.
  final Map<String, SubjectScores> stash;

  /// 'me' for the owner's own view, otherwise the care person's id.
  String get subjectKey => currentPerson?.id ?? 'me';

  bool get isCaregiver => accountType == AccountType.caregiver;

  CarePerson? get currentPerson {
    if (!isCaregiver || persons.isEmpty) return null;
    return persons.firstWhere(
      (p) => p.id == currentPersonId,
      orElse: () => persons.first,
    );
  }

  /// Training days / daily minutes of whoever is being trained now.
  List<String> get activeDays => currentPerson?.days ?? days;
  int? get activeDailyMinutes => currentPerson?.dailyMinutes ?? dailyMinutes;

  bool get assessmentDone => skillKeys.every(skillScores.containsKey);

  ProfileState copyWith({
    AccountType? accountType,
    String? userName,
    int? age,
    List<String>? days,
    int? dailyMinutes,
    List<CarePerson>? persons,
    String? currentPersonId,
    bool? onboardingComplete,
    Map<String, int>? skillScores,
    Map<String, List<ResponseSample>>? skillResponses,
    Map<String, SubjectScores>? stash,
    String? email,
    String? role,
    String? avatarPath,
    String? avatarLocalPath,
    bool clearCurrentPerson = false,
    bool clearAvatar = false,
  }) =>
      ProfileState(
        accountType: accountType ?? this.accountType,
        userName: userName ?? this.userName,
        age: age ?? this.age,
        days: days ?? this.days,
        dailyMinutes: dailyMinutes ?? this.dailyMinutes,
        persons: persons ?? this.persons,
        currentPersonId:
            clearCurrentPerson ? null : currentPersonId ?? this.currentPersonId,
        onboardingComplete: onboardingComplete ?? this.onboardingComplete,
        skillScores: skillScores ?? this.skillScores,
        skillResponses: skillResponses ?? this.skillResponses,
        stash: stash ?? this.stash,
        email: email ?? this.email,
        role: role ?? this.role,
        avatarPath: clearAvatar ? null : avatarPath ?? this.avatarPath,
        avatarLocalPath:
            clearAvatar ? null : avatarLocalPath ?? this.avatarLocalPath,
      );

  Map<String, dynamic> toLocalJson() => {
        'account_type': accountType?.name,
        'user_name': userName,
        'age': age,
        'days': days,
        'daily_minutes': dailyMinutes,
        'persons': persons.map((p) => p.toJson()).toList(),
        'current_person_id': currentPersonId,
        'onboarding_complete': onboardingComplete,
        'email': email,
        'role': role,
        'avatar_path': avatarPath,
        'avatar_local_path': avatarLocalPath,
        'skill_scores': skillScores,
        'skill_responses': skillResponses
            .map((k, v) => MapEntry(k, v.map((e) => e.toJson()).toList())),
        'score_stash': stash.map((k, v) => MapEntry(k, v.toJson())),
      };

  factory ProfileState.fromLocalJson(Map<String, dynamic> j) => ProfileState(
        accountType: j['account_type'] == 'caregiver'
            ? AccountType.caregiver
            : j['account_type'] == 'myself'
                ? AccountType.myself
                : null,
        userName: (j['user_name'] as String?) ?? '',
        age: (j['age'] as num?)?.toInt(),
        days: ((j['days'] as List?) ?? const []).cast<String>(),
        dailyMinutes: (j['daily_minutes'] as num?)?.toInt(),
        persons: ((j['persons'] as List?) ?? const [])
            .map((e) => CarePerson.fromJson(e as Map<String, dynamic>))
            .toList(),
        currentPersonId: j['current_person_id'] as String?,
        onboardingComplete: (j['onboarding_complete'] as bool?) ?? false,
        email: (j['email'] as String?) ?? '',
        role: (j['role'] as String?) ?? 'user',
        avatarPath: j['avatar_path'] as String?,
        avatarLocalPath: j['avatar_local_path'] as String?,
        skillScores: ((j['skill_scores'] as Map?) ?? const {})
            .map((k, v) => MapEntry(k as String, (v as num).toInt())),
        skillResponses: ((j['skill_responses'] as Map?) ?? const {}).map(
            (k, v) => MapEntry(
                k as String,
                (v as List)
                    .map((e) => ResponseSample.fromJson(
                        Map<String, dynamic>.from(e as Map)))
                    .toList())),
        stash: ((j['score_stash'] as Map?) ?? const {}).map((k, v) => MapEntry(
            k as String,
            SubjectScores.fromJson(Map<String, dynamic>.from(v as Map)))),
      );

  String encode() => jsonEncode(toLocalJson());
}
