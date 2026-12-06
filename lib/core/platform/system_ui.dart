import 'package:flutter/services.dart';

/// Demo mode is for full-screen captures: the status bar and the navigation bar
/// are hidden, so a screenshot shows the app and nothing else.
///
/// `immersiveSticky` rather than `immersive`, so a swipe from an edge reveals
/// the bars for a moment and they slide away again instead of staying.
Future<void> hideSystemBars() =>
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

/// Puts the bars back. `manual` with every overlay is the state the app starts
/// in, so leaving demo mode returns the screen to exactly what it was.
Future<void> showSystemBars() => SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );

/// Applies the system UI that demo mode needs: bars hidden while it is on,
/// normal while it is off. Called on entry, on exit, and again whenever the app
/// comes back to the foreground, because Android shows the bars again on
/// resume.
Future<void> applyDemoSystemUi(bool demoActive) =>
    demoActive ? hideSystemBars() : showSystemBars();
