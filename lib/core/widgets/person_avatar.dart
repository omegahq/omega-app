
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/memory_bank/data/memory_bank_controller.dart';
import '../../features/profile/domain/models.dart';
import '../theme/omega_tokens.dart';
import '../platform/device_files.dart';

/// A care person's own photo (a file on this device when Supabase is off, or
/// a signed URL for the stored object), or their initial on their mode's
/// gradient. Never the account owner's photo.
class PersonAvatar extends ConsumerWidget {
  const PersonAvatar({super.key, required this.person, required this.size});
  final CarePerson person;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memory = person.careMode == CareMode.memory;
    final g = OmegaTokens.of(memory ? ViewMode.memory : ViewMode.child)
        .accentGradient;
    final initial = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: g,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2),
      ),
      child: Text(
          person.name.isEmpty ? '?' : person.name.characters.first.toUpperCase(),
          style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: size * 0.4)),
    );
    final path = person.photoPath;
    if (path == null || path.isEmpty) return initial;
    Widget img(ImageProvider p) => ClipOval(
          child: Image(
              image: p,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => initial),
        );
    if (path.startsWith('/')) {
      final local = devicePathImage(path);
      if (local == null) return initial;
      return img(local);
    }
    final url = ref.watch(memoryPhotoUrlProvider(path)).value;
    if (url == null) return initial;
    return img(NetworkImage(url));
  }
}
