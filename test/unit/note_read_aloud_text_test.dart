// What a voice reads of a note (#1476): its language, its paragraphs, and the
// parts a long note is read in.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/frontmatter/note_language.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/reading/note_read_aloud_text.dart';

void main() {
  group('the language of a note', () {
    test('is its lang property', () {
      expect(noteLanguage('---\nlang: it\n---\nCiao'), 'it');
      expect(noteLanguage('---\ntitle: A\nLang: pt-BR\n---\nOi'), 'pt-BR');
      expect(noteLanguage('---\nlang: "fr"\n---\n'), 'fr');
    });

    test('reads an underscore as the dash a voice is asked for', () {
      expect(noteLanguage('---\nlang: en_GB\n---\n'), 'en-GB');
    });

    test('is none without the property, or with what is no tag', () {
      expect(noteLanguage('no frontmatter'), isNull);
      expect(noteLanguage('---\ntitle: A\n---\ntext'), isNull);
      expect(noteLanguage('---\nlang:\n---\ntext'), isNull);
      expect(noteLanguage('---\nlang: Italian language\n---\n'), isNull);
      expect(noteLanguage('---\nlang: [it, en]\n---\n'), 'it');
      // Not at the top of the note, it is a rule and some text.
      expect(noteLanguage('text\n---\nlang: it\n---\n'), isNull);
    });
  });

  group('the paragraphs of a note', () {
    const note = '''
---
lang: it
---
# Titolo

Primo paragrafo. Seconda frase.

```dart
void main() {}
```

- uno
- due

Ultimo.
''';

    test('are the prose blocks, each at the line it starts on', () async {
      final text = await NoteReadAloudText.of(SourceBuffer.fromText(note));
      final paragraphs = text.paragraphs(0, text.lineCount);
      expect([for (final p in paragraphs) p.line], [3, 5, 11, 12, 14]);
      expect(paragraphs[1].sentences.map((s) => s.text), [
        'Primo paragrafo.',
        'Seconda frase.',
      ]);
      // The frontmatter and the code are not read.
      expect(
        paragraphs.expand((p) => p.sentences).map((s) => s.text),
        isNot(contains('lang: it')),
      );
      expect(text.partLines, [0]);
    });

    test('are the ones between two lines, a block read once', () async {
      final text = await NoteReadAloudText.of(SourceBuffer.fromText(note));
      final head = text.paragraphs(0, 6);
      final tail = text.paragraphs(6, text.lineCount);
      expect([for (final p in head) p.line], [3, 5]);
      expect([for (final p in tail) p.line], [11, 12, 14]);
    });

    test(
      'of a long note are read a part at a time, whole and in order',
      () async {
        final lines = [for (var i = 0; i < 1500; i++) 'Paragraph $i.\n'];
        final buffer = SourceBuffer.fromText(lines.join('\n'));
        final text = await NoteReadAloudText.of(buffer);
        expect(text.partLines.length, greaterThan(1));
        expect(text.partLines.first, 0);
        final read = <int>[];
        for (var i = 0; i < text.partLines.length; i++) {
          final end = i + 1 < text.partLines.length
              ? text.partLines[i + 1]
              : text.lineCount;
          final part = text.paragraphs(text.partLines[i], end);
          expect(part, isNotEmpty);
          expect(part.first.line, text.partLines[i]);
          read.addAll(part.map((p) => p.line));
        }
        expect(read, [for (var i = 0; i < 1500; i++) i * 2]);
      },
    );

    test('of a note that is only a rule and text, are the text', () async {
      final text = await NoteReadAloudText.of(
        SourceBuffer.fromText('---\nnot frontmatter'),
      );
      expect(text.paragraphs(0, text.lineCount), isNotEmpty);
    });
  });
}
