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

/// Port of assessment-problem.html (assessment mode): locked chest, sliding
/// puzzle (3x3, 7 tiles, 2 blanks, 60s, 25-move par) and "reach the number".
/// Accuracy = round(total / 3 * 100).
class ProblemAssessmentScreen extends ConsumerStatefulWidget {
  const ProblemAssessmentScreen({super.key});

  @override
  ConsumerState<ProblemAssessmentScreen> createState() => _ProblemState();
}

class _ProblemState extends ConsumerState<ProblemAssessmentScreen>
    with AsmTimers {
  int _game = -1; // -1 start, 0..2 games, 3 result
  double _total = 0;
  int _acc = 0;

  @override
  void initState() {
    super.initState();
    ResponseRecorder.instance.clear('problem');
  }

  void _next(double score) {
    cancelAll();
    _total += score;
    if (_game + 1 < 3) {
      setState(() => _game++);
    } else {
      _acc = (_total / 3 * 100).round();
      setState(() => _game = 3);
      ref.read(profileProvider.notifier).recordSkill('problem', _acc,
        responses: ResponseRecorder.instance.take('problem')).catchError((_) {});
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
            emoji: '\u{1F9E9}', title: l.probStartTitle, desc: l.probStartDesc),
      );
    }
    if (_game == 3) {
      return AssessmentResult(
        accuracy: _acc,
        greatTitle: l.probTransGreat,
        greatDesc: l.probTransGreatDesc,
        encourageTitle: l.probTransEncourage,
        encourageDesc: l.probTransEncourageDesc,
        buttonLabel: l.asmNext,
        onNext: () => context.go(Routes.assessmentVisual),
      );
    }
    return AssessmentShell(
      step: _game,
      body: switch (_game) {
        0 => _ChestGame(key: const ValueKey('g1'), onDone: _next),
        1 => _SlideGame(key: const ValueKey('g2'), onDone: _next),
        _ => _ReachGame(key: const ValueKey('g3'), onDone: _next),
      },
    );
  }
}

// ---------------------------------------------------------------------------
class _ChestGame extends StatefulWidget {
  const _ChestGame({super.key, required this.onDone});
  final void Function(double) onDone;

  @override
  State<_ChestGame> createState() => _ChestGameState();
}

class _ChestGameState extends State<_ChestGame> {
  final _q = QuestionClock();
  int _step = 0;
  final _digits = ['?', '?', '?'];
  String? _right;
  String? _wrong;
  int _shake = 0;
  bool _open = false;
  static const _answers = ['7', '\u{1F955}', '32'];

  void _check(String v) {
    if (_open || _right != null) return;
    ResponseRecorder.instance
        .add('problem', 'chest', _q.lap(), v == _answers[_step]);
    if (v == _answers[_step]) {
      setState(() {
        _right = v;
        _digits[_step] = v;
      });
      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        if (_step < 2) {
          setState(() {
            _step++;
            _right = null;
          });
        } else {
          setState(() => _open = true);
          Future.delayed(const Duration(seconds: 1), () {
            if (mounted) widget.onDone(1);
          });
        }
      });
    } else {
      setState(() {
        _wrong = v;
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
    final q = [l.probG1Q1, l.probG1Q2, l.probG1Q3][_step];
    final opts = [
      ['6', '7', '8'],
      ['\u{1F34E}', '\u{1F34C}', '\u{1F955}'],
      ['24', '32', '20'],
    ][_step];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InstructionBox(l.probG1Desc),
        SizedBox(
          width: 200,
          height: 140,
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 60,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  transformAlignment: Alignment.bottomCenter,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.002)
                    ..rotateX(_open ? 1.92 : 0),
                  decoration: const BoxDecoration(
                    color: Color(0xFFD97706),
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(10)),
                    border: Border(
                      top: BorderSide(color: Color(0xFF78350F), width: 4),
                      left: BorderSide(color: Color(0xFF78350F), width: 4),
                      right: BorderSide(color: Color(0xFF78350F), width: 4),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 90,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFB45309),
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: const Color(0xFF78350F), width: 4),
                  ),
                ),
              ),
              Positioned(
                top: 50,
                left: 80,
                width: 40,
                height: 40,
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: OmegaPalette.warning,
                    borderRadius: BorderRadius.circular(8),
                    border:
                        Border.all(color: const Color(0xFFB45309), width: 3),
                  ),
                  child: Text(_open ? '\u{1F513}' : '\u{1F512}',
                      style: const TextStyle(fontSize: 20)),
                ),
              ),
              Positioned(
                bottom: 20,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < 3; i++) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Container(
                        width: 30,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(_digits[i],
                            style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF78350F))),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 35),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 300),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 30,
                  offset: const Offset(0, 10)),
            ],
          ),
          child: _open
              ? Text(l.probG1Success,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: OmegaPalette.success))
              : Column(
                  children: [
                    Text(q,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: OmegaPalette.navy)),
                    const SizedBox(height: 20),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final o in opts)
                          Shake(
                            trigger: _wrong == o ? _shake : 0,
                            child: GestureDetector(
                              onTap: () => _check(o),
                              child: Container(
                                width: 60,
                                height: 60,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _right == o
                                      ? correctFill
                                      : (_wrong == o
                                          ? wrongFill
                                          : const Color(0xFFF1F5F9)),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      width: 2,
                                      color: _right == o
                                          ? OmegaPalette.success
                                          : (_wrong == o
                                              ? OmegaPalette.error
                                              : Colors.transparent)),
                                ),
                                child: Text(o,
                                    style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                        color: _right == o
                                            ? OmegaPalette.success
                                            : (_wrong == o
                                                ? OmegaPalette.error
                                                : OmegaPalette.navy))),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
class _SlideGame extends StatefulWidget {
  const _SlideGame({super.key, required this.onDone});
  final void Function(double) onDone;

  @override
  State<_SlideGame> createState() => _SlideGameState();
}

class _SlideGameState extends State<_SlideGame> with AsmTimers {
  static const _n = 3;
  static const _par = 25;
  final _t = [1, 2, 3, 4, 5, 6, 7, 0, 0];
  int _moves = 0;
  int _left = 60;
  bool _solved = false;
  bool _over = false;
  bool _penalty = false;

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < 30; i++) {
      final blanks = [
        for (var k = 0; k < 9; k++)
          if (_t[k] == 0) k
      ];
      final b = blanks[rng.nextInt(blanks.length)];
      final x = b % _n, y = b ~/ _n;
      final nb = <int>[
        if (x > 0) b - 1,
        if (x < _n - 1) b + 1,
        if (y > 0) b - _n,
        if (y < _n - 1) b + _n,
      ];
      final m = nb[rng.nextInt(nb.length)];
      _t[b] = _t[m];
      _t[m] = 0;
    }
    every(const Duration(seconds: 1), (t) {
      setState(() => _left--);
      if (_left <= 0) {
        t.cancel();
        setState(() => _over = true);
        widget.onDone(0);
      }
    });
  }

  void _swipe(int idx, Offset d) {
    if (_solved || _over) return;
    var target = idx;
    final x = idx % _n, y = idx ~/ _n;
    const thr = 20;
    if (d.dx.abs() > d.dy.abs()) {
      if (d.dx > thr && x < _n - 1) {
        target = idx + 1;
      } else if (d.dx < -thr && x > 0) {
        target = idx - 1;
      }
    } else {
      if (d.dy > thr && y < _n - 1) {
        target = idx + _n;
      } else if (d.dy < -thr && y > 0) {
        target = idx - _n;
      }
    }
    // Screen-space deltas are physical; in RTL the grid itself is mirrored
    // by Directionality, so flip the horizontal intent back.
    if (target != idx && _t[target] == 0) {
      setState(() {
        _t[target] = _t[idx];
        _t[idx] = 0;
        _moves++;
      });
      _checkWin();
    } else {
      setState(() {});
    }
  }

  void _checkWin() {
    final ok = List.generate(7, (i) => _t[i] == i + 1).every((e) => e);
    if (!ok) return;
    cancelAll();
    _solved = true;
    if (_moves > _par) {
      setState(() => _penalty = true);
      after(const Duration(seconds: 2), () => widget.onDone(0.5));
    } else {
      after(const Duration(milliseconds: 500), () => widget.onDone(1));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final warn = _left <= 10;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InstructionBox(l.probG2Desc, bottom: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: (warn ? OmegaPalette.error : OmegaPalette.primary)
                .withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(_over ? l.probTimeUp : '${_left}s',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: warn ? OmegaPalette.error : OmegaPalette.primary)),
        ),
        const SizedBox(height: 15),
        // Physical (LTR) grid so swipe directions match what the user sees.
        Directionality(
          textDirection: TextDirection.ltr,
          child: Container(
            width: 280,
            height: 280,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFFCBD5E1),
              borderRadius: BorderRadius.circular(16),
              boxShadow: _solved
                  ? const [BoxShadow(color: OmegaPalette.success, blurRadius: 30)]
                  : null,
            ),
            child: GridView.count(
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              children: [
                for (var i = 0; i < 9; i++)
                  _t[i] == 0
                      ? const SizedBox()
                      : _SlideTile(
                          key: ValueKey('t${_t[i]}'),
                          value: _t[i],
                          onSwipe: (d) => _swipe(i, d),
                        ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text('${l.probMoves} $_moves',
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: OmegaPalette.slate)),
        const SizedBox(height: 5),
        SizedBox(
          height: 36,
          child: Text(
            _penalty
                ? l.probMovesMsg(_moves.toString(), _par.toString())
                : '',
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: OmegaPalette.error,
                fontWeight: FontWeight.w700,
                fontSize: 13),
          ),
        ),
      ],
    );
  }
}

class _SlideTile extends StatefulWidget {
  const _SlideTile({super.key, required this.value, required this.onSwipe});
  final int value;
  final void Function(Offset) onSwipe;

  @override
  State<_SlideTile> createState() => _SlideTileState();
}

class _SlideTileState extends State<_SlideTile> {
  Offset _d = Offset.zero;
  bool _drag = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return GestureDetector(
      onPanStart: (_) => setState(() => _drag = true),
      onPanUpdate: (u) => setState(() => _d += u.delta),
      onPanEnd: (_) {
        final d = _d;
        setState(() {
          _d = Offset.zero;
          _drag = false;
        });
        widget.onSwipe(d);
      },
      onPanCancel: () => setState(() {
        _d = Offset.zero;
        _drag = false;
      }),
      child: Transform.translate(
        offset: _d,
        child: Transform.scale(
          scale: _drag ? 1.05 : 1,
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: t.brandGradient,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4)),
              ],
            ),
            child: Text('${widget.value}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800)),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
class _ReachGame extends StatefulWidget {
  const _ReachGame({super.key, required this.onDone});
  final void Function(double) onDone;

  @override
  State<_ReachGame> createState() => _ReachGameState();
}

class _ReachGameState extends State<_ReachGame> {
  final _q = QuestionClock();
  static const _start = 4;
  static const _target = 24;
  static const _ops = [('+', 4), ('\u00D7', 2), ('-', 2)];
  int _cur = _start;
  Color _color = OmegaPalette.primary;
  bool _lock = false;

  void _apply((String, int) op) {
    if (_lock) return;
    setState(() {
      if (op.$1 == '+') _cur += op.$2;
      if (op.$1 == '-') _cur -= op.$2;
      if (op.$1 == '\u00D7') _cur *= op.$2;
    });
    if (_cur == _target) {
      ResponseRecorder.instance.add('problem', 'reach', _q.lap(), true);
      setState(() {
        _color = OmegaPalette.success;
        _lock = true;
      });
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) widget.onDone(1);
      });
    } else if (_cur > _target || _cur < 0) {
      setState(() {
        _color = OmegaPalette.error;
        _lock = true;
      });
      Future.delayed(const Duration(milliseconds: 600), () {
        if (!mounted) return;
        setState(() {
          _cur = _start;
          _color = OmegaPalette.primary;
          _lock = false;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InstructionBox(l.probG3Desc),
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            children: [
              Text('$_cur',
                  style: TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.w800,
                      color: _color,
                      height: 1)),
              const SizedBox(height: 10),
              Text.rich(
                TextSpan(
                  text: '${l.probG3Target} ',
                  children: const [
                    TextSpan(
                        text: '$_target',
                        style: TextStyle(
                            fontSize: 24,
                            color: OmegaPalette.blue,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
                style: const TextStyle(
                    fontSize: 16,
                    color: OmegaPalette.slate,
                    fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Row(
            children: [
              for (var i = 0; i < _ops.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _apply(_ops[i]),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: OmegaPalette.primary, width: 2),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4)),
                        ],
                      ),
                      child: Text('${_ops[i].$1} ${_ops[i].$2}',
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: OmegaPalette.primary)),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
