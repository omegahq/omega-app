import 'package:material_ui/material_ui.dart';

import '../theme/omega_tokens.dart';

/// Page background: bg color + the two faint radial tints of `.screen::before`.
class OmegaBackground extends StatelessWidget {
  const OmegaBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
              color: OmegaPalette.bg,
              gradient: OmegaPalette.backgroundGradient),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.7, -0.8),
                  radius: 0.9,
                  colors: [
                    OmegaPalette.purple.withValues(alpha: 0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.7, 0.8),
                  radius: 0.9,
                  colors: [
                    OmegaPalette.primary.withValues(alpha: 0.05),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// Scaffold with the prototype background, SafeArea replacing the fake
/// 52px notch padding of the phone mock.
class OmegaScaffold extends StatelessWidget {
  const OmegaScaffold({super.key, required this.body, this.bottom});
  final Widget body;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: OmegaBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(child: body),
              if (bottom != null) bottom!,
            ],
          ),
        ),
      ),
    );
  }
}
