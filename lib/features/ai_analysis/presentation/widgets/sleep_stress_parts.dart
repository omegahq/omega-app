import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/theme/omega_tokens.dart';
import '../../../home/presentation/widgets/home_cards.dart' show StripCard;
import '../../domain/sleep_stress.dart';
import 'flow_bits.dart';

/// The five answers, held while the questions are on screen. The form and
/// the daily check-in sheet both fill this in, then submit it.
class SleepStressAnswers {
  double hours = 7;
  String regularity = 'regular';
  bool caffeine = false;
  bool tired = false;
  int stress = 5;

  /// The service accepts exactly these English values (see its scoring
  /// rubric); the localized labels map onto them.
  static const regularityPayload = {
    'regular': 'Regular',
    'slight': 'Slightly irregular',
    'irregular': 'Irregular',
  };

  SleepStressSurvey toSurvey() => SleepStressSurvey(
        sleepDurationHours: hours,
        sleepRegularity: regularityPayload[regularity]!,
        caffeineAfter4pm: caffeine,
        stressLevel: stress,
        feelsTiredOnWaking: tired,
      );
}

/// The question cards: duration, regularity, caffeine, stress, tiredness.
/// Mutates [answers] and rebuilds itself; the owner reads [answers] on submit.
class SleepStressQuestions extends StatefulWidget {
  const SleepStressQuestions({super.key, required this.answers});
  final SleepStressAnswers answers;

  @override
  State<SleepStressQuestions> createState() => _SleepStressQuestionsState();
}

class _SleepStressQuestionsState extends State<SleepStressQuestions> {
  SleepStressAnswers get a => widget.answers;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(children: [
      _card(
        title: l.ssQDuration,
        value: l.ssHoursValue(a.hours == a.hours.roundToDouble()
            ? '${a.hours.round()}'
            : '${a.hours}'),
        child: Slider(
          value: a.hours,
          min: 3,
          max: 12,
          divisions: 18,
          onChanged: (v) => setState(() => a.hours = v),
        ),
      ),
      const SizedBox(height: 14),
      _card(
        title: l.ssQRegularity,
        child: _choices([
          ('regular', l.ssRegRegular),
          ('slight', l.ssRegSlight),
          ('irregular', l.ssRegIrregular),
        ], a.regularity, (v) => setState(() => a.regularity = v)),
      ),
      const SizedBox(height: 14),
      _card(
        title: l.ssQCaffeine,
        child: _choices([
          ('no', l.ssNo),
          ('yes', l.ssYes),
        ], a.caffeine ? 'yes' : 'no',
            (v) => setState(() => a.caffeine = v == 'yes')),
      ),
      const SizedBox(height: 14),
      _card(
        title: l.ssQStress,
        value: l.ssStressValue('${a.stress}'),
        child: Slider(
          value: a.stress.toDouble(),
          min: 1,
          max: 10,
          divisions: 9,
          onChanged: (v) => setState(() => a.stress = v.round()),
        ),
      ),
      const SizedBox(height: 14),
      _card(
        title: l.ssQTired,
        child: _choices([
          ('no', l.ssNo),
          ('yes', l.ssYes),
        ], a.tired ? 'yes' : 'no',
            (v) => setState(() => a.tired = v == 'yes')),
      ),
    ]);
  }

  Widget _card({required String title, String? value, required Widget child}) {
    return StripCard(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: OmegaPalette.navy)),
                ),
                if (value != null)
                  Text(value,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: OmegaPalette.primary)),
              ],
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }

  Widget _choices(List<(String, String)> options, String selected,
      ValueChanged<String> onPick) {
    final t = context.tokens;
    return Row(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: InkWell(
              borderRadius: t.rMd,
              onTap: () => onPick(options[i].$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  gradient: options[i].$1 == selected ? t.brandGradient : null,
                  color: options[i].$1 == selected
                      ? null
                      : const Color(0x140E9487),
                  borderRadius: t.rMd,
                ),
                alignment: Alignment.center,
                child: Text(
                  options[i].$2,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: options[i].$1 == selected
                        ? Colors.white
                        : OmegaPalette.navy,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The report: score ring, category, summary, habits, tips, supplements.
class SleepStressResultView extends StatelessWidget {
  const SleepStressResultView({super.key, required this.report});
  final SleepStressReport report;

  /// 80/60 cuts of the service's own categorization (not bandOf's 70/40).
  static Band _band(int score) =>
      score >= 80 ? Band.high : score >= 60 ? Band.mid : Band.low;

  static String _category(AppLocalizations l, String c) => switch (c) {
        'Healthy Sleep & Low Stress' => l.ssCatHealthy,
        'Moderate Sleep/Stress Issues' => l.ssCatModerate,
        'Poor Sleep & High Stress' => l.ssCatPoor,
        _ => c,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final r = report;
    final band = _band(r.score);
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 6, 22, 24),
      children: [
        const SizedBox(height: 8),
        Center(
          child: Container(
            width: 128,
            height: 128,
            decoration: BoxDecoration(
              gradient: bandGradient(band),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: bandColor(band).withValues(alpha: 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${r.score}',
                    style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
                Text(l.ssOutOf,
                    style: const TextStyle(fontSize: 12, color: Colors.white)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text(_category(l, r.statusCategory),
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: bandColor(band))),
        ),
        const SizedBox(height: 18),
        if (r.overallSummary.isNotEmpty) ...[
          _resultCard(l.ssSummary, [r.overallSummary]),
          const SizedBox(height: 14),
        ],
        if (r.habitIssues.isNotEmpty) ...[
          _resultCard(l.ssHabits, r.habitIssues,
              icon: Icons.warning_amber_rounded,
              iconColor: OmegaPalette.warning),
          const SizedBox(height: 14),
        ],
        if (r.recommendations.isNotEmpty) ...[
          _resultCard(l.ssTips, r.recommendations,
              icon: Icons.check_circle_outline,
              iconColor: OmegaPalette.success),
          const SizedBox(height: 14),
        ],
        if (r.supplements.isNotEmpty) ...[
          StripCard(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.ssSupplements,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: OmegaPalette.navy)),
                  const SizedBox(height: 8),
                  for (final s in r.supplements)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.medication_outlined,
                              size: 16, color: OmegaPalette.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text('${s.name}: ${s.purpose}',
                                style: const TextStyle(
                                    fontSize: 13,
                                    color: OmegaPalette.slate,
                                    height: 1.45)),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (r.medicalDisclaimer.isNotEmpty)
          Text(r.medicalDisclaimer,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: OmegaPalette.slate, height: 1.5)),
      ],
    );
  }

  Widget _resultCard(String title, List<String> lines,
      {IconData icon = Icons.notes, Color iconColor = OmegaPalette.primary}) {
    return StripCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: OmegaPalette.navy)),
            const SizedBox(height: 8),
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, size: 16, color: iconColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(line,
                          style: const TextStyle(
                              fontSize: 13,
                              color: OmegaPalette.slate,
                              height: 1.45)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The "AI service unreachable" notice, shared by the screen and the sheet.
class SleepStressFailedNotice extends StatelessWidget {
  const SleepStressFailedNotice({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return StripCard(
      borderColor: OmegaPalette.error,
      child: Row(
        children: [
          const Icon(Icons.cloud_off_outlined,
              color: OmegaPalette.error, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(l.ssFailed,
                style: const TextStyle(
                    fontSize: 13, color: OmegaPalette.error, height: 1.45)),
          ),
        ],
      ),
    );
  }
}
