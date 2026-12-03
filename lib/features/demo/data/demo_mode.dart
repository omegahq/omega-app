import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/supabase_client.dart';
import '../../../core/state/app_settings.dart';
import '../../../core/state/prefs.dart';
import '../../profile/data/profile_controller.dart';
import '../../profile/domain/models.dart';
import 'demo_data.dart';

/// Demo mode is in effect only for admins, so a flag left on after the role
/// changes cannot affect a regular user.
final demoModeActiveProvider = Provider<bool>((ref) =>
    ref.watch(appSettingsProvider.select((s) => s.demoMode)) &&
    ref.watch(profileProvider.select((p) => p.isAdmin)));

/// Where progress data, scores, the workout queue, games, check-ins and
/// caches are stored. In demo mode this is a throwaway in-memory store
/// seeded with the prototype sample data; otherwise the real preferences.
/// Settings, language, auth and the profile itself keep using
/// [sharedPrefsProvider].
final dataPrefsProvider = Provider<SharedPreferences>((ref) =>
    ref.watch(demoModeActiveProvider)
        ? seededDemoPrefs()
        : ref.watch(sharedPrefsProvider));

/// Supabase client for user data (sessions, schedules, memories, analysis).
/// Null in demo mode, so nothing is read from or written to the real
/// account.
final dataClientProvider = Provider<SupabaseClient?>((ref) =>
    ref.watch(demoModeActiveProvider) ? null : ref.watch(supabaseProvider));

/// The profile as the screens should show it: the real profile (name,
/// avatar, role) with the sample skill scores swapped in while demo mode is
/// on.
final effectiveProfileProvider = Provider<ProfileState>((ref) {
  final p = ref.watch(profileProvider);
  if (!ref.watch(demoModeActiveProvider)) return p;
  return p.copyWith(skillScores: demoSkillScores);
});
