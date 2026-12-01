import '../domain/response_log.dart';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/audio/sound.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../profile/data/profile_controller.dart';
import 'widgets/assessment_shell.dart';
import 'widgets/game_bits.dart';

const _emojis = [
  '\u{1F382}', '\u{1F388}', '\u{1F381}', '\u{1F56F}\uFE0F', '\u{1F9C1}',
  '\u{1F36C}', '\u{1F355}', '\u{1F964}', '\u{1F3A9}', '\u{1F36D}',
  '\u{1F36A}', '\u{1F9F8}', '\u{1F680}', '\u{1F338}', '\u{1F431}',
  '\u2B50', '\u{1F369}', '\u{1F6B2}',
];
const _lanternColors = [
  Color(0xFFEF4444), Color(0xFF3B82F6), Color(0xFF22C55E), Color(0xFFFBBF24),
];
const _shelfItems = [
  '\u{1F964}', '\u{1F36D}', '\u{1F9C1}', '\u{1F347}', '\u{1F37F}',
  '\u{1F369}', '\u{1F95B}', '\u{1F352}', '\u{1F36A}', '\u{1F9C3}',
  '\u{1F36B}', '\u{1F353}',
];

enum _Phase { start, r1Look, r1Pick, r2, r3Look, r3Pick, result }

/// Port of assessment-memory.html, assessment mode (3 rounds: table, lanterns,
/// shelf). Score = correct / 16.
///
/// NOT ported: the training mode (word recall, grid, what's missing, reverse
/// numbers), resuming a half-finished run (`omega_mem_state`), and the
/// lantern tones (WebAudio).
class MemoryAssessmentScreen extends ConsumerStatefulWidget {
  const MemoryAssessmentScreen({super.key});

  @override
  ConsumerState<MemoryAssessmentScreen> createState() => _MemoryState();
}

class _MemoryState extends ConsumerState<MemoryAssessmentScreen>
    with AsmTimers {
  _Phase _phase = _Phase.start;
  int _score = 0;
  int _total = 0;

  // round 1
  List<String> _r1Items = [];
  List<String> _r1Options = [];
  final _r1Sel = <String>{};
  bool _r1Revealed = false;
  bool _cloth = false;

  // round 2
  List<int> _seq = [];
  int _lit = -1;
  bool _r2Input = false;
  int _r2Pos = 0;
  int _r2Correct = 0;

  // round 3
  List<String> _r3Items = [];
  List<int> _r3Slots = [];
  List<String?> _slots = List.filled(9, null);
  List<String> _tray = [];
  String? _selected;
  List<int>? _verdict; // 1 good, 2 reveal, 0 empty
  bool _r3Done = false;

  void _round1() {
    _r1Items = sample(_emojis, 6);
    _r1Sel.clear();
    _r1Revealed = false;
    _cloth = false;
    setState(() => _phase = _Phase.r1Look);
    after(const Duration(milliseconds: 4500), () => setState(() => _cloth = true));
    after(const Duration(milliseconds: 5500), () {
      final distractors =
          sample(_emojis.where((e) => !_r1Items.contains(e)), 6);
      setState(() {
        _r1Options = shuffled([..._r1Items, ...distractors]);
        _phase = _Phase.r1Pick;
      });
    });
  }

  void _r1Confirm() {
    var correct = 0;
    for (final e in _r1Sel) {
      if (_r1Items.contains(e)) correct++;
    }
    _score += correct;
    _total += 6;
    setState(() => _r1Revealed = true);
    after(const Duration(milliseconds: 1500), _round2);
  }

  void _round2() {
    _seq = List.generate(4, (_) => rng.nextInt(4));
    _r2Input = false;
    _r2Pos = 0;
    _r2Correct = 0;
    _lit = -1;
    setState(() => _phase = _Phase.r2);
    var step = 0;
    void play() {
      if (step >= _seq.length) {
        after(const Duration(milliseconds: 500),
            () => setState(() => _r2Input = true));
        return;
      }
      setState(() => _lit = _seq[step]);
      // The prototype's playTone(FREQS[idx]) on every tile that lights up.
      ref.read(soundServiceProvider).playTile(_seq[step]);
      after(const Duration(milliseconds: 500), () {
        setState(() => _lit = -1);
        step++;
        after(const Duration(milliseconds: 300), play);
      });
    }

    after(const Duration(seconds: 1), play);
  }

  void _r2Tap(int i) {
    if (!_r2Input || _r2Pos >= 4) return;
    setState(() => _lit = i);
    ref.read(soundServiceProvider).playTile(i);
    after(const Duration(milliseconds: 300), () => setState(() => _lit = -1));
    if (i == _seq[_r2Pos]) _r2Correct++;
    setState(() => _r2Pos++);
    if (_r2Pos == 4) {
      _score += _r2Correct;
      _total += 4;
      _r2Input = false;
      after(const Duration(milliseconds: 1500), _round3);
    }
  }

  void _round3() {
    _r3Items = sample(_shelfItems, 6);
    _r3Slots = sample(List.generate(9, (i) => i), 6);
    _slots = List.filled(9, null);
    _tray = [];
    _selected = null;
    _verdict = null;
    _r3Done = false;
    setState(() => _phase = _Phase.r3Look);
    after(const Duration(seconds: 8), () {
      setState(() {
        _tray = shuffled(_r3Items);
        _phase = _Phase.r3Pick;
      });
    });
  }

  void _put(String item, int slot) {
    setState(() {
      final from = _slots.indexOf(item);
      if (from >= 0) _slots[from] = null;
      _tray.remove(item);
      final old = _slots[slot];
      if (old != null && old != item) _tray.add(old);
      _slots[slot] = item;
      _selected = null;
    });
  }

  void _r3Confirm() {
    var r = 0;
    final v = List.filled(9, 0);
    for (var s = 0; s < 9; s++) {
      final it = _slots[s];
      if (it == null) continue;
      final k = _r3Items.indexOf(it);
      if (_r3Slots[k] == s) {
        r++;
        v[s] = 1;
      } else {
        v[s] = 2;
      }
    }
    _score += r;
    _total += 6;
    setState(() {
      _verdict = v;
      _r3Done = true;
    });
    after(const Duration(milliseconds: 1500), _finish);
  }

  void _finish() {
    final acc = _total == 0 ? 0 : (_score / _total * 100).round();
    _acc = acc;
    setState(() => _phase = _Phase.result);
    ref.read(profileProvider.notifier).recordSkill('memory', acc,
        responses: ResponseRecorder.instance.take('memory')).catchError((_) {});
  }

  int _acc = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    switch (_phase) {
      case _Phase.start:
        return AssessmentShell(
          step: 0,
          centered: false,
          footer: AsmButton(label: l.memStartBtn, onPressed: _round1),
          body: Padding(
            padding: const EdgeInsets.only(top: 40),
            child: StartInterstitial(
                emoji: '\u{1F9E0}', title: l.memStartTitle, desc: l.memStartDesc),
          ),
        );
      case _Phase.r1Look:
        return AssessmentShell(
          step: 0,
          centered: false,
          body: _r1Look(l),
        );
      case _Phase.r1Pick:
        return AssessmentShell(
          step: 0,
          centered: false,
          footer: _r1Revealed
              ? null
              : AsmButton(
                  label: l.asmConfirm,
                  onPressed: _r1Sel.length == 6 ? _r1Confirm : null),
          body: _r1Pick(l),
        );
      case _Phase.r2:
        return AssessmentShell(step: 1, centered: false, body: _r2(l));
      case _Phase.r3Look:
        return AssessmentShell(step: 2, centered: false, body: _r3Look(l));
      case _Phase.r3Pick:
        return AssessmentShell(
          step: 2,
          centered: false,
          footer: _r3Done
              ? null
              : AsmButton(
                  label: l.asmConfirm,
                  onPressed: _tray.isEmpty ? _r3Confirm : null),
          body: _r3Pick(l),
        );
      case _Phase.result:
        return AssessmentResult(
          accuracy: _acc,
          greatTitle: l.memTransGreat,
          greatDesc: l.memTransGreatDesc,
          encourageTitle: l.memTransEncourage,
          encourageDesc: l.memTransEncourageDesc,
          buttonLabel: l.asmNext,
          onNext: () => context.go(Routes.assessmentAttention),
        );
    }
  }

  // ---- round 1 -----------------------------------------------------------
  Widget _r1Look(AppLocalizations l) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        children: [
          InstructionBox(l.memR1Look, bottom: 24),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Container(
              height: 220,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFEAB308), Color(0xFFCA8A04)]),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 24,
                      offset: const Offset(0, 12)),
                ],
              ),
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        runAlignment: WrapAlignment.center,
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          for (var i = 0; i < _r1Items.length; i++)
                            PopIn(
                              delay: Duration(milliseconds: i * 100),
                              child: Text(_r1Items[i],
                                  style: const TextStyle(fontSize: 48)),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: AnimatedSlide(
                      duration: const Duration(milliseconds: 700),
                      curve: const Cubic(0.65, 0, 0.35, 1),
                      offset: Offset(0, _cloth ? 0 : -1.01),
                      child: const CustomPaint(painter: _ClothPainter()),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: const _DrainBar(seconds: 5),
          ),
        ],
      ),
    );
  }

  Widget _r1Pick(AppLocalizations l) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        children: [
          InstructionBox(l.memR1Pick, bottom: 24),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 4,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: [
                for (final e in _r1Options) _r1Option(e),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _r1Option(String e) {
    final sel = _r1Sel.contains(e);
    var border = sel ? OmegaPalette.primary : OmegaPalette.border;
    var fill = sel ? selectedFill : Colors.white;
    if (_r1Revealed) {
      if (_r1Items.contains(e)) {
        border = OmegaPalette.success;
        fill = correctFill;
      } else if (sel) {
        border = OmegaPalette.error;
        fill = wrongFill;
      }
    }
    return OptionTile(
      scale: sel && !_r1Revealed ? 1.05 : 1,
      border: border,
      fill: fill,
      onTap: _r1Revealed
          ? null
          : () => setState(() {
                if (sel) {
                  _r1Sel.remove(e);
                } else if (_r1Sel.length < 6) {
                  _r1Sel.add(e);
                }
              }),
      child: Text(e, style: const TextStyle(fontSize: 34)),
    );
  }

  // ---- round 2 -----------------------------------------------------------
  Widget _r2(AppLocalizations l) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        children: [
          InstructionBox(_r2Input ? l.memR2Pick : l.memR2Look, bottom: 24),
          const SizedBox(height: 20),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 4; i++) ...[
                  if (i > 0) const SizedBox(width: 16),
                  _Lantern(
                      color: _lanternColors[i],
                      lit: _lit == i,
                      onTap: () => _r2Tap(i)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 30,
            child: Text(
              _r2Input ? '${'\u25CF' * _r2Pos}${'\u25CB' * (4 - _r2Pos)}' : '',
              style: const TextStyle(
                  fontSize: 24,
                  letterSpacing: 8,
                  color: OmegaPalette.primary,
                  fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  // ---- round 3 -----------------------------------------------------------
  Widget _shelf({required bool show}) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 300),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: const Color(0xFFCBD5E1),
            borderRadius: BorderRadius.circular(16)),
        child: GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          children: [
            for (var i = 0; i < 9; i++)
              show ? _lookSlot(i) : _pickSlot(i),
          ],
        ),
      ),
    );
  }

  Widget _slotBox(
      {required Widget? child, bool empty = false, Color? border, Color? fill}) {
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill ?? (empty ? const Color(0xFFF1F5F9) : Colors.white),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: border ?? OmegaPalette.border,
          width: 2,
          style: empty ? BorderStyle.solid : BorderStyle.solid,
        ),
      ),
      child: child,
    );
  }

  Widget _lookSlot(int i) {
    final k = _r3Slots.indexOf(i);
    return _slotBox(
      child: k >= 0
          ? FittedBox(
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Text(_r3Items[k], style: const TextStyle(fontSize: 36)),
              ),
            )
          : null,
    );
  }

  Widget _pickSlot(int i) {
    final item = _slots[i];
    Color? border;
    Color? fill;
    if (_verdict != null && _verdict![i] == 1) {
      border = OmegaPalette.success;
      fill = correctFill;
    } else if (_verdict != null && _verdict![i] == 2) {
      border = const Color(0xFFF59E0B);
      fill = const Color(0xFFFEF3C7);
    }
    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => !_r3Done,
      onAcceptWithDetails: (d) => _put(d.data, i),
      builder: (context, cand, _) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (!_r3Done && _selected != null && item != _selected) {
            _put(_selected!, i);
          }
        },
        child: _slotBox(
          empty: item == null,
          border: border ?? (cand.isNotEmpty ? OmegaPalette.primary : null),
          fill: fill,
          child: item == null
              ? null
              : _TrayItem(
                  emoji: item,
                  selected: _selected == item,
                  enabled: !_r3Done,
                  bare: true,
                  onTap: () => setState(() => _selected = item),
                ),
        ),
      ),
    );
  }

  Widget _r3Look(AppLocalizations l) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        children: [
          InstructionBox(l.memR3Look, bottom: 24),
          _shelf(show: true),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: const _DrainBar(seconds: 8),
          ),
        ],
      ),
    );
  }

  Widget _r3Pick(AppLocalizations l) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        children: [
          InstructionBox(l.memR3Pick, bottom: 10),
          _shelf(show: false),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300, minHeight: 66),
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 66),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: OmegaPalette.border, width: 2),
              ),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final e in _tray)
                    _TrayItem(
                      emoji: e,
                      selected: _selected == e,
                      enabled: !_r3Done,
                      onTap: () => setState(() => _selected = e),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A draggable emoji (`.titem`): drag onto a slot, or tap to select and tap a
/// slot.
class _TrayItem extends StatelessWidget {
  const _TrayItem({
    required this.emoji,
    required this.selected,
    required this.enabled,
    required this.onTap,
    this.bare = false,
  });
  final String emoji;
  final bool selected;
  final bool enabled;
  final bool bare;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Widget box(double opacity) => Opacity(
          opacity: opacity,
          child: AnimatedScale(
            scale: selected ? 1.08 : 1,
            duration: const Duration(milliseconds: 150),
            child: Container(
              width: bare ? double.infinity : 48,
              height: bare ? double.infinity : 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bare
                    ? Colors.transparent
                    : (selected ? selectedFill : OmegaPalette.bg),
                borderRadius: BorderRadius.circular(bare ? 10 : 12),
                border: bare
                    ? null
                    : Border.all(
                        color:
                            selected ? OmegaPalette.primary : OmegaPalette.border,
                        width: 2),
              ),
              child: FittedBox(
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Text(emoji, style: const TextStyle(fontSize: 28)),
                ),
              ),
            ),
          ),
        );
    if (!enabled) return box(1);
    return Draggable<String>(
      data: emoji,
      feedback: Transform.scale(
        scale: 1.2,
        child: Material(
          color: Colors.transparent,
          child: Text(emoji, style: const TextStyle(fontSize: 42)),
        ),
      ),
      childWhenDragging: box(0.3),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: box(1),
      ),
    );
  }
}

class _Lantern extends StatelessWidget {
  const _Lantern({required this.color, required this.lit, required this.onTap});
  final Color color;
  final bool lit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        transform: Matrix4.identity()
          ..translateByDouble(0.0, lit ? -10.0 : 0.0, 0.0, 1.0)
          ..scaleByDouble(lit ? 1.1 : 1.0, lit ? 1.1 : 1.0, 1.0, 1.0),
        transformAlignment: Alignment.center,
        width: 65,
        height: 85,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: lit ? Color.lerp(color, Colors.white, 0.25) : color,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.elliptical(26, 34),
            topRight: Radius.elliptical(26, 34),
            bottomLeft: Radius.elliptical(13, 17),
            bottomRight: Radius.elliptical(13, 17),
          ),
          boxShadow: lit
              ? [
                  BoxShadow(color: color, blurRadius: 30),
                  BoxShadow(color: color, blurRadius: 60),
                ]
              : [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      offset: const Offset(0, 8)),
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10)),
                ],
        ),
        child: const Text('\u{1F3EE}', style: TextStyle(fontSize: 32)),
      ),
    );
  }
}

/// `.timer-bar i` with `animation: drain Ns linear`.
class _DrainBar extends StatelessWidget {
  const _DrainBar({required this.seconds});
  final int seconds;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 6,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
          color: OmegaPalette.border, borderRadius: BorderRadius.circular(10)),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 1, end: 0),
        duration: Duration(seconds: seconds),
        builder: (_, v, __) => Align(
          alignment: AlignmentDirectional.centerStart,
          child: FractionallySizedBox(
            widthFactor: v,
            child: Container(color: OmegaPalette.primary),
          ),
        ),
      ),
    );
  }
}

/// `.cloth`: repeating 45deg stripes, 15px each, #0E9487 / #2EC4B6.
class _ClothPainter extends CustomPainter {
  const _ClothPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-math.pi / 4);
    final d = math.sqrt(size.width * size.width + size.height * size.height);
    final a = Paint()..color = OmegaPalette.primary;
    final b = Paint()..color = OmegaPalette.primaryLight;
    var x = -d;
    var i = 0;
    while (x < d) {
      canvas.drawRect(
          Rect.fromLTWH(x, -d, 15, 2 * d), i.isEven ? a : b);
      x += 15;
      i++;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
