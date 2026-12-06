import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/theme/omega_tokens.dart';
import '../../domain/session_plan.dart';

IconData skillIcon(String key) => switch (key) {
      'memory' => Icons.psychology_outlined,
      'attention' => Icons.gps_fixed,
      'problem' => Icons.forum_outlined,
      'visual' => Icons.visibility_outlined,
      _ => Icons.hub_outlined,
    };

String skillName(AppLocalizations l, String key) => switch (key) {
      'memory' => l.skillMemory,
      'attention' => l.skillAttention,
      'problem' => l.skillProblem,
      'visual' => l.skillVisual,
      _ => l.skillReasoning,
    };

/// Shared gradient card chrome with the two white radial glows of
/// `.hero-card::before/::after`.
class GradientHeroShell extends StatelessWidget {
  const GradientHeroShell({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
  });
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget glow(double size, double a) => IgnorePointer(
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                Colors.white.withValues(alpha: a),
                Colors.transparent,
              ], stops: const [0, 0.7]),
            ),
          ),
        );
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: t.heroGradient,
        borderRadius: t.rXl,
        boxShadow: t.heroShadows,
      ),
      child: ClipRRect(
        borderRadius: t.rXl,
        child: Stack(
          children: [
            PositionedDirectional(top: -60, end: -40, child: glow(200, 0.2)),
            PositionedDirectional(bottom: -90, start: -44, child: glow(220, 0.12)),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

class _GlassBox extends StatelessWidget {
  const _GlassBox({required this.child, this.dashed = false, this.padding});
  final Widget child;
  final bool dashed;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding ?? const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: context.tokens.rMd,
          border: Border.all(color: Colors.white.withValues(alpha: dashed ? 0.3 : 0.18)),
        ),
        child: child,
      );
}

class WhiteActionButton extends StatelessWidget {
  const WhiteActionButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.color,
    this.icon = Icons.play_arrow_rounded,
    this.big = false,
  });
  final String label;
  final VoidCallback onTap;
  final Color color;
  final IconData icon;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    // Dark palette pins the label to the spec's button text color.
    final color = OmegaPalette.isDark ? OmegaPalette.onCardButtonText : this.color;
    return Material(
      color: OmegaPalette.onCardButton,
      borderRadius: t.rMd,
      elevation: 6,
      shadowColor: Colors.black.withValues(alpha: 0.15),
      child: InkWell(
        borderRadius: t.rMd,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: big ? 28 : 20, vertical: big ? 15 : 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 7),
              // Long labels shrink instead of overflowing a phone-width row.
              Flexible(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: big ? 15 : 13.5,
                        fontWeight: FontWeight.w800,
                        color: color)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `.hero-card`: today's workout (self + child modes).
class TodayHeroCard extends StatelessWidget {
  const TodayHeroCard({
    super.key,
    required this.sessions,
    required this.isChild,
    required this.name,
    required this.onStart,
    this.onStartAnyway,
  });
  final List<PlannedSession> sessions;
  final bool isChild;
  final String name;
  final VoidCallback onStart;

  /// Shown on a rest day, so a session can still be started.
  final VoidCallback? onStartAnyway;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final dir = Directionality.of(context);
    final total = sessions.fold<int>(0, (a, s) => a + s.minutes);
    final rest = sessions.isEmpty;

    final title = rest
        ? l.heroRestTitle
        : isChild
            ? l.heroTitleChild(name)
            : l.heroTitle;
    final sub = rest
        ? (isChild ? l.heroRestSubChild(name) : l.heroRestSub)
        : (isChild ? l.heroSubChild : l.heroSub);

    return GradientHeroShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(OmegaTokens.radiusPill),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.bolt, size: 12, color: Colors.white),
                          const SizedBox(width: 5),
                          Text(isChild ? l.heroTagChild(name) : l.heroTag,
                              style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(title,
                        style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.2)),
                    const SizedBox(height: 4),
                    Text(sub,
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.85))),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                ),
                child: rest
                  ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(dir == TextDirection.rtl ? 0 : math.pi)..rotateZ(-math.pi / 8.0),
                    child: const Icon(
                      Icons.nightlight_round,
                      color: Colors.white,
                      size: 32,
                    )
                  )
                : Icon(
                  isChild
                    ? Icons.visibility_outlined
                    : Icons.psychology_outlined,
                  color: Colors.white,
                  size: 32,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (rest) ...[
            _GlassBox(
              dashed: true,
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('😴', style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(isChild ? l.restDayTextChild(name) : l.restDayText,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                ],
              ),
            ),
            if (onStartAnyway != null) ...[
              const SizedBox(height: 12),
              Center(
                child: WhiteActionButton(
                  label: l.startAnyway,
                  color: t.accent,
                  onTap: onStartAnyway!,
                ),
              ),
            ],
          ]
          else ...[
            _GlassBox(
              child: Column(
                children: [
                  for (var i = 0; i < sessions.length; i++) ...[
                    if (i > 0)
                      Divider(height: 17, color: Colors.white.withValues(alpha: 0.12)),
                    Row(
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(skillIcon(sessions[i].skill),
                              size: 14, color: Colors.white),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(skillName(l, sessions[i].skill),
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white)),
                        ),
                        Text('${sessions[i].minutes} ${l.heroTotalUnit}',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.white.withValues(alpha: 0.9))),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.heroTotalLabel,
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withValues(alpha: 0.75))),
                    Text('$total ${l.heroTotalUnit}',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                  ],
                ),
                ),
                const SizedBox(width: 10),
                WhiteActionButton(
                  label: isChild ? l.startLabel : l.startLabel,
                  color: t.accent,
                  onTap: onStart,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// `.assess-hero`: shown until the first assessment result exists.
class AssessHero extends StatelessWidget {
  const AssessHero({super.key, required this.title, required this.onStart});
  final String title;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GradientHeroShell(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.5),
            ),
            child: const Icon(Icons.psychology_outlined, color: Colors.white, size: 38),
          ),
          const SizedBox(height: 14),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white, height: 1.25)),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 290),
            child: Text(l.assessHeroDesc,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    height: 1.55,
                    color: Colors.white.withValues(alpha: 0.9))),
          ),
          const SizedBox(height: 18),
          WhiteActionButton(
            label: l.assessBtnLabel,
            color: OmegaPalette.primary,
            icon: Icons.arrow_forward,
            big: true,
            onTap: onStart,
          ),
        ],
      ),
    );
  }
}

/// `.memory-hero`: memory-care mode, replaces the whole workout section.
class MemoryHero extends StatelessWidget {
  const MemoryHero({
    super.key,
    required this.title,
    required this.sub,
    required this.cta,
    required this.onStart,
  });
  final String title;
  final String sub;
  final String cta;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return GradientHeroShell(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.5),
            ),
            child: const Text('💭', style: TextStyle(fontSize: 38)),
          ),
          const SizedBox(height: 14),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 23, fontWeight: FontWeight.w800, color: Colors.white, height: 1.25)),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 290),
            child: Text(sub,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    height: 1.55,
                    color: Colors.white.withValues(alpha: 0.92))),
          ),
          const SizedBox(height: 18),
          WhiteActionButton(
            label: cta,
            color: OmegaPalette.purple,
            icon: Icons.mic_none_rounded,
            big: true,
            onTap: onStart,
          ),
        ],
      ),
    );
  }
}

/// `.section-title` with the accent marker.
class SectionHead extends StatelessWidget {
  const SectionHead({super.key, required this.title, this.action});
  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                width: 3,
                height: 14,
                decoration: BoxDecoration(
                  gradient: context.tokens.accentGradient,
                  borderRadius: BorderRadius.circular(OmegaTokens.radiusPill),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(title,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700, color: OmegaPalette.navy)),
              ),
            ],
          ),
        ),
        if (action != null) action!,
      ],
    );
  }
}

/// White card with the 4px accent strip on top (`.progress-card::before`).
class StripCard extends StatelessWidget {
  const StripCard({super.key, required this.child, this.gradient, this.borderColor});
  final Widget child;
  final Gradient? gradient;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      decoration: BoxDecoration(
        color: OmegaPalette.card,
        borderRadius: t.rXl,
        border: Border.all(color: borderColor ?? OmegaPalette.border, width: 1.5),
        boxShadow: t.softShadow,
      ),
      child: ClipRRect(
        borderRadius: t.rXl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 4,
              decoration: BoxDecoration(gradient: gradient ?? t.accentGradient),
            ),
            Padding(padding: const EdgeInsets.all(16), child: child),
          ],
        ),
      ),
    );
  }
}

class SkillBars extends StatelessWidget {
  const SkillBars({super.key, required this.scores});
  final Map<String, int> scores;

  String _level(AppLocalizations l, int lv) => switch (lv) {
        1 => l.levelBeginner,
        2 => l.levelLearning,
        3 => l.levelIntermediate,
        4 => l.levelAdvanced,
        _ => l.levelExpert,
      };

  // Prototype getScoreClass: >=70 high, >=40 mid, else low.
  static (Color, List<Color>) _band(int score) => score >= 70
      ? (OmegaPalette.success, const [Color(0xFF22C55E), Color(0xFF4ADE80)])
      : score >= 40
          ? (OmegaPalette.warning, const [Color(0xFFFBBF24), Color(0xFFF59E0B)])
          : (OmegaPalette.error, const [Color(0xFFEF4444), Color(0xFFF87171)]);

  // Prototype .skill-bar-icon gradients and .level-badge.lvl1..5 colours.
  static List<Color> _iconGrad(String k) => switch (k) {
        'memory' => const [Color(0xFF0E9487), Color(0xFF2EC4B6)],
        'problem' => const [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
        'visual' => const [Color(0xFF2EC4B6), Color(0xFF8B5CF6)],
        'attention' => const [Color(0xFFEF4444), Color(0xFFFBBF24)],
        _ => const [Color(0xFF3B82F6), Color(0xFFEC4899)],
      };

  static Color _lvlColor(int lv) => switch (lv) {
        1 => OmegaPalette.error,
        2 => const Color(0xFFB45309),
        3 => OmegaPalette.blue,
        4 => OmegaPalette.primary,
        _ => OmegaPalette.purple,
      };

  Widget _badge(AppLocalizations l, int lv) {
    final c = _lvlColor(lv);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: lv == 5 ? null : (lv == 2 ? OmegaPalette.warning : c).withValues(alpha: 0.14),
        gradient: lv == 5
            ? LinearGradient(colors: [
                OmegaPalette.purple.withValues(alpha: 0.18),
                OmegaPalette.blue.withValues(alpha: 0.15),
              ])
            : null,
        borderRadius: BorderRadius.circular(OmegaTokens.radiusPill),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.star_rounded, size: 10, color: c),
        const SizedBox(width: 3),
        Text(_level(l, lv),
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: c)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        for (final k in const ['memory', 'attention', 'problem', 'visual', 'reasoning'])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: _iconGrad(k)),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Icon(skillIcon(k), size: 13, color: Colors.white),
                    ),
                    const SizedBox(width: 8),
                    // Shrinks a long name (Problem Solving) instead of
                    // cutting it with an ellipsis next to the badge.
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(skillName(l, k),
                            maxLines: 1,
                            style: const TextStyle(
                                fontSize: 12.5, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (scores[k] != null) _badge(l, levelFromAccuracy(scores[k]!)),
                    const Spacer(),
                    Text(
                      scores[k] == null ? '–' : '${scores[k]}%',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: scores[k] == null ? null : _band(scores[k]!).$1),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(OmegaTokens.radiusPill),
                  child: SizedBox(
                    height: 6,
                    child: Stack(
                      children: [
                        Container(color: OmegaPalette.primary.withValues(alpha: 0.08)),
                        TweenAnimationBuilder<double>(
                          tween: Tween(end: (scores[k] ?? 0) / 100),
                          duration: const Duration(milliseconds: 1200),
                          curve: const Cubic(0.65, 0, 0.35, 1),
                          builder: (_, v, __) => FractionallySizedBox(
                            alignment: AlignmentDirectional.centerStart,
                            widthFactor: v.clamp(0.0, 1.0),
                            // Tight height: a childless DecoratedBox under
                            // the Stack's loose constraints is 0 px tall.
                            heightFactor: 1,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                      colors: _band(scores[k] ?? 0).$2)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
