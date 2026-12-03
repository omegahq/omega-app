
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/state/app_settings.dart';
import '../../../../core/theme/omega_tokens.dart';
import '../../../memory_bank/data/memory_bank_controller.dart';
import '../../../memory_bank/domain/memory_bank.dart';
import 'home_cards.dart';
import '../../../../core/platform/device_files.dart';

/// Home `.memory-card` (renderMemory in home.html). Empty bank: the
/// "Build Your Memory Bank" card. Otherwise: up to 3 people chips, "+N more",
/// the counts line, a description, and Add / Manage / Train buttons.
class PersonalMemoryCard extends ConsumerWidget {
  const PersonalMemoryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final items = ref.watch(memoryItemsProvider).value ?? const <MemoryItem>[];
    final voiceOn = ref.watch(appSettingsProvider).voiceMode;
    final people = items.where((i) => i.category == 'person').toList();
    final places = items.where((i) => i.category == 'place').length;
    final events = items.where((i) => i.category == 'event').length;

    // Same total the prototype uses: people, places and events only.
    if (people.length + places + events == 0) {
      return StripCard(
        gradient: t.heartGradient,
        borderColor: OmegaPalette.pink.withValues(alpha: 0.25),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: OmegaPalette.pink.withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: _heartIcon(t, 34, 10, 17),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l.memoryEmptyTitle,
                    style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        color: OmegaPalette.navy),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: Text(
                l.memoryEmptyText,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 12, height: 1.5, color: OmegaPalette.slate),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                gradient: t.heartGradient,
                borderRadius: t.rMd,
                boxShadow: [
                  BoxShadow(
                    color: OmegaPalette.pink.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: const Key('memoryEmptyBtn'),
                  borderRadius: t.rMd,
                  onTap: () => showAddMemorySheet(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.add, size: 14, color: Colors.white),
                        const SizedBox(width: 6),
                        Text(
                          l.memoryEmptyBtn,
                          style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final first = people.take(3).toList();
    final more = people.length - first.length;
    final stats = [
      if (people.isNotEmpty) '👥 ${people.length} ${l.memoryStatsPeople}',
      if (places > 0) '📍 $places ${l.memoryStatsPlaces}',
      if (events > 0) '🎉 $events ${l.memoryStatsEvents}',
    ];
    final slate = Theme.of(context).textTheme.bodySmall;

    return StripCard(
      gradient: t.heartGradient,
      borderColor: OmegaPalette.pink.withValues(alpha: 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _heartIcon(t, 34, 10, 17),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.memorySectionTitle,
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                    Text(stats.join(' · '),
                        style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: OmegaPalette.slate)),
                  ],
                ),
              ),
            ],
          ),
          if (first.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final p in first) _PersonChip(item: p),
                if (more > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: OmegaPalette.purple.withValues(alpha: 0.08),
                      border: Border.all(color: OmegaPalette.purple.withValues(alpha: 0.18)),
                      borderRadius: BorderRadius.circular(OmegaTokens.radiusPill),
                    ),
                    child: Text('+$more ${l.memoryMore}',
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: OmegaPalette.purple)),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l.memoryDesc, style: slate),
              if (voiceOn)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: OmegaPalette.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(OmegaTokens.radiusPill),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.mic_none_rounded, size: 11, color: OmegaPalette.primary),
                    const SizedBox(width: 3),
                    Text(l.voiceBadge,
                        style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: OmegaPalette.primary)),
                  ]),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _btn(
                  key: const Key('memoryAddBtn'),
                  icon: Icons.add_rounded,
                  label: l.memoryAddBtn,
                  fg: OmegaPalette.purple,
                  bg: OmegaPalette.purple.withValues(alpha: 0.1),
                  border: OmegaPalette.purple.withValues(alpha: 0.25),
                  onTap: () => showAddMemorySheet(context),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _btn(
                  key: const Key('memoryManageBtn'),
                  icon: Icons.settings_outlined,
                  label: l.memoryManageBtn,
                  fg: OmegaPalette.primary,
                  bg: OmegaPalette.primary.withValues(alpha: 0.08),
                  border: OmegaPalette.primary.withValues(alpha: 0.2),
                  onTap: () => context.push(Routes.memoryBank),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _btn(
                  key: const Key('memoryTrainBtn'),
                  icon: Icons.play_arrow_rounded,
                  label: l.memoryTrainBtn,
                  fg: Colors.white,
                  gradient: t.heartGradient,
                  onTap: () => context.push(Routes.memoryPlay),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _heartIcon(OmegaTokens t, double size, double radius, double icon) =>
      Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
            gradient: t.heartGradient, borderRadius: BorderRadius.circular(radius)),
        child: Icon(Icons.favorite, color: Colors.white, size: icon),
      );

  static Widget _btn({
    required Key key,
    required IconData icon,
    required String label,
    required Color fg,
    required VoidCallback onTap,
    Color? bg,
    Color? border,
    Gradient? gradient,
  }) =>
      InkWell(
        key: key,
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: bg,
            gradient: gradient,
            borderRadius: BorderRadius.circular(12),
            border: border == null ? null : Border.all(color: border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: 4),
              Flexible(
                child: Text(label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: fg)),
              ),
            ],
          ),
        ),
      );
}

class _PersonChip extends ConsumerWidget {
  const _PersonChip({required this.item});
  final MemoryItem item;

  Widget _letter() => Text(
        item.title.isEmpty ? '?' : item.title.characters.first.toUpperCase(),
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    Widget inner = _letter();
    final path = item.photoPath;
    if (path != null) {
      ImageProvider? img;
      if (item.isAsset) {
        img = AssetImage(item.assetPath!);
      } else if (item.local) {
        img = devicePathImage(path);
      } else {
        final url = ref.watch(memoryPhotoUrlProvider(path)).value;
        if (url != null) img = NetworkImage(url);
      }
      if (img != null) {
        inner = ClipOval(
            child: Image(image: img, width: 22, height: 22, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Center(child: _letter())));
      }
    }
    return Container(
      constraints: const BoxConstraints(maxWidth: 140),
      padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 10, 4),
      decoration: BoxDecoration(
        color: OmegaPalette.pink.withValues(alpha: 0.06),
        border: Border.all(color: OmegaPalette.pink.withValues(alpha: 0.2)),
        borderRadius: BorderRadius.circular(OmegaTokens.radiusPill),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(gradient: t.heartGradient, shape: BoxShape.circle),
          child: inner,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(item.title.isEmpty ? '—' : item.title,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}

/// `#addMemorySheet`: pick what to add, then open the add form for it.
void showAddMemorySheet(BuildContext context) {
  final l = AppLocalizations.of(context);
  final rows = [
    ('person', Icons.people_outline, [OmegaPalette.purple, OmegaPalette.blue],
        l.addPersonTitle, l.addPersonDesc),
    ('place', Icons.place_outlined, [OmegaPalette.primary, const Color(0xFF2EC4B6)],
        l.addPlaceTitle, l.addPlaceDesc),
    ('event', Icons.celebration_outlined, [OmegaPalette.warning, const Color(0xFFF59E0B)],
        l.addEventTitle, l.addEventDesc),
  ];
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      child: Padding(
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
            Text(l.addMemoryTitle, style: Theme.of(sheet).textTheme.titleMedium),
            Text(l.addMemorySub, style: Theme.of(sheet).textTheme.bodySmall),
            const SizedBox(height: 14),
            for (final r in rows)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  key: Key('addMemory_${r.$1}'),
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    Navigator.of(sheet).pop();
                    context.push('${Routes.memoryBankAdd}?type=${r.$1}');
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: OmegaPalette.border, width: 1.5),
                    ),
                    child: Row(children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: r.$3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(r.$2, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.$4,
                                style: const TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w700)),
                            Text(r.$5, style: Theme.of(sheet).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: OmegaPalette.slate),
                    ]),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// `.mem-banner`: dashed pink call-out under the hero (decorate() in home.html).
class MemoryBanner extends StatelessWidget {
  const MemoryBanner({
    super.key,
    required this.emoji,
    required this.title,
    required this.sub,
    required this.onTap,
  });
  final String emoji, title, sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final border = OmegaPalette.pink.withValues(alpha: 0.35);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: CustomPaint(
        foregroundPainter: _DashedBorder(border),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: OmegaPalette.pink.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(sub,
                      style: const TextStyle(fontSize: 11, color: OmegaPalette.slate)),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  _DashedBorder(this.color);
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
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}
