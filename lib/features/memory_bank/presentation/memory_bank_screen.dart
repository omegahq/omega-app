
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/top_bar.dart';
import '../../ai_analysis/presentation/widgets/flow_bits.dart';
import '../data/memory_bank_controller.dart';
import '../domain/memory_bank.dart';
import '../../../core/platform/device_files.dart';

/// Port of personal-memory-bank.html. Items come from memory_items (remote)
/// or the on-device store; the prototype's five localStorage buckets map to
/// the five [bankCategories].
class MemoryBankScreen extends ConsumerStatefulWidget {
  const MemoryBankScreen({super.key});

  @override
  ConsumerState<MemoryBankScreen> createState() => _MemoryBankScreenState();
}

class _MemoryBankScreenState extends ConsumerState<MemoryBankScreen> {
  /// Prototype opens the people category by default.
  final Set<String> _open = {'person'};

  String _catName(AppLocalizations l, String c) => switch (c) {
        'person' => l.mbCatPeople,
        'place' => l.mbCatPlaces,
        'event' => l.mbCatEvents,
        'thing' => l.mbCatThings,
        _ => l.mbCatDates,
      };

  String _addLabel(AppLocalizations l, String c) => switch (c) {
        'person' => l.mbAddPerson,
        'place' => l.mbAddPlace,
        'event' => l.mbAddEvent,
        'thing' => l.mbAddThing,
        _ => l.mbAddDate,
      };

  String _meta(AppLocalizations l, MemoryItem i) {
    if (i.category == 'person' && i.relationship != null) {
      return switch (i.relationship) {
        'parent' => l.amRelParent,
        'grandparent' => l.amRelGrandparent,
        'child' => l.amRelChild,
        'sibling' => l.amRelSibling,
        'spouse' => l.amRelSpouse,
        'friend' => l.amRelFriend,
        _ => l.amRelOther,
      };
    }
    if (i.itemDate != null) return formatBankDate(l, i.itemDate!);
    return i.description ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final items = ref.watch(memoryItemsProvider).value ?? const <MemoryItem>[];
    final percent = bankCompleteness(items);

    return Scaffold(
      backgroundColor: OmegaPalette.bg,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 0),
            child: Row(children: [
              OmegaBackButton(onTap: () => context.go(Routes.home)),
            ]),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
              children: [
                FadeUp(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: t.brandGradient,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(l.mbBadgeText,
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FadeUp(
                  delayMs: 60,
                  child: Column(children: [
                    Text(l.mbHeaderTitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 6),
                    Text(l.mbHeaderSub,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: OmegaPalette.slate)),
                  ]),
                ),
                const SizedBox(height: 16),
                // Completeness card
                FadeUp(
                  delayMs: 120,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: OmegaPalette.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: OmegaPalette.border),
                    ),
                    child: Column(children: [
                      Row(children: [
                        Text(l.mbProgressLabel,
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(color: OmegaPalette.slate)),
                        const Spacer(),
                        Text('$percent%',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                    color: OmegaPalette.primary,
                                    fontWeight: FontWeight.w900)),
                      ]),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: percent / 100,
                          minHeight: 8,
                          color: OmegaPalette.primary,
                          backgroundColor: OmegaPalette.border,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(l.mbProgressHint,
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(color: OmegaPalette.slate)),
                    ]),
                  ),
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < bankCategories.length; i++)
                  FadeUp(
                    delayMs: 160 + i * 40,
                    child: _category(context, l, t, bankCategories[i],
                        items.where((e) => e.category == bankCategories[i]).toList()),
                  ),
                const SizedBox(height: 8),
                FadeUp(
                  delayMs: 380,
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.lock_outline_rounded,
                            size: 14, color: OmegaPalette.slate),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(l.mbInfoText,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(color: OmegaPalette.slate)),
                        ),
                      ]),
                ),
                const SizedBox(height: 16),
                FlowButton(
                  label: l.mbContinue,
                  delayMs: 420,
                  onPressed: () => context.go(Routes.home),
                ),
                const SizedBox(height: 8),
                FadeUp(
                  delayMs: 440,
                  child: TextButton(
                    onPressed: () => context.go(Routes.home),
                    child: Text(l.mbSkip,
                        style: const TextStyle(color: OmegaPalette.slate)),
                  ),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _category(BuildContext context, AppLocalizations l, dynamic t,
      String cat, List<MemoryItem> items) {
    final cfg = bankCategoryConfigs[cat]!;
    final open = _open.contains(cat);
    final count = items.isEmpty
        ? l.mbEmpty
        : items.length == 1
            ? '1 ${l.mbItemCount}'
            : '${items.length} ${l.mbItemsCount}';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: OmegaPalette.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: OmegaPalette.border),
      ),
      child: Column(children: [
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => setState(
              () => open ? _open.remove(cat) : _open.add(cat)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: t.brandGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_catIcon(cat),
                    color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_catName(l, cat),
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      Text(count,
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(
                                  color: items.isEmpty
                                      ? OmegaPalette.slate
                                      : OmegaPalette.primary,
                                  fontWeight: items.isEmpty
                                      ? FontWeight.w400
                                      : FontWeight.w700)),
                    ]),
              ),
              Icon(
                  open
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: OmegaPalette.slate),
            ]),
          ),
        ),
        if (open) ...[
          const Divider(height: 1, color: OmegaPalette.border),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Column(children: [
                    Text(cfg.emptyEmoji,
                        style: const TextStyle(fontSize: 26)),
                    const SizedBox(height: 4),
                    Text(l.mbEmpty,
                        style: Theme.of(context)
                            .textTheme
                            .labelMedium
                            ?.copyWith(color: OmegaPalette.slate)),
                  ]),
                )
              else
                for (final item in items) _itemRow(context, item, cfg),
              const SizedBox(height: 6),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(42),
                  side: const BorderSide(
                      color: OmegaPalette.primary, style: BorderStyle.solid),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () =>
                    context.push('${Routes.memoryBankAdd}?type=$cat'),
                icon: const Icon(Icons.add, size: 18),
                label: Text(_addLabel(l, cat)),
              ),
            ]),
          ),
        ],
      ]),
    );
  }

  IconData _catIcon(String cat) => switch (cat) {
        'person' => Icons.group_outlined,
        'place' => Icons.place_outlined,
        'event' => Icons.star_outline_rounded,
        'thing' => Icons.favorite_outline_rounded,
        _ => Icons.calendar_today_outlined,
      };

  Widget _itemRow(
      BuildContext context, MemoryItem item, BankCategoryConfig cfg) {
    final l = AppLocalizations.of(context);
    final meta = _meta(l, item);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        _photo(item, cfg),
        const SizedBox(width: 10),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.title.isEmpty ? '—' : item.title,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            if (meta.isNotEmpty)
              Text(meta,
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: OmegaPalette.slate)),
          ]),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () =>
              ref.read(memoryBankActionsProvider).remove(item),
          child: const Padding(
            padding: EdgeInsets.all(6),
            child:
                Icon(Icons.close, size: 16, color: OmegaPalette.slate),
          ),
        ),
      ]),
    );
  }

  Widget _photo(MemoryItem item, BankCategoryConfig cfg) {
    const size = 44.0;
    final radius = BorderRadius.circular(12);
    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: OmegaPalette.bg,
        borderRadius: radius,
        border: Border.all(color: OmegaPalette.border),
      ),
      alignment: Alignment.center,
      child: Text(cfg.defaultEmoji, style: const TextStyle(fontSize: 20)),
    );
    final path = item.photoPath;
    if (path == null) return fallback;
    if (item.isAsset) {
      return ClipRRect(
        borderRadius: radius,
        child: Image.asset(item.assetPath!,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => fallback),
      );
    }
    if (item.local) {
      final local = devicePathImage(path);
      if (local == null) return fallback;
      return ClipRRect(
        borderRadius: radius,
        child: Image(
            image: local,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => fallback),
      );
    }
    final url = ref.watch(memoryPhotoUrlProvider(path)).value;
    if (url == null) return fallback;
    return ClipRRect(
      borderRadius: radius,
      child: Image.network(url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback),
    );
  }
}

/// "5 Jan 2026" style, month names localized like the prototype's
/// formatDate().
String formatBankDate(AppLocalizations l, String iso) {
  final d = DateTime.tryParse(iso);
  if (d == null) return iso;
  final months = l.localeName == 'ar'
      ? const [
          'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
          'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
        ]
      : const [
          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
        ];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}
