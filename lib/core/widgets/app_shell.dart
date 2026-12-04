import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../l10n/gen/app_localizations.dart';
import '../router/routes.dart';
import '../theme/omega_tokens.dart';

/// Wraps the four top-level destinations with a bottom navigation bar.
/// Everything else (assessment, exercise, onboarding, memory bank...) is
/// outside the shell and keeps its own full-screen layout.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});
  final String location;
  final Widget child;

  static const destinations = [
    (route: Routes.home, icon: Icons.home_outlined, active: Icons.home_rounded),
    (
      route: Routes.progress,
      icon: Icons.bar_chart_outlined,
      active: Icons.bar_chart_rounded
    ),
    (
      route: Routes.weeklySchedule,
      icon: Icons.calendar_today_outlined,
      active: Icons.calendar_month
    ),
    (
      route: Routes.settings,
      icon: Icons.settings_outlined,
      active: Icons.settings
    ),
  ];

  int get _index {
    final i = destinations.indexWhere((d) => location == d.route);
    return i < 0 ? 0 : i;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final labels = [
      l.navHome,
      l.navProgress,
      l.navSchedule,
      l.navSettings,
    ];
    final selected = _index;
    return Scaffold(
      // Child screens carry their own SafeArea; the bar owns the bottom inset.
      body: MediaQuery.removePadding(
          context: context, removeBottom: true, child: child),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: OmegaPalette.card,
          border: Border(top: BorderSide(color: OmegaPalette.border, width: 1.5)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 62,
            child: Row(
              children: [
                for (var i = 0; i < destinations.length; i++)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: i == selected,
                      label: labels[i],
                      child: InkWell(
                        onTap: i == selected
                            ? null
                            : () => context.go(destinations[i].route),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                                i == selected
                                    ? destinations[i].active
                                    : destinations[i].icon,
                                size: 23,
                                color: i == selected
                                    ? t.accent
                                    : OmegaPalette.textMuted),
                            const SizedBox(height: 3),
                            Text(labels[i],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: i == selected
                                        ? t.accent
                                        : OmegaPalette.textMuted)),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
