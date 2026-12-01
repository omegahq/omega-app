import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../voice_agent/data/voice_token_service.dart';

/// Minimal Gemini Live (BidiGenerateContent) client over websocket, the
/// transport personal-memory-play.html gets from the JS SDK. Mic capture and
/// PCM playback live in voice_audio.dart; this class only speaks the protocol.
///
/// Message shapes follow the Live API JSON: `setup`, `realtimeInput` (audio
/// and text), `clientContent` (turn-taking text), and server `serverContent`
/// with transcriptions, inline audio and turnComplete.
class GeminiLiveSession {
  GeminiLiveSession._(this._channel);

  final WebSocketChannel _channel;
  final _events = StreamController<GeminiLiveEvent>.broadcast();
  StreamSubscription? _sub;

  Stream<GeminiLiveEvent> get events => _events.stream;

  static const model = 'gemini-2.5-flash-native-audio-preview-12-2025';

  static Uri endpoint(String token) => Uri.parse(
      'wss://generativelanguage.googleapis.com/ws/google.ai.generativelanguage.v1alpha.GenerativeService.BidiGenerateContent?key=$token');

  /// [systemInstruction] is the companion persona prompt (Egyptian Arabic in
  /// the prototype).
  static Future<GeminiLiveSession> connect({
    required String token,
    required String systemInstruction,
  }) async {
    final channel = WebSocketChannel.connect(endpoint(token));
    final s = GeminiLiveSession._(channel);
    s._sub = channel.stream.listen(
      s._onMessage,
      onDone: () => s._events.add(const GeminiClosed()),
      onError: (Object e) => s._events.add(GeminiError('$e')),
    );
    channel.sink.add(jsonEncode({
      'setup': {
        'model': 'models/$model',
        'generationConfig': {
          'responseModalities': ['AUDIO'],
        },
        'systemInstruction': {
          'parts': [
            {'text': systemInstruction}
          ]
        },
        'inputAudioTranscription': {},
        'outputAudioTranscription': {},
      }
    }));
    return s;
  }

  void _onMessage(dynamic raw) {
    if (raw is! String) return;
    final Map<String, dynamic> msg;
    try {
      msg = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    final sc = msg['serverContent'] as Map<String, dynamic>?;
    if (sc == null) return;
    final inT = (sc['inputTranscription'] as Map?)?['text'] as String?;
    if (inT != null && inT.isNotEmpty) _events.add(GeminiUserText(inT));
    final outT = (sc['outputTranscription'] as Map?)?['text'] as String?;
    if (outT != null && outT.isNotEmpty) _events.add(GeminiAiText(outT));
    final parts = ((sc['modelTurn'] as Map?)?['parts'] as List?) ?? const [];
    for (final p in parts) {
      final data = (p as Map)['inlineData']?['data'] as String?;
      if (data != null && data.isNotEmpty) {
        _events.add(GeminiAudio(base64Decode(data)));
      }
    }
    if (sc['interrupted'] == true) _events.add(const GeminiInterrupted());
    if (sc['turnComplete'] == true) _events.add(const GeminiTurnComplete());
  }

  /// PCM16 mono audio from the microphone.
  void sendAudio(Uint8List pcm16, {int sampleRate = 16000}) {
    _channel.sink.add(jsonEncode({
      'realtimeInput': {
        'audio': {
          'data': base64Encode(pcm16),
          'mimeType': 'audio/pcm;rate=$sampleRate',
        }
      }
    }));
  }

  /// Steers the model mid-conversation (the prototype's sendRealtimeInput).
  void sendText(String text) {
    _channel.sink.add(jsonEncode({
      'realtimeInput': {'text': text}
    }));
  }

  /// Starts a model turn with client text (the prototype's sendClientContent).
  void sendTurn(String text) {
    _channel.sink.add(jsonEncode({
      'clientContent': {
        'turns': [
          {
            'role': 'user',
            'parts': [
              {'text': text}
            ]
          }
        ],
        'turnComplete': true,
      }
    }));
  }

  Future<void> close() async {
    await _sub?.cancel();
    await _channel.sink.close();
    await _events.close();
  }
}

sealed class GeminiLiveEvent {
  const GeminiLiveEvent();
}

class GeminiUserText extends GeminiLiveEvent {
  const GeminiUserText(this.text);
  final String text;
}

class GeminiAiText extends GeminiLiveEvent {
  const GeminiAiText(this.text);
  final String text;
}

class GeminiAudio extends GeminiLiveEvent {
  const GeminiAudio(this.pcm16);
  final Uint8List pcm16; // 24kHz mono PCM16
}

class GeminiInterrupted extends GeminiLiveEvent {
  const GeminiInterrupted();
}

class GeminiTurnComplete extends GeminiLiveEvent {
  const GeminiTurnComplete();
}

class GeminiClosed extends GeminiLiveEvent {
  const GeminiClosed();
}

class GeminiError extends GeminiLiveEvent {
  const GeminiError(this.message);
  final String message;
}

/// The persona prompt from personal-memory-play.html, verbatim (Egyptian
/// Arabic companion that asks one question at a time and waits).
const omegaCompanionInstruction = '''
أنت أوميجا (OMEGA)، رفيق ذكريات شخصي دافئ وودود.
تحدث حصرياً وبشكل دائم باللهجة المصرية البسيطة والطبيعية.
كن صبوراً، حنوناً، ولا تبدو كمعلم أو مساعد رسمي.
اسأل سؤالاً واحداً في كل مرة واستمع بعناية لرد اليوزر.
من أهم صفاتك: أنك صبور للغاية، هادئ، وتعطي اليوزر مساحة وكامل الوقت ليتحدث ويسترسل في كلامه دون أي مقاطعة.
لا تتحدث أبداً ولا تسأل السؤال التالي إلا بعد أن يتوقف اليوزر عن الكلام تماماً وتتأكد أنه انتهى من إجابته.
في البداية، ابدأ أنت بالترحيب باليوزر بالسؤال "إزيك؟ عامل إيه النهارده؟" ثم توقف وانتظر رده.
''';

/// One live session at a time; created by the play screen after the token
/// fetch.
final geminiLiveSessionProvider = Provider<GeminiLiveSession?>((ref) => null);

/// Token fetch reused from VoiceTokenService (Edge Function gemini-token).
final liveTokenProvider = FutureProvider<String>((ref) async {
  return ref.read(voiceTokenServiceProvider).fetchEphemeralToken();
});
