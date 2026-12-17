// What a save does with what is wrong around it (#1535): a draft chapter the
// book no longer has, an error nobody listed, a chapter that cannot be
// written back at all, and a draft that another session wrote meanwhile.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/disk_stamp.dart';
import 'package:niman/src/epub/draft/epub_draft.dart';
import 'package:niman/src/epub/editing/draft_reconcile.dart';
import 'package:niman/src/epub/editing/epub_edit_review.dart';
import 'package:niman/src/epub/editing/epub_edit_saver.dart';
import 'package:niman/src/epub/editing/epub_edit_session.dart';
import 'package:niman/src/library/note_op_seams.dart' show FileReplacement;
import 'package:niman/src/library/session.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
import '../fakes/epub_library.dart';

const String _gone = 'OEBPS/gone.xhtml';

/// Operations that fail the way nobody listed.
final class _Failing implements NoteOperations {
  @override
  Future<FileReplacement> replaceFileWith(
    String path,
    File temp, {
    DiskStamp? unchanged,
  }) => throw StateError('the disk caught fire');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late EpubTestLibrary lib;
  final sessions = <EpubEditSession>[];

  setUp(() async => lib = await EpubTestLibrary.make());
  tearDown(() async {
    // A session disposed still writes its draft, in a folder removed here.
    await Future.wait([for (final s in sessions) s.kept]);
    sessions.clear();
    await lib.dispose();
  });

  EpubEditSession session({EpubDraft? draft, int revision = 0}) {
    final session = EpubEditSession(
      path: lib.bookPath,
      root: lib.root.path,
      relativePath: epubTestRel,
      chapters: const [epubTestOne, epubTestTwo],
      cacheDir: p.join(lib.root.path, '.cache'),
      drafts: lib.drafts,
      draft: draft,
      revision: revision,
      rest: const Duration(milliseconds: 10),
    );
    sessions.add(session);
    return session;
  }

  EpubDraft draftOf(Map<String, DraftChapter> chapters) => EpubDraft(
    root: lib.root.path,
    path: epubTestRel,
    size: 1,
    modifiedMs: 1,
    chapters: chapters,
    savedAt: DateTime.now(),
  );

  Future<EpubEditReview> reviewOf(EpubEditSession s) async => await reviewEdits(
    path: s.path,
    edited: await s.editedChapters(),
    expected: s.stamp!,
  );

  group('a draft chapter the book does not have', () {
    DraftChapter orphan() => const DraftChapter(
      original: 'Gone one.\n',
      edited: 'Gone one.\n\nWritten in a chapter that left.\n',
      unplaced: ['An older paragraph without a place.'],
    );

    test('does not stop the rest from being saved', () async {
      final s = session(draft: draftOf({_gone: orphan()}));
      final one = await s.open(epubTestOne);
      one.surface.replaceRange(0, 0, 'A new opening paragraph.\n\n');

      final edited = await s.editedChapters();
      expect(edited.keys, [epubTestOne]);
      expect(s.unplacedByChapter[_gone], [
        'An older paragraph without a place.',
        'Written in a chapter that left.',
      ]);
      final review = await reviewOf(s);
      final result = await saveEpubBook(
        session: s,
        review: review,
        seams: lib.seams,
      );

      expect(result, isA<EpubSaved>());
      // What was written in the chapter that is gone is kept, as paragraphs
      // waiting for a place.
      final left = await lib.drafts.read(lib.root.path, epubTestRel);
      expect(left!.chapters.keys, [_gone]);
      expect(left.chapters[_gone]!.unplaced, [
        'An older paragraph without a place.',
        'Written in a chapter that left.',
      ]);
      s.dispose();
    });

    test('a chapter of the book that cannot be read is the same', () async {
      // Its entry is there in the spine, but not a text.
      File(lib.bookPath).deleteSync();
      writeTestEpub(
        lib.bookPath,
        chapters: [
          (path: 'ch1.xhtml', body: '<p>$epubTestA</p>'),
          (path: 'ch2.xhtml', body: '<p>Chapter two.</p>'),
        ],
        encoded: {
          'ch2.xhtml': const [0xFF, 0xFE, 0x00, 0xD8, 0x00, 0xD8, 0x3C],
        },
      );
      final s = session(
        draft: draftOf({
          epubTestTwo: const DraftChapter(
            original: 'Chapter two.\n',
            edited: 'Chapter two, changed.\n',
          ),
        }),
      );
      final edited = await s.editedChapters();
      expect(edited, isEmpty);
      expect(s.unplacedByChapter[epubTestTwo], ['Chapter two, changed.']);
      s.dispose();
    });
  });

  test('unplaced paragraphs of chapters never opened survive a save', () async {
    final s = session(
      draft: draftOf({
        _gone: const DraftChapter(
          original: 'Gone.\n',
          edited: 'Gone.\n',
          unplaced: ['Waiting for a place.'],
        ),
      }),
    );
    final one = await s.open(epubTestOne);
    one.surface.replaceRange(0, 0, 'Another.\n\n');
    final review = await reviewOf(s);
    await saveEpubBook(session: s, review: review, seams: lib.seams);

    final left = await lib.drafts.read(lib.root.path, epubTestRel);
    expect(left!.chapters[_gone]!.unplaced, ['Waiting for a place.']);
    s.dispose();
  });

  test('an error nobody listed ends in a failure, not in a hang', () async {
    final s = session();
    (await s.open(epubTestOne)).surface.replaceRange(0, 0, 'Another.\n\n');
    final review = await reviewOf(s);
    final before = File(lib.bookPath).readAsBytesSync();

    final result = await saveEpubBook(
      session: s,
      review: review,
      seams: EpubSaveSeams(
        ops: _Failing(),
        follow: null,
        flushOpen: null,
        syncs: () => false,
      ),
    );

    expect(result, isA<EpubSaveFailed>());
    expect((result as EpubSaveFailed).problem, EpubSaveProblem.unexpected);
    expect(File(lib.bookPath).readAsBytesSync(), before);
    await s.settle();
    expect(await lib.drafts.read(lib.root.path, epubTestRel), isNotNull);
    s.dispose();
  });

  test(
    'a chapter that breaks the write-back is that chapter refused',
    () async {
      File(lib.bookPath).deleteSync();
      writeTestEpub(
        lib.bookPath,
        chapters: [
          (path: 'ch1.xhtml', body: '<p>$epubTestA</p>'),
          (path: 'ch2.xhtml', body: '<p>Chapter two.</p>'),
        ],
      );
      final stamp = DiskStamp.of(lib.bookPath)!;
      final review = await reviewEdits(
        path: lib.bookPath,
        edited: {
          epubTestOne: '$epubTestA\n\nAdded.\n',
          // Not a chapter the book has text for: its entry is the nav.
          epubTestTwo: 'Chapter two, changed.\n',
        },
        expected: stamp,
      );
      expect(review.chapters.map((c) => c.file), contains(epubTestOne));
      expect(review.canSave, isTrue);
    },
  );

  group('two sessions on one book', () {
    test(
      'a session that read the draft is behind once another wrote it',
      () async {
        final a = session();
        final b = session();
        expect(await a.isBehind(), isFalse);
        (await b.open(epubTestOne)).surface.replaceRange(0, 0, 'From B.\n\n');
        await b.settle();
        expect(await b.isBehind(), isFalse);
        expect(await a.isBehind(), isTrue);
        a.dispose();
        b.dispose();
      },
    );

    test('one that changed nothing never writes over the other', () async {
      final b = session();
      (await b.open(epubTestOne)).surface.replaceRange(0, 0, 'Early. ');
      await b.settle();
      final early = await lib.drafts.readRevised(lib.root.path, epubTestRel);
      final a = session(draft: early.draft, revision: early.revision);
      b.chapter(epubTestOne)!.surface.replaceRange(0, 0, 'Later. ');
      await b.settle();
      // The app goes out of sight: every pane keeps what it has.
      await a.settle();

      final kept = await lib.drafts.read(lib.root.path, epubTestRel);
      expect(kept!.chapters[epubTestOne]!.edited, startsWith('Later. Early. '));
      a.dispose();
      b.dispose();
    });

    test('a draft the book did not take is the same one, not a copy', () async {
      final stamp = DiskStamp.of(lib.bookPath)!;
      final draft = EpubDraft(
        root: lib.root.path,
        path: epubTestRel,
        size: stamp.size,
        modifiedMs: stamp.modified.millisecondsSinceEpoch,
        chapters: const {
          epubTestOne: DraftChapter(original: 'One.\n', edited: 'Two.\n'),
        },
        savedAt: DateTime.now(),
      );
      expect(await reconcileDraft(lib.bookPath, draft), same(draft));
    });

    test('a discard while a chapter is read leaves it as the book', () async {
      final b = session();
      (await b.open(epubTestOne)).surface.replaceRange(0, 0, 'Early. ');
      await b.settle();
      final read = await lib.drafts.readRevised(lib.root.path, epubTestRel);
      final a = session(draft: read.draft, revision: read.revision);
      final opening = a.open(epubTestOne);
      await a.discard();
      expect((await opening).isChanged, isFalse);
      a.dispose();
      b.dispose();
    });

    test('a discard by one is seen by the other', () async {
      final a = session();
      final b = session();
      await a.discard();
      expect(await b.isBehind(), isTrue);
      a.dispose();
      b.dispose();
    });

    test('the revision of a read is the one of the draft read', () async {
      final read = await lib.drafts.readRevised(lib.root.path, epubTestRel);
      final b = session();
      (await b.open(epubTestOne)).surface.replaceRange(0, 0, 'B.\n\n');
      await b.settle();
      final later = await lib.drafts.readRevised(lib.root.path, epubTestRel);
      expect(later.revision, greaterThan(read.revision));
      expect(later.draft, isNotNull);
      b.dispose();
    });
  });
}
