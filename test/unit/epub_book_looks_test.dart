// The looks of single books: what is a book's own, and where it is kept.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/epub_book_choice.dart';
import 'package:niman/src/epub/epub_book_looks.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_spacing.dart';
import 'package:path/path.dart' as p;

void main() {
  const all = EpubLook();
  EpubLook lines(EpubLook look, double? value) => look.copyWith(
    spacing: look.spacing.withMeasure(EpubMeasure.lines, value),
  );

  test("only what was changed is the book's own, a standard value too", () {
    var choice = const EpubBookChoice().changed(all, lines(all, 2));
    expect(choice.toJson(), {'epubLineSpacing': 2.0});
    // The others go to 1.8; this one back to what is standard.
    final shared = lines(all, 1.8).copyWith(font: EpubFont.mono);
    expect(choice.over(shared), lines(shared, 2));
    choice = choice.changed(choice.over(shared), lines(shared, null));
    expect(choice.over(shared).spacing[EpubMeasure.lines], 1.5);

    // A column as the notes have it, where the others have one of their own.
    final wide = all.copyWith(
      spacing: all.spacing.withMeasure(EpubMeasure.column, 700),
    );
    choice = const EpubBookChoice().changed(wide, all);
    expect(choice.over(wide).spacing[EpubMeasure.column], isNull);
    expect(EpubBookChoice.fromJson(choice.toJson()), choice);
  });

  test("the theme and what is around the text are no book's own", () {
    final choice = const EpubBookChoice().changed(
      all,
      all.copyWith(theme: 'sepia', showClock: true),
    );
    expect(choice.isEmpty, isTrue);
    expect(
      EpubBookChoice.fromJson(const {'epubTheme': 'sepia', 'x': 1}).isEmpty,
      isTrue,
    );
  });

  test("a book's look follows it, and goes with it", () async {
    final dir = Directory.systemTemp.createTempSync('niman_book_looks_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final looks = EpubBookLooks(() async => dir.path);
    final root = p.join(dir.path, 'library');
    String key(String path) => EpubBookLooks.keyOf(root, path);
    final choice = const EpubBookChoice().changed(all, lines(all, 2));
    await looks.write(key('Novels/one.epub'), choice);
    await looks.write('id:other', choice);

    await looks.moved(root, 'Novels', 'Read/Novels');
    expect((await looks.read(key('Novels/one.epub'))).isEmpty, isTrue);
    expect(await looks.read(key('Read/Novels/one.epub')), choice);

    await looks.removed(root, ['Read']);
    expect((await looks.read(key('Read/Novels/one.epub'))).isEmpty, isTrue);
    expect(await looks.read('id:other'), choice);
    await looks.write('id:other', const EpubBookChoice());
    expect((await looks.read('id:other')).isEmpty, isTrue);
  });
}
