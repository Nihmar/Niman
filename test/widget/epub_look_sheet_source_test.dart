// The look sheet reads and keeps the look through a source (#280): the open
// library's, as ever, or the device's for a book opened from outside any
// library, which it puts on screen the same way.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/custom_theme.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_look_source.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/reading/outside_books.dart';
import 'package:niman/src/reading/outside_epub_look.dart';
import 'package:niman/src/ui/epub_look_sheet.dart';
import 'package:niman/src/ui/pointer_menu_scope.dart';

import '../fakes/fake_library_session.dart';

/// A look held in memory, and what was asked of it.
final class _MemoryLook implements EpubLookSource {
  new(this.kept);

  EpubLook kept;
  int loads = 0;
  final List<EpubLook> sets = [];

  @override
  Future<EpubLook> get look async {
    loads++;
    return kept;
  }

  @override
  Future<void> setLook(EpubLook look) async {
    kept = look;
    sets.add(look);
  }

  @override
  Future<double?> get notesColumnWidth async => 840;

  @override
  Future<List<CustomTheme>> customThemes() async => const [];
}

void main() {
  tearDown(() {
    EpubLooks.clearOverride();
    EpubLooks.reset();
  });

  Future<void> open(WidgetTester tester, EpubLookSource source) async {
    tester.view.physicalSize = const Size(900, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => PointerMenuScope(child: child!),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showEpubLookSheet(context, source: source),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    // A source on the disk answers on an isolate, in real time.
    await tester.pump();
    for (var i = 0; i < 100 && source is OutsideEpubLook; i++) {
      if (find.byKey(const Key('epub-look-font-serif')).evaluate().isNotEmpty) {
        break;
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('epub-look-sheet')), findsOneWidget);
  }

  testWidgets('a source is what the sheet shows and sets', (tester) async {
    final source = _MemoryLook(const EpubLook(font: EpubFont.mono));
    await open(tester, source);
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const Key('epub-look-font-mono')))
          .selected,
      isTrue,
    );
    await tester.tap(find.byKey(const Key('epub-look-font-serif')));
    await tester.pumpAndSettle();
    expect(source.sets, [const EpubLook(font: EpubFont.serif)]);
  });

  testWidgets("the library's session is a source of its own", (tester) async {
    final session = FakeLibrarySession();
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => PointerMenuScope(child: child!),
        home: Scaffold(body: EpubLookPanel(session: session)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('epub-look-font-sans')));
    await tester.pumpAndSettle();
    expect((await session.epubLook).font, EpubFont.sans);
    expect(EpubLooks.look.font, EpubFont.sans);
  });

  testWidgets("the device's look is kept, and shown on the book", (
    tester,
  ) async {
    final dir = Directory.systemTemp.createTempSync('niman_look_sheet_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final books = OutsideBooks(() async => dir.path);
    final outside = OutsideEpubLook(books, FakeLibrarySession());
    await tester.runAsync(outside.show);
    await open(tester, outside);

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('epub-look-font-serif')));
      for (var i = 0; i < 100; i++) {
        if ((await books.look()).font == EpubFont.serif) break;
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pumpAndSettle();

    expect((await tester.runAsync(books.look))?.font, EpubFont.serif);
    expect(EpubLooks.look.font, EpubFont.serif);
    outside.hide();
    expect(EpubLooks.look, const EpubLook());
  });
}
