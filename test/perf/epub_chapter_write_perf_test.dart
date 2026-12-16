// An edited chapter written back (#1534): a chapter of a megabyte, a few
// edits, and the time it takes to read the chapter and to write it back —
// the write-back converts the whole chapter again, to check it.
//
// Every run holds it to ten times the bar, a backstop the hardware cannot
// fail; NIMAN_PERF=1 to the bar itself.
//
// Printing the measure is the point of a perf test.
// ignore_for_file: avoid_print
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/edit/chapter_write.dart';

import '../fakes/epub_chapter_page.dart';

void main() {
  final measured = Platform.environment['NIMAN_PERF'] == '1';
  const readBar = 2500;
  const writeBar = 2500;

  test('a chapter of 1 MB is read and written back within its bars', () {
    final body = StringBuffer();
    for (var i = 0; i < 5000; i++) {
      body.write(
        '<p class="indent">Paragrafo $i del capitolo, con <i class="c3">enfasi</i> '
        'e un po&#8217; di testo <b>qualsiasi</b> che segue, abbastanza lungo '
        'da riempire una riga e<a id="p$i"/> oltre.</p>\n',
      );
    }
    final xhtml = page(body.toString());
    expect(xhtml.length, greaterThan(900000));
    final clock = Stopwatch()..start();
    final source = chapterOf(xhtml);
    final read = clock.elapsedMilliseconds;
    expect(source.lock, isNull);
    final edited = source.markdown
        .replaceFirst('Paragrafo 2500', 'Paragrafo **2500**')
        .replaceFirst('Paragrafo 100 ', 'Un altro 100 ')
        .replaceFirst('Paragrafo 4000 del', 'Nuovo.\n\nParagrafo 4000 del');
    clock
      ..reset()
      ..start();
    final result = writeBackChapter(source, edited);
    final write = clock.elapsedMilliseconds;
    print(
      '${(xhtml.length / 1024).round()} KB: read in $read ms, '
      'written back in $write ms (${result.changes.length} changes)',
    );
    expect(result.changes, hasLength(3));
    expect(read, lessThan(measured ? readBar : readBar * 10));
    expect(write, lessThan(measured ? writeBar : writeBar * 10));
  });

  test('a megabyte with hundreds of blocks added and taken out', () {
    final body = StringBuffer();
    for (var i = 0; i < 5000; i++) {
      body.write(
        '<p class="indent" id="a$i">Paragrafo $i del capitolo, con '
        '<i class="c3">enfasi</i> e un po&#8217; di testo <b>qualsiasi</b> che '
        'segue, abbastanza lungo da riempire una riga oltre.</p>\n',
      );
    }
    final source = chapterOf(page(body.toString()));
    final blocks = source.markdown.split('\n\n');
    final edited = <String>[];
    for (final (i, block) in blocks.indexed) {
      if (i % 10 == 3) continue;
      edited.add(i % 10 == 7 ? '$block\n\nNuovo blocco dopo il $i.' : block);
    }
    final clock = Stopwatch()..start();
    final result = writeBackChapter(source, edited.join('\n\n'));
    final write = clock.elapsedMilliseconds;
    print('${result.changes.length} blocks added and taken out: $write ms');
    expect(result.changes, hasLength(1000));
    expect(write, lessThan(measured ? 4000 : 40000));
  });
}
