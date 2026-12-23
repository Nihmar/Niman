// The 2026-10-20 device log: a 1.5 MB note saved twice in a second, its
// reindex reading the whole file between the two writes. The second write
// took 480 ms against the first's 123 ms. Two mechanisms keep the second
// write clear of the read, and each has its own case here:
//
//  * the quiet time (`ReindexScheduler.quietBeforeReindex`) holds a note of
//    that size for two seconds, so no read has started when the next save of
//    a burst arrives. The first case measures that, and ONLY that: with the
//    wait in place the cancel logic is never reached;
//  * the cancel (`ReindexScheduler.cancelRead`) drops a read that is in
//    flight when a save arrives, and the save waits for it to let go of the
//    file. The second case takes the wait away and saves again when the
//    reader reports the note, so the read is always in flight, and measures
//    the save that has to cancel it.
//
// Every run asserts what does not depend on the machine's speed: that the
// note waits for its reindex after each save and nothing is written to the
// index until the burst is over (first case), and that a read which had
// reached the note is dropped without writing, and one reindex writes, for the
// second text (second case).
//
// The times are printed on every run, and the design's ratio between the two
// saves is asserted only by a run that asks for it: `NIMAN_PERF=1 flutter test
// test/perf/save_reindex_quiet_test.dart`. There is no wider ratio for the
// other runs: each side is one write of some 30 ms, and a loaded runner read
// 4.6x with no read anywhere near the save (2026-12-23).
// ignore_for_file: avoid_print
import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_change.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/library/note_writer.dart';
import 'package:path/path.dart' as p;

/// Whether this run is the one that holds the design's ratio.
final bool _referenceHost = Platform.environment['NIMAN_PERF'] == '1';

/// The texts of the two saves: 1.5 MB, and a byte less to tell them apart.
final String _firstText = 'a' * (1536 << 10);
final String _secondText = 'b' * ((1536 << 10) - 1);

void main() {
  late Directory root;
  late Directory dbDir;
  late IndexDatabase db;
  late Indexer indexer;
  late NoteWriter writer;

  setUp(() async {
    root = await Directory.current.createTemp('niman_save_quiet_');
    dbDir = await Directory.current.createTemp('niman_save_quiet_db_');
    db = IndexDatabase(NativeDatabase(File(p.join(dbDir.path, 'test.sqlite'))));
    indexer = Indexer(db);
    writer = NoteWriter(root: root.path, indexer: indexer);
  });

  tearDown(() async {
    await writer.indexed;
    await db.close();
    await root.delete(recursive: true);
    await dbDir.delete(recursive: true);
  });

  test('the quiet time keeps the second save clear of any read', () async {
    // Both measured saves overwrite the same file: the first save of a
    // missing note creates it, and creating is not what the device log
    // measured. The warm-up also leaves the index caught up, so the two
    // measured saves differ only in the reindex being deferred.
    await writer.save('Big.md', _firstText);
    await writer.indexed;
    final changes = <IndexChange>[];
    indexer.onChanged = changes.add;

    final first = Stopwatch()..start();
    await writer.save('Big.md', _firstText);
    first.stop();
    // Asked of the writer, not of the index: without the quiet time the
    // reindex starts here and the next save cancels it, so the index would
    // look just as untouched.
    expect(
      writer.awaits('Big.md'),
      isTrue,
      reason: 'the reindex waits for the note to be quiet',
    );

    final second = Stopwatch()..start();
    await writer.save('Big.md', _secondText);
    second.stop();
    expect(
      writer.awaits('Big.md'),
      isTrue,
      reason: 'the second save starts the wait again',
    );
    expect(changes, isEmpty, reason: 'nothing was reindexed meanwhile');

    final reindex = Stopwatch()..start();
    await writer.indexed;
    reindex.stop();
    expect(changes, [IndexChange.contents], reason: 'one reindex wrote');
    expect((await indexer.dao.find('Big.md'))!.size, _secondText.length);

    // Before the fix the second write was 3.9 times the first's, because the
    // reindex of the first read the file while the second wrote it.
    _reportRatio('quiet time', first, second, reindex);
  });

  test('a save that lands on a read in flight cancels it and is not slowed '
      'by it', () async {
    // No quiet time: the reindex of the first save starts at once, and the
    // second save arrives while it reads. This is the case the quiet time
    // hides from the test above.
    final eager = NoteWriter(
      root: root.path,
      indexer: indexer,
      quietBeforeReindex: (_) => Duration.zero,
    );
    await eager.save('Big.md', _firstText);
    await eager.indexed;
    final changes = <IndexChange>[];
    indexer.onChanged = changes.add;
    // The reader reports the note as it starts on it. Its answer can only
    // come in a later turn of the event loop, so a save made on the report
    // finds the read in flight however fast or slow either of them is.
    var reads = 0;
    final reading = Completer<void>();
    indexer.onProgress = (_) {
      reads++;
      if (!reading.isCompleted) reading.complete();
    };

    final first = Stopwatch()..start();
    await eager.save('Big.md', _firstText);
    first.stop();

    await reading.future;
    final second = Stopwatch()..start();
    await eager.save('Big.md', _secondText);
    second.stop();

    final reindex = Stopwatch()..start();
    await eager.indexed;
    reindex.stop();
    expect((await indexer.dao.find('Big.md'))!.size, _secondText.length);
    // The read in flight was dropped without writing, and one reindex wrote,
    // for the second text. Without the cancel the first read finishes and
    // writes too.
    expect(reads, 2, reason: 'the read cancelled, and the one after it');
    expect(changes, [IndexChange.contents], reason: 'one reindex wrote');

    _reportRatio('read in flight', first, second, reindex);
  });
}

/// Prints the times of a case, and holds the second save to the design's
/// ratio of the first on the run that asks for it.
void _reportRatio(
  String label,
  Stopwatch first,
  Stopwatch second,
  Stopwatch reindex,
) {
  const ceiling = 2.0;
  final ratio = second.elapsedMicroseconds / first.elapsedMicroseconds;
  final bar = _referenceHost ? 'held to $ceiling x' : 'not held to a bar';
  print(
    '1.5 MB saves, $label: first ${first.elapsedMilliseconds} ms, '
    'second ${second.elapsedMilliseconds} ms '
    '(ratio ${ratio.toStringAsFixed(2)}x, $bar), '
    'reindex ${reindex.elapsedMilliseconds} ms',
  );
  if (_referenceHost) expect(ratio, lessThan(ceiling));
}
