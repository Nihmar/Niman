// A PDF's contents beside its pages, over a PDF pdfium lays out: the entry
// of the page read marked, followed as the pages move, and the page kept as
// the panel comes and goes; and a PDF's bookmarks (#1574), listed with them.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/annotations/annotation_mark_source.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/shelf/pdf_book_reader.dart';
import 'package:niman/src/ui/file_tree_context.dart';
import 'package:niman/src/ui/pdf_document_view.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../fakes/kept_bookmarks.dart';
import '../fakes/pdf_builder.dart';

/// Marks kept in memory, the bookmarks among them.
final class _Marks with KeptBookmarks implements AnnotationMarkSource {
  @override
  List<AnnotationMark> marks = const [];

  @override
  Future<List<AnnotationMark>> marksOf(String path) async => marks;

  @override
  Stream<Object?> get changes => const Stream.empty();

  @override
  Future<HighlightColour> get colour async => HighlightColour.yellow;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late Directory dir;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_pdf_contents_');
    ReaderContents.forget();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Finder button() => find.byKey(const Key('pdf-contents-button'));
  Finder panel() => find.byKey(const Key('reader-contents'));
  Finder row(int index) => find.byKey(Key('reader-contents-$index'));

  bool marked(WidgetTester tester, int index) =>
      tester
          .widget<Material>(
            find.descendant(of: row(index), matching: find.byType(Material)),
          )
          .color !=
      Colors.transparent;

  /// Lets the isolate that lays the PDF out work, a frame at a time, until
  /// [done].
  Future<void> until(WidgetTester tester, bool Function() done) async {
    final waited = Stopwatch()..start();
    while (!done()) {
      if (waited.elapsed > const Duration(seconds: 60)) fail('it never came');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// Starts pdfium and shows a PDF with an outline; false
  /// where pdfium does not start here.
  Future<bool> show(
    WidgetTester tester, {
    Size? size,
    _Marks? marks,
    Map<int, List<String>> texts = const {},
    List<(String, int)> outline = const [
      ('Start', 1),
      ('Middle', 5),
      ('End', 10),
    ],
  }) async {
    // The folder pdfrx would ask the platform for.
    Pdfrx.cacheDirectoryPath = dir.path;
    Object? none;
    await tester.runAsync(() async {
      try {
        await startPdfium();
        await PdfrxEntryFunctions.instance.compute((_) => 1, null);
      } on Object catch (error) {
        none = error;
      }
    });
    if (none != null) {
      markTestSkipped('pdfium does not start here: $none');
      return false;
    }
    tester.view
      ..physicalSize = size ?? const Size(1200, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final path = p.join(dir.path, 'a.pdf');
    File(path).writeAsBytesSync(
      testOutlinedPdf(pages: 12, outline: outline, texts: texts),
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: ThemeData(visualDensity: VisualDensity.compact),
          home: Scaffold(
            body: PdfDocumentView(
              path: path,
              launcher: const OsLauncher(),
              marks: marks,
              positions: marks == null ? null : ReadingPositions(dir.path),
            ),
          ),
        ),
      ),
    );
    await until(
      tester,
      () =>
          button().evaluate().isNotEmpty &&
          tester.widget<IconButton>(button()).onPressed != null,
    );
    return true;
  }

  /// Lets go of the PDF, which its file may then be deleted after.
  Future<void> leave(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    // The PDF is let go of once its view has gone, and not at once.
    await until(tester, () {
      try {
        File(p.join(dir.path, 'a.pdf')).deleteSync();
        return true;
      } on FileSystemException {
        return false;
      }
    });
    // Nor before the place it was left at is written down: the writes of a
    // library run in turn, so one that changes nothing ends after it.
    var written = false;
    unawaited(
      ReadingPositions(dir.path)
          .removed(const ['none'])
          .then((_) => written = true),
    );
    await until(tester, () => written);
  }

  testWidgets('marks the page read, goes to a pick, and keeps the page', (
    tester,
  ) async {
    if (!await show(tester)) return;
    await tester.tap(button());
    await tester.pump();
    expect(panel(), findsOneWidget);
    expect(tester.widget<IconButton>(button()).isSelected, isTrue);
    expect(marked(tester, 0), isTrue);
    expect(
      find.descendant(of: row(1), matching: find.text('5')),
      findsOneWidget,
    );

    await tester.tap(row(1));
    await until(tester, () => marked(tester, 1));

    final controller = tester
        .widget<PdfViewer>(find.byType(PdfViewer))
        .controller!;
    final page = controller.layout.pageLayouts[4];
    double into() => (controller.visibleRect.top - page.top) / page.height;
    await until(tester, () => into().abs() < 0.05);
    final wide = tester.getSize(find.byType(PdfViewer)).width;
    await tester.tap(button());
    await until(
      tester,
      () => tester.getSize(find.byType(PdfViewer)).width > wide,
    );
    await tester.pumpAndSettle();
    expect(panel(), findsNothing);
    expect(into(), closeTo(0, 0.05), reason: 'the page read stays');
    await leave(tester);
  });

  testWidgets('the pages share the panel: a click goes to the page, the '
      'buttons swap and close it', (tester) async {
    if (!await show(tester)) return;
    final pages = find.byKey(const Key('pdf-pages-button'));
    bool lit(Finder finder) =>
        tester.widget<IconButton>(finder).isSelected ?? false;

    await tester.tap(pages);
    await tester.pump();
    expect(find.byKey(const Key('reader-pages')), findsOneWidget);
    expect(lit(pages), isTrue);
    expect(lit(button()), isFalse);
    expect(find.byKey(const Key('pdf-page-0')), findsOneWidget);

    await tester.tap(find.byKey(const Key('pdf-page-4')));
    final controller = tester
        .widget<PdfViewer>(find.byType(PdfViewer))
        .controller!;
    final page = controller.layout.pageLayouts[4];
    await until(
      tester,
      () =>
          ((controller.visibleRect.top - page.top) / page.height).abs() < 0.05,
    );
    await until(tester, () => find.text('5 / 12').evaluate().isNotEmpty);
    expect(find.byKey(const Key('reader-pages')), findsOneWidget);

    await tester.tap(button());
    await tester.pump();
    expect(panel(), findsOneWidget);
    expect(find.byKey(const Key('reader-pages')), findsNothing);
    expect(lit(button()), isTrue);
    expect(lit(pages), isFalse);

    await tester.tap(button());
    await tester.pumpAndSettle();
    expect(panel(), findsNothing);
    await leave(tester);
  });

  group('bookmarks (#1574)', () {
    Finder bookmark() => find.byKey(const Key('bookmark-button'));
    Finder ribbon() => find.byKey(const Key('bookmark-ribbon'));
    bool filled(WidgetTester tester) =>
        tester.widget<IconButton>(bookmark()).isSelected!;

    PdfViewerController controllerOf(WidgetTester tester) =>
        tester.widget<PdfViewer>(find.byType(PdfViewer)).controller!;

    testWidgets('keeps the words the page is read at, named by the contents, '
        'and the list goes back there', (tester) async {
      final marks = _Marks();
      if (!await show(
        tester,
        marks: marks,
        texts: const {
          5: ['The first line', 'The second line', 'The third line'],
        },
      )) {
        return;
      }
      await until(
        tester,
        () => tester.widget<IconButton>(bookmark()).onPressed != null,
      );
      await tester.tap(button());
      await until(tester, () => row(1).evaluate().isNotEmpty);
      final controller = controllerOf(tester);
      final page = controller.layout.pageLayouts[4];
      // Between the first line and the second.
      await tester.runAsync(
        () => controller.goToPosition(
          documentOffset: Offset(0, page.top + page.height * 0.13),
        ),
      );
      await tester.pump();
      await tester.tap(bookmark());
      await until(tester, () => marks.marks.isNotEmpty && filled(tester));
      final put = marks.marks.single;
      expect(put.isBookmark, isTrue);
      expect(put.label, 'Middle');
      expect(put.quote, startsWith('The second line'));
      final place = put.place as PdfLocation;
      expect(place.page, 5);
      expect(place.chars, isNotNull);
      expect(ribbon(), findsOneWidget);

      await tester.runAsync(
        () => controller.goToPosition(documentOffset: Offset.zero),
      );
      await until(tester, () => !filled(tester));
      await tester.tap(find.byKey(const Key('reader-panel-bookmarks')));
      await tester.pump();
      final listed = find.byKey(const Key('reader-bookmark-0'));
      expect(
        find.descendant(
          of: listed,
          matching: find.text('${AppStrings.comicPageLabel(5)}, 41%'),
        ),
        findsOneWidget,
      );
      await tester.tap(listed);
      await until(tester, () => filled(tester));

      // Pressed where one is, the button takes it away.
      await tester.tap(bookmark());
      await until(tester, () => marks.marks.isEmpty && !filled(tester));
      expect(ribbon(), findsNothing);
      await leave(tester);
    });

    testWidgets('a page with no text is named by its number, and a PDF with '
        'no outline lists its bookmarks alone', (tester) async {
      final marks = _Marks();
      if (!await show(tester, marks: marks, outline: const [])) return;
      await until(
        tester,
        () => tester.widget<IconButton>(bookmark()).onPressed != null,
      );
      await tester.tap(bookmark());
      await until(tester, () => marks.marks.isNotEmpty && filled(tester));
      final put = marks.marks.single;
      expect(put.place, const PdfLocation(page: 1));
      expect(put.label, AppStrings.comicPageLabel(1));
      expect(put.quote, isEmpty);
      expect(find.byKey(const Key('pdf-page-mark-1')), findsNothing);

      await tester.tap(button());
      await tester.pump();
      expect(find.byKey(const Key('reader-bookmark-0')), findsOneWidget);
      expect(find.byKey(const Key('reader-panel-switch')), findsNothing);
      await leave(tester);
    });
  });
}
