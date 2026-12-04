import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/features/voice_agent/data/voice_audio.dart';

class _FakeSink implements PcmSink {
  _FakeSink({this.reopens = true});
  final bool reopens;
  int starts = 0;
  int flushes = 0;
  final List<int> written = []; // first byte of every chunk, in order
  bool open = false;

  @override
  bool get reopensAfterFlush => reopens;

  @override
  Future<bool> start(int sampleRate) async {
    starts++;
    // Slow open, like a real AudioTrack setup.
    await Future<void>.delayed(const Duration(milliseconds: 20));
    open = true;
    return true;
  }

  @override
  Future<void> write(Uint8List pcm16, int sampleRate) async {
    expect(open, isTrue, reason: 'write into a closed output');
    written.add(pcm16[0]);
  }

  @override
  Future<void> flush() async {
    flushes++;
    if (reopens) open = false;
  }

  @override
  Future<void> close() async => open = false;
}

// 20 ms of audio at 24 kHz mono PCM16 = 960 bytes.
Uint8List _chunk(int id) => Uint8List(960)..[0] = id;

Future<void> _wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

PcmPlayer _player(_FakeSink sink) => PcmPlayer(
    sink: sink,
    prebuffer: const Duration(milliseconds: 100),
    maxHold: const Duration(milliseconds: 60));

void main() {
  test('chunks arriving together open the output once and keep their order',
      () async {
    final sink = _FakeSink();
    final p = _player(sink);
    // Six chunks (120 ms) at once, before the output has finished opening.
    await Future.wait([for (var i = 1; i <= 6; i++) p.feed(_chunk(i))]);
    await _wait(40);
    expect(sink.starts, 1);
    expect(sink.written, [1, 2, 3, 4, 5, 6]);
    await p.dispose();
  });

  test('a short burst is held for the cushion, then written after maxHold',
      () async {
    final sink = _FakeSink();
    final p = _player(sink);
    await p.feed(_chunk(1)); // 20 ms, below the 100 ms cushion
    expect(sink.written, isEmpty);
    await _wait(120);
    expect(sink.written, [1]);
    await p.dispose();
  });

  test('while audio is still playing, new chunks go straight through',
      () async {
    final sink = _FakeSink();
    final p = _player(sink);
    await Future.wait([for (var i = 1; i <= 6; i++) p.feed(_chunk(i))]);
    await _wait(30);
    await p.feed(_chunk(7)); // output still has ~90 ms queued
    await _wait(10);
    expect(sink.written.last, 7);
    await p.dispose();
  });

  test('after a gap the cushion applies again', () async {
    final sink = _FakeSink();
    final p = _player(sink);
    await Future.wait([for (var i = 1; i <= 6; i++) p.feed(_chunk(i))]);
    await _wait(200); // the 120 ms of audio has finished
    await p.feed(_chunk(9));
    expect(sink.written.contains(9), isFalse);
    await _wait(120);
    expect(sink.written.last, 9);
    await p.dispose();
  });

  test('reset drops held chunks and the next turn reopens the output once',
      () async {
    final sink = _FakeSink();
    final p = _player(sink);
    await p.feed(_chunk(1));
    await p.reset(); // before maxHold: the chunk must never be written
    await _wait(120);
    expect(sink.written, isEmpty);
    // Nothing had been written at that reset, so there was no flush.
    expect(sink.flushes, 0);
    await Future.wait([for (var i = 10; i <= 15; i++) p.feed(_chunk(i))]);
    await _wait(40);
    expect(sink.starts, 1);
    expect(sink.written, [10, 11, 12, 13, 14, 15]);
    // Interrupt, then speak again: one flush, one reopen, nothing lost.
    await p.reset();
    expect(sink.flushes, 1);
    expect(sink.starts, 2);
    await Future.wait([for (var i = 20; i <= 25; i++) p.feed(_chunk(i))]);
    await _wait(40);
    expect(sink.starts, 2);
    expect(sink.written.sublist(6), [20, 21, 22, 23, 24, 25]);
    await p.dispose();
  });

  test('a sink that does not close on flush is not reopened', () async {
    final sink = _FakeSink(reopens: false);
    final p = _player(sink);
    await Future.wait([for (var i = 1; i <= 6; i++) p.feed(_chunk(i))]);
    await _wait(30);
    await p.reset();
    expect(sink.flushes, 1);
    expect(sink.starts, 1);
    await p.dispose();
  });
}
