import '../domain/response_log.dart';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../profile/data/profile_controller.dart';
import 'widgets/assessment_shell.dart';
import 'widgets/game_bits.dart';

/// Port of assessment-visual.html (assessment mode): memory match, matrix
/// pattern, mirror image. Accuracy = round(total / 3 * 100).
///
/// NOT ported: the training mode (mental rotation, find the different colour).
class VisualAssessmentScreen extends ConsumerStatefulWidget {
  const VisualAssessmentScreen({super.key});

  @override
  ConsumerState<VisualAssessmentScreen> createState() => _VisualState();
}

class _VisualState extends ConsumerState<VisualAssessmentScreen> {
  int _game = -1;
  double _total = 0;
  int _acc = 0;

  @override
  void initState() {
    super.initState();
    ResponseRecorder.instance.clear('visual');
  }

  void _next(double score) {
    _total += score;
    if (_game + 1 < 3) {
      setState(() => _game++);
    } else {
      _acc = (_total / 3 * 100).round();
      setState(() => _game = 3);
      ref.read(profileProvider.notifier).recordSkill('visual', _acc,
        responses: ResponseRecorder.instance.take('visual')).catchError((_) {});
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
            emoji: '\u{1F441}\uFE0F', title: l.visStartTitle, desc: l.visStartDesc),
      );
    }
    if (_game == 3) {
      return AssessmentResult(
        accuracy: _acc,
        greatTitle: l.visTransGreat,
        greatDesc: l.visTransGreatDesc,
        encourageTitle: l.visTransEncourage,
        encourageDesc: l.visTransEncourageDesc,
        buttonLabel: l.asmNext,
        onNext: () => context.go(Routes.assessmentReasoning),
      );
    }
    return AssessmentShell(
      step: _game,
      body: switch (_game) {
        0 => _MatchGame(key: const ValueKey('v1'), onDone: _next),
        1 => _MatrixGame(key: const ValueKey('v2'), onDone: _next),
        _ => _MirrorGame(key: const ValueKey('v3'), onDone: _next),
      },
    );
  }
}

class _MatchGame extends StatefulWidget {
  const _MatchGame({super.key, required this.onDone});
  final void Function(double) onDone;

  @override
  State<_MatchGame> createState() => _MatchGameState();
}

class _MatchGameState extends State<_MatchGame> {
  static const _emojis = [
    '\u{1F98A}', '\u{1F43C}', '\u{1F981}', '\u{1F438}', '\u{1F427}', '\u{1F98B}'
  ];
  late final List<String> _deck = shuffled([..._emojis, ..._emojis]);
  final _flipped = <int>[];
  final _matched = <int>{};
  bool _lock = false;
  int _mistakes = 0;

  void _tap(int i) {
    if (_lock || _flipped.contains(i) || _matched.contains(i)) return;
    setState(() => _flipped.add(i));
    if (_flipped.length == 2) {
      _lock = true;
      final a = _flipped[0], b = _flipped[1];
      if (_deck[a] == _deck[b]) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (!mounted) return;
          setState(() {
            _matched.addAll([a, b]);
            _flipped.clear();
            _lock = false;
          });
          if (_matched.length == 12) {
            var s = 1.0;
            if (_mistakes > 3) s = 0.5;
            if (_mistakes > 6) s = 0;
            Future.delayed(const Duration(milliseconds: 500), () {
              if (mounted) widget.onDone(s);
            });
          }
        });
      } else {
        _mistakes++;
        Future.delayed(const Duration(milliseconds: 800), () {
          if (!mounted) return;
          setState(() {
            _flipped.clear();
            _lock = false;
          });
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InstructionBox(l.visG1Desc),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            childAspectRatio: 3 / 4,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            children: [
              for (var i = 0; i < 12; i++)
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 500),
                  opacity: _matched.contains(i) ? 0 : 1,
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 500),
                    scale: _matched.contains(i) ? 0.8 : 1,
                    child: GestureDetector(
                      onTap: () => _tap(i),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(
                            end: (_flipped.contains(i) || _matched.contains(i))
                                ? math.pi
                                : 0),
                        duration: const Duration(milliseconds: 600),
                        curve: const Cubic(0.4, 0, 0.2, 1),
                        builder: (_, a, __) {
                          final back = a > math.pi / 2;
                          return Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.001)
                              ..rotateY(a),
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                gradient: back ? null : t.brandGradient,
                                color: back ? Colors.white : null,
                                borderRadius: BorderRadius.circular(12),
                                border: back
                                    ? Border.all(
                                        color: OmegaPalette.primary, width: 2)
                                    : null,
                                boxShadow: [
                                  BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.1),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4)),
                                ],
                              ),
                              child: back
                                  ? Transform(
                                      alignment: Alignment.center,
                                      transform: Matrix4.rotationY(math.pi),
                                      child: Text(_deck[i],
                                          style:
                                              const TextStyle(fontSize: 40)),
                                    )
                                  : const Text('?',
                                      style: TextStyle(
                                          fontSize: 24, color: Colors.white)),
                            ),
                          );
                        },
                      ),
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

class _MatrixGame extends StatefulWidget {
  const _MatrixGame({super.key, required this.onDone});
  final void Function(double) onDone;

  @override
  State<_MatrixGame> createState() => _MatrixGameState();
}

class _MatrixGameState extends State<_MatrixGame> {
  final _q = QuestionClock();
  static const _pattern = [
    '\u{1F534}', '\u{1F535}', '\u{1F7E2}',
    '\u{1F7E2}', '\u{1F534}', '\u{1F535}',
    '\u{1F535}', '\u{1F7E2}', '?',
  ];
  static const _answer = '\u{1F534}';
  late final _opts = shuffled(
      ['\u{1F534}', '\u{1F535}', '\u{1F7E2}', '\u{1F7E1}']);
  bool _solved = false;
  String? _wrong;
  int _shake = 0;

  void _tap(String o) {
    if (_solved) return;
    ResponseRecorder.instance.add('visual', 'matrix', _q.lap(), o == _answer);
    if (o == _answer) {
      setState(() => _solved = true);
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) widget.onDone(1);
      });
    } else {
      setState(() {
        _wrong = o;
        _shake++;
      });
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _wrong = null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InstructionBox(l.visG2Desc),
        Container(
          width: 240,
          height: 240,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: const Color(0xFFCBD5E1),
              borderRadius: BorderRadius.circular(16)),
          child: GridView.count(
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              for (var i = 0; i < 9; i++)
                Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == 8
                        ? (_solved ? correctFill : Colors.transparent)
                        : OmegaPalette.bg,
                    borderRadius: BorderRadius.circular(8),
                    border: (i == 8 && !_solved)
                        ? Border.all(color: const Color(0xFF94A3B8), width: 2)
                        : null,
                  ),
                  child: Text(
                      i == 8 ? (_solved ? _answer : '') : _pattern[i],
                      style: const TextStyle(fontSize: 40)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _opts.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Shake(
                trigger: _wrong == _opts[i] ? _shake : 0,
                child: SizedBox(
                  width: 60,
                  height: 60,
                  child: OptionTile(
                    radius: 12,
                    border: _wrong == _opts[i]
                        ? OmegaPalette.error
                        : ((_solved && _opts[i] == _answer)
                            ? OmegaPalette.success
                            : Colors.transparent),
                    onTap: () => _tap(_opts[i]),
                    child: Text(_opts[i], style: const TextStyle(fontSize: 34)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _MirrorGame extends StatefulWidget {
  const _MirrorGame({super.key, required this.onDone});
  final void Function(double) onDone;

  @override
  State<_MirrorGame> createState() => _MirrorGameState();
}

class _MirrorGameState extends State<_MirrorGame> {
  final _q = QuestionClock();
  late final _opts = shuffled([
    ('\u2197\uFE0F', false),
    ('\u2196\uFE0F', true),
    ('\u2198\uFE0F', false),
    ('\u2199\uFE0F', false),
  ]);
  int? _right;
  int? _wrong;
  int _shake = 0;

  void _tap(int i) {
    if (_right != null) return;
    ResponseRecorder.instance.add('visual', 'mirror', _q.lap(), _opts[i].$2);
    if (_opts[i].$2) {
      setState(() => _right = i);
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) widget.onDone(1);
      });
    } else {
      setState(() {
        _wrong = i;
        _shake++;
      });
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _wrong = null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InstructionBox(l.visG3Desc),
        const SizedBox(height: 15),
        Container(
          width: 120,
          height: 120,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 10)),
            ],
          ),
          child: const Text('\u2197\uFE0F', style: TextStyle(fontSize: 80)),
        ),
        const SizedBox(height: 30),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 15,
            crossAxisSpacing: 15,
            children: [
              for (var i = 0; i < 4; i++)
                Shake(
                  trigger: _wrong == i ? _shake : 0,
                  child: OptionTile(
                    border: _wrong == i
                        ? OmegaPalette.error
                        : (_right == i
                            ? OmegaPalette.success
                            : Colors.transparent),
                    onTap: () => _tap(i),
                    child: Text(_opts[i].$1,
                        style: const TextStyle(fontSize: 50)),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
