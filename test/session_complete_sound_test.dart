import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/core/audio/sound.dart';

class _Counting extends SoundService {
  _Counting() : super(() => true);
  int plays = 0;
  @override
  Future<void> play(SoundId id) async => plays++;
}

void main() {
  testWidgets('a PlaySoundOnMount outside the list plays once, not on scroll back',
      (t) async {
    late _Counting svc;
    await t.pumpWidget(ProviderScope(
      overrides: [
        soundServiceProvider.overrideWith((ref) => svc = _Counting()),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Stack(children: [
            const PlaySoundOnMount(SoundId.complete),
            ListView(children: [
              for (var i = 0; i < 40; i++) SizedBox(height: 120, child: Text('row $i')),
            ]),
          ]),
        ),
      ),
    ));
    await t.pump();
    expect(svc.plays, 1);
    await t.drag(find.byType(ListView), const Offset(0, -3000));
    await t.pump();
    await t.drag(find.byType(ListView), const Offset(0, 3000));
    await t.pump();
    expect(svc.plays, 1);
  });

  testWidgets('control: inside the list it replays (the old bug)', (t) async {
    late _Counting svc;
    await t.pumpWidget(ProviderScope(
      overrides: [
        soundServiceProvider.overrideWith((ref) => svc = _Counting()),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: ListView(children: [
            const PlaySoundOnMount(SoundId.complete),
            for (var i = 0; i < 40; i++) SizedBox(height: 120, child: Text('row $i')),
          ]),
        ),
      ),
    ));
    await t.pump();
    await t.drag(find.byType(ListView), const Offset(0, -3000));
    await t.pump();
    await t.drag(find.byType(ListView), const Offset(0, 3000));
    await t.pump();
    expect(svc.plays, greaterThan(1));
  });
}
