import '../../../core/widgets/person_avatar.dart';
import '../../games/presentation/games_section.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/omega_scaffold.dart';
import '../../../core/widgets/profile_avatar.dart';
import '../../../core/widgets/top_bar.dart';
import '../../profile/data/profile_controller.dart';
import '../../profile/domain/models.dart';
import '../domain/session_plan.dart';
import 'widgets/home_cards.dart';
import 'widgets/memory_card.dart';
import 'widgets/person_switcher_sheet.dart';
import 'widgets/trend_chart.dart';
import 'widgets/daily_checkin_sheet.dart';
import 'widgets/sleep_stress_prompt.dart';

/// Port of home.html, the hub. The three `body[data-view]` experiences are
/// driven by [viewModeProvider]; the Theme (incl. OmegaTokens) is swapped by
/// OmegaApp when the mode changes, so every widget below just reads
/// `context.tokens`.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting(AppLocalizations l) {
    final h = DateTime.now().hour;
    // Same bands as the prototype: afternoon 12-17, evening 17-05.
    if (h >= 12 && h < 17) return l.greetAfternoon;
    if (h >= 17 || h < 5) return l.greetEvening;
    return l.greetMorning;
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
          // Once-a-day sleep & stress survey prompt (renders nothing).
          const SleepStressPrompt(),
          // Daily "How are you doing today?" sheet (renders nothing).
          const DailyCheckinPrompt(),
          // ---- header -------------------------------------------------
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(22, 12, 22, 14),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      // Picture: opens the profile screen.
                      Semantics(
                        button: true,
                        label: l.profileTitle,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => context.push(Routes.profile),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                        // The owner's photo when set; otherwise the initial on
                        // the mode's accent gradient.
                        profile.currentPerson != null
                            ? PersonAvatar(
                                person: profile.currentPerson!, size: 46)
                            : profile.avatarPath == null &&
                                profile.avatarLocalPath == null
                            ? Container(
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
                                            color: OmegaPalette.purple
                                                .withValues(alpha: 0.3),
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
                              )
                            : ProfileAvatar(profile: profile, size: 46),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Name: opens the person switcher for caregivers.
                      Expanded(
                        child: InkWell(
                          borderRadius: t.rMd,
                          onTap: () => showPersonSwitcher(context),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  isCaregiver ? l.homeLabelCaring : l.homeLabelSelf,
                                  key: const Key('homeLabel'),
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
                                  const Icon(Icons.keyboard_arrow_down,
                                      size: 18, color: OmegaPalette.slate),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (profile.isCaregiver) ...[
                  HeaderIconButton(
                    label: l.pdParentBadge,
                    onTap: () => context.push(Routes.parentDashboard),
                    child: const Icon(Icons.family_restroom_outlined,
                        size: 17, color: OmegaPalette.navy),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          // ---- content ------------------------------------------------
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 40),
              children: [
                // "Good Evening, <name> 👋" (prototype .greet-row)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    l.greetLine(_greeting(l), firstName(shownName)),
                    key: const Key('homeGreeting'),
                    style: const TextStyle(
                        fontSize: 20,
                        height: 1.25,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: OmegaPalette.navy),
                  ),
                ),
                const SizedBox(height: 14),
                ..._content(context, ref, profile, mode, shownName),
                // Games are for fun and only show once the home is the real
                // home (not the "start your assessment" screen).
                if (mode == ViewMode.memory || profile.assessmentDone)
                  const GamesSection(),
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
          onStart: () => context.push(Routes.memoryPlay),
        ),
        // decorate(): offer to add assessment and training to this person.
        if (p.isCaregiver && p.currentPerson != null) ...[
          gap,
          MemoryBanner(
            emoji: '🧠',
            title: l.memBannerTrainTitle,
            sub: l.memBannerTrainSub,
            onTap: () {
              final c = p.currentPerson!;
              ref.read(profileProvider.notifier).updateCarePerson(CarePerson(
                    id: c.id,
                    name: c.name,
                    relation: c.relation,
                    age: c.age,
                    gender: c.gender,
                    careMode: CareMode.full,
                    photoPath: c.photoPath,
                    days: c.days,
                    dailyMinutes: c.dailyMinutes,
                  ));
            },
          ),
        ],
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
        onStart: () => context.push(Routes.exerciseInstructions),
        // Same destination: the session queue does not depend on the day.
        onStartAnyway: () => context.push(Routes.exerciseInstructions),
      ),
      gap,
      if (p.isCaregiver && p.currentPerson?.careMode == CareMode.full) ...[
        gap,
        MemoryBanner(
          emoji: '💜',
          title: l.memBannerFullTitle,
          sub: l.memBannerFullSub,
          onTap: () => context.push(Routes.memoryBank),
        ),
      ],
      gap,
      SectionHead(title: l.memorySectionTitle),
      gap,
      ..._memoryBank(context, ref, p),
      gap,
      SectionHead(
        title: l.progressSectionTitle,
        action: TextButton(
          onPressed: () => context.go(Routes.progress),
          child: Text(l.seeAllText),
        ),
      ),
      StripCard(child: SkillBars(scores: p.skillScores)),
      gap,
      SectionHead(title: l.chartSectionTitle),
      gap,
      const WeeklyTrendCard(),
      gap,
      Row(
        children: [
          Expanded(
            child: _QuickButton(
              icon: Icons.bar_chart_rounded,
              title: l.quickProgress,
              sub: l.quickProgressSub,
              onTap: () => context.go(Routes.progress),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _QuickButton(
              icon: Icons.calendar_today_outlined,
              title: l.quickSchedule,
              sub: l.quickScheduleSub,
              onTap: () => context.go(Routes.weeklySchedule),
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _memoryBank(BuildContext context, WidgetRef ref, ProfileState p) =>
      const [PersonalMemoryCard()];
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

/// First word of a display name, for the greeting line. Works for single
/// names, extra spaces and Arabic names (split on any whitespace).
String firstName(String full) {
  final parts = full.trim().split(RegExp(r'\s+'));
  return parts.first.isEmpty ? full.trim() : parts.first;
}
