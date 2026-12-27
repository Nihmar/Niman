// Saving the edits of a book into the book (#1535), over a real library and
// its index: two chapters edited, a highlight in a companion note, the book
// written back and put in its place, the old one in the trash, the note, the
// reading position and the draft following — and what happens when the book
// changed under the edits, or the app died halfway.
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/bookmark_notes.dart';
import 'package:niman/src/annotations/bookmark_quote.dart';
import 'package:niman/src/annotations/companion_notes.dart';
import 'package:niman/src/annotations/epub_place_follow.dart';
import 'package:niman/src/annotations/epub_place_plan.dart';
import 'package:niman/src/core/disk_stamp.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/epub/draft/epub_draft.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/epub/edit/epub_edit_save.dart';
import 'package:niman/src/epub/edit/epub_moves_blocks.dart';
import 'package:niman/src/epub/editing/draft_reconcile.dart';
import 'package:niman/src/epub/editing/epub_edit_review.dart';
import 'package:niman/src/epub/editing/epub_edit_saver.dart';
import 'package:niman/src/epub/editing/epub_edit_session.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/epub_book.dart';
import 'package:niman/src/epub/epub_document.dart' show openEpub;
import 'package:niman/src/epub/replace/replace_chapter.dart';
import 'package:niman/src/epub/replace/replace_hits.dart';
import 'package:niman/src/epub/replace/replace_run.dart';
import 'package:niman/src/frontmatter/fields.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/library/note_relocation.dart'
    show FlushOpenNotes, LinkRewriteProgress;
import 'package:niman/src/links/mention_reader.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';

const String _rel = 'Books/Dune.epub';
const String _one = 'OEBPS/ch1.xhtml';
const String _two = 'OEBPS/ch2.xhtml';
const String _a = 'The first paragraph says nothing of interest to anyone.';
const String _b = 'Second, a long sentence about quokkas and other marsupials.';
const String _c = 'Third has the walrus, the carpenter and some oysters.';
const String _words = 'long sentence about quokkas';

void main() {
  late Directory root;
  late Directory device;
  late Directory dbDir;
  late IndexDatabase db;
  late Indexer indexer;
  late NoteOps ops;
  late EpubPlaceFollow follow;
  late ReadingPositions positions;
  late EpubDrafts drafts;
  late EpubSaveSeams seams;
  final sessions = <EpubEditSession>[];

  String bookPath() => p.join(root.path, _rel);

  File makeBook({String c = _c}) => writeTestEpub(
    bookPath(),
    chapters: [
      (path: 'ch1.xhtml', body: '<p>$_a</p><p>$_b</p><p>$c</p>'),
      (path: 'ch2.xhtml', body: '<p>Chapter two, the quiet one.</p>'),
    ],
    files: {
      'OEBPS/cover.png': const [1, 2, 3, 4],
    },
  );

  EpubEditSession session({DiskStamp? expected, EpubDraft? draft}) {
    final session = EpubEditSession(
      path: bookPath(),
      root: root.path,
      relativePath: _rel,
      chapters: const [_one, _two],
      cacheDir: p.join(root.path, '.cache'),
      drafts: drafts,
      expected: expected,
      draft: draft,
      rest: const Duration(milliseconds: 10),
    );
    sessions.add(session);
    return session;
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('niman_save_');
    device = await Directory.systemTemp.createTemp('niman_save_dev_');
    dbDir = await Directory.systemTemp.createTemp('niman_save_db_');
    db = IndexDatabase(NativeDatabase(File(p.join(dbDir.path, 't.sqlite'))));
    indexer = Indexer(db);
    ops = NoteOps(
      root: root.path,
      db: db,
      indexer: indexer,
      config: LibraryConfigRepo(root.path),
    );
    positions = ReadingPositions(root.path);
    final resolver = LinkResolver(db);
    follow = EpubPlaceFollow(
      ops: ops,
      fields: FieldRepo(db),
      links: resolver,
      mentions: MentionReader(db, resolver),
      positions: positions,
    );
    drafts = EpubDrafts(() async => device.path);
    seams = EpubSaveSeams(
      ops: ops,
      follow: follow,
      flushOpen: null,
      syncs: () => false,
    );
    Directory(p.dirname(bookPath())).createSync(recursive: true);
    makeBook();
    await indexer.fullScan(root.path);
  });

  tearDown(() async {
    // A session disposed still writes its draft, in the folder removed here.
    await Future.wait([for (final s in sessions) s.kept]);
    sessions.clear();
    await ops.writer.indexed;
    await db.close();
    await root.delete(recursive: true);
    await device.delete(recursive: true);
    await dbDir.delete(recursive: true);
  });

  /// The text of the chapters of the book on disk, by their files.
  Map<String, String> chaptersOnDisk() {
    final input = InputFileStream(bookPath());
    try {
      final book = parseEpub(EpubArchive.open(input));
      return {for (final c in book.chapters) c.file: c.markdown};
    } finally {
      input.closeSync();
    }
  }

  CompanionNotes companions() =>
      CompanionNotes(fields: FieldRepo(db), links: LinkResolver(db), ops: ops);

  Future<String> companionText() async {
    final companion = (await companions().of(_rel)).single;
    return File(p.join(root.path, companion)).readAsStringSync();
  }

  Future<void> annotate() async {
    final markdown = chaptersOnDisk()[_one]!.split('\n');
    final line = markdown.indexWhere((l) => l.contains(_words));
    final at = markdown[line].indexOf(_words);
    await companions().write(
      Annotation(
        path: _rel,
        place: EpubLocation(
          chapter: _one,
          line: line,
          chars: (start: at, end: at + _words.length),
        ),
        label: 'Dune, One',
        quote: _words,
        comment: 'A note of mine.',
      ),
      folder: 'Annotations',
      suffix: 'Annotation',
      linkType: LinkType.wikilink,
    );
    await ops.writer.indexed;
  }

  /// Two chapters edited: a paragraph added above the highlighted one, a
  /// word in the third, a word in the second chapter.
  Future<EpubEditSession> edited({DiskStamp? expected}) async {
    final s = session(expected: expected);
    final one = await s.open(_one);
    final two = await s.open(_two);
    one.surface.replaceRange(0, 0, 'A brand new opening paragraph.\n\n');
    final c = one.buffer.text.indexOf('walrus');
    one.surface.replaceRange(c, c, 'big ');
    final q = two.buffer.text.indexOf('quiet');
    two.surface.replaceRange(q, q, 'very ');
    return s;
  }

  Future<EpubEditReview> reviewOf(EpubEditSession s) async => await reviewEdits(
    path: s.path,
    edited: await s.editedChapters(),
    expected: s.stamp!,
  );

  test('the review says every change of every chapter', () async {
    final s = await edited();
    final review = await reviewOf(s);
    expect(review.canSave, isTrue);
    expect(review.chapters.map((c) => c.file), [_one, _two]);
    expect(review.chapters.first.changes.length, 2);
    expect(review.chapters.last.changes.length, 1);
    expect(review.replacements.keys, unorderedEquals([_one, _two]));
    s.dispose();
  });

  test('a chapter that cannot be written is refused with its block', () async {
    final s = session();
    final one = await s.open(_one);
    // A link definition is no paragraph of a book.
    one.surface.replaceRange(0, 0, '[a]: http://example.com\n\n');
    final review = await reviewOf(s);
    expect(review.canSave, isFalse);
    expect(review.refused.single.failure, isNotNull);
    s.dispose();
  });

  test(
    'saved: the book, the trash, the note, the position, the draft',
    () async {
      await annotate();
      // Where the reader is: the highlighted paragraph.
      final before = chaptersOnDisk()[_one]!.split('\n');
      final line = before.indexWhere((l) => l.contains(_words));
      await positions.write(_rel, EpubLocation(chapter: _one, line: line));
      final oldBytes = File(bookPath()).readAsBytesSync();
      final s = await edited();
      await s.settle();
      expect(await drafts.read(root.path, _rel), isNotNull);
      final review = await reviewOf(s);
      final plan = await follow.plan(_rel, review.moves);
      expect(plan.changing.highlights + plan.changing.annotations, 1);

      final result = await saveEpubBook(
        session: s,
        review: review,
        seams: seams,
        plan: plan,
      );

      expect(result, isA<EpubSaved>());
      final saved = result as EpubSaved;
      expect(saved.complete, isTrue);
      expect(saved.trashed, isTrue);
      // The book on disk is the new one, read back as written.
      final text = chaptersOnDisk();
      expect(text[_one], contains('A brand new opening paragraph.'));
      expect(text[_one], contains('the big walrus'));
      expect(text[_two], contains('very quiet'));
      // Every other file of the zip is as it was.
      final now = ZipDecoder().decodeBytes(File(bookPath()).readAsBytesSync());
      expect(
        now.findFile('OEBPS/cover.png')!.content as List<int>,
        Uint8List.fromList(const [1, 2, 3, 4]),
      );
      // The book as it was is in the trash, whole.
      final trashed = Directory(p.join(root.path, '.trash'))
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.epub'))
          .toList();
      expect(trashed, hasLength(1));
      expect(trashed.single.readAsBytesSync(), oldBytes);
      // The companion's link and quote follow the paragraph.
      final note = await companionText();
      expect(note, contains('line=${line + 2}'));
      expect(note, contains(_words));
      expect(note, contains('A note of mine.'));
      // The reading position moved with it.
      final left = await positions.read(_rel);
      expect((left as EpubLocation?)!.line, line + 2);
      // The draft is gone.
      expect(await drafts.read(root.path, _rel), isNull);
      s.dispose();
    },
  );

  group('a bookmark (#1573)', () {
    /// Bookmarks the paragraph of the first chapter that has [words], named
    /// as [words] are.
    Future<void> bookmark(String words) async {
      final block = drawnBlocksOf(chaptersOnDisk()[_one]!)
          .firstWhere((b) => b.text.contains(words));
      final first = firstWordsOf(block.text)!;
      await companions().write(
        Annotation(
          path: _rel,
          place: EpubLocation(
            chapter: _one,
            line: block.startLine,
            chars: (start: first.start, end: first.end),
          ),
          label: words,
          quote: first.quote,
          bookmark: true,
        ),
        folder: 'Annotations',
        suffix: 'Annotation',
        linkType: LinkType.wikilink,
      );
      await ops.writer.indexed;
    }

    /// Each bookmark's name, and the paragraph it is on: its quote is what
    /// the book has at its characters.
    Future<Map<String?, String>> placed([String book = _rel]) async {
      final blocks = drawnBlocksOf(chaptersOnDisk()[_one]!);
      final marks = await companions().marksOf(book);
      expect(marks.every((m) => m.isBookmark), isTrue);
      return {
        for (final mark in marks)
          mark.label: () {
            final place = mark.place as EpubLocation;
            final block = blocks.firstWhere((b) => b.startLine == place.line);
            final chars = place.chars!;
            expect(block.text.substring(chars.start, chars.end), mark.quote);
            return block.text;
          }(),
      };
    }

    Future<void> save(EpubEditSession s, {required int following}) async {
      final review = await reviewOf(s);
      final plan = await follow.plan(_rel, review.moves);
      expect(plan.changing.bookmarks, following);
      expect(plan.lost, isEmpty);
      final result = await saveEpubBook(
        session: s,
        review: review,
        seams: seams,
        plan: plan,
      );
      expect((result as EpubSaved).complete, isTrue);
      s.dispose();
      await ops.writer.indexed;
    }

    test('outlives an edit of its chapter, its paragraph gone too', () async {
      await bookmark('quokkas');
      await bookmark('walrus');
      final s = session();
      final one = await s.open(_one);
      final at = one.text.indexOf(_b);
      one.surface.replaceRange(at, at + _b.length + 2, '');
      one.surface.replaceRange(0, 0, 'A brand new opening paragraph.\n\n');
      // The one whose words are gone is on what took their place in the
      // text; the other's line is the one it was.
      await save(s, following: 1);
      final on = await placed();
      expect(on.keys, {'quokkas', 'walrus'});
      expect(on['walrus'], _c);
    });

    test('outlives a replace in the whole book (#1537)', () async {
      await bookmark('quokkas');
      await bookmark('walrus');
      final s = session();
      final document = (await openEpub(
        bookPath(),
        p.join(root.path, '.cache'),
      )).document;
      final chapters = await readReplaceChaptersInBackground(
        book: document.markdown,
        chapters: document.chapters,
      );
      for (final (find, by) in [('long', 'rather long'), ('walrus', 'seal')]) {
        final hits = await findToReplaceInBackground(chapters, find);
        final outcome = await replaceInBook(s, [
          for (var c = 0; c < chapters.length; c++)
            if (hits.firsts[c + 1] > hits.firsts[c])
              (
                file: chapters[c].file,
                searched: chapters[c].text.paragraphs,
                leaves: hits.leaves.sublist(hits.firsts[c], hits.firsts[c + 1]),
                starts: hits.starts.sublist(hits.firsts[c], hits.firsts[c + 1]),
                ends: hits.ends.sublist(hits.firsts[c], hits.firsts[c + 1]),
              ),
        ], by);
        expect(outcome.replaced, 1);
      }
      await save(s, following: 2);
      expect(await placed(), {
        'quokkas': _b.replaceFirst('long', 'rather long'),
        'walrus': _c.replaceFirst('walrus', 'seal'),
      });
    });

    test('outlives a rename of the book', () async {
      await bookmark('quokkas');
      await ops.rename(_rel, 'Arrakis.epub');
      await ops.linkQuestion;
      await ops.writer.indexed;
      const renamed = 'Books/Arrakis.epub';
      expect(await companions().marksOf(_rel), isEmpty);
      final mark = (await companions().marksOf(renamed)).single;
      expect(mark.isBookmark, isTrue);
      expect(mark.label, 'quokkas');
      // And it can still be named, and taken out.
      await BookmarkNotes(companions()).rename(mark, 'Marsupials');
      final again = (await companions().marksOf(renamed)).single;
      expect(again.label, 'Marsupials');
      expect(again.place, mark.place);
      await BookmarkNotes(companions()).remove(again);
      expect(await companions().marksOf(renamed), isEmpty);
    });
  });

  test('the app again: nothing is left to save, the marks are found', () async {
    await annotate();
    await openEpub(bookPath(), p.join(root.path, '.cache'));
    final s = await edited();
    final review = await reviewOf(s);
    final plan = await follow.plan(_rel, review.moves);
    await saveEpubBook(session: s, review: review, seams: seams, plan: plan);
    s.dispose();
    // The reader's converted copy was made before the save: opened again it
    // is the new book's, not the cached old one.
    final cache = p.join(root.path, '.cache');
    final doc = (await openEpub(bookPath(), cache)).document;
    expect(doc.markdown, contains('A brand new opening paragraph.'));
    // A new session on the saved book, nothing in the draft.
    final again = session();
    final one = await again.open(_one);
    expect(one.isChanged, isFalse);
    expect(await again.editedChapters(), isEmpty);
    final nothing = await reviewEdits(
      path: bookPath(),
      edited: {_one: one.text},
      expected: again.stamp!,
    );
    expect(nothing.chapters, isEmpty);
    expect(await follow.plan(_rel, nothing.moves), isNotNull);
    again.dispose();
  });

  test(
    'a book that changed meanwhile is not saved, and nothing is lost',
    () async {
      final s = await edited();
      await s.settle();
      final review = await reviewOf(s);
      // A sync brings another copy.
      final other = makeBook(c: 'Third was rewritten by someone else.')
        ..setLastModifiedSync(DateTime.now().add(const Duration(minutes: 5)));
      final theirs = other.readAsBytesSync();
      final result = await saveEpubBook(
        session: s,
        review: review,
        seams: seams,
      );
      expect(result, isA<EpubSaveFailed>());
      expect((result as EpubSaveFailed).problem, EpubSaveProblem.changedOnDisk);
      expect(File(bookPath()).readAsBytesSync(), theirs);
      // The draft is as it was, and nothing was trashed.
      expect(await drafts.read(root.path, _rel), isNotNull);
      expect(
        Directory(p.join(root.path, '.trash')).existsSync() &&
            Directory(p.join(root.path, '.trash')).listSync().isNotEmpty,
        isFalse,
      );
      s.dispose();
    },
  );

  test('a review of other text than the chapters say is stale', () async {
    final s = await edited();
    final review = await reviewOf(s);
    final one = await s.open(_one);
    one.surface.replaceRange(0, 0, 'More. ');
    final result = await saveEpubBook(session: s, review: review, seams: seams);
    expect((result as EpubSaveFailed).problem, EpubSaveProblem.stale);
    s.dispose();
  });

  test(
    'the app died after the book was put in place: the draft goes',
    () async {
      final s = await edited();
      await s.settle();
      final kept = (await drafts.read(root.path, _rel))!;
      final review = await reviewOf(s);
      await saveEpubEdits(
        path: bookPath(),
        opened: s.stamp!,
        replacements: review.replacements,
        publish: (ready, opened) =>
            ops.replaceFileWith(_rel, ready, unchanged: opened),
      );
      s.dispose();
      final left = await reconcileDraft(bookPath(), kept);
      expect(left.isEmpty, isTrue);
    },
  );

  test('notes not written after the book: saved, the plan kept', () async {
    final s = await edited();
    final review = await reviewOf(s);
    final plan = _FailingPlan();
    final result = await saveEpubBook(
      session: s,
      review: review,
      seams: seams,
      plan: plan,
    );
    final saved = result as EpubSaved;
    expect(saved.complete, isFalse);
    expect(saved.plan, same(plan));
    expect(chaptersOnDisk()[_one], contains('A brand new opening paragraph.'));
    expect(await drafts.read(root.path, _rel), isNull);
    s.dispose();
  });

  test('the paragraphs not placed stay in the draft after a save', () async {
    final s = await edited();
    (await s.open(_one)).unplaced.add('A paragraph that found no place.');
    final review = await reviewOf(s);
    await saveEpubBook(session: s, review: review, seams: seams);
    final left = await drafts.read(root.path, _rel);
    expect(left, isNotNull);
    expect(left!.chapters[_one]?.unplaced, [
      'A paragraph that found no place.',
    ]);
    expect(left.chapters[_one]?.edited, left.chapters[_one]?.original);
    s.dispose();
  });
}

/// A plan whose notes cannot be written.
final class _FailingPlan implements EpubPlacePlan {
  @override
  List<EpubNotePlan> get notes => const [];
  @override
  EpubPositionMove? get position => null;
  @override
  EpubPlaceCounts get changing =>
      (highlights: 0, annotations: 0, bookmarks: 0, links: 0);
  @override
  List<EpubLostPassage> get lost => const [];
  @override
  int get unplaced => 0;
  @override
  int get quotesKept => 0;
  @override
  List<String> get unread => const [];
  @override
  List<String> get pending => const ['Notes/A.md'];
  @override
  Future<EpubFollowReport> apply({
    FlushOpenNotes? flushOpen,
    LinkRewriteProgress? onProgress,
  }) async => const EpubFollowReport(
    updated: [],
    failed: ['Notes/A.md'],
    positionMoved: false,
    positionFailed: false,
  );
}
