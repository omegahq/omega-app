import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n/gen/app_localizations.dart';
import 'core/platform/system_ui.dart';
import 'core/router/app_router.dart';
import 'core/state/app_settings.dart';
import 'core/state/locale_controller.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_frame.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/demo/data/demo_mode.dart';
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

  /// The demo-mode system UI that is currently applied, so it is changed only
  /// on a real change and can be undone on the way out. Starts false: the app
  /// does not touch the system UI until demo mode asks it to.
  bool _demoSystemUi = false;

  /// Demo mode is for full-screen captures, so it hides the status and
  /// navigation bars while it is on and puts them back when it goes off.
  void _applyDemoSystemUi(bool demoActive) {
    if (_demoSystemUi == demoActive) return;
    _demoSystemUi = demoActive;
    applyDemoSystemUi(demoActive);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // A session restored at start-up has no profile in memory yet: a returning
    // user, or the web Google sign-in, which comes back as a page reload.
    Future.microtask(
        () => ref.read(profileProvider.notifier).hydrateIdentity());
    // Demo mode can already be on when the app starts.
    Future.microtask(
        () => _applyDemoSystemUi(ref.read(demoModeActiveProvider)));
  }

  @override
  void dispose() {
    // Whatever route the exit took, never leave the app without its bars.
    if (_demoSystemUi) applyDemoSystemUi(false);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Android shows the bars again when the app resumes, so demo mode has to
    // hide them again.
    if (state == AppLifecycleState.resumed && _demoSystemUi) {
      applyDemoSystemUi(true);
    }
  }

  @override
  void didChangePlatformBrightness() {
    final next = WidgetsBinding.instance.platformDispatcher.platformBrightness;
    if (next != _platform) setState(() => _platform = next);
  }

  @override
  Widget build(BuildContext context) {
    // Any sign-in, from any route: pull the name and email the account already
    // has instead of showing an empty profile.
    // Demo mode can be switched on and off from Settings, so follow it here.
    ref.listen<bool>(
        demoModeActiveProvider, (_, next) => _applyDemoSystemUi(next));
    ref.listen<bool>(authProvider, (prev, next) {
      if (next && prev != true) {
        ref.read(profileProvider.notifier).hydrateIdentity();
      }
    });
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
