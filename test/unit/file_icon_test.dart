// The tree's per-file icon: a note looks like a document, an image like
// an image.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/file_icon.dart';

void main() {
  group('fileIconFor', () {
    test('notes are documents, images are images', () {
      expect(fileIconFor('note.md'), Icons.description_outlined);
      expect(fileIconFor('Shopping list.MD'), Icons.description_outlined);
      expect(fileIconFor('photo.png'), Icons.image_outlined);
      expect(fileIconFor('scan.JPG'), Icons.image_outlined);
      expect(fileIconFor('paper.pdf'), Icons.picture_as_pdf_outlined);
    });

    test('a book and a comic are not plain files (#1420)', () {
      expect(fileIconFor('Dune.epub'), Icons.menu_book_outlined);
      for (final name in ['a.cbz', 'a.CBR', 'a.cb7', 'a.cbt']) {
        expect(fileIconFor(name), Icons.auto_stories_outlined, reason: name);
      }
      expect(fileIconFor('a.zip'), Icons.folder_zip_outlined);
    });

    test('anything else is a plain file', () {
      expect(fileIconFor('data.xyz'), Icons.insert_drive_file_outlined);
      expect(fileIconFor('noextension'), Icons.insert_drive_file_outlined);
      expect(fileIconFor('.hidden'), Icons.insert_drive_file_outlined);
    });
  });
}
