import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/features/voice_agent/data/gemini_live.dart';

void main() {
  test('live endpoint targets the v1alpha bidi stream with the key', () {
    final uri = GeminiLiveSession.endpoint('tok-123');
    expect(uri.scheme, 'wss');
    expect(uri.host, 'generativelanguage.googleapis.com');
    expect(uri.path,
        '/ws/google.ai.generativelanguage.v1alpha.GenerativeService.BidiGenerateContent');
    expect(uri.queryParameters['key'], 'tok-123');
  });

  test('the native-audio model is the one the prototype uses', () {
    expect(GeminiLiveSession.model,
        'gemini-2.5-flash-native-audio-preview-12-2025');
  });

  test('companion instruction keeps the one-question-at-a-time rule', () {
    expect(omegaCompanionInstruction, contains('سؤالاً واحداً في كل مرة'));
    expect(omegaCompanionInstruction, contains('إزيك؟ عامل إيه النهارده؟'));
  });
}
