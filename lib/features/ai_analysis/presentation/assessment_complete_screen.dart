import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../profile/data/profile_controller.dart';
import 'widgets/flow_bits.dart';

/// assessment-complete.html
class AssessmentCompleteScreen extends ConsumerStatefulWidget {
  const AssessmentCompleteScreen({super.key});
  @override
  ConsumerState<AssessmentCompleteScreen> createState() => _State();
}

class _State extends ConsumerState<AssessmentCompleteScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _confetti = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 5200))
    ..forward();

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scores = ref.watch(profileProvider).skillScores;
    final reduce = MediaQuery.of(context).disableAnimations;
    return FlowScaffold(
      overlay: reduce
          ? null
          : IgnorePointer(
              child: AnimatedBuilder(
                animation: _confetti,
                builder: (_, __) => CustomPaint(
                    painter: _ConfettiPainter(_confetti.value)),
              ),
            ),
      bottom: FlowButton(
          label: l.cmpNext,
          onPressed: () => context.go(Routes.aiAnalysis)),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          const _Hero(),
          const SizedBox(height: 14),
          const FadeUp(delayMs: 700, child: _AiNote()),
          const SizedBox(height: 14),
          FlowSectionHead(l.cmpSection, delayMs: 850, trailing: _Count(l.cmpCount)),
          const SizedBox(height: 14),
          SkillGrid(scores: scores, firstDelayMs: 950, barDelayMs: 1400),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: BoxDecoration(
          color: OmegaPalette.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(text,
            style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: OmegaPalette.slate)),
      );
}

class _Hero extends StatelessWidget {
  const _Hero();
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    return Column(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutBack,
          builder: (_, v, c) => Opacity(
            opacity: v.clamp(0.0, 1.0),
            child: Transform.scale(scale: 0.4 + 0.6 * v, child: c),
          ),
          child: Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: t.brandGradient,
              boxShadow: [
                BoxShadow(
                    color: OmegaPalette.primary.withValues(alpha: 0.35),
                    blurRadius: 32,
                    offset: const Offset(0, 12)),
              ],
            ),
            child: const Icon(Icons.check_rounded, color: Colors.white, size: 46),
          ),
        ),
        const SizedBox(height: 12),
        FadeUp(
          delayMs: 400,
          child: Text(l.cmpTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: OmegaPalette.navy,
                  letterSpacing: -0.5,
                  height: 1.2)),
        ),
        const SizedBox(height: 12),
        FadeUp(
          delayMs: 550,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(l.cmpDesc,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 13.5, color: OmegaPalette.slate, height: 1.6)),
          ),
        ),
      ],
    );
  }
}

class _AiNote extends StatelessWidget {
  const _AiNote();
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.all(16).copyWith(top: 14, bottom: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            OmegaPalette.purple.withValues(alpha: 0.10),
            OmegaPalette.blue.withValues(alpha: 0.10),
          ],
        ),
        border: Border.all(
            color: OmegaPalette.purple.withValues(alpha: 0.25), width: 1.5),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              gradient: t.brandGradient,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                    color: OmegaPalette.purple.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6)),
              ],
            ),
            child: const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(l.cmpAiText,
                style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: OmegaPalette.navy,
                    height: 1.5)),
          ),
          const BounceDots(color: OmegaPalette.purple),
        ],
      ),
    );
  }
}

/// Three dots from `.ai-dots` / `.spinner` (`dotBounce`).
class BounceDots extends StatefulWidget {
  const BounceDots({super.key, required this.color});
  final Color color;
  @override
  State<BounceDots> createState() => _BounceDotsState();
}

class _BounceDotsState extends State<BounceDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200))
    ..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, __) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 3),
              _dot((_c.value - i * 0.125) % 1.0),
            ],
          ],
        ),
      );

  Widget _dot(double p) {
    // 0-60%: rest; 30%: peak (matches the keyframes loosely).
    final peak = p < 0.6 ? sin(p / 0.6 * pi) : 0.0;
    return Transform.translate(
      offset: Offset(0, -4 * peak),
      child: Opacity(
        opacity: 0.4 + 0.6 * peak,
        child: Container(
            width: 4,
            height: 4,
            decoration:
                BoxDecoration(color: widget.color, shape: BoxShape.circle)),
      ),
    );
  }
}

class _Piece {
  _Piece(Random r, [this.delay = 0])
      : x = r.nextDouble(),
        y0 = -(10 + r.nextDouble() * 400),
        w = 5 + r.nextDouble() * 6,
        h = 6 + r.nextDouble() * 8,
        color = _colors[r.nextInt(_colors.length)],
        rot = r.nextDouble() * pi * 2,
        vRot = (r.nextDouble() - 0.5) * 0.15,
        vy = 1.5 + r.nextDouble() * 2.5,
        vx = (r.nextDouble() - 0.5) * 1.5,
        circle = r.nextDouble() < 0.3;
  final double x, y0, w, h, rot, vRot, vy, vx, delay;
  final Color color;
  final bool circle;
  static const _colors = [
    Color(0xFF0E9487), Color(0xFF2EC4B6), Color(0xFF3B82F6), Color(0xFF8B5CF6),
    Color(0xFFFBBF24), Color(0xFFF59E0B), Color(0xFFEC4899), Color(0xFF22C55E),
  ];
}

/// Closed-form version of the canvas confetti: 90 pieces at 0s, 60 at 0.8s,
/// 60fps frame steps from `drawConfetti` (gravity 0.02, drag 0.995).
class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t);
  final double t; // 0..1 over 5.2s
  static final _pieces = () {
    final r = Random(7);
    return [
      for (var i = 0; i < 90; i++) _Piece(r),
      for (var i = 0; i < 60; i++) _Piece(r, 0.8 / 5.2),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final secs = t * 5.2;
    for (final p in _pieces) {
      final f = ((secs - p.delay * 5.2) * 60).floor();
      if (f < 0) continue;
      final vy = p.vy + 0.02 * f;
      final y = p.y0 + p.vy * f + 0.01 * f * (f - 1);
      final drag = pow(0.995, f).toDouble();
      final x = p.x * size.width + p.vx * (1 - drag) / 0.005;
      if (y > size.height + 20 || vy.isNaN) continue;
      var opacity = 1.0;
      if (y > size.height * 0.7) {
        opacity = 1 - 0.008 * ((y - size.height * 0.7) / max(vy, 1));
      }
      if (opacity <= 0 || y < -20) continue;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.rot + p.vRot * f);
      final paint = Paint()..color = p.color.withValues(alpha: opacity.clamp(0.0, 1.0));
      if (p.circle) {
        canvas.drawCircle(Offset.zero, p.w / 2, paint);
      } else {
        canvas.drawRect(
            Rect.fromCenter(center: Offset.zero, width: p.w, height: p.h), paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
