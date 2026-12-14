// The draft of a book being edited (#1535): kept on this device, one file a
// book, written whole or not at all; a file that does not read is set aside,
// never deleted; it follows the book when the book moves, and goes with it.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/draft/epub_draft.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:path/path.dart' as p;

EpubDraft _draft({
  String root = 'lib',
  String path = 'books/a.epub',
  Map<String, DraftChapter>? chapters,
}) => EpubDraft(
  root: root,
  path: path,
  size: 100,
  modifiedMs: 5000,
  savedAt: DateTime.utc(2026, 12, 14),
  chapters:
      chapters ??
      {
        'OEBPS/one.xhtml': const DraftChapter(
          original: 'one\n',
          edited: 'one two\n',
        ),
      },
);

void main() {
  late Directory dir;
  late EpubDrafts drafts;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_drafts_');
    drafts = EpubDrafts(() async => dir.path);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  String folder() => p.join(dir.path, EpubDrafts.folderName);

  test('a draft is read as it was written', () async {
    await drafts.write(_draft());
    final read = await drafts.read('lib', 'books/a.epub');
    expect(read, isNotNull);
    expect(read!.size, 100);
    expect(read.modifiedMs, 5000);
    expect(read.chapters['OEBPS/one.xhtml']?.edited, 'one two\n');
    expect(await drafts.read('lib', 'books/b.epub'), isNull);
    expect(await drafts.read('other', 'books/a.epub'), isNull);
  });

  test('it lives in the device folder, one file a book', () async {
    await drafts.write(_draft());
    await drafts.write(_draft(path: 'b.epub'));
    final files = Directory(folder()).listSync();
    expect(files, hasLength(2));
  });

  test('a chapter edited back to what it was leaves the draft', () async {
    await drafts.write(
      _draft(
        chapters: {
          'a': const DraftChapter(original: 'x', edited: 'y'),
          'b': const DraftChapter(original: 'x', edited: 'y'),
        },
      ),
    );
    final read = (await drafts.read('lib', 'books/a.epub'))!;
    await drafts.write(
      read.withChapters({
        ...read.chapters,
        'b': const DraftChapter(original: 'x', edited: 'x'),
      }),
    );
    final again = (await drafts.read('lib', 'books/a.epub'))!;
    expect(again.chapters.keys, ['a']);
  });

  test('a draft with nothing left in it takes its file away', () async {
    await drafts.write(_draft());
    final read = (await drafts.read('lib', 'books/a.epub'))!;
    await drafts.write(read.withChapters(const {}));
    expect(await drafts.read('lib', 'books/a.epub'), isNull);
    expect(Directory(folder()).listSync(), isEmpty);
  });

  test('a torn file reads as no draft and is kept aside', () async {
    await drafts.write(_draft());
    final file = File(
      p.join(folder(), EpubDrafts.fileNameOf('lib', 'books/a.epub')),
    );
    // A file is torn when it ends in the middle of its header.
    // ignore: cascade_invocations
    file.writeAsStringSync('{"version":1,"root":"lib"');
    expect(await drafts.read('lib', 'books/a.epub'), isNull);
    final names = Directory(folder()).listSync().map((e) => p.basename(e.path));
    expect(
      names.where((n) => n.contains(EpubDrafts.asideMarker)),
      hasLength(1),
    );
    expect(file.existsSync(), isFalse);
  });

  test('a file of another version is kept aside too', () async {
    await drafts.write(_draft());
    final file = File(
      p.join(folder(), EpubDrafts.fileNameOf('lib', 'books/a.epub')),
    );
    final text = file.readAsStringSync().replaceFirst(
      '"version":1',
      '"version":99',
    );
    file.writeAsStringSync(text);
    expect(await drafts.read('lib', 'books/a.epub'), isNull);
    expect(
      Directory(folder())
          .listSync()
          .any((e) => e.path.contains(EpubDrafts.asideMarker)),
      isTrue,
    );
  });

  test('a book moved or renamed takes its draft along', () async {
    await drafts.write(_draft());
    await drafts.moved('lib', 'books/a.epub', 'shelf/b.epub');
    expect(await drafts.read('lib', 'books/a.epub'), isNull);
    final moved = await drafts.read('lib', 'shelf/b.epub');
    expect(moved?.path, 'shelf/b.epub');
    expect(moved?.chapters, isNotEmpty);
  });

  test('a folder moved takes the drafts of the books under it', () async {
    await drafts.write(_draft());
    await drafts.write(_draft(path: 'books/deep/b.epub'));
    await drafts.write(_draft(path: 'other/c.epub'));
    await drafts.moved('lib', 'books', 'shelf');
    expect(await drafts.read('lib', 'shelf/a.epub'), isNotNull);
    expect(await drafts.read('lib', 'shelf/deep/b.epub'), isNotNull);
    expect(await drafts.read('lib', 'other/c.epub'), isNotNull);
    expect(await drafts.read('lib', 'books/a.epub'), isNull);
  });

  test('a book deleted takes its draft with it, and only its own', () async {
    await drafts.write(_draft());
    await drafts.write(_draft(path: 'books/b.epub'));
    await drafts.write(_draft(root: 'else'));
    await drafts.removed('lib', ['books/a.epub']);
    expect(await drafts.read('lib', 'books/a.epub'), isNull);
    expect(await drafts.read('lib', 'books/b.epub'), isNotNull);
    expect(await drafts.read('else', 'books/a.epub'), isNotNull);
    await drafts.removed('lib', ['books']);
    expect(await drafts.read('lib', 'books/b.epub'), isNull);
  });

  test('the draft is never in the library', () async {
    final library = Directory(p.join(dir.path, 'library'))..createSync();
    await drafts.write(_draft(root: library.path));
    expect(library.listSync(recursive: true), isEmpty);
  });
}
