// Opening a very long book: a zip of a thousand chapters and ten megabytes of
// XHTML, read for the first time and opened again from the cache.
//
// The first time is the conversion of the chapters: it went through a regular
// expression for each space of the book, a chapter at a time. Measured on this
// host 2026-12-27, compiled ahead of time, for a book of 25 MB: 5.4 s before.
// The JIT of `flutter test` is slower than that and warms up as it goes, so
// the bars are of this file's own readings.
//
// Every run holds the first opening to a backstop the hardware cannot fail;
// NIMAN_PERF=1 to the bar itself.
//
// Printing the measure is the point of a perf test.
// ignore_for_file: avoid_print
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';

void main() {
  final measured = Platform.environment['NIMAN_PERF'] == '1';
  const bar = 2000;
  const chapters = 1000;

  test('a book of $chapters chapters opens within its bar', () async {
    final dir = Directory.systemTemp.createTempSync('niman_epub_open_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final paragraph =
        '<p class="c1">${'The keeper, <em>climbed</em> the stairs; ' * 9}</p>\n';
    final file = writeTestEpub(
      p.join(dir.path, 'long.epub'),
      chapters: [
        for (var c = 0; c < chapters; c++)
          (path: 'c$c.xhtml', body: '<h2>Chapter $c</h2>${paragraph * 26}'),
      ],
    );
    final cache = p.join(dir.path, 'cache');
    final clock = Stopwatch()..start();
    final first = await openEpub(file.path, cache);
    final firstMs = clock.elapsedMilliseconds;
    clock.reset();
    final again = await openEpub(file.path, cache);
    final againMs = clock.elapsedMilliseconds;
    final held = measured ? bar : bar * 10;
    print(
      'a book of ${first.document.markdown.length} characters: first opened in '
      '$firstMs ms (held to $held ms), again in $againMs ms',
    );
    expect(first.document.chapters, hasLength(chapters));
    expect(again.document.markdown, first.document.markdown);
    expect(firstMs, lessThan(held));
  });
}
