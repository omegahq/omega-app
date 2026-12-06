import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/omega_scaffold.dart';
import '../../../core/widgets/top_bar.dart';
import '../../home/presentation/widgets/home_cards.dart';

class AssessmentIntroScreen extends StatelessWidget {
  const AssessmentIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    const skills = ['memory', 'attention', 'problem', 'visual', 'reasoning'];

    return OmegaScaffold(
      bottom: Padding(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GradientButton(
              label: l.aiStart,
              onPressed: () => context.go(Routes.assessmentMemory),
            ),
            const SizedBox(height: 10),
            Text(l.aiHint, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
      body: Column(
        children: [
          // assessment-intro.html: the back button goes to home.html.
          OmegaTopBar(onBack: () => context.go(Routes.home)),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        gradient: t.brandGradient,
                        shape: BoxShape.circle,
                        boxShadow: t.heroShadows,
                      ),
                      child: const Icon(Icons.psychology_outlined,
                          color: Colors.white, size: 48),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(l.aiHeading,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  Text(l.aiSub,
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: OmegaPalette.slate)),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.timer_outlined,
                          size: 16, color: OmegaPalette.primary),
                      const SizedBox(width: 6),
                      // "Takes about 8-10 minutes" is wider than the Arabic
                      // label and overflowed the centred row on a narrow phone.
                      Flexible(
                        child: Text(l.aiDuration,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: OmegaPalette.primary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(l.aiSkillsTitle,
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final k in skills)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: OmegaPalette.card,
                            borderRadius: t.rMd,
                            border: Border.all(
                                color: OmegaPalette.border, width: 1.5),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(skillIcon(k),
                                  size: 18, color: OmegaPalette.primary),
                              const SizedBox(width: 8),
                              Text(skillName(l, k),
                                  style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: OmegaPalette.primary.withValues(alpha: 0.05),
                      borderRadius: t.rMd,
                      border: Border.all(
                          color: OmegaPalette.primary.withValues(alpha: 0.12)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline,
                            size: 18, color: OmegaPalette.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(l.aiInfo,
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
        ],
      ),
    );
  }
}
