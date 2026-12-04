import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/omega_tokens.dart';
import '../domain/session_games.dart';

/// End-of-call overlay. Kids see time, games, correct, stars and level;
/// adults see time, memories seen, games and stars (as in the prototype).
class CallSummary extends StatelessWidget {
  const CallSummary({
    super.key,
    required this.kid,
    required this.time,
    required this.viewed,
    required this.progress,
    required this.onHome,
  });

  final bool kid;
  final Duration time;
  final int viewed;
  final GameProgress progress;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final clock = '${time.inMinutes}:'
        '${(time.inSeconds % 60).toString().padLeft(2, '0')}';
    return Container(
      color: OmegaPalette.deepSurface,
      child: Center(
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.emoji_events_rounded,
                color: OmegaPalette.warning, size: 64),
            const SizedBox(height: 16),
            Text(kid ? l.mpEndTitleKid : l.mpEndTitle,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                  kid
                      ? l.mpEndDescKid
                      : (progress.stars > 0
                          ? l.mpEndDescStars('${progress.stars}')
                          : l.mpEndDesc),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.7))),
            ),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 28,
              runSpacing: 12,
              children: [
                _stat(clock, l.mpTime),
                if (kid) ...[
                  _stat('${progress.games}', l.mpGames),
                  _stat('${progress.correct}', l.mpCorrect),
                  _stat('${progress.stars}', l.mpStars),
                  _stat('${progress.level}', l.mpLevel),
                ] else ...[
                  _stat('$viewed', l.mpViewed),
                  _stat('${progress.games}', l.mpGames),
                  _stat('${progress.stars}', l.mpStars),
                ],
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: OmegaPalette.primary,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 28, vertical: 14)),
              onPressed: onHome,
              child: Text(l.mpHome),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _stat(String value, String label) => Column(children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w900)),
        Text(label,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6), fontSize: 12)),
      ]);
}
