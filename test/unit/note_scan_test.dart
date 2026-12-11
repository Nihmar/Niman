// The walk the Contains search and the library replace share (#1038, #1463):
// the notes read a few batches at a time, as a stream that stops when it is
// no longer wanted.
import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/search/note_scan.dart';
import 'package:niman/src/search/replace.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late IndexDatabase db;

  setUp(() async {
    root = await Directory.current.createTemp('niman_scan_');
    db = IndexDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    for (var i = 0; i < 25; i++) {
      await File(p.join(root.path, 'n${i.toString().padLeft(2, '0')}.md'))
          .writeAsString(i.isEven ? 'a cat here\n' : 'nothing\n');
    }
    await File(p.join(root.path, 'pic.png')).writeAsBytes([1]);
    await Indexer(db).fullScan(root.path);
  });

  tearDown(() async {
    await root.delete(recursive: true);
  });

  group('scanNotes', () {
    test('reads every note once, in path order, and ends with done', () async {
      final batches = <List<String>>[];
      final steps = await scanNotes<int>(
        IndexNoteSource(db),
        batch: 4,
        workers: 2,
        read: (rows) async {
          batches.add([for (final r in rows) r.path]);
          return [for (final r in rows) r.path.length];
        },
      ).toList();
      expect(steps.first.results, isEmpty);
      expect(steps.first.total, 25);
      expect(steps.where((s) => s.done), hasLength(1));
      expect(steps.last.done, isTrue);
      expect(steps.last.scanned, 25);
      final read = [for (final b in batches) ...b];
      expect(read, hasLength(25));
      expect(read, [...read]..sort());
      expect(batches.every((b) => b.length <= 4), isTrue);
      // A note that is no Markdown is not a note to read.
      expect(read, isNot(contains('pic.png')));
    });

    test('a library of exactly whole steps still ends with done', () async {
      final steps = await scanNotes<int>(
        IndexNoteSource(db),
        batch: 5,
        workers: 5,
        read: (rows) async => [for (final _ in rows) 0],
      ).toList();
      expect(steps.last.done, isTrue);
      expect(steps.last.scanned, 25);
      expect(steps.where((s) => s.done), hasLength(1));
    });

    test('cancelling the stream stops the reads at the step', () async {
      var reads = 0;
      final subscription = scanNotes<int>(
        IndexNoteSource(db),
        batch: 2,
        workers: 1,
        read: (rows) async {
          reads++;
          return [for (final _ in rows) 0];
        },
      ).listen(null);
      final seen = Completer<void>();
      var steps = 0;
      subscription.onData((step) {
        if (++steps == 3 && !seen.isCompleted) seen.complete();
      });
      await seen.future;
      await subscription.cancel();
      final atCancel = reads;
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(reads, atCancel, reason: 'no read after the cancel');
      expect(reads, lessThan(13), reason: 'not the whole library');
    });

    test('a scan no longer wanted stops, with no last step', () async {
      var wanted = true;
      var reads = 0;
      final steps = await scanNotes<int>(
        IndexNoteSource(db),
        batch: 2,
        workers: 1,
        isCurrent: () => wanted,
        read: (rows) async {
          if (++reads == 3) wanted = false;
          return [for (final _ in rows) 0];
        },
      ).toList();
      expect(reads, 3);
      expect(steps.any((s) => s.done), isFalse);
    });

    test('a list of notes is read in path order too', () async {
      final seen = <String>[];
      await scanNotes<int>(
        ListNoteSource(['b.md', 'sub/a.md', 'a.md']),
        batch: 2,
        read: (rows) async {
          seen.addAll([for (final r in rows) r.path]);
          return [for (final _ in rows) 0];
        },
      ).toList();
      expect(seen, ['a.md', 'b.md', 'sub/a.md']);
    });
  });

  group('ReplaceRunner.previewStream', () {
    test('stops at the limit and says it did', () async {
      final runner = ReplaceRunner(db, root.path);
      final events = await runner
          .previewStream(
            'cat',
            caseSensitive: false,
            mode: ReplaceMode.contains,
            limit: 5,
          )
          .toList();
      expect(events.last.done, isTrue);
      expect(events.last.capped, isTrue);
      expect(events.last.notes, hasLength(5));
      expect(events.last.scanned, lessThanOrEqualTo(25));
    });

    test('a preview under the limit lists everything, uncapped', () async {
      final runner = ReplaceRunner(db, root.path);
      final events = await runner
          .previewStream(
            'cat',
            caseSensitive: false,
            mode: ReplaceMode.contains,
          )
          .toList();
      expect(events.last.notes, hasLength(13));
      expect(events.last.capped, isFalse);
      expect(events.last.done, isTrue);
      expect(events.last.scanned, 25);
    });

    test('cancelling the subscription ends the read', () async {
      final runner = ReplaceRunner(db, root.path);
      var events = 0;
      final subscription = runner
          .previewStream('cat', caseSensitive: false, mode: ReplaceMode.regex)
          .listen((_) => events++);
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();
      final atCancel = events;
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(events, atCancel);
    });

    test('an expression that matches nothing reads no note', () async {
      final runner = ReplaceRunner(db, root.path);
      final events = await runner
          .previewStream('x*', caseSensitive: false, mode: ReplaceMode.regex)
          .toList();
      expect(events, hasLength(1));
      expect(events.single.done, isTrue);
      expect(events.single.total, 0);
    });

    test('the replace tells how far it has come', () async {
      final runner = ReplaceRunner(db, root.path);
      final progress = <(int, int)>[];
      final report = await runner.replaceAll(
        term: 'cat',
        replacement: 'dog',
        caseSensitive: false,
        mode: ReplaceMode.contains,
        onProgress: (done, total) => progress.add((done, total)),
      );
      expect(report.notesChanged, 13);
      expect(progress.last, (25, 25));
    });
  });
}
