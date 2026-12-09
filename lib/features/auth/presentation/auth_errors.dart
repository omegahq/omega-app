import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/omega_tokens.dart';
import '../data/auth_error.dart';

/// The app's own words for an auth failure.
String authErrorText(AppLocalizations l, Object error) =>
    switch (authFailureOf(error)) {
      AuthFailure.invalidCredentials => l.authErrInvalidCredentials,
      AuthFailure.emailNotConfirmed => l.authErrEmailNotConfirmed,
      AuthFailure.emailTaken => l.authErrEmailTaken,
      AuthFailure.weakPassword => l.authErrWeakPassword,
      AuthFailure.samePassword => l.authErrSamePassword,
      AuthFailure.rateLimited => l.authErrRateLimited,
      AuthFailure.network => l.authErrNetwork,
      AuthFailure.sessionExpired => l.authErrSessionExpired,
      AuthFailure.unknown => l.genericError,
    };

/// The failure panel a form shows above its submit button. Unlike a snack bar
/// it stays until the next attempt, so the reason is still on screen while the
/// user fixes the field it points at.
class AuthErrorBox extends StatelessWidget {
  const AuthErrorBox({super.key, required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final m = message;
    if (m == null || m.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: OmegaPalette.error.withValues(alpha: 0.08),
        borderRadius: context.tokens.rMd,
        border: Border.all(color: OmegaPalette.error.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, size: 18, color: OmegaPalette.error),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              m,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: OmegaPalette.error,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
