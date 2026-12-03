import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/omega_tokens.dart';
import '../../../../core/widgets/profile_avatar.dart';
import '../../../memory_bank/data/memory_bank_controller.dart';
import '../../../profile/data/profile_controller.dart';
import '../../../profile/domain/models.dart';

/// "People I care for" bottom sheet (`#personSwitcherSheet`), for every
/// account type: a "Me" row first, then each care person. Picking a row
/// flips the whole home view (self, child or memory) because viewModeProvider
/// derives from the account type and the selected person's care mode.
void showPersonSwitcher(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _PersonSwitcher(),
  );
}

class _PersonSwitcher extends ConsumerWidget {
  const _PersonSwitcher();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final p = ref.watch(profileProvider);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: OmegaPalette.border,
                  borderRadius: BorderRadius.circular(OmegaTokens.radiusPill),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.switcherTitle,
                          style: const TextStyle(
                              fontSize: 19, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(l.switcherSub, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                InkWell(
                  key: const Key('switcherClose'),
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: OmegaPalette.primary.withValues(alpha: 0.08),
                    ),
                    child: const Icon(Icons.close_rounded,
                        size: 16, color: OmegaPalette.slate),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _row(
              context, ref, p,
              key: const Key('switcherMe'),
              name: '${p.userName.isEmpty ? 'User' : p.userName} · ${l.personMe}',
              age: p.age,
              memory: false,
              active: !p.isCaregiver,
              pending: !p.isCaregiver && !p.assessmentDone,
              avatar: (size) => ProfileAvatar(profile: p, size: size),
              onTap: () {
                Navigator.of(context).pop();
                if (p.isCaregiver) ref.read(profileProvider.notifier).selectSelf();
              },
            ),
            for (final person in p.persons)
              _row(
                context, ref, p,
                key: Key('switcher_${person.id}'),
                name: person.name,
                age: person.age,
                memory: person.careMode == CareMode.memory,
                active: p.isCaregiver && p.currentPerson?.id == person.id,
                // Scores are kept for the active person only, so "needed"
                // is shown for them and not guessed for the others.
                pending: p.isCaregiver &&
                    p.currentPerson?.id == person.id &&
                    person.careMode == CareMode.full &&
                    !p.assessmentDone,
                avatar: (size) => _PersonAvatar(person: person, size: size),
                onTap: () {
                  Navigator.of(context).pop();
                  ref.read(profileProvider.notifier).selectPerson(person.id);
                },
              ),
            const SizedBox(height: 4),
            InkWell(
              key: const Key('switcherAdd'),
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.of(context).pop();
                context.push(Routes.addPerson);
              },
              child: CustomPaint(
                foregroundPainter: _Dashed(OmegaPalette.purple.withValues(alpha: 0.4)),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: OmegaPalette.purple.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add_rounded, size: 16, color: OmegaPalette.purple),
                      const SizedBox(width: 8),
                      Text(l.addPersonSheetLabel,
                          style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: OmegaPalette.purple)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    WidgetRef ref,
    ProfileState p, {
    required Key key,
    required String name,
    required int? age,
    required bool memory,
    required bool active,
    required bool pending,
    required Widget Function(double) avatar,
    required VoidCallback onTap,
  }) {
    final l = AppLocalizations.of(context);
    final g = OmegaTokens.of(memory ? ViewMode.memory : ViewMode.child).accentGradient;
    final fg = active ? Colors.white : OmegaPalette.navy;
    Widget pill(String text, Color color, {IconData? icon}) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: active ? Colors.white.withValues(alpha: 0.25) : color.withValues(alpha: 0.13),
            borderRadius: BorderRadius.circular(OmegaTokens.radiusPill),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[
              Icon(icon, size: 10, color: active ? Colors.white : color),
              const SizedBox(width: 3),
            ],
            Text(text,
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: active ? Colors.white : color)),
          ]),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        key: key,
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            gradient: active ? g : null,
            color: active ? null : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: active ? null : Border.all(color: OmegaPalette.border, width: 1.5),
          ),
          child: Row(
            children: [
              avatar(48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 14.5, color: fg)),
                    const SizedBox(height: 4),
                    Wrap(spacing: 6, runSpacing: 4, children: [
                      if (age != null && age > 0)
                        pill('$age ${l.years}', OmegaPalette.slate),
                      if (pending)
                        pill(l.personPendingAssess, const Color(0xFFB45309),
                            icon: Icons.info_outline)
                      else if (memory)
                        pill(l.goalMemoryName, OmegaPalette.purple,
                            icon: Icons.favorite_border)
                      else
                        pill(l.goalFullName, OmegaPalette.primary,
                            icon: Icons.psychology_outlined),
                    ]),
                  ],
                ),
              ),
              if (active)
                Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                      shape: BoxShape.circle, color: Colors.white24),
                  child: const Icon(Icons.check_rounded, size: 15, color: Colors.white),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Round avatar for a care person: photo when stored, else the initial on the
/// mode gradient (purple glow for memory care, as in the prototype).
class _PersonAvatar extends ConsumerWidget {
  const _PersonAvatar({required this.person, required this.size});
  final CarePerson person;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memory = person.careMode == CareMode.memory;
    final g = OmegaTokens.of(memory ? ViewMode.memory : ViewMode.child).accentGradient;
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
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
    );
    final path = person.photoPath;
    if (path == null) return initial;
    final url = ref.watch(memoryPhotoUrlProvider(path)).value;
    if (url == null) return initial;
    return ClipOval(
      child: Image.network(url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => initial),
    );
  }
}

class _Dashed extends CustomPainter {
  _Dashed(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.75), const Radius.circular(16)));
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += 9) {
        canvas.drawPath(m.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Dashed old) => old.color != color;
}
