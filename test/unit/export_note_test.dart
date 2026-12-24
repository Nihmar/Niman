// One note as an exported file (#24).
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/export/export_note.dart';
import 'package:niman/src/export/whiteboard_pictures.dart';
import 'package:path/path.dart' as p;

void main() {
  test('a whiteboard in the note is the picture drawn of it (#1615)', () async {
    final root = await Directory.systemTemp.createTemp('niman_export_board_');
    addTearDown(() => root.delete(recursive: true));
    await File(p.join(root.path, 'Trip.canvas')).writeAsString('{}');
    final asked = <String>[];
    final whiteboards = WhiteboardPictures((path) async {
      asked.add(path);
      return Uint8List.fromList([1, 2, 3]);
    });
    addTearDown(whiteboards.dispose);
    Future<String> page(WhiteboardPictures? drawn) async {
      final payload = await exportNote(
        text: '![[Trip.canvas]]\n\n![[Trip.canvas]]\n',
        title: 'T',
        path: 'T.md',
        root: root.path,
        language: 'en',
        format: ExportFileFormat.html,
        whiteboards: drawn,
      );
      return utf8.decode(payload.bytes);
    }

    final drawn = await page(whiteboards);
    expect(drawn, contains('src="data:image/png;base64,AQID"'));
    expect(asked, [p.join(root.path, 'Trip.canvas')]);
    // With nothing to draw it, the note's own words.
    expect(await page(null), contains('![[Trip.canvas]]</span>'));
  });

  test('Markdown is the note as it stands, under its own name', () async {
    final payload = await exportNote(
      text: '# T\n',
      title: 'A title',
      path: 'Notes/T.md',
      root: '/lib',
      language: 'en',
      format: ExportFileFormat.markdown,
    );
    expect(payload.name, 'T.md');
    expect(payload.mimeType, 'text/markdown');
    expect(utf8.decode(payload.bytes), '# T\n');
  });

  test('HTML is a page titled by the note and in the app language', () async {
    final payload = await exportNote(
      text: '# Body\n',
      title: 'Il titolo',
      path: 'Notes/T.md',
      root: '/lib',
      language: 'it',
      format: ExportFileFormat.html,
    );
    expect(payload.name, 'T.html');
    expect(payload.mimeType, 'text/html');
    final page = utf8.decode(payload.bytes);
    expect(page, contains('<html lang="it">'));
    expect(page, contains('<title>Il titolo</title>'));
    expect(page, contains('<h1 id="body">Body</h1>'));
  });

  test('a link to a note this export does not carry is its own text', () async {
    final payload = await exportNote(
      text: 'See [altrove](altrove.md) and [il web](https://example.com).\n',
      title: 'T',
      path: 'Notes/T.md',
      root: '/lib',
      language: 'en',
      format: ExportFileFormat.html,
    );
    final page = utf8.decode(payload.bytes);
    // One note carries one page: `altrove.md` is not in it, and a relative
    // href to a file that is not there is dead (E4). A wikilink becomes
    // highlighted text; a Markdown note link becomes the text it shows.
    expect(page, isNot(contains('href="altrove.md"')));
    expect(page, contains('<span>altrove</span>'));
    // An absolute URL is not a note link: it stays the link it was.
    expect(page, contains('href="https://example.com"'));
  });
}
