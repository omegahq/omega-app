import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/gen/app_localizations.dart';
import '../router/routes.dart';
import '../state/locale_controller.dart';
import '../theme/omega_tokens.dart';

class _GlassCircle extends StatelessWidget {
  const _GlassCircle({required this.child, required this.onTap, this.size = 44, this.semantic});
  final Widget child;
  final VoidCallback? onTap;
  final double size;
  final String? semantic;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semantic,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.85),
            border: Border.all(color: OmegaPalette.primary.withValues(alpha: 0.15)),
            boxShadow: [
              BoxShadow(
                color: OmegaPalette.navy.withValues(alpha: 0.05),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Back button; the arrow flips with text direction (html[dir=rtl] scaleX(-1)).
///
/// Without an explicit [onTap] it pops when there is something to pop and
/// otherwise goes home. A screen reached with `go` has an empty stack, and a
/// back button that only pops is a dead control there, which is exactly what
/// the assessment intro was.
class OmegaBackButton extends StatelessWidget {
  const OmegaBackButton({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return _GlassCircle(
      semantic: AppLocalizations.of(context).back,
      onTap: onTap ?? () => backFrom(context),
      child: const BackButtonIcon(),
    );
  }
}

/// Leaves the current screen: pop when a stack exists, else go to [fallback].
void backFrom(BuildContext context, [String fallback = Routes.home]) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}

/// The `EN | ع` pill.
class LangToggle extends ConsumerWidget {
  const LangToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l.switchLanguage,
      child: GestureDetector(
        onTap: () => ref.read(localeProvider.notifier).toggle(),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(OmegaTokens.radiusPill),
            border: Border.all(color: OmegaPalette.primary.withValues(alpha: 0.15)),
            boxShadow: [
              BoxShadow(
                color: OmegaPalette.navy.withValues(alpha: 0.05),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.language, size: 15, color: OmegaPalette.primary),
              const SizedBox(width: 6),
              Text(l.langCurrentLabel,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600, color: OmegaPalette.primary)),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text('|', style: TextStyle(color: OmegaPalette.border)),
              ),
              Text(l.langOtherLabel,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w500, color: OmegaPalette.slate)),
            ],
          ),
        ),
      ),
    );
  }
}

class OmegaTopBar extends StatelessWidget {
  const OmegaTopBar(
      {super.key, this.onBack, this.showBack = true, this.showLang = false});
  final VoidCallback? onBack;
  final bool showBack;

  /// The language switcher lives only on login/signup and in Settings.
  final bool showLang;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(18, 12, 18, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          showBack ? OmegaBackButton(onTap: onBack) : const SizedBox(width: 44),
          if (showLang) const LangToggle() else const SizedBox(width: 44),
        ],
      ),
    );
  }
}

/// Small round icon button used in the home header (38px).
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({super.key, required this.child, required this.onTap, this.label});
  final Widget child;
  final VoidCallback onTap;
  final String? label;

  @override
  Widget build(BuildContext context) =>
      _GlassCircle(size: 38, onTap: onTap, semantic: label, child: child);
}
