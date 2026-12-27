// A library book's page over a real library and index (#1524): what it reads
// of a book from its files and notes, the writes that run in the order they
// were asked, and the Shelf's grid hearing of them.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/companion_notes.dart';
import 'package:niman/src/annotations/verdict_notes.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/epub/draft/epub_draft.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/epub/edit/epub_edit_refusal.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/frontmatter/fields.dart';
import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/shelf/book/library_local_books.dart';
import 'package:niman/src/shelf/book_details.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/library_shelf.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';

const String _dune = 'Books/Dune.pdf';
const String _emma = 'Books/Emma.epub';

/// A [FieldSource] that counts the lookups of the files the notes annotate.
final class _CountingFields implements FieldSource {
  new(this._fields);

  final FieldSource _fields;

  int lookups = 0;

  @override
  Future<List<TypedNote>> typedNotes(Set<String> types, {String? folder}) =>
      _fields.typedNotes(types, folder: folder);

  @override
  Future<List<Note>> filesUnder(String folder, String extension) =>
      _fields.filesUnder(folder, extension);

  @override
  Future<List<TypedNote>> notesOf(List<int> ids, Set<String> keys) =>
      _fields.notesOf(ids, keys);

  @override
  Future<List<({Note note, String value})>> fieldValues(String key) {
    lookups++;
    return _fields.fieldValues(key);
  }

  @override
  Future<List<Note>> pinnedNotes() => _fields.pinnedNotes();

  @override
  Future<List<Note>> notesWithField(
    String key,
    String value, {
    int? limit,
    String? after,
  }) => _fields.notesWithField(key, value, limit: limit, after: after);

  @override
  Future<int> countWithField(String key, String value) =>
      _fields.countWithField(key, value);

  @override
  Future<List<FieldKeyCount>> fieldKeys() => _fields.fieldKeys();

  @override
  Future<List<String>> topValues(String key, {int limit = 20}) =>
      _fields.topValues(key, limit: limit);
}

void main() {
  late Directory root;
  late Directory dbDir;
  late IndexDatabase db;
  late Indexer indexer;
  late NoteOps ops;
  late _CountingFields fields;
  late CompanionNotes companions;
  late VerdictNotes notes;
  late StreamController<void> indexChanges;
  late LibraryShelf shelf;
  late LibraryLocalBooks books;
  late bool annotating;
  late bool hasVerdicts;
  late DateTime today;
  late List<String> events;
  late List<Set<String>> written;
  Future<void>? hold;
  late bool failSaving;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('niman_local_books_');
    dbDir = await Directory.systemTemp.createTemp('niman_local_books_db_');
    db = IndexDatabase(NativeDatabase(File(p.join(dbDir.path, 'test.sqlite'))));
    indexer = Indexer(db);
    indexChanges = StreamController<void>.broadcast();
    indexer.onChanged = (_) => indexChanges.add(null);
    ops = NoteOps(
      root: root.path,
      db: db,
      indexer: indexer,
      config: LibraryConfigRepo(root.path),
    );
    fields = _CountingFields(FieldRepo(db));
    companions = CompanionNotes(
      fields: fields,
      links: LinkResolver(db),
      ops: ops,
    );
    notes = VerdictNotes(
      companions: companions,
      folder: 'Annotations',
      suffix: 'Annotation',
    );
    for (final book in [_dune, _emma]) {
      File(p.join(root.path, book))
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync([0]);
    }
    await indexer.fullScan(root.path);
    shelf = LibraryShelf(
      root: root.path,
      db: db,
      indexChanges: indexChanges.stream,
      read: (kind, path) async => const BookDetails(),
      coalesce: const Duration(milliseconds: 1),
    );
    await shelf.want();
    annotating = true;
    hasVerdicts = true;
    today = DateTime(2026, 12, 15);
    events = [];
    written = [];
    hold = null;
    failSaving = false;
    books = LibraryLocalBooks(
      shelf: shelf,
      verdicts: () async => hasVerdicts ? notes : null,
      annotates: () => annotating,
      beforeWrite: (companion) async {
        events.add('before $companion');
        if (failSaving) throw StateError('not saved');
        await hold;
      },
      onWritten: (notes) {
        written.add(notes);
        events.add('written');
      },
      today: () => today,
      drafts: EpubDrafts(() async => dbDir.path),
    );
  });

  tearDown(() async {
    shelf.dispose();
    await ops.writer.indexed;
    await indexer.close();
    await indexChanges.close();
    await db.close();
    await root.delete(recursive: true);
    await dbDir.delete(recursive: true);
  });

  String file(String path) => File(p.join(root.path, path)).readAsStringSync();

  bool exists(String path) => File(p.join(root.path, path)).existsSync();

  Future<void> note(String name, String fields, [String body = '']) async {
    await ops.createNote(
      parentPath: '',
      name: name,
      content: '---\nannotates: "[[$_dune]]"\n$fields---\n\n$body',
    );
  }

  String mark(int page) => Annotation(
    path: _dune,
    place: PdfLocation(page: page),
    label: 'p. $page',
  ).toMarkdown(linkType: LinkType.wikilink);

  Future<void> place(String path, double? progress) =>
      ReadingPositions(root.path)
          .write(path, const PdfLocation(page: 3), progress: progress);

  group('reading', () {
    test('a book that is not there, or no library, is none', () async {
      expect(await books.read('Books/Nope.pdf'), isNull);
      // A note is no book.
      await note('Plain', '');
      expect(await books.read('Plain.md'), isNull);
      shelf.dispose();
      expect(await books.read(_dune), isNull);
    });

    test('an EPUB says why it would take no change, and follows its '
        'draft', () async {
      const rel = 'Books/Zeno.epub';
      void write([Map<String, List<int>> files = const {}]) => writeTestEpub(
        p.join(root.path, 'Books', 'Zeno.epub'),
        chapters: [(path: 'ch1.xhtml', body: '<p>Text.</p>')],
        files: files,
      );
      write();
      await indexer.fullScan(root.path);
      expect((await books.read(rel))!.rewriteBar, isNull);
      // A book of another kind takes none, and is not asked.
      expect((await books.read(_dune))!.rewriteBar, isNull);

      final changed = books.changesOf(rel).first;
      await books.drafts.write(
        EpubDraft(
          root: root.path,
          path: rel,
          size: 1,
          modifiedMs: 1,
          chapters: const {
            'ch1.xhtml': DraftChapter(original: 'a\n', edited: 'b\n'),
          },
          savedAt: DateTime(2026),
        ),
      );
      await changed;
      final bar = (await books.read(rel))!.rewriteBar!;
      expect(bar.problem, EpubRewriteProblem.unsavedChanges);
      await books.drafts.delete(root.path, rel);

      write({
        'META-INF/signatures.xml': const [1],
      });
      final signed = (await books.rewriteBarOf(rel))!;
      expect(signed.problem, EpubRewriteProblem.refused);
      expect(signed.refusal, EpubEditRefusal.signed);
    });

    test('a book nothing is said of is unread, and no note is made', () async {
      final book = (await books.read(_dune))!;
      expect(book.book.path, _dune);
      expect(book.state, ShelfReadState.unread);
      expect(book.progress, isNull);
      expect(book.verdict.isEmpty, isTrue);
      expect(book.companion, isNull);
      expect(book.catalogId, isNull);
      expect(book.marks, isEmpty);
      expect(exists('Annotations'), isFalse);
    });

    test(
      'a place makes it reading, and the end does not make it read',
      () async {
        await place(_dune, 0.4);
        var book = (await books.read(_dune))!;
        expect(book.state, ShelfReadState.reading);
        expect(book.progress, 0.4);
        // No note is made by reading, whatever the place.
        expect(exists('Annotations'), isFalse);
        // A place that does not say how far is a place at the start.
        await place(_dune, null);
        book = (await books.read(_dune))!;
        expect(book.state, ShelfReadState.reading);
        expect(book.progress, isNull);
        // At its end, and not said to be read, as the grid has it.
        await place(_dune, 1);
        book = (await books.read(_dune))!;
        expect(book.state, ShelfReadState.unread);
        expect(book.progress, 1);
      },
    );

    test(
      'a day it was finished makes it read, wherever the reader is',
      () async {
        await note('Dune notes', 'finished: 2026-12-02\n');
        expect((await books.read(_dune))!.state, ShelfReadState.read);
        await place(_dune, 0.3);
        final book = (await books.read(_dune))!;
        expect(book.state, ShelfReadState.read);
        expect(book.progress, 0.3);
        expect(book.verdict.finished, DateTime(2026, 12, 2));
      },
    );

    test('the origin is the catalog it came from', () async {
      File(p.join(root.path, '.niman', 'books.json'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(
          jsonEncode({
            _dune: {
              'catalog': 'home',
              'entry': 'e',
              'url': 'https://books.test/e',
              'at': '2026-12-01T00:00:00Z',
            },
          }),
        );
      expect((await books.read(_dune))!.catalogId, 'home');
      expect((await books.read(_emma))!.catalogId, isNull);
    });

    test('the verdict is the companion note as it is on disk', () async {
      await note(
        'Dune notes',
        'rating: 4\nfinished: 2026-12-02\n',
        'Sublime.\n',
      );
      final book = (await books.read(_dune))!;
      expect(book.companion, 'Dune notes.md');
      expect(book.verdict.rating, 4);
      expect(book.verdict.review, 'Sublime.');
      // Changed on disk behind the index, it is the disk that answers.
      final path = p.join(root.path, 'Dune notes.md');
      File(path).writeAsStringSync(
        File(path).readAsStringSync().replaceFirst('rating: 4', 'rating: 2'),
      );
      expect((await books.read(_dune))!.verdict.rating, 2);
    });

    test('a rating that does not read is none, the rest is read', () async {
      await note('Dune notes', 'rating: five\nfinished: 2026-12-02\n');
      final book = (await books.read(_dune))!;
      expect(book.verdict.rating, isNull);
      expect(book.verdict.isRead, isTrue);
      expect(book.state, ShelfReadState.read);
    });

    test(
      'with several companions, the first answers and all have marks',
      () async {
        await note('b', 'rating: 1\n', '${mark(2)}\n');
        await note('a', 'rating: 3\nfinished: 2026-12-02\n', '${mark(7)}\n');
        final book = (await books.read(_dune))!;
        expect(book.companion, 'a.md');
        expect(book.verdict.rating, 3);
        expect(book.state, ShelfReadState.read);
        expect([for (final m in book.marks) m.note], ['a.md', 'b.md']);
        expect(
          [for (final m in book.marks) m.place],
          [const PdfLocation(page: 7), const PdfLocation(page: 2)],
        );
      },
    );

    test("a bookmark is apart from the book page's marks (#1575)", () async {
      final bookmark = mark(3).replaceFirst('page=3', 'page=3&bookmark=1');
      expect(bookmark, contains('bookmark=1'));
      await note('a', '', '${mark(7)}\n\n$bookmark\n');
      final read = (await books.read(_dune))!;
      expect(
        [for (final m in read.marks) m.place],
        [const PdfLocation(page: 7)],
      );
      expect(
        [for (final m in read.bookmarks) m.place],
        [const PdfLocation(page: 3)],
      );
    });

    test('the companions are looked up once for a read', () async {
      await note('b', 'rating: 1\n', '${mark(2)}\n');
      await note('a', 'rating: 3\n', '${mark(7)}\n');
      fields.lookups = 0;
      await books.read(_dune);
      expect(fields.lookups, 1);
    });

    test('with the feature off, nothing is read from the notes', () async {
      await note(
        'Dune notes',
        'rating: 4\nfinished: 2026-12-02\n',
        '${mark(7)}\n',
      );
      annotating = false;
      hasVerdicts = false;
      fields.lookups = 0;
      expect(books.annotates, isFalse);
      var book = (await books.read(_dune))!;
      expect(book.verdict.isEmpty, isTrue);
      expect(book.companion, isNull);
      expect(book.marks, isEmpty);
      expect(book.state, ShelfReadState.unread);
      expect(fields.lookups, 0);
      // The state is then the place's alone.
      await place(_dune, 0.5);
      book = (await books.read(_dune))!;
      expect(book.state, ShelfReadState.reading);
      expect(fields.lookups, 0);
    });
  });

  group('writing', () {
    test('a rating makes the companion, and takes it away again', () async {
      await books.rate(_dune, 4);
      expect(file('Annotations/Dune - Annotation.md'), contains('rating: 4'));
      expect((await books.read(_dune))!.verdict.rating, 4);
      await books.rate(_dune, null);
      final book = (await books.read(_dune))!;
      expect(book.verdict.rating, isNull);
      expect(book.companion, 'Annotations/Dune - Annotation.md');
    });

    test('each write is told before and after', () async {
      await books.rate(_dune, 2);
      await books.writeReview(_dune, 'Fine.');
      // The first one makes the note: no editor can have it open.
      expect(events, [
        'written',
        'before Annotations/Dune - Annotation.md',
        'written',
      ]);
    });

    test('read is the day, and a day it has is kept', () async {
      await books.markRead(_dune, read: true);
      var book = (await books.read(_dune))!;
      expect(book.verdict.finished, DateTime(2026, 12, 15));
      expect(book.state, ShelfReadState.read);
      today = DateTime(2026, 12, 20);
      await books.markRead(_dune, read: true);
      expect(
        (await books.read(_dune))!.verdict.finished,
        DateTime(2026, 12, 15),
      );
      await books.markRead(_dune, read: false);
      book = (await books.read(_dune))!;
      expect(book.verdict.finished, isNull);
      expect(book.state, ShelfReadState.unread);
      expect(file(book.companion!), isNot(contains('finished')));
    });

    test(
      'a review is written beside the rating, and an empty one goes',
      () async {
        await books.rate(_dune, 5);
        await books.writeReview(_dune, 'Sublime.');
        var book = (await books.read(_dune))!;
        expect(book.verdict.rating, 5);
        expect(book.verdict.review, 'Sublime.');
        await books.writeReview(_dune, '');
        book = (await books.read(_dune))!;
        expect(book.verdict.rating, 5);
        expect(book.verdict.review, isEmpty);
      },
    );

    test('a book with several companions is written to the first', () async {
      await note('b', 'rating: 1\n');
      await note('a', 'rating: 3\n');
      await books.rate(_dune, 5);
      expect(file('a.md'), contains('rating: 5'));
      expect(file('b.md'), contains('rating: 1'));
    });

    test('they run in the order asked, the first held open', () async {
      await note('Dune notes', '');
      final held = Completer<void>();
      hold = held.future;
      final first = books.rate(_dune, 2);
      final second = books.rate(_dune, 5);
      final review = books.writeReview(_dune, 'Sublime.');
      while (events.isEmpty) {
        await Future<void>.delayed(Duration.zero);
      }
      await pumpEventQueue();
      // Only the first has begun: the others wait for it.
      expect(events, ['before Dune notes.md']);
      held.complete();
      await Future.wait([first, second, review]);
      expect(events, [
        for (var i = 0; i < 3; i++) ...['before Dune notes.md', 'written'],
      ]);
      final book = (await books.read(_dune))!;
      expect(book.verdict.rating, 5);
      expect(book.verdict.review, 'Sublime.');
    });

    test('a failed write throws to its caller and blocks none', () async {
      await note('Dune notes', '');
      final held = Completer<void>();
      hold = held.future;
      final bad = books.rate(_dune, 9);
      final good = books.rate(_dune, 3);
      final failed = expectLater(bad, throwsRangeError);
      held.complete();
      await failed;
      await good;
      expect((await books.read(_dune))!.verdict.rating, 3);
      // Nor is a failure of the editors' saving one that stops the line.
      failSaving = true;
      await expectLater(books.rate(_dune, 1), throwsStateError);
      failSaving = false;
      await books.rate(_dune, 4);
      expect((await books.read(_dune))!.verdict.rating, 4);
      // Only the writes that were written are told.
      expect(events.where((event) => event == 'written'), hasLength(2));
    });

    test('with no verdicts, or the feature off, a write throws', () async {
      hasVerdicts = false;
      await expectLater(books.rate(_dune, 3), throwsStateError);
      await expectLater(books.markRead(_dune, read: true), throwsStateError);
      await expectLater(books.writeReview(_dune, 'x'), throwsStateError);
      hasVerdicts = true;
      annotating = false;
      await expectLater(books.rate(_dune, 3), throwsStateError);
      expect(exists('Annotations'), isFalse);
      expect(events, isEmpty);
      // The line is not blocked by them.
      annotating = true;
      await books.rate(_dune, 3);
      expect((await books.read(_dune))!.verdict.rating, 3);
    });
  });

  group('writing to many', () {
    const both = [_dune, _emma];

    test('each gets its note, the companions looked up once', () async {
      await note('Dune notes', 'finished: 2026-12-02\n');
      fields.lookups = 0;
      expect(await books.rateAll(both, 4), isEmpty);
      expect(fields.lookups, 1);
      expect(file('Dune notes.md'), contains('rating: 4'));
      expect(file('Annotations/Emma - Annotation.md'), contains('rating: 4'));
      // One word at the end, with the note that was there and not the one
      // that was made.
      expect(written, [
        {'Dune notes.md'},
      ]);
      expect(await books.markAllRead(both, read: true), isEmpty);
      // A day it has is kept, as with one book.
      expect(
        (await books.read(_dune))!.verdict.finished,
        DateTime(2026, 12, 2),
      );
      expect((await books.read(_emma))!.verdict.finished, today);
      expect(await books.markAllRead(both, read: false), isEmpty);
      expect(await books.rateAll(both, null), isEmpty);
      for (final path in both) {
        final book = (await books.read(path))!;
        expect(book.state, ShelfReadState.unread);
        expect(book.verdict.rating, isNull);
      }
      expect(written, hasLength(4));
    });

    test('one that cannot be written does not stop the others', () async {
      await note('Dune notes', '');
      failSaving = true;
      // Dune's note is open in an editor that does not save; Emma has none.
      expect(await books.rateAll(both, 3), [_dune]);
      expect((await books.read(_emma))!.verdict.rating, 3);
      expect(written, hasLength(1));
      failSaving = false;
      // Nor is one that failed the end of the line.
      expect(await books.rateAll(both, 5), isEmpty);
      expect((await books.read(_dune))!.verdict.rating, 5);
    });

    test('with no verdicts, none is written and none is told', () async {
      annotating = false;
      expect(await books.rateAll(both, 3), both);
      annotating = true;
      hasVerdicts = false;
      expect(await books.markAllRead(both, read: true), both);
      expect(events, isEmpty);
      expect(exists('Annotations'), isFalse);
    });

    test('they wait for the write before them', () async {
      await note('Dune notes', '');
      final held = Completer<void>();
      hold = held.future;
      final one = books.rate(_dune, 1);
      final all = books.rateAll(both, 5);
      held.complete();
      await Future.wait([one, all]);
      expect((await books.read(_dune))!.verdict.rating, 5);
    });
  });

  test('a library closed is written nothing, whatever is open after', () async {
    await books.rate(_dune, 2);
    final note = file('Annotations/Dune - Annotation.md');
    final pending = books.writeReview(_dune, 'For the library left.');
    final failed = expectLater(pending, throwsStateError);
    shelf.dispose();
    await failed;
    await expectLater(books.rate(_dune, 5), throwsStateError);
    expect(file('Annotations/Dune - Annotation.md'), note);
  });

  test('the Shelf hears of a write, and its grid shows it', () async {
    Future<int?> stars() async => [
      for (final item in (await shelf.grid.page()).items)
        if (item.book.path == _dune) item.rating,
    ].single;

    var heard = Completer<void>();
    final listening = shelf.changes.listen((_) {
      if (!heard.isCompleted) heard.complete();
    });
    addTearDown(listening.cancel);
    expect(await stars(), isNull);
    await books.rate(_dune, 4);
    // The grid keeps what it read until it is told something changed.
    while (await stars() == null) {
      await heard.future.timeout(const Duration(seconds: 20));
      heard = Completer<void>();
    }
    expect(await stars(), 4);
  });
}
