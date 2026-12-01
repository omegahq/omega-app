import '../domain/response_log.dart';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../profile/data/profile_controller.dart';
import 'widgets/assessment_shell.dart';
import 'widgets/game_bits.dart';

enum _Phase { start, g1, g1End, g2, g2End, g3, result }

class _Bug {
  _Bug(this.id, this.target, this.fx, this.fy);
  final int id;
  final bool target;
  final double fx, fy;
  bool hit = false;
  bool fading = false;
  final born = Stopwatch()..start();
}

class _Item {
  _Item(this.id, this.gift, this.bornMs);
  final int id;
  final bool gift;
  final int bornMs;
  bool hit = false;
}

const _stroopColors = <String, Color>{
  'RED': Color(0xFFEF4444),
  'BLUE': Color(0xFF3B82F6),
  'GREEN': Color(0xFF22C55E),
  'YELLOW': Color(0xFFFBBF24),
};

/// Port of assessment-attention.html, assessment mode: fireflies (15s),
/// conveyor belt (15s), Stroop colour match (5 questions). Accuracy is
/// `min(100, round(total / 25 * 100))` like the prototype.
///
/// NOT ported: the training mode (reaction time, visual search, math
/// sequence), which belongs to the exercises flow.
class AttentionAssessmentScreen extends ConsumerStatefulWidget {
  const AttentionAssessmentScreen({super.key});

  @override
  ConsumerState<AttentionAssessmentScreen> createState() => _AttState();
}

class _AttState extends ConsumerState<AttentionAssessmentScreen>
    with AsmTimers, TickerProviderStateMixin {
  static const _seconds = 15.0;

  _Phase _phase = _Phase.start;
  double _timeLeft = _seconds;
  int _score = 0;
  int _total = 0;
  int _accuracy = 0;
  int _nextId = 0;

  final _bugs = <_Bug>[];
  final _items = <_Item>[];
  final _clock = Stopwatch();
  final _qc = QuestionClock();
  late final AnimationController _float = AnimationController(
      vsync: this, duration: const Duration(seconds: 2))
    ..repeat(reverse: true);
  late final AnimationController _belt = AnimationController(
      vsync: this, duration: const Duration(seconds: 1))
    ..repeat();

  // stroop
  int _q = 0;
  String _word = 'RED';
  String _ink = 'BLUE';
  String? _picked;

  @override
  void initState() {
    super.initState();
    ResponseRecorder.instance.clear('attention');
  }

  @override
  void dispose() {
    _float.dispose();
    _belt.dispose();
    super.dispose();
  }

  // ---- game 1 ------------------------------------------------------------
  void _startG1() {
    _total = 0;
    _begin(_Phase.g1, 600, () {
      final bug = _Bug(_nextId++, rng.nextDouble() > 0.4, rng.nextDouble(),
          rng.nextDouble());
      setState(() => _bugs.add(bug));
      after(const Duration(milliseconds: 1200), () {
        if (_bugs.any((b) => b.id == bug.id) && !bug.hit) {
          setState(() => bug.fading = true);
          after(const Duration(milliseconds: 300),
              () => setState(() => _bugs.removeWhere((b) => b.id == bug.id)));
        }
      });
    }, onEnd: () {
      _total += max(0, _score);
      setState(() => _phase = _Phase.g1End);
      after(const Duration(milliseconds: 1500), _startG2);
    });
  }

  void _begin(_Phase p, int spawnMs, VoidCallback spawn,
      {required VoidCallback onEnd}) {
    cancelAll();
    _bugs.clear();
    _items.clear();
    _score = 0;
    _timeLeft = _seconds;
    _clock
      ..reset()
      ..start();
    setState(() => _phase = p);
    every(Duration(milliseconds: spawnMs), (_) => spawn());
    every(const Duration(milliseconds: 100), (t) {
      setState(() => _timeLeft -= 0.1);
      if (_timeLeft <= 0) {
        cancelAll();
        onEnd();
      }
    });
  }

  void _tapBug(_Bug b) {
    if (b.hit) return;
    ResponseRecorder.instance
        .add('attention', 'fireflies', b.born.elapsedMilliseconds, b.target);
    setState(() {
      b.hit = true;
      _score += b.target ? 1 : -1;
    });
    after(const Duration(milliseconds: 200),
        () => setState(() => _bugs.removeWhere((x) => x.id == b.id)));
  }

  // ---- game 2 ------------------------------------------------------------
  void _startG2() {
    _begin(_Phase.g2, 800, () {
      final it = _Item(_nextId++, rng.nextDouble() > 0.4,
          _clock.elapsedMilliseconds);
      setState(() => _items.add(it));
      after(const Duration(milliseconds: 2500),
          () => setState(() => _items.removeWhere((x) => x.id == it.id)));
    }, onEnd: () {
      _total += max(0, _score);
      setState(() => _phase = _Phase.g2End);
      after(const Duration(milliseconds: 1500), _startG3);
    });
    // Per-frame repaint for item positions.
    every(const Duration(milliseconds: 33), (_) => setState(() {}));
  }

  void _tapItem(_Item it) {
    if (it.hit) return;
    ResponseRecorder.instance.add('attention', 'belt',
        _clock.elapsedMilliseconds - it.bornMs, it.gift);
    setState(() {
      it.hit = true;
      _score += it.gift ? 1 : -1;
    });
    after(const Duration(milliseconds: 200),
        () => setState(() => _items.removeWhere((x) => x.id == it.id)));
  }

  // ---- game 3 ------------------------------------------------------------
  void _startG3() {
    cancelAll();
    _score = 0;
    _q = 0;
    _nextQ();
    setState(() => _phase = _Phase.g3);
  }

  void _nextQ() {
    final keys = _stroopColors.keys.toList();
    _word = keys[rng.nextInt(4)];
    _ink = keys[rng.nextInt(4)];
    while (_ink == _word) {
      _ink = keys[rng.nextInt(4)];
    }
    _picked = null;
    _qc.lap();
  }

  void _pick(String c) {
    if (_picked != null) return;
    ResponseRecorder.instance.add('attention', 'stroop', _qc.lap(), c == _ink);
    setState(() {
      _picked = c;
      if (c == _ink) _score++;
    });
    after(const Duration(milliseconds: 400), () {
      _q++;
      if (_q >= 5) {
        _total += _score;
        after(const Duration(seconds: 1), _finish);
        setState(() => _picked = '');
      } else {
        setState(_nextQ);
      }
    });
  }

  void _finish() {
    final acc = min(100, (_total / 25 * 100).round());
    _accuracy = acc;
    setState(() => _phase = _Phase.result);
    ref.read(profileProvider.notifier).recordSkill('attention', acc,
        responses: ResponseRecorder.instance.take('attention')).catchError((_) {});
  }

  // ---- build -------------------------------------------------------------
  String _colorName(AppLocalizations l, String k) => switch (k) {
        'RED' => l.colRed,
        'BLUE' => l.colBlue,
        'GREEN' => l.colGreen,
        _ => l.colYellow,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    switch (_phase) {
      case _Phase.start:
        return AssessmentShell(
          step: 0,
          footer: AsmButton(label: l.attStartBtn, onPressed: _startG1),
          body: StartInterstitial(
              emoji: '\u{1F3AF}', title: l.attStartTitle, desc: l.attStartDesc),
        );
      case _Phase.g1:
      case _Phase.g1End:
        return AssessmentShell(
          step: 0,
          body: _gameFrame(l.attG1Intro, _fireflies(l)),
        );
      case _Phase.g2:
      case _Phase.g2End:
        return AssessmentShell(
          step: 1,
          body: _gameFrame(l.attG2Intro, _conveyor(l)),
        );
      case _Phase.g3:
        return AssessmentShell(step: 2, body: _stroop(l));
      case _Phase.result:
        return AssessmentResult(
          accuracy: _accuracy,
          greatTitle: l.attTransGreat,
          greatDesc: l.attTransGreatDesc,
          encourageTitle: l.attTransEncourage,
          encourageDesc: l.attTransEncourageDesc,
          buttonLabel: l.asmNext,
          onNext: () => context.go(Routes.assessmentProblem),
        );
    }
  }

  Widget _gameFrame(String intro, Widget area) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InstructionBox(intro),
        TimerBar(
            fraction: _timeLeft / _seconds, warning: _timeLeft <= 3),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: SizedBox(height: 280, width: double.infinity, child: area),
        ),
      ],
    );
  }

  Widget _endText(String s) => Center(
        child: Text(s,
            style: const TextStyle(
                color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
      );

  Widget _fireflies(AppLocalizations l) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0F172A), Color(0xFF1E1B4B)]),
        ),
        child: _phase == _Phase.g1End
            ? _endText(l.attG1End)
            : LayoutBuilder(builder: (context, c) {
                return AnimatedBuilder(
                  animation: _float,
                  builder: (_, __) => Stack(
                    children: [
                      for (final b in _bugs)
                        Positioned(
                          left: max(10, b.fx * (c.maxWidth - 50)),
                          top: max(10, b.fy * (c.maxHeight - 50)) -
                              10 *
                                  Curves.easeInOut.transform(
                                      b.target ? _float.value : 1 - _float.value),
                          child: Listener(
                            onPointerDown: (_) => _tapBug(b),
                            child: AnimatedScale(
                              duration: const Duration(milliseconds: 200),
                              scale: b.hit ? (b.target ? 2 : 0.5) : 1,
                              child: AnimatedOpacity(
                                duration: Duration(
                                    milliseconds: b.fading ? 300 : 200),
                                opacity: (b.hit || b.fading) ? 0 : 1,
                                child: _bugDot(b.target),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              }),
      ),
    );
  }

  Widget _bugDot(bool target) {
    final size = target ? 44.0 : 40.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: target
              ? const [Color(0xFFFEF08A), Color(0xFFEAB308)]
              : const [Color(0xFFF87171), Color(0xFFB91C1C)],
        ),
        boxShadow: target
            ? const [
                BoxShadow(color: Color(0xFFFDE047), blurRadius: 20),
                BoxShadow(color: Color(0xFFEAB308), blurRadius: 40),
              ]
            : const [BoxShadow(color: Color(0xFFEF4444), blurRadius: 15)],
      ),
    );
  }

  Widget _conveyor(AppLocalizations l) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: ColoredBox(
        color: const Color(0xFF475569),
        child: _phase == _Phase.g2End
            ? _endText(l.attG2End)
            : LayoutBuilder(builder: (context, c) {
                final now = _clock.elapsedMilliseconds;
                return Stack(
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: c.maxHeight / 2 - 30,
                      height: 60,
                      child: AnimatedBuilder(
                        animation: _belt,
                        builder: (_, __) => CustomPaint(
                            painter: _BeltPainter(_belt.value * 40)),
                      ),
                    ),
                    for (final it in _items)
                      Builder(builder: (_) {
                        final p = ((now - it.bornMs) / 2500).clamp(0.0, 1.0);
                        // left: 100% -> -20% of the area width
                        final left = c.maxWidth * (1 - 1.2 * p);
                        return Positioned(
                          left: left,
                          top: c.maxHeight / 2 - 25,
                          child: Listener(
                            onPointerDown: (_) => _tapItem(it),
                            child: AnimatedScale(
                              duration: const Duration(milliseconds: 200),
                              scale: it.hit ? 1.5 : 1,
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 200),
                                opacity: it.hit ? 0 : 1,
                                child: SizedBox(
                                  width: 50,
                                  height: 50,
                                  child: Center(
                                    child: Text(
                                        it.gift ? '\u{1F381}' : '\u{1F4A3}',
                                        style: const TextStyle(fontSize: 36)),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                  ],
                );
              }),
      ),
    );
  }

  Widget _stroop(AppLocalizations l) {
    final idx = min(_q, 4);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InstructionBox(l.attG3Intro, sub: '(${idx + 1} / 5)'),
        const SizedBox(height: 30),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 30,
                  offset: const Offset(0, 10)),
            ],
          ),
          child: Text(
            _colorName(l, _word).toUpperCase(),
            style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
                color: _stroopColors[_ink]),
          ),
        ),
        const SizedBox(height: 30),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 15,
            crossAxisSpacing: 15,
            children: [
              for (final e in _stroopColors.entries)
                Listener(
                  onPointerDown: (_) => _pick(e.key),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: e.value,
                      boxShadow: [
                        if (_picked == e.key)
                          BoxShadow(
                              color: e.key == _ink
                                  ? OmegaPalette.success
                                  : OmegaPalette.error,
                              spreadRadius: 6)
                        else ...[
                          BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              offset: const Offset(0, 8)),
                          BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 10)),
                        ],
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

/// `.belt`: dark stripes 20/20 with light top and bottom rails.
class _BeltPainter extends CustomPainter {
  _BeltPainter(this.offset);
  final double offset;

  @override
  void paint(Canvas canvas, Size size) {
    final a = Paint()..color = const Color(0xFF334155);
    final b = Paint()..color = const Color(0xFF1E293B);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    var x = -40 + offset;
    var i = 0;
    while (x < size.width) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 20, size.height), i.isEven ? a : b);
      x += 20;
      i++;
    }
    canvas.restore();
    final rail = Paint()..color = const Color(0xFF94A3B8);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, 3), rail);
    canvas.drawRect(Rect.fromLTWH(0, size.height - 3, size.width, 3), rail);
  }

  @override
  bool shouldRepaint(covariant _BeltPainter old) => old.offset != offset;
}
