// Changing the details of a library's book: read, written into the book,
// put in its place and indexed — or left alone, with the reason.
//
// XML is written in pieces, and a space between two would be text of the
// book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:io';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/disk_stamp.dart';
import 'package:niman/src/epub/details/epub_author.dart';
import 'package:niman/src/epub/details/epub_details.dart';
import 'package:niman/src/epub/details/epub_details_field.dart';
import 'package:niman/src/epub/details/epub_details_save.dart';
import 'package:niman/src/epub/draft/epub_draft.dart';
import 'package:niman/src/epub/edit/epub_edit_refusal.dart';
import 'package:niman/src/epub/editing/epub_edit_session.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/library/note_op_seams.dart' show FileReplacement;
import 'package:niman/src/library/session.dart' show NoteOperations;
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/shelf/library_shelf.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
import '../fakes/epub_library.dart';
import '../fakes/epub_zip.dart';
import '../fakes/zip_builder.dart';
import '../fakes/zip_inspect.dart';

/// Operations that cannot write.
final class _FullDisk implements NoteOperations {
  @override
  Future<FileReplacement> replaceFileWith(
    String path,
    File temp, {
    DiskStamp? unchanged,
  }) => throw FileSystemException('no space left', path);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const String _metadata =
    '<dc:identifier id="uid">urn:uuid:1</dc:identifier>'
    '<dc:creator>Italo Svevo</dc:creator>'
    '<dc:publisher>Cappelli</dc:publisher>'
    '<dc:date>1923-05-01</dc:date>';

void main() {
  late EpubTestLibrary lib;
  setUp(() async => lib = await EpubTestLibrary.make());
  tearDown(() => lib.dispose());

  /// Writes the book, saying [metadata], and has it in the index.
  Future<void> book({
    String title = 'Zeno',
    String metadata = _metadata,
  }) async {
    writeTestEpub(
      lib.bookPath,
      chapters: [
        (path: 'ch1.xhtml', body: '<p>$epubTestA</p>'),
        (path: 'ch2.xhtml', body: '<p>$epubTestB</p>'),
      ],
      title: title,
      unique: 'uid',
      metadata: metadata,
    );
    await lib.indexer.fullScan(lib.root.path);
  }

  Future<EpubDetails> load() async {
    final loaded = await loadEpubDetails(
      root: lib.root.path,
      relativePath: epubTestRel,
      drafts: lib.drafts,
    );
    expect(loaded.failed, isNull);
    return loaded.details!;
  }

  Future<EpubRewriteResult> save(
    EpubDetails was,
    EpubDetails now, {
    NoteOperations? ops,
  }) => saveEpubDetails(
    root: lib.root.path,
    relativePath: epubTestRel,
    was: was,
    now: now,
    ops: ops ?? lib.ops,
    drafts: lib.drafts,
  );

  /// The book is the bytes it was, with nothing left beside it.
  Future<void> expectUntouched(Future<void> Function() act) async {
    final before = File(lib.bookPath).readAsBytesSync();
    await act();
    expect(File(lib.bookPath).readAsBytesSync(), before);
    expect(
      Directory(p.dirname(lib.bookPath))
          .listSync()
          .map((f) => p.basename(f.path)),
      ['Dune.epub'],
    );
  }

  Matcher failsFor(EpubRewriteProblem problem, [EpubEditRefusal? refusal]) =>
      isA<EpubNotRewritten>()
          .having((r) => r.problem, 'problem', problem)
          .having((r) => r.refusal, 'refusal', refusal);

  const title = {EpubDetailsField.title};
  const renamed = EpubDetails(title: 'La coscienza di Zeno');

  test('every field, and no other file of the book', () async {
    await book();
    final before = ZipInspection.read(lib.bookPath);
    final was = await load();
    const now = EpubDetails(
      title: 'La coscienza di Zeno',
      authors: [
        EpubAuthor('Ettore Schmitz', fileAs: 'Schmitz, Ettore'),
        EpubAuthor('Italo Svevo', fileAs: 'Svevo, Italo', place: 0),
      ],
      series: 'Romanzi',
      seriesIndex: '3',
      year: 1924,
      publisher: 'Dall’Oglio',
      language: 'it',
      description: 'A man tries\n\nto stop smoking.',
      subjects: ['Trieste', 'Smoke & mirrors'],
    );
    expect(
      await save(was, now),
      isA<EpubRewritten>().having((r) => r.trashed, 'trashed', isTrue),
    );
    final read = await load();
    for (final field in EpubDetailsField.values) {
      expect(read.says(field, now), isTrue, reason: field.name);
    }
    final after = ZipInspection.read(lib.bookPath);
    expect(after.contents.keys, before.contents.keys);
    for (final name in before.contents.keys) {
      if (name == 'OEBPS/content.opf') continue;
      expect(after.contents[name], before.contents[name], reason: name);
    }
  });

  test('the book as it was is in the trash', () async {
    await book();
    final before = File(lib.bookPath).readAsBytesSync();
    final was = await load();
    await save(was, was.taking(renamed, title));
    final trash = Directory(p.join(lib.root.path, '.trash'))
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('.epub'))
        .single;
    expect(trash.readAsBytesSync(), before);
  });

  test('the library has it as it says now, once it is read again', () async {
    await book();
    final books = LibraryShelf(
      root: lib.root.path,
      db: lib.db,
      indexChanges: lib.db.tableUpdates(TableUpdateQuery.onTable(lib.db.notes)),
    );
    addTearDown(books.dispose);
    Future<void> until(bool Function(ShelfBook book) says) async {
      while (true) {
        final found = await books.queries.byPaths([epubTestRel]);
        if (found[epubTestRel] case final book? when says(book)) return;
        await Future<void>.delayed(Duration.zero);
      }
    }

    await books.want();
    await until((book) => book.title == 'Zeno' && book.year == 1923);
    final was = await load();
    const now = EpubDetails(title: 'La coscienza di Zeno', year: 1924);
    await save(was, was.taking(now, {...title, EpubDetailsField.year}));
    await until(
      (book) => book.title == 'La coscienza di Zeno' && book.year == 1924,
    );
  });

  test('where the reader is and the highlights stay', () async {
    await book();
    const place = EpubLocation(chapter: epubTestOne, line: 2);
    await lib.positions.write(epubTestRel, place);
    final note = File(p.join(lib.root.path, 'Dune - Annotation.md'))
      ..writeAsStringSync('[Dune](Books/Dune.epub#${place.toFragment()})\n');
    final text = note.readAsStringSync();
    final was = await load();
    expect(await save(was, was.taking(renamed, title)), isA<EpubRewritten>());
    expect(await lib.positions.read(epubTestRel), place);
    expect(note.readAsStringSync(), text);
  });

  test('nothing changed, nothing is written', () async {
    await book();
    final was = await load();
    await expectUntouched(() async {
      expect(await save(was, was), isA<EpubRewritten>());
    });
    expect(Directory(p.join(lib.root.path, '.trash')).existsSync(), isFalse);
  });

  test('what the book says now is not written over unseen', () async {
    await book();
    final was = await load();
    await book(title: 'Another title');
    await expectUntouched(() async {
      expect(
        await save(was, was.taking(renamed, title)),
        failsFor(EpubRewriteProblem.changedOnDisk),
      );
    });
    // A field nobody else changed is, and the other stays the new one.
    const publisher = EpubDetails(publisher: 'Einaudi');
    expect(
      await save(
        was,
        was.taking(publisher, const {EpubDetailsField.publisher}),
      ),
      isA<EpubRewritten>(),
    );
    final read = await load();
    expect((read.title, read.publisher), ('Another title', 'Einaudi'));
  });

  test('a book being edited is told at once, and left alone', () async {
    await book();
    final was = await load();
    final session = EpubEditSession(
      path: lib.bookPath,
      root: lib.root.path,
      relativePath: epubTestRel,
      chapters: const [epubTestOne, epubTestTwo],
      cacheDir: p.join(lib.device.path, 'cache'),
      drafts: lib.drafts,
    )..editing = true;
    addTearDown(() => session.editing = false);
    final loaded = await loadEpubDetails(
      root: lib.root.path,
      relativePath: epubTestRel,
      drafts: lib.drafts,
    );
    expect(loaded.details, isNull);
    expect(loaded.failed, failsFor(EpubRewriteProblem.unsavedChanges));
    await expectUntouched(() async {
      expect(
        await save(was, was.taking(renamed, title)),
        failsFor(EpubRewriteProblem.unsavedChanges),
      );
    });
  });

  test('so is one with changes kept and not saved', () async {
    await lib.drafts.write(
      EpubDraft(
        root: lib.root.path,
        path: epubTestRel,
        size: 1,
        modifiedMs: 1,
        chapters: const {
          epubTestOne: DraftChapter(original: 'a\n', edited: 'b\n'),
        },
        savedAt: DateTime.now(),
      ),
    );
    final loaded = await loadEpubDetails(
      root: lib.root.path,
      relativePath: epubTestRel,
      drafts: lib.drafts,
    );
    expect(loaded.failed, failsFor(EpubRewriteProblem.unsavedChanges));
  });

  test('a book with DRM, a damaged one and none at all are refused', () async {
    Future<EpubNotRewritten?> refused() async => (await loadEpubDetails(
      root: lib.root.path,
      relativePath: epubTestRel,
      drafts: lib.drafts,
    )).failed;
    buildZip(
      epubParts(
        metaInf: {
          'encryption.xml': encryptionXml({
            'OEBPS/c1.xhtml': 'http://www.w3.org/2001/04/xmlenc#aes256-cbc',
          }),
        },
      ),
    ).writeTo(lib.bookPath);
    expect(
      await refused(),
      failsFor(EpubRewriteProblem.refused, EpubEditRefusal.protected),
    );
    final bytes = File(lib.bookPath).readAsBytesSync();
    File(lib.bookPath).writeAsBytesSync(bytes.sublist(0, bytes.length ~/ 2));
    expect(
      await refused(),
      failsFor(EpubRewriteProblem.refused, EpubEditRefusal.notABook),
    );
    File(lib.bookPath).deleteSync();
    expect(await refused(), isNotNull);
  });

  test('a book that cannot be written says so, and is as it was', () async {
    await book();
    final was = await load();
    await expectUntouched(() async {
      expect(
        await save(was, was.taking(renamed, title), ops: _FullDisk()),
        failsFor(EpubRewriteProblem.unwritable),
      );
    });
  });
}
