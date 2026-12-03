import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/state/prefs.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../ai_analysis/domain/analysis.dart';
import '../../ai_analysis/presentation/widgets/flow_bits.dart';
import '../../home/presentation/widgets/home_cards.dart' show skillName;
import '../../onboarding/presentation/widgets/setup_widgets.dart' show dayLabel;
import '../../profile/data/profile_controller.dart';
import '../data/purchase_gate.dart';
import '../data/schedule_repository.dart';
import '../domain/week_schedule.dart';

const _premium = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF8B5CF6), Color(0xFF3B82F6), Color(0xFF0E9487)],
  stops: [0, 0.5, 1],
);
const _gold = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
);

void _back(BuildContext c) =>
    c.canPop() ? c.pop() : c.go(Routes.home);

/// weekly-schedule.html: paywall view (locked) and schedule view (unlocked).
/// Payment is out of scope: "Subscribe Now" only navigates to the payment
/// route when it exists (see [Routes.payment]); the unlock seam is
/// [purchaseGateProvider].
class WeeklyScheduleScreen extends ConsumerWidget {
  const WeeklyScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unlocked = ref.watch(purchaseGateProvider);
    return unlocked ? const _Schedule() : const _Paywall();
  }
}

class _Paywall extends ConsumerWidget {
  const _Paywall();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    String up(String s) => ar ? s : s.toUpperCase();
    final features = [l.wsFeature1, l.wsFeature2, l.wsFeature3, l.wsFeature4];
    return FlowScaffold(
      back: () => _back(context),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeUp(
            delayMs: 850,
            durationMs: 700,
            dy: 20,
            child: _GradientButton(
              gradient: _premium,
              shadow: OmegaPalette.purple.withValues(alpha: 0.35),
              label: l.wsSubscribe,
              bold: true,
              onTap: () {
                // Payment UI only: the screen simulates the purchase and
                // unlocks through purchaseGateProvider (the seam).
                context.push(Routes.payment);
              },
            ),
          ),
          const SizedBox(height: 10),
          FadeUp(
            delayMs: 950,
            durationMs: 700,
            dy: 0,
            child: TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                foregroundColor: OmegaPalette.slate,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                ref
                    .read(sharedPrefsProvider)
                    .setBool('omega_weekly_plan_skipped', true);
                context.go(Routes.home);
              },
              child: Text(l.wsSkip,
                  style: const TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        children: [
          Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutBack,
              builder: (_, v, c) => Opacity(
                opacity: v.clamp(0.0, 1.0),
                child: Transform.scale(scale: 0.6 + 0.4 * v, child: c),
              ),
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  gradient: _premium,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                        color: OmegaPalette.purple.withValues(alpha: 0.35),
                        blurRadius: 40,
                        offset: const Offset(0, 20)),
                  ],
                ),
                child: const Icon(Icons.lock_outline,
                    color: Colors.white, size: 44),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: FadeUp(
              delayMs: 350,
              dy: 10,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  gradient: _gold,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                        color: OmegaPalette.warning.withValues(alpha: 0.35),
                        blurRadius: 20,
                        offset: const Offset(0, 8)),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bolt, size: 13, color: Colors.white),
                    const SizedBox(width: 6),
                    Text(up(l.wsPremiumBadge),
                        style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 0.8)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: FadeUp(
              delayMs: 450,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 300),
                child: Text(l.wsPaywallTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: OmegaPalette.navy,
                        letterSpacing: -0.5,
                        height: 1.25)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: FadeUp(
              delayMs: 550,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 300),
                child: Text(l.wsPaywallDesc,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 13,
                        color: OmegaPalette.slate,
                        height: 1.6)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: FadeUp(
              delayMs: 650,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: context.tokens.rXl,
                    border:
                        Border.all(color: OmegaPalette.border, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                          color: OmegaPalette.navy.withValues(alpha: 0.04),
                          blurRadius: 24,
                          offset: const Offset(0, 8)),
                    ],
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < features.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        Row(children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              gradient: context.tokens.brandGradient,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                    color: OmegaPalette.primary
                                        .withValues(alpha: 0.25),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4)),
                              ],
                            ),
                            child: const Icon(Icons.check,
                                size: 11, color: Colors.white),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(features[i],
                                style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                    color: OmegaPalette.navy,
                                    height: 1.4)),
                          ),
                        ]),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: FadeUp(
              delayMs: 750,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        OmegaPalette.purple.withValues(alpha: 0.08),
                        OmegaPalette.primary.withValues(alpha: 0.06),
                      ],
                    ),
                    borderRadius: context.tokens.rXl,
                    border: Border.all(
                        color: OmegaPalette.purple.withValues(alpha: 0.3),
                        width: 1.5),
                  ),
                  child: Column(
                    children: [
                      Text(up(l.wsPriceLabel),
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: OmegaPalette.purple,
                              letterSpacing: 0.6)),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          ShaderMask(
                            shaderCallback: (r) => _premium.createShader(
                                Rect.fromLTWH(0, 0, r.width, r.height)),
                            child: const Text(r'$4.99',
                                style: TextStyle(
                                    fontSize: 34,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: -1.5,
                                    height: 1)),
                          ),
                          const SizedBox(width: 4),
                          Text(l.wsPricePeriod,
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: OmegaPalette.slate)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(l.wsPriceNote,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              color: OmegaPalette.slate)),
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
}

class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.gradient,
    required this.shadow,
    required this.label,
    required this.onTap,
    this.bold = false,
  });
  final Gradient gradient;
  final Color shadow;
  final String label;
  final VoidCallback onTap;
  final bool bold;
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: context.tokens.rMd,
          boxShadow: [
            BoxShadow(color: shadow, blurRadius: 32, offset: const Offset(0, 14)),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: context.tokens.rMd,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 54),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(label,
                        style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                            color: Colors.white,
                            letterSpacing: 0.4)),
                  ),
                  const SizedBox(width: 8),
                  const _Arrow(),
                ],
              ),
            ),
          ),
        ),
      );
}

class _Arrow extends StatelessWidget {
  const _Arrow();
  @override
  Widget build(BuildContext context) => Icon(
        Directionality.of(context) == TextDirection.rtl
            ? Icons.arrow_back
            : Icons.arrow_forward,
        size: 16,
        color: Colors.white,
      );
}

class _Schedule extends ConsumerWidget {
  const _Schedule();

  static String? _lastSavedSignature;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final p = ref.watch(profileProvider);
    final plan = buildPriorities(p.skillScores,
        dailyMinutes: p.activeDailyMinutes,
        trainingDayCount: p.activeDays.length);
    final week = buildSchedule(plan: plan, trainingDays: p.activeDays);
    // Keep the schedules table in sync (cross-device + parent dashboard).
    // Fire-and-forget; the screen renders from local state either way.
    // Guarded so rebuilds do not re-write an unchanged plan.
    final sig =
        '${p.currentPerson?.id}|${p.activeDays.join(',')}|${plan.map((e) => '${e.skill}:${e.rank}:${e.sessions}:${e.minutes}').join(',')}';
    if (sig != _lastSavedSignature) {
      _lastSavedSignature = sig;
      ref
          .read(scheduleRepositoryProvider)
          .save(
            days: p.activeDays,
            plan: [
              for (final pr in plan)
                {
                  'key': pr.skill,
                  'rank': pr.rank,
                  'sessions': pr.sessions,
                  'minutes': pr.minutes,
                },
            ],
            personId: p.currentPerson?.id,
          )
          .catchError((_) {});
    }
    final today = DateTime.now().weekday % 7; // Sunday = 0
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return FlowScaffold(
      back: () => _back(context),
      bottom: FlowButton(
          label: l.wsGoHome, delayMs: 0, onPressed: () => context.go(Routes.home)),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          FadeUp(
            delayMs: 100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    gradient: _gold,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                          color: OmegaPalette.warning.withValues(alpha: 0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 6)),
                    ],
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.bolt, size: 11, color: Colors.white),
                    const SizedBox(width: 6),
                    Text(ar ? l.wsUnlockedBadge : l.wsUnlockedBadge.toUpperCase(),
                        style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 0.6)),
                  ]),
                ),
                const SizedBox(height: 4),
                Text(l.wsHeaderTitle,
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: OmegaPalette.navy,
                        letterSpacing: -0.4,
                        height: 1.2)),
                const SizedBox(height: 4),
                Text(l.wsHeaderSub,
                    style: const TextStyle(
                        fontSize: 13, color: OmegaPalette.slate, height: 1.5)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          FadeUp(
            delayMs: 250,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _Stat(
                      icon: Icons.calendar_today_outlined,
                      accent: context.tokens.brandGradient,
                      iconGradient: const LinearGradient(colors: [
                        Color(0xFF0E9487),
                        Color(0xFF2EC4B6),
                      ]),
                      value: week.totalSessions,
                      unit: l.planPerWeek('').replaceAll(RegExp(r'^\s+'), ''),
                      label: l.wsSessionsLabel,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Stat(
                      icon: Icons.schedule,
                      accent: _gold,
                      iconGradient: _gold,
                      value: week.totalMinutes,
                      unit: l.planMin('').trim(),
                      label: l.wsMinutesLabel,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          FlowSectionHead(l.wsSection, delayMs: 400),
          const SizedBox(height: 14),
          for (var i = 0; i < week.days.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            FadeUp(
              delayMs: 450 + i * 50,
              durationMs: 500,
              dy: 14,
              child: _DayCard(
                  day: week.days[i], isToday: week.days[i].index == today),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.accent,
    required this.iconGradient,
    required this.value,
    required this.unit,
    required this.label,
  });
  final IconData icon;
  final Gradient accent, iconGradient;
  final int value;
  final String unit, label;
  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: OmegaPalette.border, width: 1.5),
        ),
        child: Stack(
          children: [
            PositionedDirectional(
              top: 0,
              bottom: 0,
              start: 0,
              child: Container(
                  width: 3, decoration: BoxDecoration(gradient: accent)),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      gradient: iconGradient,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(icon, size: 15, color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text('$value',
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: OmegaPalette.navy,
                              letterSpacing: -0.8,
                              height: 1)),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(unit,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: OmegaPalette.slate)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(ar ? label : label.toUpperCase(),
                      style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: OmegaPalette.slate,
                          letterSpacing: 0.3)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.day, required this.isToday});
  final DayPlan day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final rest = day.isRest;
    final inner = Row(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 46),
          child: Center(
            child: Text(
                ar ? dayLabel(l, day.key) : dayLabel(l, day.key).toUpperCase(),
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: isToday ? OmegaPalette.primary : OmegaPalette.slate)),
          ),
        ),
        const SizedBox(width: 12),
        Container(width: 1, height: 34, color: OmegaPalette.border),
        const SizedBox(width: 12),
        if (rest)
          Expanded(
            child: Opacity(
              opacity: 0.6,
              child: Row(children: [
                const Text('\u{1F634}', style: TextStyle(fontSize: 18, height: 1)),
                const SizedBox(width: 8),
                Text(l.wsRestDay,
                    style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                        color: OmegaPalette.slate)),
              ]),
            ),
          )
        else ...[
          Expanded(
            child: Column(
              children: [
                for (var i = 0; i < day.sessions.length; i++) ...[
                  if (i > 0) const SizedBox(height: 6),
                  _SessionRow(day.sessions[i]),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: OmegaPalette.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.schedule, size: 11, color: OmegaPalette.primary),
              const SizedBox(width: 4),
              Text(l.planMin('${day.minutes}'),
                  style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: OmegaPalette.primary)),
            ]),
          ),
        ],
      ],
    );

    final card = Container(
      padding: EdgeInsets.fromLTRB(14, isToday ? 18 : 12, 14, 12),
      decoration: BoxDecoration(
        // Today sits on the gradient frame, so its own fill must be opaque.
        color: rest && !isToday
            ? OmegaPalette.primary.withValues(alpha: 0.03)
            : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: rest
            ? Border.all(color: OmegaPalette.border, width: 1.5)
            : isToday
                ? null
                : Border.all(color: OmegaPalette.border, width: 1.5),
      ),
      child: inner,
    );
    if (!isToday) return card;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            gradient: context.tokens.brandGradient,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                  color: OmegaPalette.primary.withValues(alpha: 0.28),
                  blurRadius: 32,
                  offset: const Offset(0, 12)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: card,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            gradient: context.tokens.brandGradient,
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(10)),
            boxShadow: [
              BoxShadow(
                  color: OmegaPalette.primary.withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4)),
            ],
          ),
          child: Text(ar ? l.wsToday : l.wsToday.toUpperCase(),
              style: const TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.6)),
        ),
      ],
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow(this.s);
  final SessionSlot s;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        SkillBadge(s.skill, size: 26, iconSize: 13),
        const SizedBox(width: 8),
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(skillName(l, s.skill),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: OmegaPalette.navy,
                        letterSpacing: -0.1)),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: OmegaPalette.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(l.planMin('${s.minutes}'),
                    style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: OmegaPalette.primary)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
