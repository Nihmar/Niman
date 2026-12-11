// Reading the text of an area (#1479): the pixels of an area cut out, the
// lines of a page joined into text, and the reader that asks the engine for
// it and says when there is none to ask.
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ocr/ocr_area.dart';
import 'package:niman/src/ocr/ocr_engine_locator.dart';
import 'package:niman/src/ocr/ocr_installation.dart';
import 'package:niman/src/ocr/ocr_language.dart';
import 'package:niman/src/ocr/ocr_line.dart';
import 'package:niman/src/ocr/ocr_page_source.dart';
import 'package:path/path.dart' as p;

OcrLine _line(String text, {bool paragraph = false}) => OcrLine(
  text,
  left: 0,
  top: 0,
  right: 1,
  bottom: 1,
  paragraphStart: paragraph,
);

/// A 4 by 3 picture whose pixel at (x, y) is `y * 4 + x` in its first byte.
OcrPixels _picture() {
  final bytes = Uint8List(4 * 3 * 4);
  for (var i = 0; i < 12; i++) {
    bytes[i * 4] = i;
  }
  return (
    data: TransferableTypedData.fromList([bytes]),
    width: 4,
    height: 3,
    bgra: false,
    ppi: 300,
  );
}

void main() {
  group('the text of lines', () {
    test('joins a paragraph by spaces and paragraphs by a blank line', () {
      expect(
        ocrLinesText([
          _line('The first', paragraph: true),
          _line('paragraph.'),
          _line('The second.', paragraph: true),
        ]),
        'The first paragraph.\n\nThe second.',
      );
    });

    test('joins a word broken at the line end', () {
      expect(
        ocrLinesText([
          _line('A hyphen-', paragraph: true),
          _line('ated word, and a dash -'),
          _line('kept.'),
        ]),
        'A hyphenated word, and a dash - kept.',
      );
    });

    test('leaves out empty lines, and says nothing for none', () {
      expect(
        ocrLinesText([_line('  '), _line('Words', paragraph: true)]),
        'Words',
      );
      expect(ocrLinesText(const []), isEmpty);
    });
  });

  group('cutting an area out', () {
    test('keeps the rows and columns the fractions name', () {
      final cut = cropPixelsHere(
        _picture(),
        const Rect.fromLTRB(0.25, 0.34, 0.75, 1),
      );
      expect((cut.width, cut.height), (2, 2));
      final bytes = cut.data.materialize().asUint8List();
      // Rows 1 and 2, columns 1 and 2: pixels 5, 6, 9, 10.
      expect([for (var i = 0; i < 4; i++) bytes[i * 4]], [5, 6, 9, 10]);
    });

    test('is the same on an isolate, and refuses an empty area', () async {
      final cut = await cropOcrPixels(
        _picture(),
        const Rect.fromLTRB(0, 0, 0.5, 0.34),
      );
      expect((cut.width, cut.height), (2, 2));
      expect(
        () =>
            cropPixelsHere(_picture(), const Rect.fromLTRB(0.5, 0.5, 0.5, 0.5)),
        throwsRangeError,
      );
    });
  });

  group('the reader', () {
    late Directory dir;
    late OcrInstallation installation;
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('niman_ocr_area_');
      installation = OcrInstallation(
        directory: () async => dir.path,
        build: null,
        findInstalled: () async => (
          name: 'libtesseract.so.5',
          source: OcrEngineSource.system,
          version: '5.5.3',
        ),
        probe: (_) async => '5.5.3',
      );
      await installation.load();
    });
    tearDown(() async {
      installation.dispose();
      await dir.delete(recursive: true);
    });

    void installLanguages() {
      final reader = OcrAreaReader(installation: installation);
      for (final language in reader.languages) {
        final file = language.file(OcrQuality.fast)!;
        File(p.join(dir.path, file.fileName))
          ..parent.createSync(recursive: true)
          ..writeAsBytesSync([1]);
      }
    }

    test(
      'reads the area with the languages chosen, and closes its worker',
      () async {
        installLanguages();
        final started = <String>[];
        final seen = <(int, int)>[];
        var closed = false;
        final reader = OcrAreaReader(
          installation: installation,
          start:
              ({required engine, required datapath, required languages}) async {
                started.add(languages);
                return (
                  recognize: (OcrPixels page) async {
                    seen.add((page.width, page.height));
                    return [_line('Hello', paragraph: true), _line('world')];
                  },
                  close: () => closed = true,
                );
              },
        );
        final text = await reader.read(
          _picture(),
          area: const Rect.fromLTRB(0, 0, 0.5, 1),
        );
        expect(text, 'Hello world');
        expect(seen, [(2, 3)]);
        expect(started.single, reader.languages.map((l) => l.code).join('+'));
        expect(closed, isTrue);
      },
    );

    test(
      'says what is missing, as what a download would fetch (#1479)',
      () async {
        final reader = OcrAreaReader(installation: installation);
        try {
          await reader.read(_picture());
          fail('the languages are not there');
        } on OcrNotReady catch (lack) {
          final names = [for (final item in lack.missing) item.id];
          expect(names, [
            for (final language in reader.languages)
              language.file(OcrQuality.fast)!.id,
          ]);
          expect(lack.missing.every((item) => item.bytes > 0), isTrue);
        }
      },
    );

    test(
      'a download of nothing is done, and of what does not come fails',
      () async {
        installLanguages();
        await installation.rescan();
        final reader = OcrAreaReader(installation: installation);
        await reader.download(const []);
        // A language file taken away is still missing: the reader says so.
        final file = File(
          p.join(
            dir.path,
            reader.languages.first.file(OcrQuality.fast)!.fileName,
          ),
        )..deleteSync();
        expect(file.existsSync(), isFalse);
        await installation.rescan();
        await expectLater(reader.download(const []), throwsStateError);
      },
    );

    test('says what is missing, and starts nothing', () async {
      var started = false;
      final reader = OcrAreaReader(
        installation: installation,
        start:
            ({required engine, required datapath, required languages}) async {
              started = true;
              throw StateError('no');
            },
      );
      await expectLater(
        reader.read(_picture()),
        throwsA(
          isA<OcrNotReady>().having(
            (lack) => lack.missing,
            'missing',
            isNotEmpty,
          ),
        ),
      );
      expect(started, isFalse);
    });
  });
}
