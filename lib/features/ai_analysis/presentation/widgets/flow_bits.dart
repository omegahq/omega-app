import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/theme/omega_tokens.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/top_bar.dart';
import '../../../home/presentation/widgets/home_cards.dart'
    show skillIcon, skillName;

/// Score bands of the prototype (`getScoreClass`).
enum Band { high, mid, low }

Band bandOf(int s) => s >= 70
    ? Band.high
    : s >= 40
        ? Band.mid
        : Band.low;

Color bandColor(Band b) => switch (b) {
      Band.high => OmegaPalette.success,
      Band.mid => OmegaPalette.warning,
      Band.low => OmegaPalette.error,
    };

LinearGradient bandGradient(Band b) => switch (b) {
      Band.high => _lg(const Color(0xFF22C55E), const Color(0xFF4ADE80)),
      Band.mid => _lg(const Color(0xFFFBBF24), const Color(0xFFF59E0B)),
      Band.low => _lg(const Color(0xFFEF4444), const Color(0xFFF87171)),
    };

LinearGradient _lg(Color a, Color b) => LinearGradient(
    begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [a, b]);

/// `.skill-icon.<key>::before` gradients.
LinearGradient skillGradient(String key) => switch (key) {
      'memory' => _lg(const Color(0xFF0E9487), const Color(0xFF2EC4B6)),
      'attention' => _lg(const Color(0xFFEF4444), const Color(0xFFFBBF24)),
      'problem' => _lg(const Color(0xFF8B5CF6), const Color(0xFF3B82F6)),
      'visual' => _lg(const Color(0xFF2EC4B6), const Color(0xFF8B5CF6)),
      _ => _lg(const Color(0xFF3B82F6), const Color(0xFFEC4899)),
    };

class SkillBadge extends StatelessWidget {
  const SkillBadge(this.skill, {super.key, this.size = 30, this.iconSize = 16});
  final String skill;
  final double size, iconSize;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: skillGradient(skill),
          borderRadius: BorderRadius.circular(size * 0.3),
        ),
        child: Icon(skillIcon(skill), color: Colors.white, size: iconSize),
      );
}

/// Fade + 12px rise, as `fadeUp`, after [delayMs].
class FadeUp extends StatelessWidget {
  const FadeUp({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.durationMs = 600,
    this.dy = 12,
  });
  final Widget child;
  final int delayMs, durationMs;
  final double dy;

  @override
  Widget build(BuildContext context) {
    return _Delayed(
      delay: Duration(milliseconds: delayMs),
      builder: (ctx, shown) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: shown ? 1 : 0),
        duration: shown ? Duration(milliseconds: durationMs) : Duration.zero,
        curve: Curves.ease,
        builder: (_, v, c) => Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(0, dy * (1 - v)), child: c),
        ),
        child: child,
      ),
    );
  }
}

class _Delayed extends StatefulWidget {
  const _Delayed({required this.delay, required this.builder});
  final Duration delay;
  final Widget Function(BuildContext, bool) builder;
  @override
  State<_Delayed> createState() => _DelayedState();
}

class _DelayedState extends State<_Delayed> {
  bool _shown = false;
  Timer? _timer;
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _shown = true;
    } else {
      _timer = Timer(widget.delay, () {
        if (mounted) setState(() => _shown = true);
      });
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _shown);
}

/// Number that counts up with cubic ease-out (`animateNumber`).
class CountUp extends StatelessWidget {
  const CountUp(
      {super.key,
      required this.target,
      required this.style,
      this.delayMs = 100,
      this.durationMs = 1200});
  final int target;
  final TextStyle style;
  final int delayMs, durationMs;
  @override
  Widget build(BuildContext context) => _Delayed(
        delay: Duration(milliseconds: delayMs),
        builder: (_, shown) => TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: shown ? target.toDouble() : 0),
          duration: shown ? Duration(milliseconds: durationMs) : Duration.zero,
          curve: Curves.easeOutCubic,
          builder: (_, v, __) => Text('${v.round()}', style: style),
        ),
      );
}

/// `.screen` background + glass language toggle on the top row.
class FlowScaffold extends StatelessWidget {
  const FlowScaffold({
    super.key,
    required this.child,
    this.bottom,
    this.back,
    this.overlay,
  });
  final Widget child;
  final Widget? bottom;
  final VoidCallback? back;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OmegaPalette.bg,
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: OmegaPalette.backgroundGradient),
        child: Stack(
          children: [
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(-0.6, -0.8),
                    radius: 0.9,
                    colors: [Color(0x0F8B5CF6), Color(0x008B5CF6)],
                  ),
                ),
              ),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0.7, 0.8),
                    radius: 1.0,
                    colors: [Color(0x0D0E9487), Color(0x000E9487)],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 10, 22, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        back == null
                            ? const SizedBox(width: 44)
                            : OmegaBackButton(onTap: back),
                        const SizedBox(width: 44),
                      ],
                    ),
                  ),
                  Expanded(child: child),
                  if (bottom != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                      child: bottom,
                    ),
                ],
              ),
            ),
            if (overlay != null) Positioned.fill(child: overlay!),
          ],
        ),
      ),
    );
  }
}

/// `.btn-primary` with the delayed fade-up the result screens use.
class FlowButton extends StatelessWidget {
  const FlowButton(
      {super.key,
      required this.label,
      required this.onPressed,
      this.delayMs = 1300});
  final String label;
  final VoidCallback onPressed;
  final int delayMs;
  @override
  Widget build(BuildContext context) => FadeUp(
        delayMs: delayMs,
        durationMs: 700,
        dy: 20,
        child: GradientButton(label: label, onPressed: onPressed),
      );
}

class FlowSectionHead extends StatelessWidget {
  const FlowSectionHead(this.title,
      {super.key, this.trailing, this.gradient, this.delayMs = 0});
  final String title;
  final Widget? trailing;
  final Gradient? gradient;
  final int delayMs;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return FadeUp(
      delayMs: delayMs,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(children: [
              Container(
                width: 3,
                height: 14,
                decoration: BoxDecoration(
                  gradient: gradient ?? t.brandGradient,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(width: 8),
              Text(title,
                  style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: OmegaPalette.navy,
                      letterSpacing: 0.2)),
            ]),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

/// `.skill-card`: icon + name, big score, thin bar.
class SkillScoreCard extends StatelessWidget {
  const SkillScoreCard({
    super.key,
    required this.skill,
    required this.score,
    required this.delayMs,
    required this.barDelayMs,
  });
  final String skill;
  final int score;
  final int delayMs, barDelayMs;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final band = bandOf(score);
    return FadeUp(
      delayMs: delayMs,
      durationMs: 500,
      dy: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: OmegaPalette.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: OmegaPalette.border, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              SkillBadge(skill),
              const SizedBox(width: 8),
              Expanded(
                child: Text(skillName(l, skill),
                    maxLines: 2,
                    style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        color: OmegaPalette.navy)),
              ),
            ]),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                CountUp(
                  target: score,
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                      height: 1,
                      color: bandColor(band),
                      fontFeatures: const [FontFeature.tabularFigures()]),
                ),
                const SizedBox(width: 3),
                Text('%',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: OmegaPalette.slate)),
              ],
            ),
            const SizedBox(height: 10),
            _Bar(score: score, band: band, delayMs: barDelayMs),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.score, required this.band, required this.delayMs});
  final int score;
  final Band band;
  final int delayMs;
  @override
  Widget build(BuildContext context) => _Delayed(
        delay: Duration(milliseconds: delayMs),
        builder: (_, shown) => Container(
          height: 5,
          decoration: BoxDecoration(
            color: OmegaPalette.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(999),
          ),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: shown ? score / 100 : 0),
            duration:
                shown ? const Duration(milliseconds: 1200) : Duration.zero,
            curve: const Cubic(0.65, 0, 0.35, 1),
            builder: (_, v, __) => Align(
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: v.clamp(0.0, 1.0),
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: bandGradient(band),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

/// Two-column grid whose rows size to their content (no fixed aspect ratio).
class SkillGrid extends StatelessWidget {
  const SkillGrid(
      {super.key,
      required this.scores,
      required this.firstDelayMs,
      required this.barDelayMs});
  final Map<String, int> scores;
  final int firstDelayMs, barDelayMs;

  @override
  Widget build(BuildContext context) {
    const keys = ['memory', 'attention', 'problem', 'visual', 'reasoning'];
    Widget card(int i) => Expanded(
          child: SkillScoreCard(
            skill: keys[i],
            score: scores[keys[i]] ?? 0,
            delayMs: firstDelayMs + i * 50,
            barDelayMs: barDelayMs,
          ),
        );
    return Column(
      children: [
        for (var r = 0; r < keys.length; r += 2) ...[
          if (r > 0) const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                card(r),
                const SizedBox(width: 10),
                if (r + 1 < keys.length) card(r + 1) else const Spacer(),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
