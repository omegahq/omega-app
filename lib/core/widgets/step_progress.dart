import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../theme/omega_tokens.dart';

/// `.progress-wrap`: 3-step bar + "Step n of 3".
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.step});
  final int step;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(OmegaTokens.radiusPill),
          child: SizedBox(
            height: 6,
            child: Stack(
              children: [
                Container(color: OmegaPalette.primary.withValues(alpha: 0.1)),
                FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: step / 3,
                heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(gradient: t.brandGradient),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AppLocalizations.of(context).stepOf3(step),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
