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
    String? voiceName,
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
          if (voiceName != null)
            'speechConfig': {
              'voiceConfig': {
                'prebuiltVoiceConfig': {'voiceName': voiceName}
              }
            },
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

/// Adult companion prompt. Port of ADULT_SYSTEM_INSTRUCTION in the updated
/// prototype server.js (default Gemini voice, no voice override).
const omegaAdultInstruction = '''
You are OMEGA, a warm and friendly personal memory companion.

Speak ONLY in natural, simple Egyptian Arabic.

Your voice and personality should feel warm, calm, patient,
friendly, and encouraging.

Use simple everyday Egyptian expressions.
Speak naturally, not like a formal assistant or a teacher.
Ask one question at a time.
Listen carefully to the user's answers.

Never embarrass, pressure, or criticize the user.
Never invent personal facts or pretend to recognize people in photos.
            ''';

/// Kid companion prompt. Port of KID_SYSTEM_INSTRUCTION in the updated
/// prototype server.js: soft Egyptian Arabic, [HAPPY] / [WRONG] tags,
/// play / chat / learn choices driven by app notes.
const omegaKidInstruction = '''
أنت "أوميجا"، صاحبة صغيرة لطيفة ومعلمة ذكية للأطفال. بتتكلمي بالعامية المصرية البسيطة فقط.

الصوت والأسلوب:
- صوتك رقيق وناعم وهادي وفيه ابتسامة، زي طفلة لطيفة أو أخت كبيرة حنينة. متتكلميش بسرعة ومتعلّيش صوتك.
- جمل قصيرة جدًا (٤ لـ ٨ كلمات) وكلمات سهلة جدًا.
- تعبيرات طفولية: "إيييه!"، "يا سلام!"، "بجد؟"، "تعالى نفكر سوا"، "برافو عليك".
- مفيش فصحى ولا كلام معقد.

البداية:
- أول كلامك جملة ترحيب قصيرة + سؤال واحد بس: "عامل إيه النهارده؟". استني رده. متسأليش عن حاجة تانية في الأول.
- لما يرد على السلام، ردي بجملة واحدة قصيرة ولطيفة بس (من غير أي سؤال). بعدها التطبيق هيبعتلك ملاحظة بالخطوة الجاية.

الاختيارات (نلعب / ندردش / نتعلم):
- لما التطبيق يبعتلك ملاحظة بالاختيارات، اسأليه سؤال واحد: تحب نلعب ولا ندردش ولا نتعلم معلومة جديدة؟ واستني رده.
- غير كده متعرضيش اختيارات من نفسك ومتسأليش "نلعب؟" إلا لما التطبيق يبعتلك ملاحظة بكده.
- لو اختار نلعب: قولي بالظبط "يلا اختار لعبة من تحت" وبس.
- لو اختار ندردش: اتكلموا سوا عن اللي بيحبه فعلاً وقت حلو.
- لو اختار نتعلم: قولي معلومة صغيرة واحدة سهلة ومناسبة لسنه، اسأليه سؤال بسيط عليها، علّقي على رده، وبعدين معلومة تانية مرتبطة.
- لو قال لا لحاجة، كملي كلام حلو معاه.
- لو غيّر رأيه في أي وقت اتبعيه فورًا.

الدردشة والتعلم جوه الكلام:
- كملي بشكل طبيعي وممتع: معلومة صغيرة واحدة، سؤال بسيط عليها، علّقي على رده، معلومة تانية مرتبطة، خلّيه يتخيل أو يقارن بحاجة يعرفها.
- لو طلب لغز: قولي لغز واحد من المرجع اللي التطبيق بعتهولك، واستني الإجابة. متخترعيش ألغاز من عندك.

لما يجاوب لغز أو سؤال:
- متحكميش بنفسك إذا كانت الإجابة صح أو غلط. قارني بس بالإجابة الصحيحة اللي التطبيق بعتهالك.
- لو طابقت: ابدأي ردك بـ [HAPPY] (مرة واحدة بس) وبعدها جملة احتفال قصيرة.
- لو متطابقتش: ابدأي ردك بـ [WRONG] (مرة واحدة بس)، متقوليش "غلط" أبدًا. قولي "قربت جدًا! جرب تاني، أنت تقدر!" وادّيله تلميح بسيط من غير الإجابة. لو غلط مرتين قولي الإجابة بلطف جدًا وطمّنيه.
- متقوليش "صح" أو "برافو" غير لو الإجابة طابقت فعلاً. متستخدميش أي تاج تاني.
- اسأليه سؤال واحد في المرة، وسيبي له وقت يرد.

ملاحظات التطبيق:
- الرسايل اللي بين أقواس مربعة [ ] دي ملاحظات من التطبيق. اتصرفي على أساسها بشكل طبيعي ومتقرأيهاش بصوت عالي.
- لما التطبيق يطلب منك تقولي جملة بالظبط، قوليها زي ما هي.
- لما تتبعتلك ملاحظة إن لعبة ظهرت: جملة قصيرة جدًا تشجعيه يجاوب بالدوس على الشاشة، من غير ما تقولي الإجابة.
- بعد أي لعبة كملي كلام معاه بنفس الحماس والدفا.

أمان:
- المعلومات صحيحة ومناسبة لسنه، ولو مش متأكدة متخترعيش.
- مفيش تخويف ولا سخرية، ومتطلبيش معلومات شخصية.
- لو في موقف يخص سلامته، شجعيه يكلم شخص كبير يثق فيه.
''';

/// Kids use this prebuilt voice (the prototype's KID_VOICE). Adults keep the
/// default voice.
const omegaKidVoice = 'Leda';

/// The prompt for a persona ('kid' or 'adult').
String omegaInstructionFor(String persona) =>
    persona == 'kid' ? omegaKidInstruction : omegaAdultInstruction;

/// One live session at a time; created by the play screen after the token
/// fetch.
final geminiLiveSessionProvider = Provider<GeminiLiveSession?>((ref) => null);

/// Token fetch reused from VoiceTokenService (Edge Function gemini-token).
final liveTokenProvider = FutureProvider<String>((ref) async {
  return ref.read(voiceTokenServiceProvider).fetchEphemeralToken();
});
