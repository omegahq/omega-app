import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/features/voice_agent/data/gemini_live.dart';

void main() {
  test('live endpoint targets the v1alpha Constrained stream with the token', () {
    final uri = GeminiLiveSession.endpoint('tok-123');
    expect(uri.scheme, 'wss');
    expect(uri.host, 'generativelanguage.googleapis.com');
    expect(uri.path,
        '/ws/google.ai.generativelanguage.v1alpha.GenerativeService.BidiGenerateContentConstrained');
    expect(uri.queryParameters['access_token'], 'tok-123');
  });

  test('the native-audio model is the one the prototype uses', () {
    expect(GeminiLiveSession.model,
        'gemini-2.5-flash-native-audio-preview-12-2025');
  });

  test('adult and kid prompts are the updated prototype ones', () {
    expect(omegaInstructionFor('adult'), omegaAdultInstruction);
    expect(omegaInstructionFor('kid'), omegaKidInstruction);
    expect(omegaAdultInstruction, contains('You are OMEGA'));
    expect(omegaAdultInstruction, contains('Egyptian Arabic'));
    expect(omegaKidInstruction, contains('[HAPPY]'));
    expect(omegaKidInstruction, contains('[WRONG]'));
    expect(omegaKidInstruction, contains('يلا اختار لعبة من تحت'));
    expect(omegaKidVoice, 'Leda');
  });
}
