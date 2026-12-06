import 'package:flutter/services.dart';

/// The Android side of this, in `MainActivity.kt`. It uses
/// WindowInsetsController, which is the only way to take the bars away on
/// Android 15 and 16: Flutter's own SystemUiMode calls are ignored there while
/// the app targets SDK 36.
const _channel = MethodChannel('omega/system_ui');

/// Sends one call to the Android side. False when there is no Android side, so
/// the caller falls back to Flutter's own system UI call.
Future<bool> _native(String method) async {
  try {
    final ok = await _channel.invokeMethod<bool>(method);
    return ok ?? false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}

/// Demo mode is for full-screen captures: the status bar and the navigation bar
/// are hidden, so a screenshot shows the app and nothing else.
///
/// Android first, through the channel. Where the channel is absent (iOS, macOS,
/// Linux, Windows, web) the Flutter call does the work; on iOS immersiveSticky
/// hides the status bar and the home indicator.
Future<void> hideSystemBars() async {
  if (await _native('hide')) return;
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
}

/// Puts the bars back. On Android the channel shows them; elsewhere `manual`
/// with every overlay is the state the app starts in.
Future<void> showSystemBars() async {
  if (await _native('show')) return;
  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: SystemUiOverlay.values,
  );
}

/// Applies the system UI that demo mode needs: bars hidden while it is on,
/// normal while it is off. Called on entry, on exit, and again whenever the app
/// comes back to the foreground, because Android shows the bars again on
/// resume.
Future<void> applyDemoSystemUi(bool demoActive) =>
    demoActive ? hideSystemBars() : showSystemBars();
