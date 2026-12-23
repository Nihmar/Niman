// Changing the contents list of a library's book: written into the book, put
// in its place and indexed, or left alone with the reason (#1539).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/contents/contents_entry.dart';
import 'package:niman/src/epub/contents/contents_find.dart';
import 'package:niman/src/epub/contents/contents_tree.dart';
import 'package:niman/src/epub/contents/epub_contents_list.dart';
import 'package:niman/src/epub/contents/epub_contents_save.dart';
import 'package:niman/src/epub/draft/epub_draft.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_contents_book.dart';
import '../fakes/epub_library.dart';
import '../fakes/zip_inspect.dart';

const String _nav =
    '<ol><li><a href="one.xhtml">One</a></li> '
    '<li><a href="two.xhtml">Two</a></li></ol>';

void main() {
  late EpubTestLibrary lib;
  setUp(() async => lib = await EpubTestLibrary.make());
  tearDown(() => lib.dispose());

  Future<void> book({Object? nav}) async {
    writeBook(lib.bookPath, contentsBook(nav: nav ?? navFile(_nav)));
    await lib.indexer.fullScan(lib.root.path);
  }

  Future<EpubContentsLoad> load() => loadEpubContents(
    root: lib.root.path,
    relativePath: epubTestRel,
    drafts: lib.drafts,
  );

  Future<EpubRewriteResult> save(
    EpubContentsList was,
    List<ContentsEntry> now,
  ) => saveEpubContents(
    root: lib.root.path,
    relativePath: epubTestRel,
    was: was,
    now: now,
    ops: lib.ops,
    drafts: lib.drafts,
  );

  test('the list and an anchor, and no other file of the book', () async {
    await book();
    final document = readEpub(lib.bookPath, p.join(lib.device.path, 'x'));
    final before = ZipInspection.read(lib.bookPath);
    final was = (await load()).contents!;
    final headings = await contentsHeadings(lib.bookPath);
    final road = headings.first.headings.singleWhere(
      (spot) => spot.title == 'The road',
    );
    expect(road.place, isNotNull);
    expect(
      await save(was, inserted(was.entries, 1, road.entry(9, level: 1))),
      isA<EpubRewritten>().having((r) => r.trashed, 'trashed', isTrue),
    );
    final after = ZipInspection.read(lib.bookPath);
    expect(after.contents.keys, before.contents.keys);
    for (final name in before.contents.keys) {
      if (name.endsWith('.opf') ||
          name.endsWith('nav.xhtml') ||
          name.endsWith('one.xhtml')) {
        continue;
      }
      expect(after.records[name], before.records[name], reason: name);
    }
    expect(
      utf8.decode(after.contents['OEBPS/one.xhtml']!),
      contains('<h2 id="toc-1">The road</h2>'),
    );
    final read = readEpub(lib.bookPath, p.join(lib.device.path, 'y'));
    expect(read.markdown, document.markdown);
    expect(read.contents.map((entry) => entry.title), [
      'One',
      'The road',
      'Two',
    ]);
  });

  test('where the reader is and the highlights stay', () async {
    await book();
    const place = EpubLocation(chapter: 'OEBPS/two.xhtml', line: 2);
    await lib.positions.write(epubTestRel, place);
    final note = File(p.join(lib.root.path, 'Dune - Annotation.md'))
      ..writeAsStringSync('[Dune](Books/Dune.epub#${place.toFragment()})\n');
    final text = note.readAsStringSync();
    final was = (await load()).contents!;
    expect(await save(was, removed(was.entries, 1)), isA<EpubRewritten>());
    expect(await lib.positions.read(epubTestRel), place);
    expect(note.readAsStringSync(), text);
  });

  test('nothing changed, nothing is written', () async {
    await book();
    final bytes = File(lib.bookPath).readAsBytesSync();
    final was = (await load()).contents!;
    expect(await save(was, was.entries), isA<EpubRewritten>());
    expect(File(lib.bookPath).readAsBytesSync(), bytes);
    expect(Directory(p.join(lib.root.path, '.trash')).existsSync(), isFalse);
  });

  test('a list that changed on disk is not written over', () async {
    await book();
    final was = (await load()).contents!;
    await book(nav: navFile(_nav.replaceFirst('>Two<', '>Second<')));
    final bytes = File(lib.bookPath).readAsBytesSync();
    expect(
      await save(was, renamed(was.entries, 0, 'Uno')),
      isA<EpubNotRewritten>().having(
        (r) => r.problem,
        'problem',
        EpubRewriteProblem.changedOnDisk,
      ),
    );
    expect(File(lib.bookPath).readAsBytesSync(), bytes);
  });

  test('a list that is not XML, and a book with a draft, are told', () async {
    await book(nav: '<html><nav><ol><li></ol>');
    expect((await load()).failed?.problem, EpubRewriteProblem.contentsDamaged);
    await book();
    await lib.drafts.write(
      EpubDraft(
        root: lib.root.path,
        path: epubTestRel,
        size: 1,
        modifiedMs: 1,
        chapters: const {
          'OEBPS/one.xhtml': DraftChapter(original: 'a\n', edited: 'b\n'),
        },
        savedAt: DateTime.now(),
      ),
    );
    expect((await load()).failed?.problem, EpubRewriteProblem.unsavedChanges);
  });
}
