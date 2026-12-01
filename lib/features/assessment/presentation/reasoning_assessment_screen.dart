import '../domain/response_log.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../profile/data/profile_controller.dart';
import 'widgets/assessment_shell.dart';
import 'widgets/game_bits.dart';

/// Port of assessment-reasoning.html (assessment mode): analogy, symbol
/// equations, logic towers. One question per game; a wrong answer reveals the
/// right one. Accuracy = round(total / 3 * 100). The finish button goes home,
/// like the prototype.
///
/// NOT ported: the training mode (number sequence, odd one out, logic).
class ReasoningAssessmentScreen extends ConsumerStatefulWidget {
  const ReasoningAssessmentScreen({super.key});

  @override
  ConsumerState<ReasoningAssessmentScreen> createState() => _ReasoningState();
}

class _ReasoningState extends ConsumerState<ReasoningAssessmentScreen> {
  int _game = -1;
  int _total = 0;
  int _acc = 0;

  @override
  void initState() {
    super.initState();
    ResponseRecorder.instance.clear('reasoning');
  }

  void _next(bool ok) {
    _total += ok ? 1 : 0;
    if (_game + 1 < 3) {
      setState(() => _game++);
    } else {
      _acc = (_total / 3 * 100).round();
      setState(() => _game = 3);
      ref.read(profileProvider.notifier).recordSkill('reasoning', _acc,
        responses: ResponseRecorder.instance.take('reasoning')).catchError((_) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (_game == -1) {
      return AssessmentShell(
        step: 0,
        footer: AsmButton(
            label: l.asmStartChallenge,
            onPressed: () => setState(() => _game = 0)),
        body: StartInterstitial(
            emoji: '\u{1F9E0}', title: l.reaStartTitle, desc: l.reaStartDesc),
      );
    }
    if (_game == 3) {
      return AssessmentResult(
        accuracy: _acc,
        greatTitle: l.reaTransGreat,
        greatDesc: l.reaTransGreatDesc,
        encourageTitle: l.reaTransEncourage,
        encourageDesc: l.reaTransEncourageDesc,
        buttonLabel: l.reaFinish,
        onNext: () => context.go(Routes.assessmentComplete),
      );
    }
    return AssessmentShell(
      step: _game,
      body: switch (_game) {
        0 => _Pick(
            key: const ValueKey('r1'),
            onDone: _next,
            instruction: l.reaG1Desc,
            header: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 320),
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
              decoration: _card(),
              child: Column(
                children: [
                  const Text('\u{1F41F}', style: TextStyle(fontSize: 60)),
                  const SizedBox(height: 10),
                  Text(l.reaG1Q,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: OmegaPalette.navy)),
                ],
              ),
            ),
            options: [
              ('\u{1F985} ${l.reaG1Opt1}', true),
              ('\u{1F6B6} ${l.reaG1Opt2}', false),
              ('\u{1F634} ${l.reaG1Opt3}', false),
              ('\u{1F3CA} ${l.reaG1Opt4}', false),
            ],
            style: _PickStyle.analogy,
          ),
        1 => _Pick(
            key: const ValueKey('r2'),
            onDone: _next,
            instruction: l.reaG2Desc,
            header: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 320),
              padding: const EdgeInsets.all(20),
              decoration: _card(),
              child: const Column(
                children: [
                  _EqRow(['\u{1F34E}', '+', '\u{1F34E}', '=', '10']),
                  SizedBox(height: 15),
                  _EqRow(['\u{1F34E}', '+', '\u{1F34C}', '=', '8']),
                  SizedBox(height: 15),
                  _EqRow(['\u{1F34C}', '+', '\u{1F347}', '=', '9']),
                  SizedBox(height: 15),
                  _EqRow(['\u{1F347}', '+', '\u{1F34E}', '=', '?'],
                      highlight: true),
                ],
              ),
            ),
            options: const [('11', true), ('10', false), ('12', false)],
            style: _PickStyle.equation,
          ),
        _ => _TowerGame(key: const ValueKey('r3'), onDone: _next),
      },
    );
  }
}

BoxDecoration _card() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 30,
            offset: const Offset(0, 10)),
      ],
    );

class _EqRow extends StatelessWidget {
  const _EqRow(this.parts, {this.highlight = false});
  final List<String> parts;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < parts.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Text(parts[i],
              style: (i == 1 || i == 3)
                  ? const TextStyle(fontSize: 20, color: OmegaPalette.slate)
                  : const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: OmegaPalette.navy)),
        ],
      ],
    );
    if (!highlight) return row;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: selectedFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: OmegaPalette.primary, width: 2),
      ),
      child: row,
    );
  }
}

enum _PickStyle { analogy, equation }

/// Single-question game: pick one option; wrong answers reveal the right one.
class _Pick extends StatefulWidget {
  const _Pick({
    super.key,
    required this.onDone,
    required this.instruction,
    required this.header,
    required this.options,
    required this.style,
  });
  final void Function(bool) onDone;
  final String instruction;
  final Widget header;
  final List<(String, bool)> options;
  final _PickStyle style;

  @override
  State<_Pick> createState() => _PickState();
}

class _PickState extends State<_Pick> {
  final _q = QuestionClock();
  int? _chosen;
  int _shake = 0;

  void _tap(int i) {
    if (_chosen != null) return;
    setState(() {
      _chosen = i;
      _shake++;
    });
    final ok = widget.options[i].$2;
    ResponseRecorder.instance.add('reasoning', 'pick', _q.lap(), ok);
    Future.delayed(Duration(milliseconds: ok ? 800 : 1800), () {
      if (mounted) widget.onDone(ok);
    });
  }

  Widget _opt(int i) {
    final o = widget.options[i];
    final chosen = _chosen == i;
    final reveal = _chosen != null && o.$2;
    final good = reveal;
    final bad = chosen && !o.$2;
    final color = good
        ? OmegaPalette.success
        : (bad ? OmegaPalette.error : OmegaPalette.navy);
    final eq = widget.style == _PickStyle.equation;
    return Shake(
      trigger: bad ? _shake : 0,
      child: GestureDetector(
        onTap: () => _tap(i),
        child: Container(
          width: eq ? 60 : null,
          height: eq ? 60 : null,
          padding: eq
              ? null
              : const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: good ? correctFill : Colors.white,
            borderRadius: BorderRadius.circular(eq ? 12 : 16),
            border: Border.all(
                color: good
                    ? OmegaPalette.success
                    : (bad ? OmegaPalette.error : OmegaPalette.border),
                width: 2),
            boxShadow: [
              if (good && chosen == false)
                BoxShadow(
                    color: OmegaPalette.success.withValues(alpha: 0.4),
                    blurRadius: 15)
              else if (!eq)
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4)),
            ],
          ),
          child: Text(o.$1,
              textAlign: TextAlign.center,
              style: eq
                  ? TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: (good || bad) ? color : OmegaPalette.primary)
                  : TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700, color: color)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.options.length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InstructionBox(widget.instruction),
        widget.header,
        const SizedBox(height: 20),
        if (widget.style == _PickStyle.equation)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < n; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                _opt(i),
              ],
            ],
          )
        else
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Column(
              children: [
                for (var r = 0; r < n; r += 2) ...[
                  if (r > 0) const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _opt(r)),
                      const SizedBox(width: 12),
                      Expanded(child: _opt(r + 1)),
                    ],
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _TowerGame extends StatefulWidget {
  const _TowerGame({super.key, required this.onDone});
  final void Function(bool) onDone;

  @override
  State<_TowerGame> createState() => _TowerGameState();
}

class _TowerGameState extends State<_TowerGame> {
  static const _towers = [
    ('red', Color(0xFFEF4444)),
    ('blue', Color(0xFF3B82F6)),
    ('yellow', Color(0xFFFBBF24)),
    ('green', Color(0xFF22C55E)),
  ];
  final _q = QuestionClock();
  String? _chosen;
  int _shake = 0;

  void _tap(String c) {
    if (_chosen != null) return;
    setState(() {
      _chosen = c;
      _shake++;
    });
    final ok = c == 'green';
    ResponseRecorder.instance.add('reasoning', 'tower', _q.lap(), ok);
    Future.delayed(Duration(milliseconds: ok ? 800 : 1800), () {
      if (mounted) widget.onDone(ok);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InstructionBox(l.reaG3Desc),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 320),
          padding: const EdgeInsets.all(15),
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4)),
            ],
          ),
          child: Text('${l.reaG3Clue1}\n${l.reaG3Clue2}\n${l.reaG3Clue3}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: OmegaPalette.navy,
                  height: 1.7)),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Row(
            children: [
              for (var i = 0; i < _towers.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(child: _tower(_towers[i])),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _tower((String, Color) t) {
    final correct = t.$1 == 'green';
    final glow = _chosen != null && correct;
    final dim = _chosen == t.$1 && !correct;
    return Shake(
      trigger: dim ? _shake : 0,
      child: GestureDetector(
        onTap: () => _tap(t.$1),
        child: AnimatedScale(
          scale: glow ? 1.05 : 1,
          duration: const Duration(milliseconds: 200),
          child: AnimatedOpacity(
            opacity: dim ? 0.4 : 1,
            duration: const Duration(milliseconds: 200),
            child: Container(
              height: 120,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: t.$2,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  if (glow)
                    const BoxShadow(color: OmegaPalette.success, blurRadius: 25),
                ],
              ),
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.96, 0.96],
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.2),
                  ],
                ),
              ),
              child: const Text('?',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800)),
            ),
          ),
        ),
      ),
    );
  }
}
