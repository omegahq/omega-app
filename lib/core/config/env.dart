/// Build-time configuration, supplied with --dart-define.
///
///   flutter run \
///     --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///     --dart-define=SUPABASE_ANON_KEY=eyJ...
///
/// When either value is empty the app runs in *local mode*: auth is simulated
/// and data is stored only in SharedPreferences. Useful for UI work, never for
/// production.
class Env {
  const Env._();

  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Name of the Edge Function that proxies the Python AI services.
  static const aiAnalysisFunction = 'ai-analysis';

  /// Dev only: call docker compose's omega-ai directly (no auth), e.g.
  /// `--dart-define=OMEGA_AI_URL=http://10.0.2.2:8001` on the Android emulator.
  /// Used only when Supabase is not configured.
  static const omegaAiUrl = String.fromEnvironment('OMEGA_AI_URL');

  /// Storage bucket for memory photos (created by the SQL migration).
  static const memoryBucket = 'memory-photos';

  /// Storage bucket for profile photos (created by
  /// 20261201000005_users_and_avatars.sql).
  static const avatarBucket = 'avatars';

  /// Public Storage bucket for question images (created by
  /// 20261201000007_question_images.sql). Rows reference objects by name in
  /// `payload.imagePath`.
  static const questionImageBucket = 'question-images';

  /// Name of the Edge Function that mints Gemini Live ephemeral tokens.
  static const geminiTokenFunction = 'gemini-token';

  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
