// A web page made an EPUB in one worker (#1548): the page's HTML conversion
// and its book build both run on the same background isolate, with no text or
// pictures crossing the UI isolate.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/convert/page_epub_job.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/export/epub_note_writer.dart'
    show EpubExportCancelled, EpubExportFailed;
import 'package:niman/src/export/printed_todo_block.dart';
import 'package:niman/src/import/html/html_convert_types.dart';
import 'package:niman/src/import/html/html_page.dart' show HtmlExtent;
import 'package:path/path.dart' as p;

import '../support/no_temp_folder.dart';

const _png = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 1, 2, 3];

void main() {
  late Directory tmp;
  late String page;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('niman_page_epub_');
    final pictures = Directory(p.join(tmp.path, 'pics'))..createSync();
    File(p.join(pictures.path, 'a.png')).writeAsBytesSync(_png);
    page = p.join(tmp.path, 'Page.html');
    File(page).writeAsStringSync(
      '<html><head><title>Page</title><meta name="author" content="Ada"> '
      '</head><body><article><h1>Page</h1><p>Text '
      '<img src="pics/a.png" alt="a"></p></article></body></html>',
    );
  });

  tearDown(() async {
    if (tmp.existsSync()) await tmp.delete(recursive: true);
  });

  HtmlPageRequest request(String source) => (
    source: source,
    name: null,
    parent: '',
    attachments: 'assets',
    linkType: LinkType.wikilink,
    extent: HtmlExtent.article,
    importedOn: null,
    book: null,
    words: defaultBookWords,
  );

  test('the page and its book are built in one worker isolate', () async {
    final probe = ReceivePort();
    final seen = probe.first;
    final progress = <String>[];
    final payload = await withoutTempFolder(
      () => exportPageEpub(
        page: request(page),
        language: 'en',
        kanban: false,
        isCancelled: () => false,
        todoBlocks: null,
        onProgress: (what, part) {
          progress.add(what);
          expect(part, isNotNull);
        },
        probe: probe.sendPort,
      ),
    );
    final writer = await seen.timeout(const Duration(seconds: 5));
    expect(writer, isA<SendPort>());
    expect(writer, isNot(Isolate.current.controlPort));
    probe.close();

    expect(payload, isNotNull);
    expect(payload!.name, 'Page.epub');
    expect(progress, isNotEmpty);
    final archive = ZipDecoder().decodeBytes(payload.bytes);
    expect(archive.findFile('mimetype'), isNotNull);
    expect(archive.findFile('OEBPS/images/img-1.png')!.content, _png);
    final opf = utf8.decode(archive.findFile('OEBPS/content.opf')!.content);
    expect(opf, contains('Ada'));
    final text = [
      for (final file in archive.files)
        if (file.name.startsWith('OEBPS/text/')) utf8.decode(file.content),
    ].join();
    expect(text, contains('Text'));
  });

  test('a stop before it starts answers null', () async {
    final payload = await exportPageEpub(
      page: request(page),
      language: 'en',
      kanban: false,
      isCancelled: () => true,
      todoBlocks: null,
      onProgress: (_, _) {},
    );
    expect(payload, isNull);
  });

  test('a stop while it runs cancels the worker', () async {
    final probe = ReceivePort();
    var cancelled = false;
    final ready = probe.first;
    final future = exportPageEpub(
      page: request(page),
      language: 'en',
      kanban: false,
      isCancelled: () => cancelled,
      todoBlocks: null,
      onProgress: (_, _) {},
      probe: probe.sendPort,
    );
    await ready.timeout(const Duration(seconds: 5));
    cancelled = true;
    await expectLater(future, throwsA(isA<EpubExportCancelled>()));
    probe.close();
  });

  test('the todo fences are resolved back through the caller', () async {
    final withTodo = p.join(tmp.path, 'Todo.html');
    File(withTodo).writeAsStringSync(
      '<html><head><title>Todo</title></head><body> '
      '<pre><code class="language-todo">project: home</code></pre>'
      '<p>Body</p></body></html>',
    );
    var asked = <String>[];
    final payload = await exportPageEpub(
      page: request(withTodo),
      language: 'en',
      kanban: false,
      isCancelled: () => false,
      todoBlocks: (sources, note) async {
        asked = sources;
        return <String, PrintedTodoBlock>{
          for (final source in sources)
            todoBlockKey(source): const PrintedTodoBlock(
              head: 'Tasks · home · 1',
              tasks: [(done: false, text: 'Write it')],
            ),
        };
      },
      onProgress: (_, _) {},
    );
    expect(asked, ['project: home']);
    final archive = ZipDecoder().decodeBytes(payload!.bytes);
    final text = [
      for (final file in archive.files)
        if (file.name.startsWith('OEBPS/text/')) utf8.decode(file.content),
    ].join();
    expect(text, contains('todo-block'));
    expect(text, contains('home · 1'));
    expect(text, contains('Write it'));
  });

  test('a todo the caller cannot read fails instead of hanging', () async {
    final withTodo = p.join(tmp.path, 'Todo.html');
    File(withTodo).writeAsStringSync(
      '<html><head><title>Todo</title></head><body> '
      '<pre><code class="language-todo">project: home</code></pre>'
      '</body></html>',
    );
    await expectLater(
      exportPageEpub(
        page: request(withTodo),
        language: 'en',
        kanban: false,
        isCancelled: () => false,
        todoBlocks: (sources, note) async => throw StateError('no tasks'),
        onProgress: (_, _) {},
      ),
      throwsA(
        isA<EpubExportFailed>().having(
          (error) => error.message,
          'message',
          contains('no tasks'),
        ),
      ),
    );
  });
}
