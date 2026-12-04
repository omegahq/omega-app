
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/profile/data/profile_repository.dart';
import '../../features/profile/domain/models.dart';
import '../theme/omega_tokens.dart';
import '../platform/device_files.dart';

/// Signed URL for a private avatar object (1h), keyed by storage path.
final avatarUrlProvider =
    FutureProvider.family<String?, String>((ref, path) async {
  return ref.read(profileRepositoryProvider).signedAvatarUrl(path);
});

/// The account owner's photo, or their initial on the brand gradient when no
/// photo is set. Prefers a locally picked file so the photo shows instantly
/// and offline; otherwise resolves the stored object to a signed URL.
class ProfileAvatar extends ConsumerWidget {
  const ProfileAvatar({
    super.key,
    required this.profile,
    this.size = 62,
    this.initialsStyle,
  });

  final ProfileState profile;
  final double size;
  final TextStyle? initialsStyle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final local = profile.avatarLocalPath;
    final remote = profile.avatarPath;

    Widget initial() => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: OmegaPalette.avatarGradient,
            boxShadow: [
              BoxShadow(
                  color: OmegaPalette.primary.withValues(alpha: OmegaPalette.isDark ? 0.15 : 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8)),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            (profile.userName.isEmpty ? 'U' : profile.userName[0]).toUpperCase(),
            style: initialsStyle ??
                TextStyle(
                    color: Colors.white,
                    fontSize: size * 0.42,
                    fontWeight: FontWeight.w800),
          ),
        );

    Widget photo(ImageProvider provider) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                  color: OmegaPalette.navy.withValues(alpha: 0.15),
                  blurRadius: 14,
                  offset: const Offset(0, 6)),
            ],
          ),
          child: ClipOval(
            child: Image(
              image: provider,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => initial(),
            ),
          ),
        );

    final localImage = local == null ? null : devicePathImage(local);
    if (localImage != null) return photo(localImage);
    if (remote != null && remote.isNotEmpty) {
      final url = ref.watch(avatarUrlProvider(remote)).value;
      if (url != null) return photo(NetworkImage(url));
    }
    return initial();
  }
}
