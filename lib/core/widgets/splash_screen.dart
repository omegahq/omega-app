import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/omega_tokens.dart';
import 'omega_logo.dart';

/// Shown by `main()` before Supabase and preferences are ready. It must not
/// depend on providers, localisation or the router, so it uses plain colours.
/// The mark pulses gently and three dots bounce underneath as the "waiting"
/// animation. The dots keep moving even when the OS "remove animations" or
/// battery-saver setting is on, because they are the only sign that the app
/// is still starting; only the logo pulse stops then.
/// The saved Auto/Light/Dark value, as `main()` reads it for the splash.
Future<String> savedThemeMode() async =>
    (await SharedPreferences.getInstance()).getString('omega_theme_mode') ??
    'system';

///
/// [themeMode] is the saved Auto/Light/Dark value ('system', 'light', 'dark'),
/// read by `main()` from preferences before the first frame. 'system' follows
/// the phone's brightness.
class OmegaSplash extends StatelessWidget {
  const OmegaSplash({super.key, this.themeMode = 'system'});
  final String themeMode;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Omega',
      themeMode: switch (themeMode) {
        'dark' => ThemeMode.dark,
        'light' => ThemeMode.light,
        _ => ThemeMode.system,
      },
      theme: ThemeData(brightness: Brightness.light),
      darkTheme: ThemeData(brightness: Brightness.dark),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
    // Do not let the OS "remove animations" setting speed this up or skip it.
    animationBehavior: AnimationBehavior.preserve,
  );

  @override
  void initState() {
    super.initState();
    _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: dark ? OmegaPalette.dark.bg : Colors.white,
      body: Semantics(
        label: 'Omega',
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            // 0 -> 1 -> 0 over one cycle.
            final wave = (1 - (2 * _c.value - 1).abs());
            final still = MediaQuery.of(context).disableAnimations;
            final eased = still ? 1.0 : Curves.easeInOut.transform(wave);
            return Stack(
              children: [
                Center(
                  child: Opacity(
                    opacity: 0.55 + 0.45 * eased,
                    child: Transform.scale(
                      scale: 0.94 + 0.06 * eased,
                      child: const OmegaLogo(size: 120),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.center,
                  child: Transform.translate(
                    offset: const Offset(0, 100),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < 3; i++) _Dot(_c.value, i),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.t, this.index);
  final double t;
  final int index;

  @override
  Widget build(BuildContext context) {
    // Each dot is offset by a third of the cycle.
    final p = (t - index / 3) % 1.0;
    final up = p < 0.5
        ? Curves.easeOut.transform(p * 2)
        : Curves.easeIn.transform(2 - p * 2);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Transform.translate(
        offset: Offset(0, -8 * up),
        child: Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).brightness == Brightness.dark
                ? Color.lerp(
                    OmegaPalette.dark.track, OmegaPalette.dark.primary, up)
                : Color.lerp(
                    const Color(0xFFB9DDD9), const Color(0xFF0E9487), up),
          ),
        ),
      ),
    );
  }
}
