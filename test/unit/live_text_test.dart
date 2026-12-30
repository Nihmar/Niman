// A note open on several devices (lib/src/sync/server/live_text.dart): however
// their batches cross, every device ends with the same text.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diff/text_op.dart';
import 'package:niman/src/sync/server/live_text.dart';

typedef _Batch = ({int by, int base, int number, TextOp op});

/// The server: it numbers what comes, and keeps it.
class _Room {
  final List<_Batch> log = [];
}

class _Device {
  new(this.id, this.live);

  final int id;
  LiveText live;

  /// How much of the log it has heard.
  int heard = 0;

  /// What it sent and has not arrived.
  ({int base, TextOp op})? onTheWay;

  void send() {
    if (onTheWay != null) return;
    if (live.next() case final op?) onTheWay = (base: live.rev, op: op);
  }

  void arrive(_Room room) {
    final batch = onTheWay;
    if (batch == null) return;
    onTheWay = null;
    room.log.add((
      by: id,
      base: batch.base,
      number: room.log.length + 1,
      op: batch.op,
    ));
  }

  void hear(_Room room) {
    if (heard == room.log.length) return;
    final batch = room.log[heard++];
    final before = live.text;
    final change = live.heard(
      TextOp.fromJson(batch.op.toJson()),
      base: batch.base,
      number: batch.number,
      mine: batch.by == id,
    );
    expect(change.apply(before), live.text);
  }

  void drain(_Room room) {
    while (onTheWay != null || heard < room.log.length || !live.quiet) {
      send();
      arrive(room);
      hear(room);
    }
  }
}

void main() {
  test('every device ends with the same text', () {
    for (var seed = 0; seed < 400; seed++) {
      final random = Random(seed);
      final room = _Room();
      const start = 'the quick brown\nfox jumps 😀\n';
      final devices = [
        for (var id = 0; id < 3; id++) _Device(id, LiveText(start)),
      ];
      for (var step = 0; step < 120; step++) {
        final device = devices[random.nextInt(devices.length)];
        switch (random.nextInt(5)) {
          case 0 || 1:
            final text = device.live.text;
            final at = random.nextInt(text.length + 1);
            final end = min(text.length, at + random.nextInt(4));
            device.live.typed(
              text.replaceRange(at, end, 'abc \n'.substring(random.nextInt(5))),
            );
          case 2:
            device.send();
          case 3:
            device.arrive(room);
          default:
            device.hear(room);
        }
        if (step == 60) {
          // Somebody joins half way, from the text one of them sends.
          final giver = devices.first.live;
          devices.add(
            _Device(3, LiveText(giver.agreed, rev: giver.rev, past: giver.past))
              ..heard = giver.rev,
          );
        }
      }
      for (var round = 0; round < 3; round++) {
        for (final device in devices) {
          device.drain(room);
        }
      }
      final texts = {for (final device in devices) device.live.text};
      expect(texts, hasLength(1), reason: 'seed $seed');
      expect(devices.first.live.agreed, texts.single);
    }
  });

  test('two write in one place: both stay, whole', () {
    final a = LiveText('- \n')..typed('- milk\n');
    final b = LiveText('- \n')..typed('- bread\n');
    final first = a.next()!;
    final second = b.next()!;
    a
      ..heard(first, base: 0, number: 1, mine: true)
      ..heard(second, base: 0, number: 2);
    b
      ..heard(first, base: 0, number: 1)
      ..heard(second, base: 0, number: 2, mine: true);
    expect(a.text, b.text);
    expect(a.text, anyOf('- milkbread\n', '- breadmilk\n'));
  });

  test('what does not fit is refused, not guessed', () {
    final live = LiveText('abc', rev: 4);
    final op = TextOp.replace(0, 'x', 'y');
    expect(() => live.heard(op, base: 4, number: 6), throwsStateError);
    expect(() => live.heard(op, base: 2, number: 5), throwsStateError);
    expect(() => live.heard(op, base: 4, number: 5), throwsStateError);
  });
}
