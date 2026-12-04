import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/omega_tokens.dart';

final rng = Random();

List<T> shuffled<T>(Iterable<T> a) => [...a]..shuffle(rng);
List<T> sample<T>(Iterable<T> a, int n) => shuffled(a).take(n).toList();

/// `popIn` keyframe: scale 0 -> 1 with an overshoot, after [delay].
class PopIn extends StatefulWidget {
  const PopIn({super.key, required this.child, this.delay = Duration.zero});
  final Widget child;
  final Duration delay;

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 400));

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: Curves.easeOutBack);
    return AnimatedBuilder(
      animation: a,
      builder: (_, child) => Opacity(
        opacity: _c.value.clamp(0.0, 1.0),
        child: Transform.scale(scale: a.value.clamp(0.0, 1.3), child: child),
      ),
      child: widget.child,
    );
  }
}

/// `shake` keyframe (translateX -5 / 5), used for wrong answers.
class Shake extends StatefulWidget {
  const Shake({super.key, required this.child, required this.trigger});
  final Widget child;

  /// Increment to replay the shake.
  final int trigger;

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 300));

  @override
  void didUpdateWidget(Shake old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) => Transform.translate(
          offset: Offset(sin(_c.value * 2 * pi) * -5, 0), child: child),
      child: widget.child,
    );
  }
}

/// White rounded option tile used by several games (`.p-opt`, `.opt-btn`...).
class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.child,
    required this.onTap,
    this.border,
    this.fill,
    this.radius = 16,
    this.borderWidth = 2,
    this.scale = 1,
    this.shadow = true,
  });
  final Widget child;
  final VoidCallback? onTap;
  final Color? border;
  final Color? fill;
  final double radius;
  final double borderWidth;
  final double scale;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedScale(
        scale: scale,
        duration: const Duration(milliseconds: 200),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill ?? OmegaPalette.card,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
                color: border ?? OmegaPalette.border, width: borderWidth),
            boxShadow: shadow
                ? [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4)),
                  ]
                : null,
          ),
          child: child,
        ),
      ),
    );
  }
}

// Answer feedback fills. Light keeps the pastel tints; dark uses deep tinted
// surfaces so the (light) answer text stays readable.
Color get correctFill =>
    OmegaPalette.isDark ? const Color(0xFF143A2B) : const Color(0xFFDCFCE7);
Color get wrongFill =>
    OmegaPalette.isDark ? const Color(0xFF3D1F24) : const Color(0xFFFEE2E2);
Color get selectedFill =>
    OmegaPalette.isDark ? OmegaPalette.selected : const Color(0xFFF0FDFA);
