// The per-file icon: a note looks like a document, an image like an image,
// and each family of files has a glyph of its own.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/file_family.dart';
import 'package:niman/src/ui/file_icon.dart';

void main() {
  void expectFamily(FileFamily family, List<String> names) {
    for (final name in names) {
      expect(fileFamilyOf(name), family, reason: name);
      expect(fileIconFor(name), family.outline, reason: name);
      expect(currentFileIconFor(name), family.filled, reason: name);
    }
  }

  group('fileIconFor', () {
    test('notes are documents, plain text is not one', () {
      expectFamily(FileFamily.note, ['note.md', 'Shopping list.MD']);
      expectFamily(FileFamily.text, ['a.txt', 'b.TEXT', 'todo list.txt']);
      expect(fileIconFor('note.md'), Icons.description_outlined);
      expect(fileIconFor('a.txt'), Icons.notes_outlined);
    });

    test('the task and event files are told from plain text by name', () {
      expectFamily(FileFamily.todo, ['todo.txt', 'Done.txt', 'a/todo.txt']);
      expectFamily(FileFamily.calendar, ['calendar.txt']);
    });

    test('web pages, books, PDFs and comics (#1420)', () {
      expectFamily(FileFamily.web, ['a.html', 'a.htm', 'a.XHTML']);
      expectFamily(FileFamily.book, ['Dune.epub']);
      expectFamily(FileFamily.whiteboard, ['Ideas.canvas', 'b.CANVAS']);
      expectFamily(FileFamily.pdf, ['paper.pdf']);
      expectFamily(FileFamily.comic, ['a.cbz', 'a.CBR', 'a.cb7', 'a.cbt']);
    });

    test('media and archives', () {
      expectFamily(FileFamily.image, ['photo.png', 'scan.JPG', 'a.tiff']);
      expectFamily(FileFamily.audio, ['a.mp3', 'a.opus', 'a.m4a']);
      expectFamily(FileFamily.video, ['a.mp4', 'a.webm']);
      expectFamily(FileFamily.archive, ['a.zip', 'a.tar', 'a.7z']);
    });

    test('tables, code, documents and slides', () {
      expectFamily(FileFamily.table, ['a.csv', 'a.xlsx', 'a.ods']);
      expectFamily(FileFamily.code, ['a.json', 'a.yaml', 'a.xml', 'a.dart']);
      expectFamily(FileFamily.document, ['a.docx', 'a.odt', 'a.rtf']);
      expectFamily(FileFamily.slides, ['a.pptx', 'a.odp']);
    });

    test('anything else is a plain file', () {
      expectFamily(FileFamily.other, [
        'data.xyz',
        'noextension',
        '.hidden',
        // A path's folders are not the file's extension.
        'v1.2/noextension',
        'folder/.hidden',
      ]);
    });

    test('no two families share a glyph', () {
      final outlines = {for (final f in FileFamily.values) f.outline};
      final filled = {for (final f in FileFamily.values) f.filled};
      expect(outlines, hasLength(FileFamily.values.length));
      expect(filled, hasLength(FileFamily.values.length));
    });
  });
}
