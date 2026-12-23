// A tile of the Shelf's grid (#1523): the format's badge, the title, the
// author, the stars and the bar, always in the same height; one button.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/grid/shelf_item.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/shelf/grid/shelf_book_tile.dart';
import 'package:niman/src/ui/shelf/grid/shelf_origin_line.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_shelf_grid_source.dart';

Widget _app(
  ShelfItem item, {
  double width = 140,
  double textScale = 1,
  ValueChanged<ShelfBook>? onOpen,
  Brightness brightness = Brightness.light,
  ShelfOriginLabel? origin,
}) => MaterialApp(
  theme: ThemeData(
    brightness: brightness,
    platform: TargetPlatform.windows,
    visualDensity: VisualDensity.compact,
  ),
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: ShelfBookTile(
              item: item,
              onOpen: onOpen ?? (_) {},
              origin: origin,
            ),
          ),
        ),
      ),
    ),
  ),
);

Size _size(WidgetTester tester) => tester.getSize(find.byType(ShelfBookTile));

void main() {
  testWidgets('shows the format badge, the title and the first author', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(fakeShelfItem(1, authors: const ['Ada', 'Bob'])),
    );
    expect(find.text('EPUB'), findsOneWidget);
    expect(find.text('Book 001'), findsWidgets);
    expect(find.text('Ada'), findsWidgets);
    expect(find.text('Bob'), findsNothing);
  });

  testWidgets("the badge is the file's own extension, upper-cased", (
    tester,
  ) async {
    await tester.pumpWidget(_app(fakeShelfItem(1, kind: BookKind.pdf)));
    expect(find.text('PDF'), findsOneWidget);
    await tester.pumpWidget(_app(fakeShelfItem(1, kind: BookKind.comic)));
    expect(find.text('CBZ'), findsOneWidget);
    await tester.pumpWidget(
      _app(fakeShelfItem(1, kind: BookKind.comic, ext: 'cbr')),
    );
    expect(find.text('CBR'), findsOneWidget);
  });

  testWidgets('the cover fills the width at its aspect', (tester) async {
    await tester.pumpWidget(_app(fakeShelfItem(1)));
    final cover = tester.getSize(find.byKey(const Key('book-cover')));
    expect(cover.width, closeTo(140, 0.5));
    expect(cover.height, closeTo(140 / 0.7, 0.5));
  });

  group('the same height', () {
    final variants = {
      'bare': fakeShelfItem(1),
      'stars': fakeShelfItem(1, rating: 4),
      'bar': fakeShelfItem(1, progress: 0.5),
      'both': fakeShelfItem(1, rating: 5, progress: 0.2),
      'read': fakeShelfItem(1, state: ShelfReadState.read),
      'no author': fakeShelfItem(1, authors: const []),
      'long title': fakeShelfItem(1, title: 'A title ' * 20),
      'chapters': fakeShelfItem(1, chapters: 1234),
      'chapter': fakeShelfItem(1, progress: 0.4, chapter: (at: 107, of: 123)),
      'from a catalog': fakeShelfItem(1, catalogId: 'home'),
      'from a catalog, stars and bar': fakeShelfItem(
        1,
        catalogId: 'home',
        rating: 3,
        progress: 0.4,
      ),
    };
    for (final scale in [1.0, 2.0]) {
      for (final width in [100.0, 140.0]) {
        testWidgets('at $width wide and text x$scale', (tester) async {
          final sizes = <String, Size>{};
          final covers = <String, Offset>{};
          for (final MapEntry(:key, :value) in variants.entries) {
            await tester.pumpWidget(
              _app(
                value,
                width: width,
                textScale: scale,
                origin: (id) => 'from a very long name of a catalog',
              ),
            );
            expect(tester.takeException(), isNull, reason: key);
            sizes[key] = _size(tester);
            covers[key] = tester.getTopLeft(
              find.byKey(const Key('book-cover')),
            );
          }
          expect(sizes.values.toSet(), hasLength(1), reason: '$sizes');
          expect(covers.values.toSet(), hasLength(1));
          final expected = ShelfBookTile.extentFor(
            tester.element(find.byType(ShelfBookTile)),
            width,
          );
          expect(sizes.values.first.height, expected);
        });
      }
    }
  });

  group('the line of origin', () {
    String? label(String id) => id == 'home' ? 'from Home' : 'from a catalog';

    testWidgets('names the catalog, in the primary colour', (tester) async {
      await tester.pumpWidget(
        _app(fakeShelfItem(1, catalogId: 'home'), origin: label),
      );
      final line = find.byKey(const Key('shelf-origin-line'));
      expect(find.text('from Home'), findsOneWidget);
      expect(
        tester.widget<Text>(line).style?.color,
        Theme.of(tester.element(line)).colorScheme.primary,
      );
      // Under the cover and inside the tile.
      expect(
        tester.getTopLeft(line).dy,
        greaterThan(
          tester.getBottomLeft(find.byKey(const Key('book-cover'))).dy,
        ),
      );
      expect(
        tester.getBottomLeft(line).dy,
        lessThanOrEqualTo(tester.getBottomLeft(find.byType(ShelfBookTile)).dy),
      );
    });

    testWidgets('is said of a book whose catalog is gone, too', (tester) async {
      await tester.pumpWidget(
        _app(fakeShelfItem(1, catalogId: 'gone'), origin: label),
      );
      expect(find.text('from a catalog'), findsOneWidget);
    });

    testWidgets('is not there for a book put in the folder, or unasked', (
      tester,
    ) async {
      await tester.pumpWidget(_app(fakeShelfItem(1), origin: label));
      expect(find.byKey(const Key('shelf-origin-line')), findsNothing);
      await tester.pumpWidget(_app(fakeShelfItem(1, catalogId: 'home')));
      expect(find.byKey(const Key('shelf-origin-line')), findsNothing);
      // Until the catalogs are read there is nothing to say.
      await tester.pumpWidget(
        _app(fakeShelfItem(1, catalogId: 'home'), origin: (_) => null),
      );
      expect(find.byKey(const Key('shelf-origin-line')), findsNothing);
    });

    testWidgets('is read out with the book', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(fakeShelfItem(1, catalogId: 'home'), origin: label),
      );
      expect(
        find.bySemanticsLabel(RegExp('Book 001, Author 1, from Home')),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  testWidgets('stars: the ones it has are filled, the others outlined', (
    tester,
  ) async {
    await tester.pumpWidget(_app(fakeShelfItem(1, rating: 3)));
    expect(find.byIcon(Icons.star), findsNWidgets(3));
    expect(find.byIcon(Icons.star_border), findsNWidgets(2));
    await tester.pumpWidget(_app(fakeShelfItem(1)));
    expect(find.byIcon(Icons.star), findsNothing);
    expect(find.byIcon(Icons.star_border), findsNothing);
  });

  for (final brightness in Brightness.values) {
    testWidgets('the stars have contrast in the $brightness theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(fakeShelfItem(1, rating: 3), brightness: brightness),
      );
      final star = tester.widget<Icon>(find.byIcon(Icons.star).first);
      final page = ThemeData(brightness: brightness).colorScheme.surface;
      double lum(Color c) => c.computeLuminance();
      final a = lum(star.color!) + 0.05;
      final b = lum(page) + 0.05;
      final ratio = a > b ? a / b : b / a;
      expect(ratio, greaterThanOrEqualTo(3));
    });
  }

  testWidgets('the bar shows how far, full for a book that was read', (
    tester,
  ) async {
    await tester.pumpWidget(_app(fakeShelfItem(1, progress: 0.4)));
    expect(
      tester
          .widget<LinearProgressIndicator>(
            find.byKey(const Key('shelf-tile-bar')),
          )
          .value,
      0.4,
    );
    await tester.pumpWidget(
      _app(fakeShelfItem(1, progress: 0.4, state: ShelfReadState.read)),
    );
    expect(
      tester
          .widget<LinearProgressIndicator>(
            find.byKey(const Key('shelf-tile-bar')),
          )
          .value,
      1,
    );
  });

  group('the chapters', () {
    final badge = find.byKey(const Key('shelf-tile-chapters'));
    String said(WidgetTester tester) => tester
        .widget<Text>(find.descendant(of: badge, matching: find.byType(Text)))
        .data!;

    testWidgets('are how many, and the one reached once it is begun', (
      tester,
    ) async {
      await tester.pumpWidget(_app(fakeShelfItem(1, chapters: 23)));
      expect(said(tester), AppStrings.shelfChapters(23));
      final cover = tester.getRect(find.byKey(const Key('book-cover')));
      expect(cover.right - tester.getRect(badge).right, 5);
      final format = tester.getRect(find.text('EPUB'));
      // The reader's count, which leaves out the ones with no text.
      final begun = fakeShelfItem(
        1,
        chapters: 23,
        progress: 0.3,
        chapter: (at: 7, of: 22),
        state: ShelfReadState.reading,
      );
      await tester.pumpWidget(_app(begun));
      expect(said(tester), '7 / 22');
      expect(tester.getRect(find.text('EPUB')), format);
    });

    testWidgets('are how many again for a book that was read', (tester) async {
      final read = fakeShelfItem(
        1,
        chapters: 23,
        chapter: (at: 7, of: 22),
        state: ShelfReadState.read,
      );
      await tester.pumpWidget(_app(read));
      expect(said(tester), AppStrings.shelfChapters(22));
    });

    testWidgets('are not said of one alone, nor when not known', (
      tester,
    ) async {
      for (final item in [
        fakeShelfItem(1),
        fakeShelfItem(1, chapters: 1),
        fakeShelfItem(1, chapters: 2, progress: 0.5, chapter: (at: 1, of: 1)),
        fakeShelfItem(1, kind: BookKind.pdf, progress: 0.5),
      ]) {
        await tester.pumpWidget(_app(item));
        expect(badge, findsNothing);
      }
    });

    testWidgets('are in what a screen reader says', (tester) async {
      final handle = tester.ensureSemantics();
      final begun = fakeShelfItem(1, progress: 0.3, chapter: (at: 7, of: 22));
      await tester.pumpWidget(_app(begun));
      final said = AppStrings.epubProgressBook(30, 7, 22);
      expect(find.bySemanticsLabel(RegExp(RegExp.escape(said))), findsOne);
      handle.dispose();
    });
  });

  testWidgets('the bar is right under the cover, before the title', (
    tester,
  ) async {
    await tester.pumpWidget(_app(fakeShelfItem(1, progress: 0.4)));
    final cover = tester.getRect(find.byKey(const Key('book-cover')));
    final bar = tester.getRect(find.byKey(const Key('shelf-tile-bar')));
    expect(bar.top - cover.bottom, lessThanOrEqualTo(4));
    expect(bar.width, cover.width);
    expect(
      tester.getTopLeft(find.text('Book 001').last).dy,
      greaterThan(bar.bottom),
    );
  });

  testWidgets('is one button, labelled with all it says', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        fakeShelfItem(
          1,
          kind: BookKind.pdf,
          rating: 4,
          progress: 0.37,
          authors: const ['Ada'],
        ),
      ),
    );
    final node = tester.getSemantics(
      find.bySemanticsLabel(RegExp('^Book 001, Ada')),
    );
    expect(
      node,
      matchesSemantics(
        isButton: true,
        hasTapAction: true,
        label: 'Book 001, Ada, PDF, ${AppStrings.shelfStars(4)}, 37%',
      ),
    );
    handle.dispose();
  });

  testWidgets('a tap opens it', (tester) async {
    final opened = <String>[];
    await tester.pumpWidget(
      _app(fakeShelfItem(7), onOpen: (book) => opened.add(book.path)),
    );
    await tester.tap(find.byType(ShelfBookTile));
    expect(opened, ['Book 007.epub']);
  });

  testWidgets('a keyboard user focuses it and presses Enter', (tester) async {
    final opened = <String>[];
    await tester.pumpWidget(
      _app(fakeShelfItem(7), onOpen: (book) => opened.add(book.path)),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(opened, ['Book 007.epub']);
  });

  testWidgets('the ink for hover and focus covers the whole tile', (
    tester,
  ) async {
    await tester.pumpWidget(_app(fakeShelfItem(7)));
    final ink = find.byKey(const Key('shelf-book-Book 007.epub'));
    expect(tester.getRect(ink), tester.getRect(find.byType(ShelfBookTile)));
    expect(tester.widget<InkWell>(ink).onTap, isNotNull);
  });

  testWidgets('text at 2.0 does not overflow in a narrow tile', (tester) async {
    await tester.pumpWidget(
      _app(
        fakeShelfItem(
          1,
          rating: 5,
          progress: 0.5,
          title: 'A very long title that goes on',
          authors: const ['An author with a very long name'],
        ),
        width: 100,
        textScale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
