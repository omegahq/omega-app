import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/omega_logo.dart';
import '../../../core/widgets/omega_scaffold.dart';
import '../../../core/widgets/omega_text_field.dart';
import '../../../core/widgets/top_bar.dart';
import '../data/auth_repository.dart';
import '../data/password_recovery.dart';
import 'auth_errors.dart';

/// Sets a new password, reached only from a password reset link.
///
/// The link signs the user in, so the guard would otherwise take them to the
/// home screen and the password they came to change would stay the same. The
/// recovery flag in [passwordRecoveryProvider] is what routes them here, and
/// what the guard checks before anything else.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  bool _passErr = false, _matchErr = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool _validate() {
    setState(() {
      _passErr = _password.text.length < 6;
      _matchErr = !_passErr && _confirm.text != _password.text;
    });
    return !(_passErr || _matchErr);
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    if (!_validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).updatePassword(_password.text);
      ref.read(passwordRecoveryProvider.notifier).clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.passwordUpdated)));
      // The new password is live and the session is still the one the link
      // opened, so the guard picks the next screen: home, or onboarding.
      context.go(Routes.home);
    } catch (e) {
      if (mounted) setState(() => _error = authErrorText(l, e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// The link may have been opened by mistake, or by someone else. Signing out
  /// is the way back to the ordinary sign-in screen.
  Future<void> _leave() async {
    ref.read(passwordRecoveryProvider.notifier).clear();
    await ref.read(authProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    return OmegaScaffold(
      body: Column(
        children: [
          const OmegaTopBar(showBack: false, showLang: true),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: OmegaLogo()),
                  const SizedBox(height: 20),
                  Text(
                    l.headingResetPassword,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l.subResetPassword,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: OmegaPalette.slate),
                  ),
                  const SizedBox(height: 20),
                  OmegaTextField(
                    label: l.labelNewPassword,
                    controller: _password,
                    icon: Icons.lock_outline,
                    hint: '••••••••',
                    error: _passErr ? l.errPassword : null,
                    obscure: _obscure,
                    autofillHints: const [AutofillHints.newPassword],
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => setState(() => _passErr = false),
                    suffix: IconButton(
                      tooltip: _obscure ? l.showPass : l.hidePass,
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 18,
                        color: OmegaPalette.slate,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  OmegaTextField(
                    label: l.labelConfirmPassword,
                    controller: _confirm,
                    icon: Icons.lock_outline,
                    hint: '••••••••',
                    error: _matchErr ? l.errPasswordMismatch : null,
                    obscure: _obscure,
                    autofillHints: const [AutofillHints.newPassword],
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() => _matchErr = false),
                  ),
                  const SizedBox(height: 20),
                  AuthErrorBox(message: _error),
                  GradientButton(
                    label: l.btnSavePassword,
                    loading: _loading,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _loading ? null : _leave,
                    child: Text(
                      l.signOut,
                      style: TextStyle(
                        color: t.accent,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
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
