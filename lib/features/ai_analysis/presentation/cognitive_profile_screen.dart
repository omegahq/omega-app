import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../home/presentation/widgets/home_cards.dart' show skillName;
import '../../profile/data/profile_controller.dart';
import '../../profile/domain/models.dart';
import '../data/ai_analysis_repository.dart';
import '../domain/analysis.dart';
import 'widgets/flow_bits.dart';

/// cognitive-profile.html
///
/// Addition not in the prototype: when the AI service produced text, an
/// "AI Summary" card (overall summary + tips) is shown at the bottom, and when
/// it did not, one muted line says so. Nothing else changes.
class CognitiveProfileScreen extends ConsumerWidget {
  const CognitiveProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final p = ref.watch(profileProvider);
    final report = ref.watch(analysisProvider);
    final scores = p.skillScores;
    final overall = overallScore(scores);
    final ranked = [...skillKeys]..sort((a, b) {
        final c = (scores[b] ?? 0).compareTo(scores[a] ?? 0);
        return c != 0 ? c : skillKeys.indexOf(a).compareTo(skillKeys.indexOf(b));
      });
    final strengths = ranked.take(2).toList();
    final needs = ranked.reversed.take(2).toList();
    final name = p.isCaregiver
        ? (p.currentPerson?.name ?? p.userName)
        : p.userName;

    return FlowScaffold(
      back: () => context.go(Routes.home),
      bottom: FlowButton(
          label: l.profNext,
          delayMs: 1000,
          onPressed: () => context.go(Routes.personalizedPlan)),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          FadeUp(
            delayMs: 100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.profGreet,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: OmegaPalette.slate,
                        letterSpacing: 0.2)),
                const SizedBox(height: 4),
                ShaderMask(
                  shaderCallback: (r) => context.tokens.textGradient
                      .createShader(Rect.fromLTWH(0, 0, r.width, r.height)),
                  child: Text(name.isEmpty ? 'User' : name,
                      style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.5,
                          height: 1.15)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FadeUp(
            delayMs: 250,
            dy: 14,
            child: _OverallCard(score: overall),
          ),
          const SizedBox(height: 16),
          FlowSectionHead(l.profSkills, delayMs: 400),
          const SizedBox(height: 16),
          SkillGrid(scores: scores, firstDelayMs: 450, barDelayMs: 900),
          const SizedBox(height: 16),
          FlowSectionHead(l.profStrengths,
              delayMs: 700, gradient: bandGradient(Band.high)),
          const SizedBox(height: 16),
          for (var i = 0; i < strengths.length; i++) ...[
            _Highlight(
                skill: strengths[i],
                score: scores[strengths[i]] ?? 0,
                tag: l.profTopSkill,
                strength: true,
                delayMs: 750 + i * 50),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 6),
          FlowSectionHead(l.profNeeds,
              delayMs: 900, gradient: bandGradient(Band.mid)),
          const SizedBox(height: 16),
          for (var i = 0; i < needs.length; i++) ...[
            _Highlight(
                skill: needs[i],
                score: scores[needs[i]] ?? 0,
                tag: l.profPriorityFocus,
                strength: false,
                delayMs: 950 + i * 50),
            const SizedBox(height: 10),
          ],
          if (report != null) ...[
            const SizedBox(height: 6),
            _AiBlock(report: report),
          ],
        ],
      ),
    );
  }
}

class _OverallCard extends StatelessWidget {
  const _OverallCard({required this.score});
  final int score;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final band = bandOf(score);
    final (label, icon) = switch (band) {
      Band.high => (l.profExcellent, Icons.check_rounded),
      Band.mid => (l.profGood, Icons.error_outline),
      Band.low => (l.profNeedsPractice, Icons.star_border_rounded),
    };
    final col = bandColor(band);
    return ClipRRect(
      borderRadius: t.rXl,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: t.rXl,
          border: Border.all(color: OmegaPalette.border, width: 1.5),
          boxShadow: [
            BoxShadow(
                color: OmegaPalette.navy.withValues(alpha: 0.04),
                blurRadius: 24,
                offset: const Offset(0, 8)),
          ],
        ),
        child: Column(
          children: [
            Container(
                height: 4,
                decoration: BoxDecoration(gradient: t.brandGradient)),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
              child: Column(
                children: [
                  Text(
                      Localizations.localeOf(context).languageCode == 'ar'
                          ? l.profOverall
                          : l.profOverall.toUpperCase(),
                      style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: OmegaPalette.slate,
                          letterSpacing: 0.6)),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: 140,
                    height: 140,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: score / 100),
                          duration: const Duration(milliseconds: 1600),
                          curve: const Cubic(0.65, 0, 0.35, 1),
                          builder: (_, v, __) => CustomPaint(
                              size: const Size(140, 140),
                              painter: _RingPainter(v)),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ShaderMask(
                              shaderCallback: (r) => t.textGradient.createShader(
                                  Rect.fromLTWH(0, 0, r.width, r.height)),
                              child: CountUp(
                                target: score,
                                delayMs: 600,
                                durationMs: 1600,
                                style: const TextStyle(
                                    fontSize: 42,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: -2,
                                    height: 1),
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text('%',
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: OmegaPalette.slate)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: col.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, size: 13, color: col),
                        const SizedBox(width: 6),
                        Text(label,
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: col,
                                letterSpacing: 0.3)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.v);
  final double v;
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 6 - (140 - size.width) / 2; // r=70/150 * 140
    final rect = Rect.fromCircle(center: c, radius: 70 / 150 * size.width);
    final w = 12 / 150 * size.width;
    canvas.drawCircle(
        c,
        rect.width / 2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..color = OmegaPalette.primary.withValues(alpha: 0.08));
    if (r < 0) return;
    canvas.drawArc(
        rect,
        -pi / 2,
        2 * pi * v,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..strokeCap = StrokeCap.round
          ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                OmegaPalette.primary,
                OmegaPalette.blue,
                OmegaPalette.purple,
              ],
              stops: [0, 0.55, 1]).createShader(rect));
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.v != v;
}

class _Highlight extends StatelessWidget {
  const _Highlight({
    required this.skill,
    required this.score,
    required this.tag,
    required this.strength,
    required this.delayMs,
  });
  final String skill, tag;
  final int score, delayMs;
  final bool strength;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final base = strength ? OmegaPalette.success : OmegaPalette.warning;
    return FadeUp(
      delayMs: delayMs,
      durationMs: 500,
      dy: 14,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [base.withValues(alpha: 0.05), base.withValues(alpha: 0.02)],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: base.withValues(alpha: 0.25), width: 1.5),
        ),
        child: Row(
          children: [
            const SizedBox(width: 0),
            SkillBadge(skill, size: 38, iconSize: 20),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(skillName(l, skill),
                      style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: OmegaPalette.navy,
                          letterSpacing: 0.1)),
                  const SizedBox(height: 2),
                  Text(
                      Localizations.localeOf(context).languageCode == 'ar'
                          ? tag
                          : tag.toUpperCase(),
                      style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: OmegaPalette.slate,
                          letterSpacing: 0.3)),
                ],
              ),
            ),
            Text('$score%',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                    color: base)),
          ],
        ),
      ),
    );
  }
}

/// Not in the prototype; see the class comment of [CognitiveProfileScreen].
class _AiBlock extends StatelessWidget {
  const _AiBlock({required this.report});
  final OmegaReport report;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (!report.hasAiText) {
      return FadeUp(
        delayMs: 1100,
        child: Text(l.profAiLocal,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 11.5, color: OmegaPalette.slate, height: 1.5)),
      );
    }
    final lines = [
      if ((report.summary ?? '').isNotEmpty) report.summary!,
      ...report.tips,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FlowSectionHead(l.profAiSummary, delayMs: 1050),
        const SizedBox(height: 12),
        FadeUp(
          delayMs: 1100,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                  color: OmegaPalette.purple.withValues(alpha: 0.25),
                  width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < lines.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  Text(lines[i],
                      style: const TextStyle(
                          fontSize: 12,
                          color: OmegaPalette.navy,
                          height: 1.55)),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
