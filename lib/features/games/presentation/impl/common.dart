import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/omega_tokens.dart';

class GInfo extends StatelessWidget {
  const GInfo(this.text, {super.key, this.small});
  final String text;
  final String? small;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 22),
        child: Column(
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: OmegaPalette.slate),
            ),
            if (small != null)
              Text(
                small!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: OmegaPalette.slate),
              ),
          ],
        ),
      );
}

/// Square tile used by the grid games.
class GTile extends StatelessWidget {
  const GTile({
    super.key,
    required this.color,
    this.child,
    this.onTap,
    this.radius = 18,
    this.border,
    this.scale = 1,
    this.gradient,
  });
  final Color color;
  final Gradient? gradient;
  final Widget? child;
  final VoidCallback? onTap;
  final double radius;
  final Border? border;
  final double scale;

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 1,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: onTap == null ? null : (_) => onTap!(),
          child: AnimatedScale(
            scale: scale,
            duration: const Duration(milliseconds: 100),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: gradient == null ? color : null,
                gradient: gradient,
                borderRadius: BorderRadius.circular(radius),
                border: border,
              ),
              child: child,
            ),
          ),
        ),
      );
}

const kFireGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
);
const kLitGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [OmegaPalette.purple, OmegaPalette.blue],
);
