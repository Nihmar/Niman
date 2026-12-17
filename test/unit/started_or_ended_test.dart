// When the tree's selection ends (#1548): as the run starts, not as it ends.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/shell_marked_batch.dart';

void main() {
  test('is true as the run says it started, while it goes on', () async {
    final finish = Completer<void>();
    var over = false;
    final answer = startedOrEnded((onStarted) async {
      onStarted();
      await finish.future;
      over = true;
    });
    expect(await answer, isTrue);
    expect(over, isFalse, reason: 'the run is still going');
    finish.complete();
  });

  test('is false when the dialog was turned back from', () async {
    expect(await startedOrEnded((onStarted) async {}), isFalse);
  });

  test(
    'is false when it fails before it started: the selection stays',
    () async {
      expect(
        await startedOrEnded((onStarted) async => throw StateError('x')),
        isFalse,
      );
    },
  );
}
