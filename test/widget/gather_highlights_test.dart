// Gathering a file's highlights and annotations from its row (#1474): the
// dialog shows the list, copies it, keeps it in the companion note.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_gather.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/annotations/annotation_mark_source.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/ui/gather_highlights.dart';

import '../fakes/no_bookmarks.dart';

final class _Source with NoBookmarks implements AnnotationMarkSource {
  new(this.marks);

  List<AnnotationMark> marks;
  final List<(String, String)> kept = [];

  @override
  Future<List<AnnotationMark>> marksOf(String path) async => marks;

  @override
  Future<String> keepGathered(String path, String section) async {
    kept.add((path, section));
    return 'Annotations/Dune - Annotation.md';
  }

  @override
  Stream<Object?> get changes => const Stream.empty();

  @override
  void open(AnnotationMark mark) {}

  @override
  Future<HighlightColour> get colour async => HighlightColour.yellow;

  @override
  Future<void> highlight(
    Annotation annotation, {
    HighlightColour? colour,
  }) async {}

  @override
  Future<void> recolour(AnnotationMark mark, HighlightColour colour) async {}

  @override
  Future<void> removeHighlight(AnnotationMark mark) async {}

  @override
  Future<void> annotateHighlight(AnnotationMark mark, String comment) async {}
}

void main() {
  final marks = [
    const AnnotationMark(
      note: 'n.md',
      offset: 0,
      place: PdfLocation(page: 12),
      label: 'Dune, p. 12',
      passage: 'The spice must flow.',
      comment: 'Remember this.',
    ),
  ];

  Future<void> open(WidgetTester tester, _Source source) async {
    tester.view.physicalSize = const Size(900, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showGatheredMarks(
                context,
                source: source,
                path: 'Books/Dune.pdf',
                linkType: LinkType.wikilink,
                groupOf: (place) => (order: 1, title: 'Part one', position: 12),
              ),
              child: const Text('gather'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('gather'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the marks under their group, without the fences', (
    tester,
  ) async {
    await open(tester, _Source(marks));
    final text = tester
        .widget<SelectableText>(find.byKey(const Key('gathered-text')))
        .data!;
    expect(text, startsWith('## Highlights'));
    expect(text, contains('### Part one'));
    expect(text, contains('> The spice must flow.'));
    expect(text, contains('[[Books/Dune.pdf#page=12|Dune, p. 12]]'));
    expect(text, contains('Remember this.'));
    expect(text, isNot(contains(gatheredStart)));
  });

  testWidgets('copies what it shows', (tester) async {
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
    await open(tester, _Source(marks));
    await tester.tap(find.byKey(const Key('gathered-copy')));
    await tester.pumpAndSettle();
    expect(copied, contains('> The spice must flow.'));
    expect(copied, isNot(contains(gatheredStart)));
  });

  testWidgets('keeps the fenced section in the companion note', (tester) async {
    final source = _Source(marks);
    await open(tester, source);
    await tester.tap(find.byKey(const Key('gathered-keep')));
    await tester.pumpAndSettle();
    expect(source.kept, hasLength(1));
    expect(source.kept.single.$1, 'Books/Dune.pdf');
    expect(source.kept.single.$2, startsWith(gatheredStart));
    expect(source.kept.single.$2, endsWith(gatheredEnd));
    expect(find.byKey(const Key('gathered-dialog')), findsNothing);
  });

  testWidgets('says so when there is nothing to gather', (tester) async {
    await open(tester, _Source(const []));
    expect(find.byKey(const Key('gathered-dialog')), findsNothing);
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
