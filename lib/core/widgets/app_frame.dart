import 'package:material_ui/material_ui.dart';

import '../theme/omega_tokens.dart';

/// Keeps the app in a phone-width column on wide windows (desktop and the web
/// build). Omega's layouts are drawn for a phone, so on a 1280px browser the
/// home grid stretched its cards to half the window each. Narrow windows pass
/// straight through, untouched.
class AppFrame extends StatelessWidget {
  const AppFrame({super.key, required this.child, this.maxWidth = phoneWidth});

  final Widget child;
  final double maxWidth;

  /// The widest the app column gets. Slightly wider than the prototype's
  /// 375px phone, so a tablet in portrait still uses its width.
  static const double phoneWidth = 430;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth <= maxWidth) return child;
      final size = Size(maxWidth, constraints.maxHeight);
      return ColoredBox(
        color: const Color(0xFFE2E8F0),
        child: Center(
          child: Container(
            width: maxWidth,
            height: constraints.maxHeight,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: OmegaPalette.bg,
              boxShadow: [
                const BoxShadow(
                    color: Color(0x330F172A),
                    blurRadius: 40,
                    offset: Offset(0, 12)),
              ],
            ),
            // Children that read the window size see the column, not the
            // whole browser.
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(size: size),
              child: child,
            ),
          ),
        ),
      );
    });
  }
}
