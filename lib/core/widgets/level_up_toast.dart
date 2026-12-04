import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../theme/omega_tokens.dart';

/// Prototype showLevelUpToast: a purple-to-blue pill near the top that
/// slides in, stays 2.5 s and fades out.
void showLevelUpToast(BuildContext context) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  final text = '🎉 ${AppLocalizations.of(context).levelUpToast}';
  late OverlayEntry entry;
  entry = OverlayEntry(builder: (_) => _Toast(text: text, onDone: entry.remove));
  overlay.insert(entry);
}

class _Toast extends StatefulWidget {
  const _Toast({required this.text, required this.onDone});
  final String text;
  final VoidCallback onDone;
  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 3500))
    ..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 70,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Center(
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, child) {
              // 0..0.14 slide in, hold to 0.86 (2.5 s), then fade out.
              final v = _c.value;
              final a = v < 0.14 ? v / 0.14 : v > 0.86 ? (1 - v) / 0.14 : 1.0;
              return Opacity(
                opacity: a.clamp(0.0, 1.0),
                child: Transform.translate(
                    offset: Offset(0, -30 * (1 - a.clamp(0.0, 1.0))),
                    child: child),
              );
            },
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [
                    OmegaPalette.purple,
                    const Color(0xFF3B82F6),
                  ]),
                  borderRadius: BorderRadius.circular(99),
                  boxShadow: [
                    BoxShadow(
                        color: OmegaPalette.purple.withValues(alpha: 0.45),
                        blurRadius: 32,
                        offset: const Offset(0, 12)),
                  ],
                ),
                child: Text(widget.text,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w800)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
