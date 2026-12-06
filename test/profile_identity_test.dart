import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/profile/data/profile_controller.dart';
import 'package:omega_app/features/profile/data/profile_repository.dart';
import 'package:omega_app/features/profile/domain/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stands in for the Supabase repository: no client, a canned remote profile.
class _FakeRepo extends ProfileRepository {
  _FakeRepo(this.remote) : super(null);
  final ProfileState? remote;
  int loads = 0;

  @override
  Future<ProfileState?> load() async {
    loads++;
    return remote;
  }
}

Future<ProviderContainer> _boot(ProfileState? local, _FakeRepo repo) async {
  SharedPreferences.setMockInitialValues({
    'omega_lang': 'en',
    if (local != null) 'omega_profile_v1': local.encode(),
  });
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPrefsProvider.overrideWithValue(prefs),
      profileRepositoryProvider.overrideWithValue(repo),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  // The web Google sign-in returns as a page reload, so the profile has to be
  // pulled from the account at start-up instead of from the sign-in screen.
  test('an empty cache takes the name and email the account already has',
      () async {
    final repo = _FakeRepo(const ProfileState(
      userName: 'Osama Ragab',
      email: 'osama@example.com',
      onboardingComplete: true,
    ));
    final c = await _boot(null, repo);
    expect(c.read(profileProvider).userName, isEmpty);

    await c.read(profileProvider.notifier).hydrateIdentity();

    final p = c.read(profileProvider);
    expect(p.userName, 'Osama Ragab');
    expect(p.email, 'osama@example.com');
    expect(p.onboardingComplete, isTrue);
    expect(repo.loads, 1);
  });

  test('a profile already in the cache is never overwritten', () async {
    final repo =
        _FakeRepo(const ProfileState(userName: 'Remote', email: 'r@x'));
    final c = await _boot(
        const ProfileState(userName: 'Local', email: 'l@x'), repo);

    await c.read(profileProvider.notifier).hydrateIdentity();

    expect(c.read(profileProvider).userName, 'Local');
    expect(c.read(profileProvider).email, 'l@x');
    expect(repo.loads, 0);
  });

  test('no users row and no Auth user leaves the cache alone', () async {
    final repo = _FakeRepo(null);
    final c = await _boot(null, repo);

    await c.read(profileProvider.notifier).hydrateIdentity();

    expect(c.read(profileProvider).userName, isEmpty);
    expect(c.read(profileProvider).email, isEmpty);
    expect(repo.loads, 1);
  });
}
