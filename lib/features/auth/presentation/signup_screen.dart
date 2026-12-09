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
import '../../profile/data/profile_controller.dart';
import '../../../core/router/return_path.dart';
import '../data/auth_repository.dart';
import 'auth_errors.dart';

/// Port of signup.html: sign up / login tabs, validation, password strength.
class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isSignup = true;
  bool _obscure = true;
  bool _loading = false;
  bool _nameErr = false, _emailErr = false, _passErr = false;

  /// Why the last attempt failed, in the user's language, shown in the form
  /// until the next attempt.
  String? _error;

  static final _emailRe = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  int get _strength {
    final v = _password.text;
    var score = 0;
    if (v.length >= 6) score++;
    if (v.length >= 10) score++;
    if (RegExp(r'[A-Z]').hasMatch(v) && RegExp(r'[a-z]').hasMatch(v)) score++;
    if (RegExp(r'[0-9]').hasMatch(v)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(v)) score++;
    return score > 4 ? 4 : score;
  }

  bool _validate() {
    setState(() {
      _nameErr = _isSignup && _name.text.trim().length < 2;
      _emailErr = !_emailRe.hasMatch(_email.text.trim());
      _passErr = _password.text.length < 6;
    });
    return !(_nameErr || _emailErr || _passErr);
  }

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    if (!_validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final repo = ref.read(authRepositoryProvider);
    try {
      if (_isSignup) {
        final out = await repo.signUp(
          name: _name.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
        );
        await ref.read(profileProvider.notifier).setName(_name.text.trim());
        await ref
            .read(profileProvider.notifier)
            .setEmail(_email.text.trim());
        if (out == SignUpOutcome.needsEmailConfirmation) {
          if (mounted) {
            _snack(l.checkEmailConfirm);
            setState(() => _isSignup = false);
          }
          return;
        }
        ref.read(authProvider.notifier).refresh();
        if (mounted) context.go(Routes.accountType);
      } else {
        await repo.signIn(email: _email.text.trim(), password: _password.text);
        ref.read(authProvider.notifier).refresh();
        await ref
            .read(profileProvider.notifier)
            .setEmail(_email.text.trim());
        await ref.read(profileProvider.notifier).syncFromRemote();
        if (!mounted) return;
        // Back to the page the link asked for, or the guard's choice: an
        // unfinished onboarding goes to account type, everything else home.
        final from = safeReturnPath(
            GoRouterState.of(context).uri.queryParameters['from']);
        context.go(from ?? Routes.home);
      }
    } catch (e) {
      // The SDK's own message is English prose from the server, so it is
      // mapped to the app's copy instead of being shown as it arrives.
      if (mounted) setState(() => _error = authErrorText(l, e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _google() async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(authRepositoryProvider);
    if (repo.isLocalMode) {
      _snack(l.googleNeedsSupabase);
      return;
    }
    setState(() => _loading = true);
    try {
      _googlePending = true;
      final established = await repo.signInWithGoogle();
      if (established) await _afterOAuth();
      // Otherwise the session arrives via the auth listener in build().
    } catch (e) {
      _googlePending = false;
      if (mounted) _snack(authErrorText(l, e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  bool _handedOff = false;
  bool _googlePending = false;

  Future<void> _afterOAuth() async {
    if (_handedOff) return;
    _handedOff = true;
    ref.read(authProvider.notifier).refresh();
    await ref.read(profileProvider.notifier).syncFromRemote();
    // The router guard sends a new user to onboarding and a returning one home.
    if (mounted) context.go(Routes.home);
  }

  Future<void> _forgot() async {
    final l = AppLocalizations.of(context);
    if (!_emailRe.hasMatch(_email.text.trim())) {
      _snack(l.enterEmailFirst);
      return;
    }
    try {
      await ref.read(authRepositoryProvider).resetPassword(_email.text.trim());
      if (mounted) _snack(l.resetSent);
    } catch (e) {
      if (mounted) _snack(authErrorText(l, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    // Web and mobile Google sign-in return through a deep link: the session
    // lands after this screen launched the browser.
    ref.listen<bool>(authProvider, (prev, next) {
      if (next && prev != true && _googlePending) _afterOAuth();
    });

    return OmegaScaffold(
      body: Column(
        children: [
          // No back arrow: the prototype's onboarding welcome screen was folded
          // into this screen, so there is nothing to go back to.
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
                    _isSignup ? l.headingSignup : l.headingLogin,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _isSignup ? l.subSignup : l.subLogin,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: OmegaPalette.slate),
                  ),
                  const SizedBox(height: 20),
                  _Tabs(
                    isSignup: _isSignup,
                    signupLabel: l.tabSignup,
                    loginLabel: l.tabLogin,
                    onChanged: (v) => setState(() {
                      _isSignup = v;
                      _nameErr = _emailErr = _passErr = false;
                      _error = null;
                    }),
                  ),
                  const SizedBox(height: 20),
                  if (_isSignup) ...[
                    OmegaTextField(
                      label: l.labelName,
                      controller: _name,
                      icon: Icons.person_outline,
                      hint: l.phName,
                      error: _nameErr ? l.errName : null,
                      autofillHints: const [AutofillHints.name],
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() => _nameErr = false),
                    ),
                    const SizedBox(height: 16),
                  ],
                  OmegaTextField(
                    label: l.labelEmail,
                    controller: _email,
                    icon: Icons.mail_outline,
                    hint: l.phEmail,
                    error: _emailErr ? l.errEmail : null,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => setState(() => _emailErr = false),
                  ),
                  const SizedBox(height: 16),
                  OmegaTextField(
                    label: l.labelPassword,
                    controller: _password,
                    icon: Icons.lock_outline,
                    hint: '••••••••',
                    error: _passErr ? l.errPassword : null,
                    obscure: _obscure,
                    autofillHints: [
                      _isSignup
                          ? AutofillHints.newPassword
                          : AutofillHints.password,
                    ],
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
                  if (_isSignup && _password.text.isNotEmpty)
                    _StrengthBars(score: _strength),
                  if (!_isSignup)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        onPressed: _forgot,
                        child: Text(
                          l.forgot,
                          style: TextStyle(
                            color: OmegaPalette.primary,
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  AuthErrorBox(message: _error),
                  GradientButton(
                    label: _isSignup ? l.btnSignup : l.btnLogin,
                    loading: _loading,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(child: Divider(color: OmegaPalette.border)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(l.orText,
                            style: Theme.of(context).textTheme.bodySmall),
                      ),
                      Expanded(child: Divider(color: OmegaPalette.border)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _SocialButton(
                    label: l.continueWithGoogle,
                    icon: Icons.g_mobiledata,
                    onTap: _loading ? () {} : _google,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Both halves flex: the English footer ("Already have an
                      // account?" plus "Login") is wider than the Arabic one
                      // and overflows a narrow column at a large font scale.
                      Flexible(
                        child: Text(_isSignup ? l.footerSignup : l.footerLogin,
                            style: Theme.of(context).textTheme.bodySmall),
                      ),
                      Flexible(
                        child: TextButton(
                          onPressed: () =>
                              setState(() => _isSignup = !_isSignup),
                          child: Text(
                            _isSignup ? l.footerLinkSignup : l.footerLinkLogin,
                            style: TextStyle(
                              color: t.accent,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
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

class _Tabs extends StatelessWidget {
  const _Tabs({
    required this.isSignup,
    required this.signupLabel,
    required this.loginLabel,
    required this.onChanged,
  });
  final bool isSignup;
  final String signupLabel;
  final String loginLabel;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: OmegaPalette.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(OmegaTokens.radiusPill),
      ),
      child: Stack(
        children: [
          // Indicator slides with the same easing curve as the prototype
          // (cubic-bezier(.65,0,.35,1)); AlignmentDirectional handles RTL.
          AnimatedAlign(
            duration: const Duration(milliseconds: 400),
            curve: const Cubic(0.65, 0, 0.35, 1),
            alignment: isSignup
                ? AlignmentDirectional.centerStart
                : AlignmentDirectional.centerEnd,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  gradient: t.brandGradient,
                  borderRadius: BorderRadius.circular(OmegaTokens.radiusPill),
                  boxShadow: [
                    BoxShadow(
                      color: OmegaPalette.primary.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              _tab(context, signupLabel, isSignup, () => onChanged(true)),
              _tab(context, loginLabel, !isSignup, () => onChanged(false)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tab(BuildContext context, String label, bool active,
          VoidCallback onTap) =>
      Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            height: 44,
            alignment: Alignment.center,
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              // merge, so the theme font (Poppins/Cairo) is kept
              style: DefaultTextStyle.of(context).style.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : OmegaPalette.slate,
                  ),
              child: Text(label),
            ),
          ),
        ),
      );
}

class _StrengthBars extends StatelessWidget {
  const _StrengthBars({required this.score});
  final int score;

  @override
  Widget build(BuildContext context) {
    final color = score <= 1
        ? OmegaPalette.error
        : score <= 3
            ? OmegaPalette.warning
            : OmegaPalette.success;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
      child: Row(
        children: [
          for (var i = 0; i < 4; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 4,
                decoration: BoxDecoration(
                  color: i < score ? color : OmegaPalette.border,
                  borderRadius: BorderRadius.circular(OmegaTokens.radiusPill),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton(
      {required this.label, required this.icon, required this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: OmegaPalette.card,
      shape: RoundedRectangleBorder(
        borderRadius: t.rMd,
        side: BorderSide(color: OmegaPalette.border, width: 1.5),
      ),
      child: InkWell(
        borderRadius: t.rMd,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: OmegaPalette.navy),
              const SizedBox(width: 6),
              Flexible(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: OmegaPalette.navy)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
