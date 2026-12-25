// The notes annotating a file (#284): found by the file their frontmatter
// names, wherever they are; made in the annotations folder when the file
// has none; appended to after.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_gather.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/annotations/annotation_picture.dart';
import 'package:niman/src/annotations/bookmark_notes.dart';
import 'package:niman/src/annotations/companion_notes.dart';
import 'package:niman/src/annotations/verdict_notes.dart';
import 'package:niman/src/core/files.dart' show DiskStamp;
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/editor/markdown_format.dart';
import 'package:niman/src/frontmatter/fields.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/library/note_save_result.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/markdown/note_load.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late Directory dbDir;
  late IndexDatabase db;
  late NoteOps ops;
  late CompanionNotes companions;

  setUp(() async {
    root = await Directory.current.createTemp('niman_companions_');
    dbDir = await Directory.current.createTemp('niman_companions_db_');
    db = IndexDatabase(NativeDatabase(File(p.join(dbDir.path, 'test.sqlite'))));
    final indexer = Indexer(db);
    ops = NoteOps(
      root: root.path,
      db: db,
      indexer: indexer,
      config: LibraryConfigRepo(root.path),
    );
    companions = CompanionNotes(
      fields: FieldRepo(db),
      links: LinkResolver(db),
      ops: ops,
    );
    for (final book in ['Books/Dune.pdf', 'Books/Emma.epub']) {
      File(p.join(root.path, book))
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync([0]);
    }
    await indexer.fullScan(root.path);
  });

  tearDown(() async {
    await ops.writer.indexed;
    await db.close();
    await root.delete(recursive: true);
    await dbDir.delete(recursive: true);
  });

  Annotation on(String path, int page, [String comment = '']) => Annotation(
    path: path,
    place: PdfLocation(page: page),
    label: 'p. $page',
    comment: comment,
  );

  Future<WrittenAnnotation> write(Annotation annotation) => companions.write(
    annotation,
    folder: 'Annotations',
    suffix: 'Annotation',
    linkType: LinkType.wikilink,
  );

  String read(String path) => File(p.join(root.path, path)).readAsStringSync();

  test('an annotations folder held under other capitals is the one the '
      'companion goes in (#904)', () async {
    await ops.createFolder(parentPath: '', name: 'annotations');

    final written = await write(on('Books/Dune.pdf', 3, 'First.'));

    expect(written.path, 'annotations/Dune - Annotation.md');
    expect(await ops.find('Annotations'), isNull);
    expect(await ops.find('annotations/Dune - Annotation.md'), isNotNull);
  });

  test('a file with none gets one, in the annotations folder', () async {
    expect(await companions.of('Books/Dune.pdf'), isEmpty);
    final written = await write(on('Books/Dune.pdf', 3, 'First.'));
    expect(written.path, 'Annotations/Dune - Annotation.md');
    final text = read(written.path);
    expect(
      text,
      '---\n'
      'annotates: "[[Books/Dune.pdf]]"\n'
      '---\n'
      '\n'
      '## p. 3\n'
      '\n'
      '[[Books/Dune.pdf#page=3|p. 3]]\n'
      '\n'
      'First.\n',
    );
    expect(text.substring(written.offset), startsWith('## p. 3'));
    expect(await companions.of('Books/Dune.pdf'), [written.path]);
  });

  test('a second annotation joins the first, at the end', () async {
    final first = await write(on('Books/Dune.pdf', 3));
    final second = await write(on('Books/Dune.pdf', 9, 'Later.'));
    expect(second.path, first.path);
    final text = read(second.path);
    expect(text.indexOf('## p. 3'), lessThan(text.indexOf('## p. 9')));
    expect(
      text.substring(second.offset),
      '## p. 9\n\n'
      '[[Books/Dune.pdf#page=9|p. 9]]\n\nLater.\n',
    );
  });

  test('a companion written by hand is found wherever it is', () async {
    await ops.createNote(
      parentPath: '',
      name: 'My reading',
      content: '---\nannotates: "[[Dune.pdf]]"\n---\nMy own notes.\n',
    );
    expect(await companions.of('Books/Dune.pdf'), ['My reading.md']);
    final written = await write(on('Books/Dune.pdf', 5));
    expect(written.path, 'My reading.md');
    expect(read('My reading.md'), startsWith('---\nannotates'));
    expect(read('My reading.md'), contains('My own notes.\n\n## p. 5'));
  });

  test("another file's companion is not this file's", () async {
    await write(on('Books/Emma.epub', 1));
    expect(await companions.of('Books/Dune.pdf'), isEmpty);
    final written = await write(on('Books/Dune.pdf', 2));
    expect(written.path, 'Annotations/Dune - Annotation.md');
  });

  test('the file may be named by a Markdown link or a bare path', () async {
    await ops.createNote(
      parentPath: '',
      name: 'a',
      content: '---\nannotates: "[Dune](Books/Dune.pdf)"\n---\n',
    );
    await ops.createNote(
      parentPath: '',
      name: 'b',
      content: '---\nannotates: Books/Dune.pdf\n---\n',
    );
    expect(await companions.of('Books/Dune.pdf'), ['a.md', 'b.md']);
  });

  // #776: the annotations folder is read on disk only for the notes the
  // index lags behind — compared at the whole second the index keeps.
  group('the annotations folder on disk', () {
    /// Writes a companion of Dune at [path] with an mtime off a whole
    /// second, as almost every real write has.
    File companion(String path) => File(p.join(root.path, path))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('---\nannotates: "[[Books/Dune.pdf]]"\n---\n')
      ..setLastModifiedSync(DateTime(2026, 1, 2, 3, 4, 5, 678));

    test('an up-to-date folder reads nothing', () async {
      companion(p.join('Annotations', 'Dune.md'));
      await Indexer(db).fullScan(root.path);

      expect(await companions.freshIn('Annotations', root: root.path), isEmpty);
    });

    test('a note rewritten since the index read it is read', () async {
      final file = companion(p.join('Annotations', 'Dune.md'));
      await Indexer(db).fullScan(root.path);
      file
        ..writeAsStringSync('---\nannotates: "[[Books/Dune.pdf]]"\n---\nMore')
        ..setLastModifiedSync(DateTime(2026, 1, 2, 3, 4, 9, 123));

      expect(await companions.freshIn('Annotations', root: root.path), {
        'Annotations/Dune.md': ['Books/Dune.pdf'],
      });
    });

    test('a note the index does not know is read', () async {
      companion(p.join('Annotations', 'Dune.md'));

      expect(await companions.freshIn('Annotations', root: root.path), {
        'Annotations/Dune.md': ['Books/Dune.pdf'],
      });
    });
  });

  group('the gathering kept in the note (#1474)', () {
    const first = '$gatheredStart\n\n## Highlights\n\nOne.\n\n$gatheredEnd';
    const second = '$gatheredStart\n\n## Highlights\n\nTwo.\n\n$gatheredEnd';

    test('a file with no companion gets one holding it', () async {
      final path = await companions.keepGathered(
        'Books/Dune.pdf',
        first,
        folder: 'Annotations',
        suffix: 'Annotation',
      );
      expect(path, 'Annotations/Dune - Annotation.md');
      final text = read(path);
      expect(text, contains('annotates: "[[Books/Dune.pdf]]"'));
      expect(text, contains(first));
      expect(await companions.of('Books/Dune.pdf'), [path]);
    });

    test('goes after the annotations, and again in its own place', () async {
      final written = await write(on('Books/Dune.pdf', 3, 'Mine.'));
      await companions.keepGathered(
        'Books/Dune.pdf',
        first,
        folder: 'Annotations',
        suffix: 'Annotation',
      );
      await write(on('Books/Dune.pdf', 9));
      await companions.keepGathered(
        'Books/Dune.pdf',
        second,
        folder: 'Annotations',
        suffix: 'Annotation',
      );
      final text = read(written.path);
      expect(text, isNot(contains('One.')));
      expect(text, contains('Two.'));
      expect(gatheredRegions(text), hasLength(1));
      // The annotations are still the marks: the section adds none.
      final marks = await companions.marksOf('Books/Dune.pdf');
      expect(marks.map((m) => (m.place as PdfLocation).page), [3, 9]);
      expect(marks.first.comment, 'Mine.');
    });
  });

  group('where a file was annotated (#285)', () {
    test("its companions' links to it, not to other files", () async {
      await write(on('Books/Dune.pdf', 3));
      await write(on('Books/Dune.pdf', 9));
      await ops.createNote(
        parentPath: '',
        name: 'By hand',
        content:
            '---\nannotates: "[[Dune.pdf]]"\n---\n'
            'See [p. 5](Books/Dune.pdf#page=5) and [[Emma.epub#page=2]].\n',
      );
      // A note that is no companion marks nothing.
      await ops.createNote(
        parentPath: '',
        name: 'Elsewhere',
        content: '[[Books/Dune.pdf#page=7]]\n',
      );
      final marks = await companions.marksOf('Books/Dune.pdf');
      expect(
        [for (final m in marks) (m.note, (m.place as PdfLocation).page)],
        [
          ('Annotations/Dune - Annotation.md', 3),
          ('Annotations/Dune - Annotation.md', 9),
          ('By hand.md', 5),
        ],
      );
      final text = read('Annotations/Dune - Annotation.md');
      expect(text.substring(marks[1].offset), startsWith('## p. 9'));
      expect(marks[1].title, 'p. 9');
    });

    test('a file with no companion has no marks', () async {
      expect(await companions.marksOf('Books/Dune.pdf'), isEmpty);
    });

    test(
      "a CRLF companion's mark opens where the editor shows it (#374)",
      () async {
        final file = File(p.join(root.path, 'My reading.md'))
          ..createSync(recursive: true)
          ..writeAsStringSync(
            '---\r\n'
            'annotates: "[[Dune.pdf]]"\r\n'
            '---\r\n'
            '\r\n'
            '## Dune, p. 3\r\n'
            '\r\n'
            '[[Books/Dune.pdf#page=3|Dune, p. 3]]\r\n',
          );
        await Indexer(db).fullScan(root.path);
        final mark = (await companions.marksOf('Books/Dune.pdf')).single;
        // The text the editor opens the note with, which is what a caret
        // stands at.
        final shown = normalizedLineEndings(file.readAsStringSync());
        expect(shown.substring(mark.offset), startsWith('## Dune, p. 3'));
        expect(mark.title, 'Dune, p. 3');
      },
    );

    test(
      'an annotation written into a CRLF companion opens at itself (#374)',
      () async {
        await ops.createNote(
          parentPath: '',
          name: 'My reading',
          content: '---\nannotates: "[[Dune.pdf]]"\n---\nMy own notes.\n',
        );
        final file = File(p.join(root.path, 'My reading.md'));
        file.writeAsStringSync(
          file.readAsStringSync().replaceAll('\n', '\r\n'),
        );
        await Indexer(db).fullScan(root.path);
        final written = await write(on('Books/Dune.pdf', 9));
        final shown = normalizedLineEndings(read(written.path));
        expect(shown.substring(written.offset), startsWith('## p. 9'));
      },
    );
  });

  group('a file renamed or moved keeps its companions (#1573)', () {
    Future<void> settled() async {
      await ops.linkQuestion;
      await ops.writer.indexed;
    }

    Future<void> note(String name, String annotates, {String body = 'x\n'}) =>
        ops.createNote(
          parentPath: '',
          name: name,
          content: '---\nmood: calm\n$annotates # mine\n---\n$body',
        );

    test('renamed, its marks are found and the rest is as written', () async {
      final path = (await write(on('Books/Dune.pdf', 9))).path;
      final before = read(path);
      await ops.rename('Books/Dune.pdf', 'Arrakis.pdf');
      await settled();
      expect(await companions.of('Books/Dune.pdf'), isEmpty);
      expect(await companions.of('Books/Arrakis.pdf'), [path]);
      expect(await companions.marksOf('Books/Arrakis.pdf'), hasLength(1));
      expect(
        read(path),
        before.replaceAll('Books/Dune.pdf', 'Books/Arrakis.pdf'),
      );
    });

    test('a companion with no link to it follows too, however it names '
        'it', () async {
      await note('A', 'annotates: "[[Books/Dune.pdf]]"');
      await note('B', "annotates: '[[Dune.pdf]]'");
      await note('C', 'annotates: Books/Dune.pdf');
      await note('D', 'annotates: "[the book](Books/Dune.pdf)"');
      await note('E', 'annotates: ["[[Dune.pdf]]", "[[Books/Emma.pdf]]"]');
      await ops.writer.indexed;
      expect(await companions.of('Books/Dune.pdf'), hasLength(5));
      await ops.rename('Books/Dune.pdf', 'Arrakis.pdf');
      await settled();
      String line(String name) => read('$name.md').split('\n')[2];
      expect(line('A'), 'annotates: "[[Books/Arrakis.pdf]]" # mine');
      expect(line('B'), "annotates: '[[Arrakis.pdf]]' # mine");
      expect(line('C'), 'annotates: Books/Arrakis.pdf # mine');
      expect(line('D'), 'annotates: "[the book](Books/Arrakis.pdf)" # mine');
      expect(
        line('E'),
        'annotates: ["[[Arrakis.pdf]]", "[[Books/Emma.pdf]]"] # mine',
      );
      expect(await companions.of('Books/Arrakis.pdf'), hasLength(5));
    });

    test("its folder renamed, and another's companion is left", () async {
      final path = (await write(on('Books/Dune.pdf', 9))).path;
      await note('Other', 'annotates: "[[Elsewhere/Dune.pdf]]"');
      await ops.writer.indexed;
      final other = read('Other.md');
      await ops.rename('Books', 'Shelf');
      await settled();
      expect(await companions.of('Shelf/Dune.pdf'), [path]);
      expect(await companions.marksOf('Shelf/Dune.pdf'), hasLength(1));
      expect(read('Other.md'), other);
    });

    test('a path without brackets is the file its reader takes it for, '
        'not one beside the note', () async {
      for (final path in ['Dune.pdf', 'Notes/Dune.pdf']) {
        File(p.join(root.path, path))
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(path);
      }
      File(p.join(root.path, 'Notes', 'C.md'))
          .writeAsStringSync('---\nannotates: Dune.pdf\n---\n');
      await ops.indexer.fullScan(root.path);
      expect(await companions.of('Dune.pdf'), ['Notes/C.md']);

      await ops.rename('Notes/Dune.pdf', 'Emma.pdf');
      await settled();
      expect(read('Notes/C.md'), '---\nannotates: Dune.pdf\n---\n');

      await ops.rename('Dune.pdf', 'Arrakis.pdf');
      await settled();
      expect(read('Notes/C.md'), '---\nannotates: Arrakis.pdf\n---\n');
      expect(await companions.of('Arrakis.pdf'), ['Notes/C.md']);
    });

    test('left alone where links are never updated', () async {
      await ops.config.update((c) => c.copyWith(linkUpdate: LinkUpdate.never));
      final path = (await write(on('Books/Dune.pdf', 9))).path;
      final before = read(path);
      await ops.rename('Books/Dune.pdf', 'Arrakis.pdf');
      await settled();
      expect(read(path), before);
    });
  });

  group('a comic annotation with its picture (#1420)', () {
    final stored = AnnotationPicture(
      bytes: Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xD9]),
      name: 'Saga - p12',
    ).storedAt('Attachments/Saga - p12 - 4f3a.jpg');
    final comic = Annotation(
      path: 'Books/Dune.pdf',
      place: const PdfLocation(page: 12),
      label: 'Page 12',
      picture: stored,
    );

    Future<WrittenAnnotation> writeAs(
      Annotation annotation,
      LinkType linkType, {
      String folder = 'Annotations',
    }) => companions.write(
      annotation,
      folder: folder,
      suffix: 'Annotation',
      linkType: linkType,
    );

    test('is embedded by its path from the root as a wikilink', () async {
      final written = await writeAs(comic, LinkType.wikilink);
      expect(
        read(written.path),
        contains('\n![[Attachments/Saga - p12 - 4f3a.jpg]]\n'),
      );
    });

    test("a Markdown embed is written from the new note's folder", () async {
      final written = await writeAs(comic, LinkType.markdown);
      expect(written.path, 'Annotations/Dune - Annotation.md');
      expect(
        read(written.path),
        contains('\n![](../Attachments/Saga%20-%20p12%20-%204f3a.jpg)\n'),
      );
    });

    test('and from the root when the note is made there', () async {
      final written = await writeAs(comic, LinkType.markdown, folder: '');
      expect(written.path, 'Dune - Annotation.md');
      expect(
        read(written.path),
        contains('\n![](Attachments/Saga%20-%20p12%20-%204f3a.jpg)\n'),
      );
    });

    test("and from the folder of an existing companion's own", () async {
      await ops.createNote(
        parentPath: '',
        name: 'Reading',
        content: '---\nannotates: "[[Dune.pdf]]"\n---\n',
      );
      await ops.createFolder(parentPath: '', name: 'Notes');
      await ops.createNote(
        parentPath: 'Notes',
        name: 'Deep',
        content: '---\nannotates: "[[Emma.epub]]"\n---\n',
      );
      final first = await writeAs(comic, LinkType.markdown);
      expect(first.path, 'Reading.md');
      expect(
        read('Reading.md'),
        contains('\n![](Attachments/Saga%20-%20p12%20-%204f3a.jpg)\n'),
      );
      final deep = await writeAs(
        Annotation(
          path: 'Books/Emma.epub',
          place: const PdfLocation(page: 1),
          label: 'Page 1',
          picture: stored,
        ),
        LinkType.markdown,
      );
      expect(deep.path, 'Notes/Deep.md');
      expect(
        read('Notes/Deep.md'),
        contains('\n![](../Attachments/Saga%20-%20p12%20-%204f3a.jpg)\n'),
      );
    });
  });

  group('bookmarks (#1573)', () {
    late BookmarkNotes bookmarks;
    setUp(() => bookmarks = BookmarkNotes(companions));

    Annotation bookmark(int page, String name) => Annotation(
      path: 'Books/Dune.pdf',
      place: PdfLocation(page: page, chars: (start: 0, end: 9)),
      label: name,
      quote: 'Passage $page.',
      bookmark: true,
    );
    Future<List<AnnotationMark>> marks() =>
        companions.marksOf('Books/Dune.pdf');
    Future<List<String?>> names() async => [
      for (final mark in await marks())
        if (mark.isBookmark) mark.label,
    ];

    test('the first makes the note, and each is read back', () async {
      final written = await write(bookmark(4, 'Spice'));
      await write(bookmark(5, 'Worms'));
      expect(written.path, 'Annotations/Dune - Annotation.md');
      final read = await marks();
      expect([for (final m in read) m.isBookmark], [true, true]);
      expect(await names(), ['Spice', 'Worms']);
      expect(read.first.quote, 'Passage 4.');
      expect(read.first.isHighlight, isFalse);
    });

    test('renamed, only its name is another', () async {
      await write(on('Books/Dune.pdf', 3, 'A comment.'));
      await write(bookmark(4, 'Spice'));
      await write(bookmark(5, 'Worms'));
      final path = (await companions.of('Books/Dune.pdf')).single;
      final before = read(path);
      final mark = (await marks())[1];
      await bookmarks.rename(mark, '  The [great]  | sand\n');
      expect(
        read(path),
        before.replaceFirst('|Spice]]', '|The (great) - sand]]'),
      );
      expect(await names(), ['The (great) - sand', 'Worms']);
    });

    test('a name that would take the link with it is refused', () async {
      await write(bookmark(4, 'Spice'));
      final path = (await companions.of('Books/Dune.pdf')).single;
      final source = read(path)
          .replaceAll(RegExp(r'\[\[(Books/Dune\.pdf#[^|]*)\|Spice\]\]'), '')
          .trimRight();
      await ops.saveNote(
        path,
        '$source [Spice](../Books/Dune.pdf#page=4&chars=0-9&bookmark=1)\n',
      );
      await ops.writer.indexed;
      final before = read(path);
      final mark = (await marks()).single;
      await expectLater(bookmarks.rename(mark, r'back\'), throwsStateError);
      expect(read(path), before);
    });

    for (final crlf in [false, true]) {
      test('taken out and put back, the note is the bytes it was '
          '(${crlf ? 'CRLF' : 'LF'})', () async {
        await write(on('Books/Dune.pdf', 3, 'A comment.'));
        await write(bookmark(4, 'Spice'));
        await write(bookmark(5, 'Worms'));
        final path = (await companions.of('Books/Dune.pdf')).single;
        if (crlf) await ops.saveNote(path, read(path).replaceAll('\n', '\r\n'));
        final before = read(path);
        final mark = (await marks()).firstWhere((m) => m.label == 'Spice');
        final removed = await bookmarks.remove(mark);
        expect(await names(), ['Worms']);
        expect(read(path), contains('A comment.'));
        await bookmarks.putBack(removed);
        expect(read(path), before);
      });
    }

    test('put back in a note changed since, it is at its end', () async {
      await write(bookmark(4, 'Spice'));
      await write(bookmark(5, 'Worms'));
      final removed = await bookmarks.remove((await marks()).first);
      await write(bookmark(6, 'Late'));
      await bookmarks.putBack(removed);
      expect(await names(), ['Worms', 'Late', 'Spice']);
    });

    test('a note edited since is not changed blindly', () async {
      await write(bookmark(4, 'Spice'));
      final mark = (await marks()).single;
      final path = mark.note;
      final edited = read(path)
          .replaceFirst('---\n\n', '---\n\nA preface.\n\n');
      await ops.saveNote(path, edited);
      await expectLater(bookmarks.remove(mark), throwsStateError);
      await expectLater(bookmarks.rename(mark, 'x'), throwsStateError);
      expect(read(path), edited);
      final highlight = (await marks()).single;
      expect(highlight.label, 'Spice');
    });

    test('a highlight is not renamed as one', () async {
      await write(
        const Annotation(
          path: 'Books/Dune.pdf',
          place: PdfLocation(page: 4),
          label: 'p. 4',
          quote: 'Passage.',
          highlight: HighlightColour.green,
        ),
      );
      final mark = (await marks()).single;
      await expectLater(bookmarks.rename(mark, 'x'), throwsStateError);
      await expectLater(bookmarks.remove(mark), throwsStateError);
    });
  });

  group('an edit saved while a mark is changed is kept', () {
    const typed = '\nTyped meanwhile.\n';
    late String note;

    /// The companions, whose next read of the note is followed by an edit of
    /// it before the text is theirs.
    CompanionNotes edited() => CompanionNotes(
      fields: companions.fields,
      links: companions.links,
      ops: _EditedMeanwhile(
        ops,
        () => ops.saveNote(note, '${read(note)}$typed', editSession: 1),
      ),
    );

    setUp(() async {
      final written = await write(
        const Annotation(
          path: 'Books/Dune.pdf',
          place: PdfLocation(page: 4, chars: (start: 0, end: 9)),
          label: 'Spice',
          quote: 'Passage.',
          bookmark: true,
        ),
      );
      note = written.path;
    });

    Future<AnnotationMark> mark() async =>
        (await companions.marksOf('Books/Dune.pdf')).single;

    test('a bookmark renamed', () async {
      await BookmarkNotes(edited()).rename(await mark(), 'Sand');
      expect(read(note), allOf(contains('|Sand]]'), endsWith(typed)));
    });

    test('a bookmark taken out', () async {
      await BookmarkNotes(edited()).remove(await mark());
      expect(read(note), allOf(isNot(contains('Spice')), endsWith(typed)));
    });

    test('a bookmark put back, which goes at the end', () async {
      final removed = await BookmarkNotes(companions).remove(await mark());
      await BookmarkNotes(edited()).putBack(removed);
      expect(
        read(note),
        stringContainsInOrder(['Typed meanwhile.', '|Spice]]']),
      );
    });

    test('a rating written in the companion', () async {
      final verdicts = VerdictNotes(
        companions: edited(),
        folder: 'Annotations',
        suffix: 'Annotation',
      );
      await verdicts.setRating('Books/Dune.pdf', 4);
      expect(read(note), allOf(contains('rating: 4'), endsWith(typed)));
    });
  });

  group('highlights (#626)', () {
    Annotation highlight(int page, HighlightColour colour) => Annotation(
      path: 'Books/Dune.pdf',
      place: PdfLocation(page: page, chars: (start: 0, end: 9)),
      label: 'p. $page',
      quote: 'Passage $page.',
      highlight: colour,
    );

    test('are written into the companion, and read back as marks', () async {
      await write(on('Books/Dune.pdf', 3, 'A comment.'));
      await write(highlight(4, HighlightColour.green));
      await write(highlight(5, HighlightColour.pink));
      final marks = await companions.marksOf('Books/Dune.pdf');
      expect(
        [for (final m in marks) m.highlight],
        [null, HighlightColour.green, HighlightColour.pink],
      );
      expect(marks[1].quote, 'Passage 4.');
      expect(marks[1].title, isNull);
    });

    test('one is removed with its quote, the rest kept', () async {
      await write(on('Books/Dune.pdf', 3, 'A comment.'));
      await write(highlight(4, HighlightColour.green));
      await write(highlight(5, HighlightColour.pink));
      final path = (await companions.of('Books/Dune.pdf')).single;
      final before = read(path);
      final green = (await companions.marksOf('Books/Dune.pdf'))[1];
      await companions.removeHighlight(green);
      final after = read(path);
      expect(after, isNot(contains('Passage 4.')));
      expect(after, contains('A comment.\n\n> Passage 5.'));
      expect(after.length, lessThan(before.length));
      // The last one too, and the note ends as a note does.
      final pink = (await companions.marksOf('Books/Dune.pdf')).last;
      await companions.removeHighlight(pink);
      expect(read(path), endsWith('A comment.\n'));
      expect(
        [for (final m in await companions.marksOf('Books/Dune.pdf')) m.title],
        ['p. 3'],
      );
    });

    test('its colour changes in its link', () async {
      await write(highlight(4, HighlightColour.green));
      final mark = (await companions.marksOf('Books/Dune.pdf')).single;
      await companions.recolour(mark, HighlightColour.blue);
      final again = (await companions.marksOf('Books/Dune.pdf')).single;
      expect(again.highlight, HighlightColour.blue);
      expect(again.quote, 'Passage 4.');
    });

    test('a tidied companion keeps its marks and quotes (#1183)', () async {
      await write(highlight(4, HighlightColour.green));
      await write(on('Books/Dune.pdf', 5, 'A comment.'));
      final path = (await companions.of('Books/Dune.pdf')).single;
      final file = File(p.join(root.path, path));
      final tidied = formatMarkdown(file.readAsStringSync());
      file.writeAsStringSync(tidied);
      await Indexer(db).fullScan(root.path);

      final marks = await companions.marksOf('Books/Dune.pdf');
      expect(
        [for (final m in marks) m.highlight],
        [HighlightColour.green, null],
      );
      expect(marks.first.quote, 'Passage 4.');
      // The link stayed on the line of its own, as it was written.
      expect(
        tidied,
        contains(
          '> Passage 4.\n'
          '> — [[Books/Dune.pdf#page=4&chars=0-9&highlight=green|p. 4]]\n',
        ),
      );
      await companions.recolour(marks.first, HighlightColour.blue);
      expect(
        (await companions.marksOf('Books/Dune.pdf')).first.highlight,
        HighlightColour.blue,
      );
    });

    test(
      'a quote an older tidy folded the link into is read (#1183)',
      () async {
        await write(highlight(4, HighlightColour.green));
        final path = (await companions.of('Books/Dune.pdf')).single;
        final file = File(p.join(root.path, path));
        file.writeAsStringSync(
          file.readAsStringSync().replaceFirst(
            '> Passage 4.\n> — ',
            '> Passage 4. — ',
          ),
        );
        await Indexer(db).fullScan(root.path);

        final mark = (await companions.marksOf('Books/Dune.pdf')).single;
        expect(mark.quote, 'Passage 4.');
        await companions.removeHighlight(mark);
        expect(file.readAsStringSync(), isNot(contains('Passage 4.')));
      },
    );

    test(
      'a folded link under a wrapped quote keeps its passage (#1183)',
      () async {
        await write(highlight(4, HighlightColour.green));
        final path = (await companions.of('Books/Dune.pdf')).single;
        final file = File(p.join(root.path, path));
        file.writeAsStringSync(
          file.readAsStringSync().replaceFirst(
            '> Passage 4.\n> — ',
            '> Passage\n> 4. — ',
          ),
        );
        await Indexer(db).fullScan(root.path);

        final mark = (await companions.marksOf('Books/Dune.pdf')).single;
        expect(mark.quote, 'Passage 4.');
        await companions.recolour(mark, HighlightColour.blue);
        expect(
          (await companions.marksOf('Books/Dune.pdf')).single.quote,
          'Passage 4.',
        );
      },
    );

    test(
      "an older tidy's fold keeps a quote's recolour and annotate (#1183)",
      () async {
        await write(highlight(4, HighlightColour.green));
        final path = (await companions.of('Books/Dune.pdf')).single;
        final file = File(p.join(root.path, path));
        file.writeAsStringSync(
          file.readAsStringSync().replaceFirst(
            '> Passage 4.\n> — ',
            '> Passage 4. — ',
          ),
        );
        await Indexer(db).fullScan(root.path);

        final folded = (await companions.marksOf('Books/Dune.pdf')).single;
        await companions.recolour(folded, HighlightColour.blue);
        final blue = (await companions.marksOf('Books/Dune.pdf')).single;
        expect(blue.highlight, HighlightColour.blue);
        expect(blue.quote, 'Passage 4.');

        await companions.annotateHighlight(
          blue,
          label: blue.label!,
          comment: 'Worth a second look.',
        );
        final annotated = (await companions.marksOf('Books/Dune.pdf')).single;
        expect(annotated.highlight, isNull);
        expect(annotated.title, 'p. 4');
        expect(read(path), contains('## p. 4\n\n> Passage 4. — '));
        expect(read(path), contains('\nWorth a second look.\n'));
      },
    );

    test('a folded link in a CRLF note is read too (#1183)', () async {
      await write(highlight(4, HighlightColour.green));
      final path = (await companions.of('Books/Dune.pdf')).single;
      final file = File(p.join(root.path, path));
      file.writeAsStringSync(
        file
            .readAsStringSync()
            .replaceFirst('> Passage 4.\n> — ', '> Passage 4. — ')
            .replaceAll('\n', '\r\n'),
      );
      await Indexer(db).fullScan(root.path);

      final mark = (await companions.marksOf('Books/Dune.pdf')).single;
      expect(mark.quote, 'Passage 4.');
      await companions.removeHighlight(mark);
      final text = file.readAsStringSync();
      expect(text, isNot(contains('Passage 4.')));
      expect(text.replaceAll('\r\n', ''), isNot(contains('\n')));
    });

    test('annotated, it becomes an annotation where it is', () async {
      await write(highlight(4, HighlightColour.green));
      await write(highlight(5, HighlightColour.pink));
      final green = (await companions.marksOf('Books/Dune.pdf')).first;
      expect(green.label, 'p. 4');
      await companions.annotateHighlight(
        green,
        label: green.label!,
        comment: 'Worth a second look.',
      );
      final marks = await companions.marksOf('Books/Dune.pdf');
      expect(
        [for (final m in marks) m.highlight],
        [null, HighlightColour.pink],
      );
      expect(marks.first.title, 'p. 4');
      final text = read(marks.first.note);
      expect(
        text,
        contains(
          '## p. 4\n\n> Passage 4.\n'
          '> — [[Books/Dune.pdf#page=4&chars=0-9|p. 4]]\n'
          '\nWorth a second look.\n\n> Passage 5.',
        ),
      );
    });

    test('its link is rewritten in any case and order (#642)', () async {
      await write(highlight(4, HighlightColour.green));
      final path = (await companions.of('Books/Dune.pdf')).single;
      Future<void> relink(String from, String to) =>
          ops.saveNote(path, read(path).replaceFirst(from, to));
      Future<List<AnnotationMark>> marks() =>
          companions.marksOf('Books/Dune.pdf');

      await relink('highlight=green', 'highlight=Green');
      await companions.recolour((await marks()).single, HighlightColour.blue);
      expect((await marks()).single.highlight, HighlightColour.blue);

      await relink(
        '#page=4&chars=0-9&highlight=blue',
        '#highlight=blue&page=4&chars=0-9',
      );
      await companions.annotateHighlight(
        (await marks()).single,
        label: 'p. 4',
        comment: 'Noted.',
      );
      expect((await marks()).single.highlight, isNull);
      expect(read(path), contains('[[Books/Dune.pdf#page=4&chars=0-9|p. 4]]'));
    });

    test('a note edited since is not changed blindly', () async {
      await write(highlight(4, HighlightColour.green));
      final mark = (await companions.marksOf('Books/Dune.pdf')).single;
      final path = mark.note;
      await ops.saveNote(
        path,
        read(path).replaceFirst('---\n\n', '---\n\nNew line.\n\n'),
      );
      await expectLater(companions.removeHighlight(mark), throwsStateError);
      expect(read(path), contains('Passage 4.'));
    });

    test('a CRLF companion stays CRLF', () async {
      await write(highlight(4, HighlightColour.green));
      await write(highlight(5, HighlightColour.pink));
      final path = (await companions.of('Books/Dune.pdf')).single;
      final file = File(p.join(root.path, path));
      file.writeAsStringSync(file.readAsStringSync().replaceAll('\n', '\r\n'));
      await Indexer(db).fullScan(root.path);
      final green = (await companions.marksOf('Books/Dune.pdf')).first;
      await companions.removeHighlight(green);
      final text = file.readAsStringSync();
      expect(text, isNot(contains('Passage 4.')));
      expect(text.replaceAll('\r\n', ''), isNot(contains('\n')));
      expect(text, contains('> Passage 5.\r\n'));
    });
  });
}

/// The operations of [_ops], with [_edit] made once between a read of a note
/// that is to be written and the write.
final class _EditedMeanwhile implements NoteOperations {
  new(this._ops, this._edit);

  final NoteOps _ops;
  final Future<void> Function() _edit;
  bool _done = false;

  Future<void> _once() async {
    if (_done) return;
    _done = true;
    await _edit();
  }

  @override
  String? get root => _ops.root;

  @override
  Future<String> readNote(String path) async {
    final text = await _ops.readNote(path);
    await _once();
    return text;
  }

  @override
  Future<bool> editNote(
    String path,
    FutureOr<String?> Function(String text) change, {
    int? editSession,
  }) => _ops.editNote(path, (text) async {
    await _once();
    return await change(text);
  }, editSession: editSession);

  @override
  Future<Note> appendToNote(String path, String content) =>
      _ops.appendToNote(path, content);

  @override
  Future<List<DiskNoteStamp>> markdownOnDisk(String folder) =>
      _ops.markdownOnDisk(folder);

  @override
  Future<NoteSaveResult?> saveNote(
    String path,
    String content, {
    int? editSession,
    DiskStamp? expected,
    bool mustExist = false,
  }) => _ops.saveNote(path, content);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
