import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/state/locale_controller.dart';
import '../../../../core/theme/omega_tokens.dart';
import '../../../profile/data/profile_controller.dart';

/// Which avatar set the result screens use (prototype: age 1..12 -> kid).
bool useKidAvatar(WidgetRef ref) {
  final p = ref.read(profileProvider);
  final age = p.isCaregiver ? (p.currentPerson?.age ?? 0) : (p.age ?? 0);
  return age > 0 && age <= 12;
}

/// Shared chrome of every assessment-*.html page: header (exit, 3 progress
/// pills, language button), a scrolling main area with 100px bottom padding,
/// and a footer pinned to the bottom with a fade-out gradient.
class AssessmentShell extends ConsumerWidget {
  const AssessmentShell({
    super.key,
    required this.body,
    this.footer,
    this.step,
    this.centered = true,
    this.guardExit = true,
  });

  final Widget body;
  final Widget? footer;

  /// 0-based active pill; 3 or more marks every pill done; null hides them.
  final int? step;
  final bool centered;
  final bool guardExit;

  Future<void> _exit(BuildContext context) async {
    final l = AppLocalizations.of(context);
    if (guardExit) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(l.asmExitMsg),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l.back)),
            TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l.asmExitAction)),
          ],
        ),
      );
      if (ok != true) return;
    }
    if (context.mounted) context.go(Routes.assessmentIntro);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(localeProvider).languageCode;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _exit(context);
      },
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF8FAFC), Color(0xFFE2E8F0)],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _IconBtn(
                        label: '\u2715',
                        color: OmegaPalette.slate,
                        onTap: () => _exit(context),
                      ),
                      if (step != null) _Pills(step: step!),
                      _IconBtn(
                        label: lang == 'ar' ? 'EN' : '\u0639',
                        color: OmegaPalette.primary,
                        size: 13,
                        onTap: () => ref.read(localeProvider.notifier).toggle(),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: LayoutBuilder(builder: (context, c) {
                          final content = Padding(
                            padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
                            child: body,
                          );
                          return SingleChildScrollView(
                            child: ConstrainedBox(
                              constraints:
                                  BoxConstraints(minHeight: c.maxHeight),
                              child: centered
                                  ? Center(child: content)
                                  : Align(
                                      alignment: Alignment.topCenter,
                                      child: content),
                            ),
                          );
                        }),
                      ),
                      if (footer != null)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                stops: [0.8, 1],
                                colors: [
                                  OmegaPalette.bg,
                                  Color(0x00F8FAFC),
                                ],
                              ),
                            ),
                            child: footer,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  const _IconBtn(
      {required this.label,
      required this.color,
      required this.onTap,
      this.size = 16});
  final String label;
  final Color color;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: OmegaPalette.border),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Text(label,
            style: TextStyle(
                color: color, fontWeight: FontWeight.w700, fontSize: size)),
      ),
    );
  }
}

class _Pills extends StatelessWidget {
  const _Pills({required this.step});
  final int step;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: i == step ? 32 : 24,
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: i < step
                  ? OmegaPalette.blue
                  : (i == step ? OmegaPalette.primary : const Color(0xFFCBD5E1)),
            ),
          ),
        ],
      ],
    );
  }
}

/// `.instruction-box h2`.
class InstructionBox extends StatelessWidget {
  const InstructionBox(this.text, {super.key, this.sub, this.bottom = 15});
  final String text;
  final String? sub;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 50),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      margin: EdgeInsets.only(bottom: bottom),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: (w * 0.05).clamp(16.0, 20.0),
              fontWeight: FontWeight.w800,
              color: OmegaPalette.navy,
              height: 1.4,
            ),
          ),
          if (sub != null)
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(sub!,
                  style: const TextStyle(
                      fontSize: 12, color: OmegaPalette.slate)),
            ),
        ],
      ),
    );
  }
}

/// `.btn`: brand gradient, 54px, disabled = flat #CBD5E1.
class AsmButton extends StatelessWidget {
  const AsmButton({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final on = onPressed != null;
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 54),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: on ? t.brandGradient : null,
          color: on ? null : const Color(0xFFCBD5E1),
          borderRadius: BorderRadius.circular(16),
          boxShadow: on
              ? [
                  BoxShadow(
                      color: OmegaPalette.primary.withValues(alpha: 0.3),
                      blurRadius: 24,
                      offset: const Offset(0, 10)),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: on ? Colors.white : const Color(0xFF94A3B8),
          ),
        ),
      ),
    );
  }
}

/// Start card: floating emoji, title, description (`.interstitial`).
class StartInterstitial extends StatefulWidget {
  const StartInterstitial(
      {super.key, required this.emoji, required this.title, required this.desc});
  final String emoji;
  final String title;
  final String desc;

  @override
  State<StartInterstitial> createState() => _StartInterstitialState();
}

class _StartInterstitialState extends State<StartInterstitial>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1500))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _c,
          builder: (_, child) => Transform.translate(
              offset: Offset(0, -10 * Curves.easeInOut.transform(_c.value)),
              child: child),
          child: Text(widget.emoji, style: const TextStyle(fontSize: 80)),
        ),
        const SizedBox(height: 20),
        Text(widget.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: OmegaPalette.navy,
                height: 1.3)),
        const SizedBox(height: 20),
        SizedBox(
          width: 280,
          child: Text(widget.desc,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 15, color: OmegaPalette.slate, height: 1.5)),
        ),
      ],
    );
  }
}

/// Result card shared by every assessment: round avatar that flips between
/// two photos (250ms when passed, 800ms otherwise) for 2.5s, then the footer
/// button appears. Falls back to the prototype's emoji when assets are gone.
class AssessmentResult extends ConsumerStatefulWidget {
  const AssessmentResult({
    super.key,
    required this.accuracy,
    required this.greatTitle,
    required this.greatDesc,
    required this.encourageTitle,
    required this.encourageDesc,
    required this.buttonLabel,
    required this.onNext,
  });

  final int accuracy;
  final String greatTitle, greatDesc, encourageTitle, encourageDesc;
  final String buttonLabel;
  final VoidCallback onNext;

  @override
  ConsumerState<AssessmentResult> createState() => _AssessmentResultState();
}

class _AssessmentResultState extends ConsumerState<AssessmentResult> {
  Timer? _flip;
  Timer? _done;
  int _idx = 0;
  bool _ready = false;

  bool get _passed => widget.accuracy >= 50;

  @override
  void initState() {
    super.initState();
    _flip = Timer.periodic(Duration(milliseconds: _passed ? 250 : 800), (_) {
      if (mounted) setState(() => _idx = (_idx + 1) % 2);
    });
    _done = Timer(const Duration(milliseconds: 2500), () {
      _flip?.cancel();
      if (mounted) {
        setState(() {
          _idx = 0;
          _ready = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _flip?.cancel();
    _done?.cancel();
    super.dispose();
  }

  String get _asset {
    final kid = useKidAvatar(ref);
    final set = kid ? 'kid' : 'adult';
    if (_passed) return 'assets/avatars/${set}_clap_${_idx + 1}.jpg';
    return 'assets/avatars/${set}_encourage.jpg';
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final size = (w * 0.5).clamp(160.0, 220.0);
    return AssessmentShell(
      step: 3,
      guardExit: false,
      footer: _ready
          ? AsmButton(label: widget.buttonLabel, onPressed: widget.onNext)
          : null,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: OmegaPalette.border,
              border: Border.all(color: Colors.white, width: 5),
              boxShadow: [
                BoxShadow(
                    color: OmegaPalette.navy.withValues(alpha: 0.15),
                    blurRadius: 40,
                    offset: const Offset(0, 15)),
              ],
            ),
            child: Image.asset(
              _asset,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) => Center(
                  child: Text(_passed ? '\u{1F44F}' : '\u{1F49C}',
                      style: const TextStyle(fontSize: 60))),
            ),
          ),
          const SizedBox(height: 20),
          Text(_passed ? widget.greatTitle : widget.encourageTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: OmegaPalette.navy,
                  height: 1.3)),
          const SizedBox(height: 20),
          SizedBox(
            width: 280,
            child: Text(
                '${_passed ? widget.greatDesc : widget.encourageDesc} (${widget.accuracy}%)',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 15, color: OmegaPalette.slate, height: 1.5)),
          ),
        ],
      ),
    );
  }
}

/// `.timer-bar`: 6px rail, fill drains, turns red under 3s.
class TimerBar extends StatelessWidget {
  const TimerBar({super.key, required this.fraction, this.warning = false, this.maxWidth});
  final double fraction;
  final bool warning;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: maxWidth == null ? null : BoxConstraints(maxWidth: maxWidth!),
      height: 6,
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
          color: OmegaPalette.border, borderRadius: BorderRadius.circular(10)),
      alignment: AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: fraction.clamp(0.0, 1.0),
        child: Container(
            color: warning ? OmegaPalette.error : OmegaPalette.primary),
      ),
    );
  }
}

/// Shared bits of the per-skill state machines.
mixin AsmTimers<T extends StatefulWidget> on State<T> {
  final _timers = <Timer>[];
  final _periodic = <Timer>[];

  Timer after(Duration d, VoidCallback f) {
    final t = Timer(d, () {
      if (mounted) f();
    });
    _timers.add(t);
    return t;
  }

  Timer every(Duration d, void Function(Timer) f) {
    final t = Timer.periodic(d, (t) {
      if (mounted) f(t);
    });
    _periodic.add(t);
    return t;
  }

  void cancelAll() {
    for (final t in _timers) {
      t.cancel();
    }
    for (final t in _periodic) {
      t.cancel();
    }
    _timers.clear();
    _periodic.clear();
  }

  @override
  void dispose() {
    cancelAll();
    super.dispose();
  }
}
