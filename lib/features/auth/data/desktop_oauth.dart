import 'package:supabase_flutter/supabase_flutter.dart';

import 'desktop_oauth_stub.dart'
    if (dart.library.io) 'desktop_oauth_io.dart' as impl;

/// Desktop Google sign-in: opens the system browser and waits for the
/// loopback redirect. Not available on the web, which uses the plain OAuth
/// redirect instead.
Future<void> runDesktopGoogle(SupabaseClient c) => impl.runDesktopGoogle(c);
