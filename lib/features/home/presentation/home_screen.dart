import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/state/locale_controller.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/omega_scaffold.dart';
import '../../../core/widgets/top_bar.dart';
import '../../profile/data/profile_controller.dart';
import '../../profile/domain/models.dart';
import '../../voice_agent/data/voice_token_service.dart';
import '../domain/session_plan.dart';
import 'widgets/home_cards.dart';
import 'widgets/person_switcher_sheet.dart';

/// Port of home.html, the hub. The three `body[data-view]` experiences are
/// driven by [viewModeProvider]; the Theme (incl. OmegaTokens) is swapped by
/// OmegaApp when the mode changes, so every widget below just reads
/// `context.tokens`.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting(AppLocalizations l) {
    final h = DateTime.now().hour;
    if (h < 12) return l.greetMorning;
    if (h < 18) return l.greetAfternoon;
    return l.greetEvening;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider);
    final mode = ref.watch(viewModeProvider);
    final person = profile.currentPerson;
    final isCaregiver = profile.isCaregiver && person != null;
    final name = isCaregiver ? person.name : profile.userName;
    final shownName = name.isEmpty ? 'User' : name;
    final t = context.tokens;

    return OmegaScaffold(
      body: Column(
        children: [
          // ---- header -------------------------------------------------
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(22, 12, 22, 14),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: t.rMd,
                    onTap: profile.isCaregiver
                        ? () => showPersonSwitcher(context)
                        : null,
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: t.accentGradient,
                            shape: BoxShape.circle,
                            boxShadow: mode == ViewMode.self
                                ? null
                                : [
                                    BoxShadow(
                                      color: OmegaPalette.purple.withValues(alpha: 0.3),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                          ),
                          child: Text(
                            shownName.characters.first.toUpperCase(),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${_greeting(l)} 👋',
                                  style: Theme.of(context).textTheme.bodySmall),
                              Row(
                                children: [
                                  Flexible(
                                    child: ShaderMask(
                                      blendMode: BlendMode.srcIn,
                                      shaderCallback: (r) => t.textGradient
                                          .createShader(Rect.fromLTWH(0, 0, r.width, r.height)),
                                      child: Text(shownName,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontSize: 18, fontWeight: FontWeight.w800)),
                                    ),
                                  ),
                                  if (profile.isCaregiver)
                                    const Icon(Icons.keyboard_arrow_down,
                                        size: 18, color: OmegaPalette.slate),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                HeaderIconButton(
                  label: l.switchLanguage,
                  onTap: () => ref.read(localeProvider.notifier).toggle(),
                  child: Text(l.langCurrentLabel,
                      style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: OmegaPalette.primary)),
                ),
                const SizedBox(width: 6),
                HeaderIconButton(
                  label: l.settingsTitle,
                  onTap: () => _showSettings(context, ref),
                  child: const Icon(Icons.settings_outlined,
                      size: 17, color: OmegaPalette.navy),
                ),
              ],
            ),
          ),
          // ---- content ------------------------------------------------
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 40),
              children: [
                ..._content(context, ref, profile, mode, shownName),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _content(BuildContext context, WidgetRef ref, ProfileState p,
      ViewMode mode, String name) {
    final l = AppLocalizations.of(context);
    const gap = SizedBox(height: 14);
    final isChild = mode == ViewMode.child;

    // memory-care mode (caregiver + person.careMode == memory)
    if (mode == ViewMode.memory) {
      return [
        MemoryHero(
          title: l.memHeroTitleChild(name),
          sub: l.memHeroSubChild,
          cta: l.memStartLabelChild,
          onStart: () => _startVoice(context, ref),
        ),
        gap,
        SectionHead(title: l.memRecentTitle),
        gap,
        // STUB: session history (session_memories table) is not wired yet.
        StripCard(
          child: Text(l.memNoSessions,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall),
        ),
        gap,
        ..._memoryBank(context, ref, p),
      ];
    }

    // before the first assessment
    if (!p.assessmentDone) {
      return [
        AssessHero(
          title: isChild ? l.assessHeroTitleChild(name) : l.assessHeroTitle,
          onStart: () => context.push(Routes.assessmentIntro),
        ),
      ];
    }

    // after assessment
    final sessions = todaySessions(trainingDays: daysFor(p));
    return [
      TodayHeroCard(
        sessions: sessions,
        isChild: isChild,
        name: name,
        // STUB: exercise-instructions / exercise-play not ported.
        onStart: () => _stub(context),
      ),
      gap,
      SectionHead(title: l.memorySectionTitle),
      gap,
      ..._memoryBank(context, ref, p),
      gap,
      SectionHead(
        title: l.progressSectionTitle,
        action: TextButton(
          onPressed: () => _stub(context),
          child: Text(l.seeAllText),
        ),
      ),
      StripCard(child: SkillBars(scores: p.skillScores)),
      gap,
      SectionHead(title: l.chartSectionTitle),
      gap,
      // STUB: weekly chart needs session history.
      StripCard(
        child: Text(l.chartStub,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall),
      ),
      gap,
      Row(
        children: [
          Expanded(
            child: _QuickButton(
              icon: Icons.bar_chart_rounded,
              title: l.quickProgress,
              sub: l.quickProgressSub,
              onTap: () => _stub(context),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _QuickButton(
              icon: Icons.calendar_today_outlined,
              title: l.quickSchedule,
              sub: l.quickScheduleSub,
              onTap: () => context.push(Routes.weeklySchedule),
            ),
          ),
        ],
      ),
    ];
  }

  /// Empty-state card for the memory bank (`.memory-card`). The populated
  /// state needs personal-memory-bank, which is not ported.
  List<Widget> _memoryBank(BuildContext context, WidgetRef ref, ProfileState p) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    return [
      StripCard(
        gradient: t.heartGradient,
        borderColor: OmegaPalette.pink.withValues(alpha: 0.25),
        child: Column(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(gradient: t.heartGradient, borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.favorite, color: Colors.white),
            ),
            const SizedBox(height: 10),
            Text(l.memoryEmptyTitle, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(l.memoryEmptyText,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: OmegaPalette.pink,
                shape: RoundedRectangleBorder(borderRadius: t.rMd),
              ),
              onPressed: () => _stub(context),
              child: Text(l.memoryEmptyBtn),
            ),
          ],
        ),
      ),
    ];
  }

  void _stub(BuildContext context) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).stubNotice)));

  Future<void> _startVoice(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final svc = ref.read(voiceTokenServiceProvider);
    final m = ScaffoldMessenger.of(context);
    if (!svc.isAvailable) {
      m.showSnackBar(SnackBar(content: Text(l.voiceNotConfigured)));
      return;
    }
    try {
      await svc.fetchEphemeralToken();
      m.showSnackBar(SnackBar(content: Text(l.voiceTokenOk)));
    } catch (_) {
      m.showSnackBar(SnackBar(content: Text(l.genericError)));
    }
  }

  void _showSettings(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.settingsTitle, style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.logout, color: OmegaPalette.error),
                title: Text(l.signOut),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await ref.read(signOutAndResetProvider)();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickButton extends StatelessWidget {
  const _QuickButton({required this.icon, required this.title, required this.sub, required this.onTap});
  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: t.rLg,
        side: const BorderSide(color: OmegaPalette.border, width: 1.5),
      ),
      child: InkWell(
        borderRadius: t.rLg,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(gradient: t.accentGradient, borderRadius: t.rMd),
                child: Icon(icon, size: 18, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                    Text(sub,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
