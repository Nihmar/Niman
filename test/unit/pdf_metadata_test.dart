// What a PDF's title and author are worth to the Shelf (#1522): producers
// leave behind what is worse than the file's name.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/shelf/pdf_metadata.dart';

void main() {
  group('a title', () {
    const kept = {
      'The Hobbit': 'The Hobbit',
      '  Il  barone\trampante \n': 'Il barone rampante',
      'Citt\u00e0 invisibili': 'Citt\u00e0 invisibili',
      'Word of the Day': 'Word of the Day',
      'Learning Python, 3rd ed.': 'Learning Python, 3rd ed.',
      'Documents and Settings': 'Documents and Settings',
      'Untitled Masterpiece': 'Untitled Masterpiece',
      'Chapter 1.5': 'Chapter 1.5',
      'The C.I.A.': 'The C.I.A.',
      'Word - a dictionary': 'Word - a dictionary',
    };
    for (final MapEntry(key: raw, value: title) in kept.entries) {
      test('"${raw.trim()}" is kept as "$title"', () {
        expect(cleanPdfTitle(raw), title);
      });
    }

    const dropped = [
      null,
      '',
      '   ',
      'Microsoft Word - Report',
      'Microsoft Word - report.docx',
      'microsoft excel - budget',
      'Microsoft PowerPoint - Slides',
      'report.doc',
      'report.DOCX',
      'Chapter 3.indd',
      'thesis.tex',
      'main.dvi',
      'layout.qxd',
      'scan.pdf',
      'notes.rtf',
      'draft.odt',
      'Untitled',
      'untitled',
      '(untitled)',
      'Untitled-1',
      'Untitled Document',
      'Untitled document 3',
      'Document1',
      'Document 12',
      'Presentation1',
      'Senza titolo',
      'Unbenannt',
      'Sans titre 2',
      r'C:\Users\me\Desktop\report',
      '/home/me/report',
    ];
    for (final raw in dropped) {
      test('${raw == null ? 'null' : '"$raw"'} is no title', () {
        expect(cleanPdfTitle(raw), isNull);
      });
    }
  });

  group('the authors', () {
    List<String> names(String? raw) => [
      for (final author in cleanPdfAuthors(raw)) author.name,
    ];

    test('are the one named', () {
      expect(names(' Italo   Calvino '), ['Italo Calvino']);
    });

    test('are several when the names are divided by semicolons', () {
      expect(names('Calvino, Italo; Eco, Umberto;'), [
        'Calvino, Italo',
        'Eco, Umberto',
      ]);
    });

    test('are none for an empty field or the name of an account', () {
      expect(names(null), isEmpty);
      expect(names(''), isEmpty);
      expect(names('Administrator'), isEmpty);
      expect(names('admin'), isEmpty);
      expect(names('Unknown'), isEmpty);
      expect(names('Untitled'), isEmpty);
    });

    test('are each named once', () {
      expect(names('A B; A B'), ['A B']);
    });
  });
}
