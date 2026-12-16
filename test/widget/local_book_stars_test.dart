// The stars of a library book's page (#1524): a tap gives a number, a tap on
// the chosen one clears it, each star is a labelled button and the keyboard
// reaches them.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/shelf/book/local_book_stars.dart';
import 'package:niman/src/ui/shelf/grid/shelf_stars.dart';
import 'package:niman/src/ui/strings.dart';

void main() {
  late List<int?> given;

  Future<void> boot(
    WidgetTester tester, {
    int? stars,
    bool enabled = true,
    bool spread = false,
    TextDirection direction = TextDirection.ltr,
    double width = 400,
  }) async {
    given = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: direction,
          child: Scaffold(
            body: Align(
              alignment: AlignmentDirectional.topStart,
              child: SizedBox(
                width: width,
                child: LocalBookStars(
                  stars: stars,
                  enabled: enabled,
                  spread: spread,
                  onChanged: given.add,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Finder star(int n) => find.byKey(Key('local-book-star-$n'));

  testWidgets('a tap on a star gives its number', (tester) async {
    await boot(tester);
    await tester.tap(star(4));
    expect(given, [4]);
  });

  testWidgets('a tap on another star gives that one', (tester) async {
    await boot(tester, stars: 2);
    await tester.tap(star(5));
    expect(given, [5]);
  });

  testWidgets('a tap on the chosen star clears it', (tester) async {
    await boot(tester, stars: 3);
    await tester.tap(star(3));
    expect(given, [null]);
  });

  testWidgets('does nothing when disabled', (tester) async {
    await boot(tester, stars: 3, enabled: false);
    await tester.tap(star(2), warnIfMissed: false);
    expect(given, isEmpty);
    expect(tester.widget<IconButton>(star(2)).onPressed, isNull);
  });

  testWidgets('fills the stars up to the chosen one', (tester) async {
    await boot(tester, stars: 2);
    IconData iconOf(int n) =>
        (tester.widget<IconButton>(star(n)).icon as Icon).icon!;
    expect(iconOf(1), Icons.star);
    expect(iconOf(2), Icons.star);
    expect(iconOf(3), Icons.star_border);
    expect(iconOf(5), Icons.star_border);
  });

  testWidgets('are the colour the grid draws them in', (tester) async {
    await boot(tester, stars: 1);
    final theme = Theme.of(tester.element(star(1)));
    expect(tester.widget<IconButton>(star(1)).color, ShelfStars.colorOf(theme));
  });

  testWidgets('each star is a button of 48 by 48 at least', (tester) async {
    await boot(tester, stars: 1);
    for (var n = 1; n <= 5; n++) {
      final size = tester.getSize(star(n));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
  });

  testWidgets('spread, they reach both edges of the width', (tester) async {
    await boot(tester, spread: true, width: 360);
    expect(tester.getTopLeft(star(1)).dx, 0);
    expect(tester.getTopRight(star(5)).dx, 360);
  });

  testWidgets('say their number, the chosen one selected', (tester) async {
    final handle = tester.ensureSemantics();
    await boot(tester, stars: 3);
    for (var n = 1; n <= 5; n++) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(AppStrings.shelfStars(n))),
        matchesSemantics(
          label: AppStrings.shelfStars(n),
          isButton: true,
          isSelected: n == 3,
          hasSelectedState: true,
          isEnabled: true,
          hasEnabledState: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
    }
    handle.dispose();
  });

  testWidgets('a screen reader can tap a star', (tester) async {
    final handle = tester.ensureSemantics();
    await boot(tester, stars: 3);
    await tester.tap(find.bySemanticsLabel(AppStrings.shelfStars(2)));
    expect(given, [2]);
    handle.dispose();
  });

  testWidgets('the keyboard reaches them and Enter chooses', (tester) async {
    await boot(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(given, [2]);
  });

  testWidgets('the arrow keys move between them', (tester) async {
    await boot(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(given, [3]);
  });

  testWidgets('the focus lands on a star, which draws it', (tester) async {
    await boot(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final focused = FocusManager.instance.primaryFocus!.context!;
    expect(
      find.descendant(
        of: star(1),
        matching: find.byElementPredicate((e) => e == focused),
      ),
      findsOneWidget,
    );
    // The ink of a button focused from the keyboard is drawn by the button.
    expect(FocusManager.instance.highlightMode, FocusHighlightMode.traditional);
  });

  testWidgets('right to left, the first star is at the start', (tester) async {
    await boot(tester, direction: TextDirection.rtl);
    expect(
      tester.getTopLeft(star(1)).dx,
      greaterThan(tester.getTopLeft(star(5)).dx),
    );
    await tester.tap(star(1));
    expect(given, [1]);
  });
}
