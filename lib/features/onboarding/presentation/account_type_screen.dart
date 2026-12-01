import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/omega_scaffold.dart';
import '../../../core/widgets/step_progress.dart';
import '../../../core/widgets/top_bar.dart';
import '../../profile/data/profile_controller.dart';
import '../../profile/domain/models.dart';

class AccountTypeScreen extends ConsumerStatefulWidget {
  const AccountTypeScreen({super.key});

  @override
  ConsumerState<AccountTypeScreen> createState() => _AccountTypeScreenState();
}

class _AccountTypeScreenState extends ConsumerState<AccountTypeScreen> {
  AccountType? _selected;
  bool _busy = false;

  Future<void> _continue() async {
    final sel = _selected;
    if (sel == null) return;
    setState(() => _busy = true);
    try {
      await ref.read(profileProvider.notifier).setAccountType(sel);
      if (!mounted) return;
      context.go(sel == AccountType.myself
          ? Routes.profileSetup
          : Routes.careProfileSetup);
    } catch (e) {
      // Profile sync failures no longer block onboarding; in debug the real
      // message is shown so a backend problem stays visible.
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  kDebugMode ? '$e' : AppLocalizations.of(context).genericError)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return OmegaScaffold(
      body: Column(
        children: [
          OmegaTopBar(onBack: () => context.go(Routes.signup)),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const StepProgress(step: 1),
                  const SizedBox(height: 24),
                  Text(l.atHeading,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 6),
                  Text(l.atSub,
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: OmegaPalette.slate)),
                  const SizedBox(height: 24),
                  _OptionCard(
                    title: l.atMyself,
                    desc: l.atMyselfDesc,
                    icon: Icons.person_rounded,
                    gradient: context.tokens.brandGradient,
                    selected: _selected == AccountType.myself,
                    onTap: () => setState(() => _selected = AccountType.myself),
                  ),
                  const SizedBox(height: 14),
                  _OptionCard(
                    title: l.atCaregiver,
                    desc: l.atCaregiverDesc,
                    icon: Icons.favorite_rounded,
                    gradient: OmegaTokens.of(ViewMode.child).accentGradient,
                    selected: _selected == AccountType.caregiver,
                    onTap: () =>
                        setState(() => _selected = AccountType.caregiver),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: OmegaPalette.primary.withValues(alpha: 0.05),
                      borderRadius: context.tokens.rMd,
                      border: Border.all(
                          color: OmegaPalette.primary.withValues(alpha: 0.12)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info_outline,
                            size: 18, color: OmegaPalette.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(l.atInfo,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(height: 1.55)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
            child: GradientButton(
              label: l.continueLabel,
              loading: _busy,
              onPressed: _selected == null ? null : _continue,
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.title,
    required this.desc,
    required this.icon,
    required this.gradient,
    required this.selected,
    required this.onTap,
  });
  final String title;
  final String desc;
  final IconData icon;
  final Gradient gradient;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selected ? OmegaPalette.primary.withValues(alpha: 0.04) : Colors.white,
            borderRadius: t.rLg,
            border: Border.all(
              color: selected ? OmegaPalette.primary : OmegaPalette.border,
              width: 1.5,
            ),
            boxShadow: selected
                ? [BoxShadow(color: t.focusRing, spreadRadius: 4)]
                : t.softShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(gradient: gradient, borderRadius: t.rMd),
                child: Icon(icon, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(desc, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: selected ? 1 : 0,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    gradient: t.brandGradient,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, size: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
