import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> runDesktopGoogle(SupabaseClient c) async {
  throw const AuthException('desktop-oauth-unsupported');
}
