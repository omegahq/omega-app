import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/omega_scaffold.dart';
import '../../home/presentation/widgets/home_cards.dart' show StripCard;
import '../../settings/presentation/widgets/settings_bits.dart'
    show SettingsBackButton;
import '../data/sleep_stress_controller.dart';
import '../domain/sleep_stress.dart';
import 'widgets/flow_bits.dart';

/// Sleep & stress survey and result. The prototype has no such screen; the
/// layout follows the app's own cards and tokens. The service returns its
/// generated text in English, shown as-is in every locale.
class SleepStressScreen extends ConsumerStatefulWidget {
  const SleepStressScreen({super.key});
  @override
  ConsumerState<SleepStressScreen> createState() => _State();
}

class _State extends ConsumerState<SleepStressScreen> {
  double _hours = 7;
  String _regularity = 'regular';
  bool _caffeine = false, _tired = false;
  int _stress = 5;
  bool _showResult = false;

  /// The service accepts exactly these English values (see its scoring
  /// rubric); the localized labels map onto them.
  static const _regularityPayload = {
    'regular': 'Regular',
    'slight': 'Slightly irregular',
    'irregular': 'Irregular',
  };

  /// 80/60 cuts of the service's own categorization (not bandOf's 70/40).
  static Band _band(int score) =>
      score >= 80 ? Band.high : score >= 60 ? Band.mid : Band.low;

  String _category(AppLocalizations l, String c) => switch (c) {
        'Healthy Sleep & Low Stress' => l.ssCatHealthy,
        'Moderate Sleep/Stress Issues' => l.ssCatModerate,
        'Poor Sleep & High Stress' => l.ssCatPoor,
        _ => c,
      };

  void _submit() {
    ref.read(sleepStressProvider.notifier).submit(SleepStressSurvey(
          sleepDurationHours: _hours,
          sleepRegularity: _regularityPayload[_regularity]!,
          caffeineAfter4pm: _caffeine,
          stressLevel: _stress,
          feelsTiredOnWaking: _tired,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // A finished submit with a fresh report flips the screen to the result.
    ref.listen(sleepStressProvider, (prev, next) {
      if (prev?.busy == true &&
          !next.busy &&
          !next.failed &&
          next.report != null) {
        setState(() => _showResult = true);
      }
    });
    final st = ref.watch(sleepStressProvider);

    final showResult = _showResult && st.report != null;
    return OmegaScaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(22, 12, 22, 8),
            child: Row(
              children: [
                SettingsBackButton(onTap: () => context.pop()),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(l.ssTitle,
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: OmegaPalette.navy)),
                ),
              ],
            ),
          ),
          Expanded(
            child: showResult
                ? _result(context, l, st.report!)
                : _form(context, l, st),
          ),
        ],
      ),
      bottom: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(22, 8, 22, 20),
        child: showResult
            ? GradientButton(
                label: l.ssDone,
                showArrow: false,
                onPressed: () => context.pop(),
              )
            : GradientButton(
                label: l.ssSubmit,
                loading: st.busy,
                onPressed: st.busy ? null : _submit,
              ),
      ),
    );
  }

  Widget _form(BuildContext context, AppLocalizations l, SleepStressState st) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 6, 22, 24),
      children: [
        Text(l.ssIntro,
            style: const TextStyle(
                fontSize: 13.5, color: OmegaPalette.slate, height: 1.55)),
        const SizedBox(height: 14),
        if (st.failed) ...[
          StripCard(
            borderColor: OmegaPalette.error,
            child: Row(
              children: [
                const Icon(Icons.cloud_off_outlined,
                    color: OmegaPalette.error, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(l.ssFailed,
                      style: const TextStyle(
                          fontSize: 13,
                          color: OmegaPalette.error,
                          height: 1.45)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        _card(
          title: l.ssQDuration,
          value: l.ssHoursValue(
              _hours == _hours.roundToDouble() ? '${_hours.round()}' : '$_hours'),
          child: Slider(
            value: _hours,
            min: 3,
            max: 12,
            divisions: 18,
            onChanged: (v) => setState(() => _hours = v),
          ),
        ),
        const SizedBox(height: 14),
        _card(
          title: l.ssQRegularity,
          child: _choices([
            ('regular', l.ssRegRegular),
            ('slight', l.ssRegSlight),
            ('irregular', l.ssRegIrregular),
          ], _regularity, (v) => setState(() => _regularity = v)),
        ),
        const SizedBox(height: 14),
        _card(
          title: l.ssQCaffeine,
          child: _choices([
            ('no', l.ssNo),
            ('yes', l.ssYes),
          ], _caffeine ? 'yes' : 'no',
              (v) => setState(() => _caffeine = v == 'yes')),
        ),
        const SizedBox(height: 14),
        _card(
          title: l.ssQStress,
          value: l.ssStressValue('$_stress'),
          child: Slider(
            value: _stress.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            onChanged: (v) => setState(() => _stress = v.round()),
          ),
        ),
        const SizedBox(height: 14),
        _card(
          title: l.ssQTired,
          child: _choices([
            ('no', l.ssNo),
            ('yes', l.ssYes),
          ], _tired ? 'yes' : 'no', (v) => setState(() => _tired = v == 'yes')),
        ),
        const SizedBox(height: 14),
        Text(l.ssEnglishNote,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: OmegaPalette.slate)),
      ],
    );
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
                  gradient:
                      options[i].$1 == selected ? t.brandGradient : null,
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

  Widget _result(
      BuildContext context, AppLocalizations l, SleepStressReport r) {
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
