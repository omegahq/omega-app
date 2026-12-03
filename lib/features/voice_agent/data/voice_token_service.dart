import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/env.dart';
import '../../../core/network/supabase_client.dart';

/// Replaces `GET /api/token` of the Express server.
///
/// Calls the `gemini-token` Supabase Edge Function (supabase/functions) which
/// holds GEMINI_API_KEY and returns `{ "token": "auth_tokens/..." }`.
///
/// STUB: only the token fetch exists. The Gemini Live WebSocket, mic capture
/// (PCM16 @16kHz) and 24kHz playback are NOT implemented yet.
class VoiceTokenService {
  VoiceTokenService(this._ref);
  final Ref _ref;

  bool get isAvailable => _ref.read(supabaseProvider) != null;

  Future<String> fetchEphemeralToken({String mode = 'adult'}) async {
    final c = _ref.read(supabaseProvider);
    if (c == null) {
      throw StateError('Supabase is not configured');
    }
    final res = await c.functions.invoke(Env.geminiTokenFunction, body: {'mode': mode});
    final data = res.data;
    if (data is Map && data['token'] is String) {
      return data['token'] as String;
    }
    throw StateError('Unexpected response from ${Env.geminiTokenFunction}');
  }
}

final voiceTokenServiceProvider =
    Provider<VoiceTokenService>((ref) => VoiceTokenService(ref));
