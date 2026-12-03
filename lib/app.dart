import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n/gen/app_localizations.dart';
import 'core/router/app_router.dart';
import 'core/state/app_settings.dart';
import 'core/state/locale_controller.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_frame.dart';
import 'features/profile/data/profile_controller.dart';

class OmegaApp extends ConsumerWidget {
  const OmegaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final mode = ref.watch(viewModeProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Omega',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // The Theme (ColorScheme + OmegaTokens extension + font family) is
      // rebuilt per view mode and language.
      theme: AppTheme.build(mode, locale),
      // Settings > Font Size (prototype `data-font-size` on <html>).
      builder: (context, child) {
        final scale = ref.watch(appSettingsProvider).textScale;
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          // Phone-width column on a wide window (desktop and web).
          child: AppFrame(child: child!),
        );
      },
    );
  }
}
