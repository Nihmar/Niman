// A book's row (#280): one line, a thumb high, on a narrow pane — the
// contents, the progress, full screen, more — and three zones on a wide one:
// the book's title over the progress, the track across the room left, the
// actions by how often they are used in groups at the end. The rest is in
// the book sheet from "more".
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/ui/epub_bar.dart';
import 'package:niman/src/ui/epub_progress_line.dart';
import 'package:niman/src/ui/file_tree_context.dart';
import 'package:niman/src/ui/place_link_button.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/row_group_divider.dart';
import 'package:niman/src/ui/shelf/rewrite/open_book_rewrite.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// Records what it was asked to open.
final class _Launcher extends OsLauncher {
  new();

  final List<String> opened = [];

  @override
  Future<bool> openFile(String path) async {
    opened.add(path);
    return true;
  }
}

void main() {
  late Directory dir;
  late String path;
  late _Launcher launcher;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_epub_bar_');
    path = p.join(dir.path, 'novel.epub');
    File(path).writeAsStringSync('x');
    launcher = _Launcher();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  const moreKey = Key('epub-more-button');
  const progressKey = Key('epub-progress');

  Widget progress({required EpubProgressShape shape, String? heading}) =>
      SizedBox(
        key: progressKey,
        height: 20,
        width: 40,
        child: Text(heading == null ? '$shape' : '$shape · $heading'),
      );

  PlaceToLink? place() => (
    path: 'novel.epub',
    place: const EpubLocation(chapter: 'one.xhtml', line: 3),
    label: 'novel',
  );

  Future<void> pump(
    WidgetTester tester, {
    required double width,
    bool full = true,
    bool readsAloud = true,
    ThemeData? theme,
    VoidCallback? onConvert,
    VoidCallback? onAnnotate,
    VoidCallback? onReadAloud,
    ValueChanged<Rect?>? onEditLook,
    bool withProgress = true,
    String? title,
    BookRewriteCommand? rewrite,
  }) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: EpubBar(
              path: path,
              launcher: launcher,
              linkType: LinkType.wikilink,
              title: title,
              onEditLook: full ? (anchor) => onEditLook?.call(anchor) : null,
              onContents: full ? () {} : null,
              onConvert: full ? () => onConvert?.call() : null,
              rewrite: rewrite,
              here: full ? place : null,
              onAnnotate: full ? () => onAnnotate?.call() : null,
              onFullScreen: () {},
              progress: withProgress ? progress : null,
              readsAloud: readsAloud,
              onReadAloud: full ? () => onReadAloud?.call() : null,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(find.byKey(moreKey));
    await tester.pumpAndSettle();
  }

  /// The entries of the sheet, from the top.
  List<String> entries(WidgetTester tester) {
    final listed = {
      for (final element in find.byType(ListTile).evaluate())
        if ((element.widget.key as ValueKey<String>?)?.value case final key?
            when key.startsWith('epub-book-'))
          tester.getTopLeft(find.byWidget(element.widget)).dy: key.substring(
            'epub-book-'.length,
          ),
    };
    return [for (final dy in listed.keys.toList()..sort()) listed[dy]!];
  }

  bool enabled(WidgetTester tester, String entry) =>
      tester.widget<ListTile>(find.byKey(Key('epub-book-$entry'))).enabled;

  group('a narrow pane', () {
    testWidgets('lays out in the least a text keeps beside the panel', (
      tester,
    ) async {
      await pump(tester, width: ReaderContents.minTextWidth);
      expect(tester.takeException(), isNull);
      final row = tester.getRect(find.byType(EpubBar));
      expect(row.width, ReaderContents.minTextWidth);
      for (final button in find.byType(IconButton).evaluate()) {
        final at = tester.getRect(find.byWidget(button.widget));
        expect(at.left, greaterThanOrEqualTo(row.left));
        expect(at.right, lessThanOrEqualTo(row.right));
      }
    });

    testWidgets('one row: contents, progress, full screen, more', (
      tester,
    ) async {
      await pump(tester, width: 400);
      final keys = [
        for (final button in tester.widgetList<IconButton>(
          find.byType(IconButton),
        ))
          button.key,
      ];
      expect(keys, [
        const Key('epub-contents-button'),
        const Key('epub-full-screen-button'),
        moreKey,
      ]);
      expect(
        find.text('novel.epub'),
        findsNothing,
        reason: 'the app bar has it',
      );
      expect(tester.getSize(find.byType(EpubBar)).height, 48);
      final contents = tester.getRect(
        find.byKey(const Key('epub-contents-button')),
      );
      final shown = tester.getRect(find.byKey(progressKey));
      final fullScreen = tester.getRect(
        find.byKey(const Key('epub-full-screen-button')),
      );
      final more = tester.getRect(find.byKey(moreKey));
      expect(shown.left, greaterThanOrEqualTo(contents.right));
      expect(shown.right, lessThanOrEqualTo(fullScreen.left));
      expect(fullScreen.right, lessThanOrEqualTo(more.left));
      expect(more.right, lessThanOrEqualTo(400));
      expect(find.text('${EpubProgressShape.compact}'), findsOneWidget);
    });

    testWidgets('the buttons keep their place while there is no progress', (
      tester,
    ) async {
      await pump(tester, width: 400);
      final before = [
        for (final key in const [
          Key('epub-contents-button'),
          Key('epub-full-screen-button'),
          moreKey,
        ])
          tester.getRect(find.byKey(key)),
      ];
      await pump(tester, width: 400, withProgress: false);
      expect(find.byKey(progressKey), findsNothing);
      expect([
        for (final key in const [
          Key('epub-contents-button'),
          Key('epub-full-screen-button'),
          moreKey,
        ])
          tester.getRect(find.byKey(key)),
      ], before);
    });

    testWidgets('full screen shows its state', (tester) async {
      await pump(tester, width: 400);
      final button = tester.widget<IconButton>(
        find.byKey(const Key('epub-full-screen-button')),
      );
      expect(button.isSelected, isFalse);
      expect(button.selectedIcon, isNotNull);
    });
  });

  group('a wide pane', () {
    const actions = [
      Key('epub-find-button'),
      Key('epub-contents-button'),
      Key('epub-look-button'),
      Key('read-aloud-button'),
      Key('annotate-button'),
      Key('place-link-button'),
      Key('epub-full-screen-button'),
      moreKey,
    ];

    List<Rect> rects(WidgetTester tester) => [
      for (final key in actions) tester.getRect(find.byKey(key)),
    ];

    testWidgets('three zones: the progress, naming the book, across the room '
        'the actions leave at the end', (tester) async {
      await pump(tester, width: 1000);
      expect(tester.getSize(find.byType(EpubBar)).height, EpubBar.wideHeight);
      expect(
        find.text('${EpubProgressShape.inline} · novel'),
        findsOneWidget,
        reason: 'the progress line names the book, without its extension',
      );
      expect(find.text('novel.epub'), findsNothing);
      final order = [tester.getRect(find.byKey(progressKey)), ...rects(tester)];
      var after = 0.0;
      for (final rect in order) {
        expect(rect.left, greaterThanOrEqualTo(after - 1));
        after = rect.right;
      }
      final zone = tester.getRect(
        find.ancestor(
          of: find.byKey(progressKey),
          matching: find.byType(Expanded),
        ),
      );
      final contents = order[1];
      expect(zone.left, 12, reason: 'the row starts with the progress');
      expect(
        zone.right,
        closeTo(contents.left - EpubBar.wideGap, 1),
        reason: 'and it takes every pixel the actions leave',
      );
      expect(order.last.right, closeTo(1000 - 12, 1), reason: 'at the end');
      expect(find.byType(IconButton), findsNWidgets(8));
      expect(
        find.byKey(const Key('epub-convert-button')),
        findsNothing,
        reason: 'in the sheet',
      );
      expect(find.byKey(const Key('attachment-open-outside')), findsNothing);
    });

    testWidgets('the actions in three groups: reading, marking, the screen', (
      tester,
    ) async {
      await pump(tester, width: 1000);
      final lines = [
        for (final element in find.byType(RowGroupDivider).evaluate())
          tester.getRect(find.byWidget(element.widget)),
      ]..sort((a, b) => a.left.compareTo(b.left));
      expect(lines, hasLength(2));
      final at = rects(tester);
      // Read aloud ends the reading group; the link ends the marking one.
      expect(lines[0].left, greaterThanOrEqualTo(at[3].right - 1));
      expect(lines[0].right, lessThanOrEqualTo(at[4].left + 1));
      expect(lines[1].left, greaterThanOrEqualTo(at[5].right - 1));
      expect(lines[1].right, lessThanOrEqualTo(at[6].left + 1));
    });

    testWidgets("the book's own title, where it gives one", (tester) async {
      await pump(tester, width: 1000, title: "A Champion's New Hope");
      expect(
        find.text("${EpubProgressShape.inline} · A Champion's New Hope"),
        findsOneWidget,
      );
    });

    testWidgets('with no progress the name stands alone, and the actions '
        'keep their place', (tester) async {
      await pump(tester, width: 1000);
      final before = rects(tester);
      await pump(tester, width: 1000, withProgress: false);
      expect(find.byKey(progressKey), findsNothing);
      expect(find.byKey(const Key('epub-bar-heading')), findsOneWidget);
      expect(find.text('novel'), findsOneWidget);
      expect(rects(tester), before);
    });

    testWidgets('reading aloud is on the row only where the platform does', (
      tester,
    ) async {
      await pump(tester, width: 1000, readsAloud: false);
      expect(find.byKey(const Key('read-aloud-button')), findsNothing);
      expect(find.byType(IconButton), findsNWidgets(7));
      expect(find.byType(RowGroupDivider), findsNWidgets(2));
    });
  });

  group('the book sheet', () {
    final opens = supportsOpenInDefaultApp ? ['openOutside'] : <String>[];

    testWidgets('narrow: every verb the row has no button for, in order', (
      tester,
    ) async {
      await pump(tester, width: 400);
      await openSheet(tester);
      expect(entries(tester), [
        'find',
        'readAloud',
        'annotate',
        'look',
        'copyLink',
        'gather',
        'convert',
        ...opens,
      ]);
      expect(find.byKey(const Key('epub-book-sheet-header')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('epub-book-sheet-header')),
          matching: find.text('novel.epub'),
        ),
        findsOneWidget,
        reason: 'it names the book',
      );
      for (final text in [
        AppStrings.readAloud,
        AppStrings.annotateAction,
        AppStrings.epubLookTitle,
        AppStrings.copyPlaceLink,
        AppStrings.convertCommand,
      ]) {
        expect(find.text(text), findsOneWidget);
      }
    });

    testWidgets('narrow, where the platform does not read aloud', (
      tester,
    ) async {
      await pump(tester, width: 400, readsAloud: false);
      await openSheet(tester);
      expect(entries(tester), [
        'find',
        'annotate',
        'look',
        'copyLink',
        'gather',
        'convert',
        ...opens,
      ]);
    });

    testWidgets('wide: only what the row does not carry', (tester) async {
      await pump(tester, width: 1000);
      await openSheet(tester);
      expect(entries(tester), ['gather', 'convert', ...opens]);
    });

    testWidgets('a pointer gets the menu at the button, without a header', (
      tester,
    ) async {
      await pump(
        tester,
        width: 1000,
        theme: ThemeData(visualDensity: VisualDensity.compact),
      );
      await openSheet(tester);
      expect(entries(tester), ['gather', 'convert', ...opens]);
      expect(find.byKey(const Key('epub-book-sheet-header')), findsNothing);
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('edits the details and sets the cover, in a library', (
      tester,
    ) async {
      final asked = <BookRewrite>[];
      await pump(tester, width: 1000, rewrite: (run: asked.add, reason: null));
      for (final entry in ['details', 'cover']) {
        await openSheet(tester);
        expect(entries(tester), [
          'gather',
          'convert',
          'details',
          'cover',
          ...opens,
        ]);
        await tester.tap(find.byKey(Key('epub-book-$entry')));
        await tester.pumpAndSettle();
      }
      expect(asked, [BookRewrite.details, BookRewrite.cover]);
    });

    testWidgets('both are greyed with why the book takes no change', (
      tester,
    ) async {
      await pump(tester, width: 1000, rewrite: (run: null, reason: 'Signed'));
      await openSheet(tester);
      expect(enabled(tester, 'details'), isFalse);
      expect(enabled(tester, 'cover'), isFalse);
      expect(find.text('Signed'), findsNWidgets(2));
    });

    testWidgets('a verb with nothing to act on is shown, greyed', (
      tester,
    ) async {
      await pump(tester, width: 400, full: false);
      await openSheet(tester);
      expect(entries(tester), [
        'find',
        'readAloud',
        'annotate',
        'look',
        'copyLink',
        'gather',
        'convert',
        ...opens,
      ]);
      for (final entry in [
        'find',
        'readAloud',
        'annotate',
        'look',
        'copyLink',
        'gather',
        'convert',
      ]) {
        expect(enabled(tester, entry), isFalse, reason: entry);
      }
      if (supportsOpenInDefaultApp) {
        expect(enabled(tester, 'openOutside'), isTrue);
      }
    });

    testWidgets('the more button is there, enabled, with nothing loaded', (
      tester,
    ) async {
      await pump(tester, width: 400, full: false);
      expect(
        tester.widget<IconButton>(find.byKey(moreKey)).onPressed,
        isNotNull,
      );
    });

    testWidgets('a pick runs its callback and closes the sheet', (
      tester,
    ) async {
      final calls = <String>[];
      Rect? looked;
      await pump(
        tester,
        width: 400,
        onReadAloud: () => calls.add('readAloud'),
        onAnnotate: () => calls.add('annotate'),
        onConvert: () => calls.add('convert'),
        onEditLook: (anchor) {
          calls.add('look');
          looked = anchor;
        },
      );
      for (final entry in ['readAloud', 'annotate', 'look', 'convert']) {
        await openSheet(tester);
        await tester.tap(find.byKey(Key('epub-book-$entry')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('epub-book-sheet-header')), findsNothing);
      }
      expect(calls, ['readAloud', 'annotate', 'look', 'convert']);
      expect(looked, tester.getRect(find.byKey(moreKey)));
    });

    testWidgets('copy link copies the link to the place and says so', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pump(tester, width: 400);
      await openSheet(tester);
      await tester.tap(find.byKey(const Key('epub-book-copyLink')));
      await tester.pumpAndSettle();
      expect(copied, '[[novel.epub#chapter=one.xhtml&line=3|novel]]');
      expect(find.text(AppStrings.placeLinkCopied), findsOneWidget);
    });

    testWidgets('open in the default app hands the book to the system', (
      tester,
    ) async {
      await pump(tester, width: 1000);
      await openSheet(tester);
      await tester.tap(find.byKey(const Key('epub-book-openOutside')));
      await tester.pump();
      await tester.runAsync(() async {
        for (var i = 0; i < 50 && launcher.opened.isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await tester.pump();
        }
      });
      await tester.pumpAndSettle();
      expect(launcher.opened, [path]);
    }, skip: !supportsOpenInDefaultApp);
  });
}
