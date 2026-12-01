import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/theme/omega_tokens.dart';

const dayKeys = ['sun', 'mon', 'tue', 'wed', 'thu', 'fri', 'sat'];
const hourOptions = [15, 30, 45, 60, 90, 120];

String dayLabel(AppLocalizations l, String key) => switch (key) {
      'sun' => l.daySun,
      'mon' => l.dayMon,
      'tue' => l.dayTue,
      'wed' => l.dayWed,
      'thu' => l.dayThu,
      'fri' => l.dayFri,
      _ => l.daySat,
    };

/// Section title with the gradient marker bar (`.section-title::before`).
class SetupSectionTitle extends StatelessWidget {
  const SetupSectionTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 14,
            decoration: BoxDecoration(
              gradient: context.tokens.accentGradient,
              borderRadius: BorderRadius.circular(OmegaTokens.radiusPill),
            ),
          ),
          const SizedBox(width: 8),
          Text(text,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w700, color: OmegaPalette.navy)),
        ],
      ),
    );
  }
}

class SetupErrorText extends StatelessWidget {
  const SetupErrorText(this.text, {super.key});
  final String? text;

  @override
  Widget build(BuildContext context) => text == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, top: 6),
          child: Text(text!,
              style: const TextStyle(
                  fontSize: 11.5, fontWeight: FontWeight.w500, color: OmegaPalette.error)),
        );
}

/// `.age-wrap`: - [ number years ] +
class AgeStepper extends StatelessWidget {
  const AgeStepper({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    Widget btn(IconData i, VoidCallback? onTap) => Material(
          color: OmegaPalette.primary.withValues(alpha: 0.08),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Icon(i, color: OmegaPalette.primary),
            ),
          ),
        );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: t.rLg,
        border: Border.all(color: OmegaPalette.border, width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          btn(Icons.remove, value > min ? () => onChanged(value - 1) : null),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('$value',
                  style: const TextStyle(
                      fontSize: 34, fontWeight: FontWeight.w800, color: OmegaPalette.navy)),
              const SizedBox(width: 6),
              Text(l.years, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          btn(Icons.add, value < max ? () => onChanged(value + 1) : null),
        ],
      ),
    );
  }
}

class DayChips extends StatelessWidget {
  const DayChips({super.key, required this.selected, required this.onToggle});
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final d in dayKeys)
          GestureDetector(
            onTap: () => onToggle(d),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              constraints: const BoxConstraints(minWidth: 56, minHeight: 44),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                gradient: selected.contains(d) ? t.brandGradient : null,
                color: selected.contains(d) ? null : Colors.white,
                borderRadius: BorderRadius.circular(OmegaTokens.radiusPill),
                border: Border.all(
                  color: selected.contains(d) ? Colors.transparent : OmegaPalette.border,
                  width: 1.5,
                ),
              ),
              child: Text(
                dayLabel(l, d),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected.contains(d) ? Colors.white : OmegaPalette.navy,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class HoursGrid extends StatelessWidget {
  const HoursGrid({super.key, required this.value, required this.onChanged});
  final int? value;
  final ValueChanged<int> onChanged;

  (String, String) _label(AppLocalizations l, int m) => switch (m) {
        60 => ('1', l.hour1),
        90 => ('1.5', l.hours),
        120 => ('2', l.hours),
        _ => ('$m', l.min),
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    return LayoutBuilder(builder: (context, c) {
      final w = (c.maxWidth - 20) / 3;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final m in hourOptions)
            GestureDetector(
              onTap: () => onChanged(m),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: w,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: value == m
                      ? OmegaPalette.primary.withValues(alpha: 0.08)
                      : Colors.white,
                  borderRadius: t.rMd,
                  border: Border.all(
                    color: value == m ? OmegaPalette.primary : OmegaPalette.border,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    Text(_label(l, m).$1,
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: value == m ? OmegaPalette.primary : OmegaPalette.navy)),
                    Text(_label(l, m).$2,
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ),
        ],
      );
    });
  }
}
