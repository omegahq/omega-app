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
  });

  final AccountType? accountType;
  final String userName;
  final int? age;
  final List<String> days;
  final int? dailyMinutes;
  final List<CarePerson> persons;
  final String? currentPersonId;
  final bool onboardingComplete;

  /// Latest accuracy (0-100) per skill key for the *current* subject.
  final Map<String, int> skillScores;

  bool get isCaregiver => accountType == AccountType.caregiver;

  CarePerson? get currentPerson {
    if (!isCaregiver || persons.isEmpty) return null;
    return persons.firstWhere(
      (p) => p.id == currentPersonId,
      orElse: () => persons.first,
    );
  }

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
  }) =>
      ProfileState(
        accountType: accountType ?? this.accountType,
        userName: userName ?? this.userName,
        age: age ?? this.age,
        days: days ?? this.days,
        dailyMinutes: dailyMinutes ?? this.dailyMinutes,
        persons: persons ?? this.persons,
        currentPersonId: currentPersonId ?? this.currentPersonId,
        onboardingComplete: onboardingComplete ?? this.onboardingComplete,
        skillScores: skillScores ?? this.skillScores,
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
        'skill_scores': skillScores,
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
        skillScores: ((j['skill_scores'] as Map?) ?? const {})
            .map((k, v) => MapEntry(k as String, (v as num).toInt())),
      );

  String encode() => jsonEncode(toLocalJson());
}
