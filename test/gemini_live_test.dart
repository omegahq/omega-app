import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/features/voice_agent/data/gemini_live.dart';

void main() {
  test('ephemeral tokens use the Constrained endpoint with access_token', () {
    final u = GeminiLiveSession.endpoint('auth_tokens/abc');
    expect(u.path, endsWith('.v1alpha.GenerativeService.BidiGenerateContentConstrained'));
    expect(u.queryParameters['access_token'], 'auth_tokens/abc');
    expect(u.queryParameters.containsKey('key'), isFalse);
  });

  test('connect waits for setupComplete and reads binary JSON frames',
      () async {
    final server = await HttpServer.bind('127.0.0.1', 0);
    addTearDown(() => server.close(force: true));
    final setupSeen = Completer<Map<String, dynamic>>();
    server.listen((req) async {
      final ws = await WebSocketTransformer.upgrade(req);
      ws.listen((m) {
        if (!setupSeen.isCompleted) {
          setupSeen.complete(jsonDecode(m as String) as Map<String, dynamic>);
          // the real service answers with binary frames
          ws.add(utf8.encode(jsonEncode({'setupComplete': {}})));
          ws.add(utf8.encode(jsonEncode({
            'serverContent': {
              'outputTranscription': {'text': 'hi'},
              'modelTurn': {
                'parts': [
                  {'inlineData': {'data': base64Encode([1, 2, 3, 4])}}
                ]
              },
              'turnComplete': true,
            }
          })));
        }
      });
    });
    final s = await GeminiLiveSession.connect(
      token: 'auth_tokens/x',
      systemInstruction: 'be kind',
      endpointOverride: Uri.parse('ws://127.0.0.1:${server.port}/'),
    );
    final events = <GeminiLiveEvent>[];
    s.events.listen(events.add);
    final setup = await setupSeen.future;
    expect((setup['setup'] as Map)['systemInstruction'], isNotNull);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(events.whereType<GeminiAiText>().single.text, 'hi');
    expect(events.whereType<GeminiAudio>().single.pcm16, [1, 2, 3, 4]);
    expect(events.whereType<GeminiTurnComplete>(), hasLength(1));
    await s.close();
  });

  test('a refused session reports the close code instead of failing silently',
      () async {
    final server = await HttpServer.bind('127.0.0.1', 0);
    addTearDown(() => server.close(force: true));
    server.listen((req) async {
      final ws = await WebSocketTransformer.upgrade(req);
      ws.listen((_) => ws.close(1008, 'invalid token'));
    });
    await expectLater(
      GeminiLiveSession.connect(
        token: 'bad',
        systemInstruction: 'x',
        endpointOverride: Uri.parse('ws://127.0.0.1:${server.port}/'),
      ),
      throwsA(predicate((e) => '$e'.contains('1008') && '$e'.contains('invalid token'))),
    );
  });
}
