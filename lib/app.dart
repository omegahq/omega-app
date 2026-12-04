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

class OmegaApp extends ConsumerStatefulWidget {
  const OmegaApp({super.key});

  @override
  ConsumerState<OmegaApp> createState() => _OmegaAppState();
}

class _OmegaAppState extends ConsumerState<OmegaApp>
    with WidgetsBindingObserver {
  Brightness _platform =
      WidgetsBinding.instance.platformDispatcher.platformBrightness;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    final next = WidgetsBinding.instance.platformDispatcher.platformBrightness;
    if (next != _platform) setState(() => _platform = next);
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final mode = ref.watch(viewModeProvider);
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(appSettingsProvider).themeMode;
    final brightness = switch (themeMode) {
      'dark' => Brightness.dark,
      'light' => Brightness.light,
      _ => _platform,
    };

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
      // rebuilt per view mode, language and brightness. AppTheme.build also
      // activates the palette, so `OmegaPalette.*` reads in this frame match.
      theme: AppTheme.build(mode, locale, brightness: brightness),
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
