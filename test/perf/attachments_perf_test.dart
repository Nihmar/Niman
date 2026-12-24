// What the attachment manager asks of the index at a million files (#1580):
// the first page and a deep one in every order, a filter's count, a name typed
// into the box; and what keeping the rows costs the writing of the notes.
//
// The rows are written straight into the index, as `shelf_books_perf_test`
// does, so the numbers are SQLite's. Every run prints them and asserts a
// backstop, on a tenth of the files; `NIMAN_PERF=1` takes the million and holds
// the ceilings (AGENTS.md).
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/attachments/attachment_filter.dart';
import 'package:niman/src/attachments/attachment_order.dart';
import 'package:niman/src/attachments/attachment_page.dart';
import 'package:niman/src/attachments/attachment_queries.dart';
import 'package:niman/src/attachments/duplicates/duplicate_candidates.dart';
import 'package:niman/src/db/attachments_table.dart';
import 'package:niman/src/db/index_database.dart';

final bool _referenceHost = Platform.environment['NIMAN_PERF'] == '1';

/// The bar [ceiling] is held to, per [_referenceHost].
double _bar(double ceiling) => _referenceHost ? ceiling : ceiling * 5;

final int _files = _referenceHost ? 1000000 : 100000;
const int _notes = 100000;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<double> timed(Future<void> Function() body) async {
    final clock = Stopwatch()..start();
    await body();
    return clock.elapsedMicroseconds / 1000;
  }

  /// [count] files of every kind, eight in ten of them pictures.
  Future<void> addFiles(IndexDatabase db, int count) => db.customStatement(
    'WITH RECURSIVE s(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM s '
    'WHERE i < $count), '
    'f(i, x) AS (SELECT i, CASE i % 10 '
    "WHEN 0 THEN '.mp3' WHEN 1 THEN '.pdf' ELSE '.png' END FROM s) "
    'INSERT INTO notes (path, parent, name, is_dir, size, modified, '
    'created, pinned, name_key) '
    "SELECT 'assets/photo-' || i || x, 0, 'photo-' || i || x, 0, "
    '(i * 7919) % 5000000, (i * 104729) % 100000000, i, 0, '
    "'photo-' || printf('%02d', length(i)) || i || x FROM f",
  );

  Future<void> addNotes(IndexDatabase db, String folder) => db.customStatement(
    'WITH RECURSIVE s(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM s '
    'WHERE i < $_notes) '
    'INSERT INTO notes (path, parent, name, is_dir, size, modified, '
    'created, pinned, name_key) '
    "SELECT '$folder/n' || i || '.md', 0, 'n' || i || '.md', 0, 1, i, i, 0, "
    "'n' || i || '.md' FROM s",
  );

  Future<void> dropAttachments(IndexDatabase db) async {
    for (final what in [
      'TRIGGER attachments_add',
      'TRIGGER attachments_drop',
      'TRIGGER attachments_change',
      'TRIGGER attachments_use',
      'TRIGGER attachments_unuse',
      'TABLE $attachmentsTable',
    ]) {
      await db.customStatement('DROP $what');
    }
  }

  group('a library of $_files files', () {
    // On disk, as the app has it, and once: filling it is most of the run.
    late IndexDatabase db;
    late AttachmentQueries queries;
    late Directory folder;
    late double filled;

    setUpAll(() async {
      folder = await Directory.systemTemp.createTemp('niman_attachments');
      db = IndexDatabase(
        NativeDatabase(
          File.fromUri(folder.uri.resolve('index.sqlite')),
          setup: (raw) => raw
            ..execute('PRAGMA journal_mode = WAL')
            ..execute('PRAGMA synchronous = NORMAL'),
        ),
      );
      await db.customSelect('SELECT 1').get();
      await dropAttachments(db);
      await addFiles(db, _files);
      filled = await timed(db.ensureAttachments);
      queries = AttachmentQueries(db);
    });

    tearDownAll(() async {
      await db.close();
      await folder.delete(recursive: true);
    });

    test('an index from before it is filled behind the tree', () async {
      _say('filled in ${filled.round()} ms');
      expect((await queries.total()).files, _files);
      expect(filled, lessThan(_bar(_files * 0.02)));
    });

    test('a page costs the page, wherever it is', () async {
      for (final filter in [
        AttachmentFilter.all,
        AttachmentFilter.audio,
        AttachmentFilter.unused,
      ]) {
        for (final order in AttachmentOrder.values) {
          late AttachmentPage page;
          final first = await timed(
            () async => page = await queries.page(order: order, filter: filter),
          );
          expect(page.files, hasLength(60));
          final half = await queries.page(
            order: order,
            filter: filter,
            limit: _files ~/ 25,
          );
          final deep = await timed(
            () async => page = await queries.page(
              order: order,
              filter: filter,
              after: half.next,
            ),
          );
          expect(page.files, hasLength(60));
          _say(
            'page of ${filter.name} by ${order.name}: '
            'first ${first.toStringAsFixed(1)} ms, '
            'deep ${deep.toStringAsFixed(1)} ms',
          );
          expect(first, lessThan(_bar(100)));
          expect(deep, lessThan(_bar(100)));
        }
      }
    });

    test('a filter is counted, with what its files take', () async {
      for (final filter in [
        AttachmentFilter.all,
        AttachmentFilter.images,
        AttachmentFilter.unused,
      ]) {
        final ms = await timed(() => queries.total(filter: filter));
        _say('count of ${filter.name}: ${ms.round()} ms');
        expect(ms, lessThan(_bar(300)));
      }
    });

    test('the files of one length are told by the index', () async {
      final candidates = DuplicateCandidates(db);
      late List<SharedSize> sizes;
      final ms = await timed(() async => sizes = await candidates.sizes());
      _say('lengths more than one file has: ${sizes.length}, ${ms.round()} ms');
      expect(ms, lessThan(_bar(1000)));
    });

    test('a name is looked for in every file', () async {
      for (final text in ['photo', '99999', 'nowhere']) {
        final page = await timed(
          () => queries.page(order: AttachmentOrder.size, text: text),
        );
        final total = await timed(() => queries.total(text: text));
        _say(
          'name with "$text": page ${page.round()} ms, '
          'count ${total.round()} ms',
        );
        expect(total, lessThan(_bar(1000)));
      }
    });
  });

  test('a library of notes pays little for its attachments', () async {
    final db = IndexDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await addFiles(db, 1000);
    Future<double> links() => timed(
      () => db.customStatement(
        'INSERT INTO note_links (from_note, to_note, kind) '
        "SELECT id, 1 + id % 1000, 'wiki' FROM notes WHERE id > 1000",
      ),
    );
    final kept = await timed(() => addNotes(db, 'a'));
    final linked = await links();
    await db.customStatement('DELETE FROM note_links');
    await dropAttachments(db);
    await db.customStatement('DELETE FROM notes WHERE id > 1000');
    final bare = await timed(() => addNotes(db, 'b'));
    final bareLinked = await links();
    _say(
      '$_notes notes: written in ${kept.round()} ms (${bare.round()} without '
      'the table), a link each in ${linked.round()} ms '
      '(${bareLinked.round()})',
    );
    expect(kept - bare, lessThan(_bar(500)));
    expect(linked - bareLinked, lessThan(_bar(1000)));
  });
}

/// Prints a measurement. The numbers are the point of this file, so they
/// go to the console rather than into an assertion message nobody sees.
// ignore: avoid_print
void _say(String line) => print(line);
