// What is done to the books of the Shelf from the page that lists them: the
// menu of a tile and of a card of the Reading row, on a pointer and under a
// thumb, and the books selected together, with their bar, keys and Back.
import 'dart:io';
import 'dart:ui' show SemanticsAction, SemanticsActionEvent, Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/edit/epub_edit_refusal.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/shelf/grid/shelf_item.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/ui/shelf/actions/shelf_book_actions.dart';
import 'package:niman/src/ui/shelf/actions/shelf_selection.dart';
import 'package:niman/src/ui/shelf/actions/shelf_selection_area.dart';
import 'package:niman/src/ui/shelf/book/shelf_book_host.dart';
import 'package:niman/src/ui/shelf/grid/shelf_book_tile.dart';
import 'package:niman/src/ui/shelf/grid/shelf_grid_controller.dart';
import 'package:niman/src/ui/shelf/shelf_library_page.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';
import '../fakes/fake_local_book_batch.dart';
import '../fakes/fake_shelf_grid_source.dart';

const _wide = Size(1400, 900);
const _phone = Size(400, 800);

final _windows = TargetPlatformVariant.only(TargetPlatform.windows);
final _android = TargetPlatformVariant.only(TargetPlatform.android);

/// A copy asked of the save dialog: the name proposed and the bytes given.
typedef _Saved = ({String name, List<int> bytes, String mimeType});

void main() {
  late Directory dir;
  late FakeLibrarySession session;
  late ChangeNotifier changed;
  late FakeShelfGridSource source;
  late ShelfGridController grid;
  late ShelfSelection selection;
  late FakeLocalBookBatch batch;
  late List<String> opened;
  late List<String> details;
  late List<String> edited;
  late List<String> covers;
  late List<List<String>> deleted;
  late List<_Saved> saved;
  String? saveTo;
  String? folder;

  final bar = find.byKey(const Key('selection-bar'));
  final menu = find.byKey(const Key('shelf-book-menu'));

  String path(int i) => fakeShelfItem(i).book.path;
  Finder key(String name) => find.byKey(Key(name));
  Finder tile(int i) => key('shelf-book-${path(i)}');
  Finder mark(int i) => key('shelf-mark-${path(i)}');

  bool marked(WidgetTester tester, int i) =>
      find
          .descendant(of: mark(i), matching: find.byIcon(Icons.check_box))
          .evaluate()
          .length ==
      1;

  Future<void> boot(
    WidgetTester tester, {
    Size size = _wide,
    List<ShelfItem>? books,
    bool annotates = true,
    Widget? header,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    opened = [];
    details = [];
    edited = [];
    covers = [];
    deleted = [];
    saved = [];
    saveTo = null;
    folder = null;
    final shown = books ?? [for (var i = 0; i < 20; i++) fakeShelfItem(i)];
    session = FakeLibrarySession();
    await tester.runAsync(() async {
      dir = await Directory.systemTemp.createTemp('niman_shelf_actions_');
      await session.open(dir.path, create: true);
      for (final item in shown.take(20)) {
        await session.seedFile(item.book.path);
        await File(p.join(dir.path, item.book.path))
            .writeAsString(item.book.path);
      }
    });
    addTearDown(
      () => tester.runAsync(() async {
        await session.close();
        await session.dispose();
        await dir.delete(recursive: true);
      }),
    );
    changed = ChangeNotifier();
    addTearDown(changed.dispose);
    source = FakeShelfGridSource(shown);
    grid = ShelfGridController(source: () async => source, changed: changed);
    addTearDown(grid.dispose);
    selection = ShelfSelection(grid);
    addTearDown(selection.dispose);
    batch = FakeLocalBookBatch()..annotates = annotates;
    late BuildContext context;
    final actions = ShelfBookActions(
      selection: selection,
      session: session,
      batch: () => batch,
      open: opened.add,
      details: (book) => details.add(book.path),
      editDetails: (book) => edited.add(book.path),
      setCover: (book) => covers.add(book.path),
      host: ShelfBookHost(
        openPlace: (_, _) {},
        readIncognito: (path) => opened.add('incognito $path'),
        delete: (context, paths) async {
          deleted.add(paths);
          for (final path in paths) {
            if (session.failDeletes.contains(path)) continue;
            await session.ops!.delete(path);
          }
          source.books = [
            for (final item in source.books)
              if (!paths.contains(item.book.path) ||
                  session.failDeletes.contains(item.book.path))
                item,
          ];
          changed.notifyListeners();
        },
        saveFile:
            ({
              required name,
              required bytes,
              required mimeType,
              required dialogTitle,
              initialDirectory,
            }) async {
              saved.add((name: name, bytes: bytes, mimeType: mimeType));
              return saveTo;
            },
        pickFolder: ({required dialogTitle, initialDirectory}) async => folder,
      ),
      context: () => context,
      mounted: () => true,
    );
    addTearDown(actions.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (inner) {
              context = inner;
              return ShelfSelectionArea(
                actions: actions,
                child: ShelfLibraryPage(
                  controller: grid,
                  onOpen: opened.add,
                  onBook: (book) => details.add(book.path),
                  header: header,
                  actions: actions,
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> rightClick(WidgetTester tester, Finder what) async {
    await tester.tap(
      what,
      buttons: kSecondaryButton,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
  }

  Future<void> hold(WidgetTester tester, Finder what) async {
    await tester.longPress(what);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.tap(what);
    await tester.pumpAndSettle();
  }

  Future<void> tapWith(
    WidgetTester tester,
    LogicalKeyboardKey modifier,
    Finder what,
  ) async {
    await tester.sendKeyDownEvent(modifier);
    await tester.tap(what, kind: PointerDeviceKind.mouse);
    await tester.sendKeyUpEvent(modifier);
    await tester.pumpAndSettle();
  }

  /// Turns both event loops until [done]; the landing is awaited, not a time.
  Future<void> until(WidgetTester tester, bool Function() done) async {
    final deadline = DateTime.now().add(const Duration(seconds: 30));
    while (!done()) {
      if (DateTime.now().isAfter(deadline)) fail('it never came');
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// The entries of the menu, from the top.
  List<String> entries(WidgetTester tester) => [
    for (final entry
        in find
            .descendant(of: menu, matching: find.byType(ListTile))
            .evaluate())
      (entry.widget.key! as ValueKey<String>).value,
  ];

  group('the menu', () {
    testWidgets('of a right click has the entries in their order', (
      tester,
    ) async {
      await boot(tester);
      await rightClick(tester, tile(3));
      expect(entries(tester), [
        'shelf-menu-open',
        'shelf-menu-incognito',
        'shelf-menu-details',
        'shelf-menu-markRead',
        'shelf-menu-save',
        'shelf-menu-edit',
        'shelf-menu-cover',
        'shelf-menu-select',
        'shelf-menu-delete',
      ]);
      // The stars are between the book's own entries and the read mark.
      double top(String name) => tester.getTopLeft(key(name)).dy;
      expect(top('local-book-star-1'), greaterThan(top('shelf-menu-details')));
      expect(top('local-book-star-1'), lessThan(top('shelf-menu-markRead')));

      await tap(tester, key('shelf-menu-open'));
      expect(opened, [path(3)]);
      expect(details, isEmpty);
      await rightClick(tester, tile(3));
      await tap(tester, key('shelf-menu-details'));
      expect(details, [path(3)]);
      await rightClick(tester, tile(3));
      await tap(tester, key('shelf-menu-incognito'));
      expect(opened.last, 'incognito ${path(3)}');
    }, variant: _windows);

    testWidgets(
      'edits an EPUB and sets its cover, and offers it for no other',
      (tester) async {
        await boot(
          tester,
          books: [
            fakeShelfItem(0),
            fakeShelfItem(1, kind: BookKind.pdf),
            fakeShelfItem(2, kind: BookKind.comic),
          ],
        );
        await rightClick(tester, tile(0));
        await tap(tester, key('shelf-menu-edit'));
        expect(edited, [path(0)]);
        expect(covers, isEmpty);
        await rightClick(tester, tile(0));
        await tap(tester, key('shelf-menu-cover'));
        expect(edited, hasLength(1));
        expect(covers, [path(0)]);
        for (final other in ['Book 001.pdf', 'Book 002.cbz']) {
          await rightClick(tester, key('shelf-book-$other'));
          expect(entries(tester), isNot(contains('shelf-menu-edit')));
          expect(entries(tester), isNot(contains('shelf-menu-cover')));
          await tap(tester, key('shelf-menu-open'));
        }
      },
      variant: _windows,
    );

    testWidgets('an EPUB that takes no change has both greyed, with why', (
      tester,
    ) async {
      await boot(tester);
      batch.bars[path(0)] = const EpubNotRewritten(
        EpubRewriteProblem.refused,
        refusal: EpubEditRefusal.signed,
      );
      await rightClick(tester, tile(0));
      for (final entry in ['edit', 'cover']) {
        final row = tester.widget<ListTile>(key('shelf-menu-$entry'));
        expect(row.enabled, isFalse, reason: entry);
        expect(
          find.descendant(
            of: key('shelf-menu-$entry'),
            matching: find.text(AppStrings.epubEditSigned),
          ),
          findsOne,
        );
      }
      await tap(tester, key('shelf-menu-open'));
      await rightClick(tester, tile(1));
      expect(tester.widget<ListTile>(key('shelf-menu-edit')).enabled, isTrue);
    }, variant: _windows);

    testWidgets('held on a phone is a sheet with the title of the book', (
      tester,
    ) async {
      await boot(tester, size: _phone);
      await hold(tester, tile(1));
      expect(find.byType(BottomSheet), findsOne);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Book 001'),
        ),
        findsOne,
      );
      await tap(tester, key('shelf-menu-details'));
      expect(details, [path(1)]);
      expect(opened, isEmpty);
    }, variant: _android);

    testWidgets('of a card of the Reading row is the same', (tester) async {
      await boot(
        tester,
        books: [
          fakeShelfItem(0, state: ShelfReadState.reading, progress: 0.4),
          fakeShelfItem(1),
        ],
      );
      final card = key('shelf-reading-${path(0)}');
      await rightClick(tester, card);
      await tap(tester, key('shelf-menu-markRead'));
      expect(batch.calls, ['read:true ${path(0)}']);
      await hold(tester, card);
      await tap(tester, key('shelf-menu-select'));
      expect(selection.contains(path(0)), isTrue);
      // The book is in the row and in the grid, and says so in both.
      expect(mark(0), findsNWidgets(2));
      await tap(tester, card);
      expect(selection.selecting, isFalse);
      await tap(tester, card);
      expect(opened, [path(0)]);
    }, variant: _windows);

    testWidgets('of a book read offers to mark it unread', (tester) async {
      await boot(tester, books: [fakeShelfItem(0, state: ShelfReadState.read)]);
      await rightClick(tester, tile(0));
      expect(key('shelf-menu-markRead'), findsNothing);
      await tap(tester, key('shelf-menu-markUnread'));
      expect(batch.calls, ['read:false ${path(0)}']);
      expect(find.byType(SnackBar), findsNothing);
    }, variant: _windows);

    testWidgets('gives the stars tapped, and takes away those it has', (
      tester,
    ) async {
      await boot(tester, books: [fakeShelfItem(0, rating: 2)]);
      await rightClick(tester, tile(0));
      await tap(tester, key('local-book-star-4'));
      expect(menu, findsNothing);
      await rightClick(tester, tile(0));
      await tap(tester, key('local-book-star-2'));
      expect(batch.calls, ['rate:4 ${path(0)}', 'rate:null ${path(0)}']);
    }, variant: _windows);

    testWidgets('of a library that does not annotate has neither', (
      tester,
    ) async {
      await boot(tester, annotates: false);
      await rightClick(tester, tile(0));
      expect(key('local-book-star-1'), findsNothing);
      expect(entries(tester), [
        'shelf-menu-open',
        'shelf-menu-incognito',
        'shelf-menu-details',
        'shelf-menu-save',
        'shelf-menu-edit',
        'shelf-menu-cover',
        'shelf-menu-select',
        'shelf-menu-delete',
      ]);
      await tap(tester, key('shelf-menu-select'));
      expect(key('selection-bar-rate'), findsNothing);
      expect(key('selection-bar-markRead'), findsNothing);
      expect(key('selection-bar-save'), findsOne);
    }, variant: _windows);

    testWidgets('says when the note could not be written', (tester) async {
      await boot(tester);
      batch.fails.add(path(0));
      await rightClick(tester, tile(0));
      await tap(tester, key('shelf-menu-markRead'));
      expect(find.text(AppStrings.shelfVerdictFailed), findsOne);
    }, variant: _windows);

    testWidgets('opens from the keyboard, on the book that has it', (
      tester,
    ) async {
      await boot(tester);
      Focus.of(
        tester.element(
          find.descendant(of: tile(2), matching: find.byType(MouseRegion)),
        ),
      ).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
      await tester.pumpAndSettle();
      await tap(tester, key('shelf-menu-open'));
      expect(opened, [path(2)]);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.f10);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(menu, findsOne);
    }, variant: _windows);

    testWidgets('is an action a reader of the screen names', (tester) async {
      final semantics = tester.ensureSemantics();
      await boot(tester, size: _phone);
      SemanticsNode node() =>
          tester.getSemantics(find.byType(ShelfBookTile).at(1));
      expect(
        node(),
        matchesSemantics(
          label: node().label,
          isButton: true,
          isFocusable: node().getSemanticsData().hasAction(
            SemanticsAction.focus,
          ),
          hasTapAction: true,
          hasLongPressAction: true,
          onLongPressHint: AppStrings.homeTileActions,
        ),
      );
      tester.binding.performSemanticsAction(
        SemanticsActionEvent(
          type: SemanticsAction.longPress,
          viewId: tester.view.viewId,
          nodeId: node().id,
        ),
      );
      await tester.pumpAndSettle();
      await tap(tester, key('shelf-menu-select'));
      expect(node().flagsCollection.isSelected, Tristate.isTrue);
      semantics.dispose();
    }, variant: _android);
  });

  group('delete', () {
    testWidgets('moves one to the trash through the shell, unasked', (
      tester,
    ) async {
      await boot(tester);
      await rightClick(tester, tile(0));
      await tap(tester, key('shelf-menu-delete'));
      expect(deleted, [
        [path(0)],
      ]);
      expect(tile(0), findsNothing);
      expect(
        [for (final item in await session.ops!.trashItems()) item.originalPath],
        [path(0)],
      );
    }, variant: _windows);

    testWidgets('of several asks once, and no leaves them selected', (
      tester,
    ) async {
      await boot(tester);
      selection
        ..start(path(0))
        ..toggle(path(1));
      await tester.pumpAndSettle();
      await tap(tester, key('selection-bar-delete'));
      expect(find.text(AppStrings.syncMassTrashTitle(2)), findsOne);
      await tap(tester, find.text(AppStrings.actionCancel));
      expect(deleted, isEmpty);
      expect(selection.marks.length, 2);

      await tap(tester, key('selection-bar-delete'));
      await tap(tester, key('shelf-delete-confirm'));
      expect(deleted, [
        [path(0), path(1)],
      ]);
      expect(bar, findsNothing);
      expect(tile(0), findsNothing);
    }, variant: _windows);

    testWidgets('leaves selected what would not go', (tester) async {
      await boot(tester);
      session.failDeletes.add(path(1));
      selection
        ..start(path(0))
        ..toggle(path(1));
      await tester.pumpAndSettle();
      await tap(tester, key('selection-bar-delete'));
      await tap(tester, key('shelf-delete-confirm'));
      expect(selection.marks.toList(), [path(1)]);
    }, variant: _windows);

    testWidgets('is never for good: with the trash off nothing goes', (
      tester,
    ) async {
      await boot(tester);
      await session.ops!.setTrashEnabled(enabled: false);
      await rightClick(tester, tile(0));
      expect(find.text(AppStrings.shelfTrashOff), findsOne);
      expect(
        tester.widget<ListTile>(key('shelf-menu-delete')).enabled,
        isFalse,
      );
      await tap(tester, key('shelf-menu-select'));
      await tap(tester, key('selection-bar-delete'));
      expect(find.text(AppStrings.shelfTrashOff), findsOne);
      expect(deleted, isEmpty);
      expect(selection.selecting, isTrue);
    }, variant: _windows);
  });

  group('save a copy', () {
    testWidgets('proposes the name, with the bytes of the book', (
      tester,
    ) async {
      await boot(tester);
      saveTo = p.join(dir.parent.path, 'copy.epub');
      await rightClick(tester, tile(0));
      await tester.tap(key('shelf-menu-save'));
      await until(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);
      expect(saved.single.name, path(0));
      expect(String.fromCharCodes(saved.single.bytes), path(0));
      expect(saved.single.mimeType, 'application/epub+zip');
      expect(find.text(AppStrings.exportDone(saveTo!)), findsOne);
      expect(session.writtenFiles, isEmpty);
    }, variant: _windows);

    testWidgets('in the library itself tells it', (tester) async {
      await boot(tester);
      saveTo = p.join(dir.path, 'copy.epub');
      await rightClick(tester, tile(0));
      await tester.tap(key('shelf-menu-save'));
      await until(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);
      expect(session.writtenFiles, ['copy.epub']);
    }, variant: _windows);

    testWidgets('of several goes into a folder, one message for them', (
      tester,
    ) async {
      await boot(tester);
      final out = Directory(p.join(dir.path, 'out'));
      await tester.runAsync(() async {
        await out.create();
        await File(p.join(out.path, path(0))).writeAsString('was here');
        await File(p.join(dir.path, path(2))).delete();
      });
      selection
        ..start(path(0))
        ..toggle(path(1))
        ..toggle(path(2));
      await tester.pumpAndSettle();
      // Turned back from, nothing is copied and they stay selected.
      await tap(tester, key('selection-bar-save'));
      expect(selection.marks.length, 3);

      folder = out.path;
      await tester.tap(key('selection-bar-save'));
      await until(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);
      expect(saved, isEmpty);
      expect(
        [for (final file in out.listSync()) p.basename(file.path)]..sort(),
        ['Book 000.epub', 'Book 000_1.epub', 'Book 001.epub'],
      );
      expect(File(p.join(out.path, path(0))).readAsStringSync(), 'was here');
      expect(find.textContaining(AppStrings.shelfBatchFailed(1, 3)), findsOne);
      // The one that failed stays, to be tried again.
      expect(selection.marks.toList(), [path(2)]);
    }, variant: _windows);
  });

  group('the selection', () {
    testWidgets('starts and ends without moving anything', (tester) async {
      await boot(tester);
      Map<int, Rect> places() => {
        for (var i = 0; i < 20; i++) i: tester.getRect(tile(i)),
      };
      final before = places();
      final heading = tester.getRect(key('shelf-grid-heading'));
      await rightClick(tester, tile(4));
      await tap(tester, key('shelf-menu-select'));
      expect(bar, findsOne);
      expect(find.text(AppStrings.treeMarkedCount(1)), findsOne);
      expect(marked(tester, 4), isTrue);
      expect(marked(tester, 5), isFalse);
      expect(places(), before);
      expect(tester.getRect(key('shelf-grid-heading')), heading);

      // A tap takes a book, and another lets it go.
      await tap(tester, tile(5));
      expect(marked(tester, 5), isTrue);
      await tap(tester, tile(5));
      expect(marked(tester, 5), isFalse);
      expect(details, isEmpty);

      await tap(tester, key('selection-close'));
      expect(bar, findsNothing);
      expect(mark(4), findsNothing);
      expect(places(), before);
      await tap(tester, tile(4));
      expect(details, [path(4)]);
    }, variant: _windows);

    testWidgets('leaves the last row in reach above the bar, and there when '
        'it ends', (tester) async {
      await boot(
        tester,
        size: _phone,
        books: [for (var i = 0; i < 60; i++) fakeShelfItem(i)],
      );
      final scroll = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      scroll.position.jumpTo(scroll.position.maxScrollExtent);
      await tester.pumpAndSettle();
      scroll.position.jumpTo(scroll.position.maxScrollExtent);
      await tester.pumpAndSettle();
      await hold(tester, tile(59));
      await tap(tester, key('shelf-menu-select'));
      final last = tester.getRect(tile(59));
      expect(last.bottom, lessThanOrEqualTo(tester.getRect(bar).top));
      await tap(tester, key('selection-close'));
      expect(tester.getRect(tile(59)), last);
    }, variant: _android);

    testWidgets('with Ctrl and Shift on a desktop', (tester) async {
      await boot(tester);
      await tapWith(tester, LogicalKeyboardKey.controlLeft, tile(2));
      expect(selection.marks.toList(), [path(2)]);
      await tapWith(tester, LogicalKeyboardKey.shiftLeft, tile(5));
      expect(selection.marks.length, 4);
      await tapWith(tester, LogicalKeyboardKey.controlLeft, tile(3));
      expect(selection.contains(path(3)), isFalse);
      expect(details, isEmpty);
      expect(find.text(AppStrings.treeMarkedCount(3)), findsOne);
    }, variant: _windows);

    testWidgets('Ctrl+A takes all of the filter, and Esc lets them go', (
      tester,
    ) async {
      await boot(
        tester,
        books: [for (var i = 0; i < 150; i++) fakeShelfItem(i)],
      );
      Future<void> all() async {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pumpAndSettle();
      }

      // A click among the books gives them the keyboard.
      await tester.tap(
        key('shelf-grid-heading'),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      await all();
      expect(find.text(AppStrings.treeMarkedCount(150)), findsOne);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(bar, findsNothing);
      grid.filter = const ShelfFilter(text: 'Book 00');
      await tester.pumpAndSettle();
      await all();
      expect(find.text(AppStrings.treeMarkedCount(10)), findsOne);
      // Under another filter, those of them that pass it.
      grid.filter = const ShelfFilter(text: 'Book 001');
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.treeMarkedCount(1)), findsOne);
    }, variant: _windows);

    testWidgets('leaves a text box over the books its own keys', (
      tester,
    ) async {
      await boot(tester, header: const TextField(key: Key('box')));
      selection.start(path(0));
      await tester.pumpAndSettle();
      await tester.enterText(key('box'), 'dune');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(selection.marks.length, 1);
    }, variant: _windows);

    testWidgets("ends at the system's Back, the page staying", (tester) async {
      await boot(tester, size: _phone);
      await hold(tester, tile(0));
      await tap(tester, key('shelf-menu-select'));
      // Held, another is taken: there is no menu in a selection.
      await hold(tester, tile(1));
      expect(menu, findsNothing);
      expect(selection.marks.length, 2);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(bar, findsNothing);
      expect(find.byType(ShelfLibraryPage), findsOne);
    }, variant: _android);

    testWidgets('is written in one go, one message for what failed', (
      tester,
    ) async {
      await boot(tester);
      for (var i = 0; i < 3; i++) {
        selection.toggle(path(i));
      }
      await tester.pumpAndSettle();
      batch.fails.add(path(1));
      await tap(tester, key('selection-bar-markRead'));
      expect(batch.calls, ['read:true ${path(0)},${path(1)},${path(2)}']);
      expect(find.text(AppStrings.shelfBatchFailed(1, 3)), findsOne);
      expect(selection.marks.toList(), [path(1)]);
      batch.fails.clear();
      await tap(tester, key('selection-bar-rate'));
      await tap(tester, key('local-book-star-5'));
      expect(batch.calls.last, 'rate:5 ${path(1)}');
      expect(bar, findsNothing);
    }, variant: _windows);

    testWidgets('takes the stars away from all of them', (tester) async {
      await boot(tester, size: _phone);
      selection
        ..start(path(0))
        ..toggle(path(1));
      await tester.pumpAndSettle();
      await tap(tester, key('selection-bar-rate'));
      await tap(tester, key('shelf-stars-clear'));
      expect(batch.calls, ['rate:null ${path(0)},${path(1)}']);
    }, variant: _android);

    testWidgets(
      'has its menu on a right click, and a book outside it its own',
      (tester) async {
        await boot(tester);
        selection
          ..start(path(0))
          ..toggle(path(1));
        await tester.pumpAndSettle();
        await rightClick(tester, tile(1));
        expect(entries(tester), [
          'shelf-menu-markRead',
          'shelf-menu-markUnread',
          'shelf-menu-save',
          'shelf-menu-delete',
        ]);
        await tap(tester, key('shelf-menu-markUnread'));
        expect(batch.calls, ['read:false ${path(0)},${path(1)}']);
        expect(bar, findsNothing);

        selection.start(path(0));
        await tester.pumpAndSettle();
        await rightClick(tester, tile(3));
        await tap(tester, key('shelf-menu-markRead'));
        expect(batch.calls.last, 'read:true ${path(3)}');
        expect(selection.marks.toList(), [path(0)]);
      },
      variant: _windows,
    );

    for (final size in [const Size(320, 640), _phone, _wide]) {
      testWidgets('does not overflow $size with a large text', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await boot(tester, size: size);
        selection.start(path(0));
        await tester.pumpAndSettle();
        expect(bar, findsOne);
        expect(tester.takeException(), isNull);
      }, variant: _android);
    }
  });
}
