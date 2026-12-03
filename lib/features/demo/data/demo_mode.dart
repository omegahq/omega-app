import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/app_settings.dart';
import '../../profile/data/profile_controller.dart';

/// Demo mode is in effect only for admins, so a flag left on after the role
/// changes cannot affect a regular user.
final demoModeActiveProvider = Provider<bool>((ref) =>
    ref.watch(appSettingsProvider.select((s) => s.demoMode)) &&
    ref.watch(profileProvider.select((p) => p.isAdmin)));
