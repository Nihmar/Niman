// A file is marked as read when the reader moves onto its end (#1524): only
// that transition counts, and only in a library.
import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/companion_notes.dart';
import 'package:niman/src/annotations/finish_on_arrival.dart';
import 'package:niman/src/annotations/verdict_notes.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/frontmatter/fields.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/outside_books.dart';
import 'package:niman/src/reading/reading_finished.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_progress.dart';
import 'package:niman/src/reading/reading_tracker.dart';
import 'package:path/path.dart' as p;

const String _dune = 'Books/Dune.pdf';
const PdfLocation _place = PdfLocation(page: 3);

void main() {
  late Directory root;
  late Directory dbDir;
  late IndexDatabase db;
  late NoteOps ops;
  late ReadingPositions positions;
  late VerdictNotes verdicts;
  late List<ReadingArrival> arrived;
  late StreamSubscription<ReadingArrival> listening;

  setUp(() async {
    root = await Directory.current.createTemp('niman_arrival_');
    dbDir = await Directory.current.createTemp('niman_arrival_db_');
    db = IndexDatabase(NativeDatabase(File(p.join(dbDir.path, 'test.sqlite'))));
    final indexer = Indexer(db);
    ops = NoteOps(
      root: root.path,
      db: db,
      indexer: indexer,
      config: LibraryConfigRepo(root.path),
    );
    verdicts = VerdictNotes(
      companions: CompanionNotes(
        fields: FieldRepo(db),
        links: LinkResolver(db),
        ops: ops,
      ),
      folder: 'Annotations',
      suffix: 'Annotation',
    );
    File(p.join(root.path, _dune))
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync([0]);
    await indexer.fullScan(root.path);
    positions = ReadingPositions(root.path);
    arrived = [];
    listening = ReadingPositions.arrivals.listen(arrived.add);
  });

  tearDown(() async {
    await listening.cancel();
    await ops.writer.indexed;
    await db.close();
    await root.delete(recursive: true);
    await dbDir.delete(recursive: true);
  });

  Future<List<String>> arrivalsAfter(Future<void> Function() reading) async {
    // What an earlier write announced is delivered before this one counts.
    await Future<void>.delayed(Duration.zero);
    arrived.clear();
    await reading();
    await Future<void>.delayed(Duration.zero);
    return [for (final arrival in arrived) arrival.path];
  }

  group('the end', () {
    test('is where the Home and the tree already call a file read', () {
      expect(readingFinished, 0.98);
    });
  });

  group('a position written down', () {
    test('onto the end is an arrival, in the library it was written', () async {
      await positions.write(_dune, _place, progress: 0.4);
      final paths = await arrivalsAfter(
        () => positions.write(_dune, _place, progress: 1),
      );
      expect(paths, [_dune]);
      expect(arrived.single.root, root.path);
    });

    test('a file first written at its end arrives', () async {
      expect(
        await arrivalsAfter(
          () => positions.write('a.cbz', _place, progress: 1),
        ),
        ['a.cbz'],
      );
    });

    test('where the file already was is none', () async {
      await positions.write(_dune, _place, progress: 1);
      expect(
        await arrivalsAfter(() => positions.write(_dune, _place, progress: 1)),
        isEmpty,
      );
      // Past the threshold either way: nearer the end is no new arrival.
      await positions.write(_dune, _place, progress: readingFinished);
      expect(
        await arrivalsAfter(() => positions.write(_dune, _place, progress: 1)),
        isEmpty,
      );
    });

    test('short of the end, or saying nothing of it, is none', () async {
      expect(
        await arrivalsAfter(() async {
          await positions.write(_dune, _place, progress: 0.97);
          await positions.write(_dune, _place);
          await positions.write(_dune, _place, progress: 0.5);
        }),
        isEmpty,
      );
    });

    test('going back and arriving again is another arrival', () async {
      await positions.write(_dune, _place, progress: 1);
      await positions.write(_dune, _place, progress: 0);
      expect(
        await arrivalsAfter(() => positions.write(_dune, _place, progress: 1)),
        [_dune],
      );
    });

    test('the threshold itself counts', () async {
      expect(
        await arrivalsAfter(
          () => positions.write(_dune, _place, progress: readingFinished),
        ),
        [_dune],
      );
    });

    test(
      'a file whose place had no progress arrives once it says so',
      () async {
        await positions.write(_dune, _place);
        expect(
          await arrivalsAfter(
            () => positions.write(_dune, _place, progress: 1),
          ),
          [_dune],
        );
      },
    );
  });

  group('the tracker', () {
    Future<List<String>> read(
      ReadingTracker tracker,
      BookLocation to,
      double progress,
    ) => arrivalsAfter(() => _rest(tracker, to, progress));

    test('a reader moving onto the end of a library file arrives', () async {
      final tracker = ReadingTracker(positions, p.join(root.path, _dune))
        ..placed(null);
      expect(await read(tracker, const PdfLocation(page: 2), 0.5), isEmpty);
      expect(await read(tracker, const PdfLocation(page: 4), 1), [_dune]);
    });

    test(
      'opening a file already at its end, and resting there, is none',
      () async {
        await positions.write(_dune, const PdfLocation(page: 4), progress: 1);
        final tracker = ReadingTracker(positions, p.join(root.path, _dune))
          ..placed(const PdfLocation(page: 4));
        expect(
          await read(tracker, const PdfLocation(page: 4, fraction: 0.5), 1),
          isEmpty,
        );
        expect(
          await read(tracker, const PdfLocation(page: 4, fraction: 0.9), 1),
          isEmpty,
        );
      },
    );

    test('a book from outside any library never arrives', () async {
      final dir = Directory.systemTemp.createTempSync('niman_outside_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final outside = OutsideBooks(() async => dir.path);
      final tracker = ReadingTracker.keyed(outside, 'abc')..placed(null);
      expect(await read(tracker, const PdfLocation(page: 9), 1), isEmpty);
      expect(await outside.read('abc'), const PdfLocation(page: 9));
    });

    test('no library, no place: nothing is written or announced', () async {
      final tracker = ReadingTracker(null, '/elsewhere/Dune.pdf')..placed(null);
      // No write to wait for: the tracker drops the place as it flushes.
      final arrivals = await arrivalsAfter(() async {
        tracker
          ..moved(const PdfLocation(page: 9), progress: 1)
          ..flush();
      });
      expect(arrivals, isEmpty);
    });
  });

  group('finishing', () {
    late int saved;
    late int written;
    late FinishOnArrival finishing;
    var today = DateTime(2026, 12, 2, 23, 59);
    String? open;

    setUp(() {
      saved = 0;
      written = 0;
      today = DateTime(2026, 12, 2, 23, 59);
      open = root.path;
      finishing = FinishOnArrival(
        arrivals: ReadingPositions.arrivals,
        root: () => open,
        verdicts: () async => verdicts,
        today: () => today,
        beforeWrite: () async => saved++,
        onWritten: () => written++,
      );
    });

    tearDown(() => finishing.stop());

    ReadingArrival arrival([String path = _dune]) =>
        (root: root.path, path: path);

    test('writes today, local, into a note made for the file', () async {
      expect(await finishing.finish(arrival()), isTrue);
      final verdict = await verdicts.read(_dune);
      expect(verdict.finished, DateTime(2026, 12, 2));
      expect(saved, 1);
      expect(written, 1);
      final note = File(p.join(root.path, 'Annotations/Dune - Annotation.md'));
      expect(note.readAsStringSync(), contains('finished: 2026-12-02\n'));
    });

    test('keeps the day the file already has', () async {
      await verdicts.setFinished(_dune, DateTime(2026, 5));
      today = DateTime(2026, 12, 2);
      expect(await finishing.finish(arrival()), isFalse);
      expect((await verdicts.read(_dune)).finished, DateTime(2026, 5));
      expect(written, 0);
    });

    test('is none for a file of another library, or with none open', () async {
      expect(await finishing.finish((root: '/other', path: _dune)), isFalse);
      open = null;
      expect(await finishing.finish(arrival()), isFalse);
      expect(Directory(p.join(root.path, 'Annotations')).existsSync(), isFalse);
    });

    test('is none while the library does not want verdicts written', () async {
      final off = FinishOnArrival(
        arrivals: ReadingPositions.arrivals,
        root: () => root.path,
        verdicts: () async => null,
      );
      expect(await off.finish(arrival()), isFalse);
      expect(Directory(p.join(root.path, 'Annotations')).existsSync(), isFalse);
    });

    test('a failure is told to nobody and writes nothing', () async {
      final failing = FinishOnArrival(
        arrivals: ReadingPositions.arrivals,
        root: () => root.path,
        verdicts: () async => throw StateError('closed'),
      );
      expect(await failing.finish(arrival()), isFalse);
    });

    test(
      'from the tracker to the note, once, and again only after leaving',
      () async {
        finishing.start();
        final tracker = ReadingTracker(positions, p.join(root.path, _dune))
          ..placed(null);

        // Resolves once the place is written down and, when that was an
        // arrival, the note is written too.
        Future<void> rest(BookLocation to, double progress) async {
          final noted = written;
          final arrivals = await arrivalsAfter(
            () => _rest(tracker, to, progress),
          );
          if (arrivals.isEmpty) return;
          while (written == noted) {
            await Future<void>.delayed(const Duration(milliseconds: 5));
          }
        }

        await rest(const PdfLocation(page: 4), 1);
        expect((await verdicts.read(_dune)).finished, DateTime(2026, 12, 2));
        expect(written, 1);

        // Marked as unread by hand; resting at the end again writes nothing.
        await verdicts.setFinished(_dune, null);
        await rest(const PdfLocation(page: 4, fraction: 0.5), 1);
        expect((await verdicts.read(_dune)).isRead, isFalse);
        expect(written, 1);

        // Read again from the start, then to the end: a new arrival.
        await rest(const PdfLocation(page: 1), 0.25);
        today = DateTime(2026, 12, 20);
        await rest(const PdfLocation(page: 4), 1);
        expect((await verdicts.read(_dune)).finished, DateTime(2026, 12, 20));
        expect(written, 2);
      },
    );
  });
}

/// Moves the reader of [tracker] to [to] and resolves once the place is
/// written down: the write is the tracker's own, behind the reader, and takes
/// as long as the machine makes it.
Future<void> _rest(
  ReadingTracker tracker,
  BookLocation to,
  double progress,
) async {
  final done = Completer<void>();
  void heard() {
    if (!done.isCompleted) done.complete();
  }

  ReadingProgress.written.addListener(heard);
  tracker
    ..moved(to, progress: progress)
    ..flush();
  await done.future;
  ReadingProgress.written.removeListener(heard);
}
