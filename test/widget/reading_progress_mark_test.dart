// The mark a tree row wears for a file that was read (#1473): a ring filled
// to how far, a check once read through, nothing for a file never read.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/ui/reading_progress_scope.dart';

void main() {
  late Directory root;
  setUp(() => root = Directory.systemTemp.createTempSync('niman_mark_'));
  tearDown(() => root.deleteSync(recursive: true));

  Future<void> pump(WidgetTester tester) async {
    await tester.runAsync(() async {
      final positions = ReadingPositions(root.path);
      const place = PdfLocation(page: 2);
      await positions.write('half.pdf', place, progress: 0.5);
      await positions.write('done.epub', place, progress: 1);
      await positions.write('unsaid.cbz', place);
    });
    await tester.pumpWidget(
      MaterialApp(
        home: ReadingProgressScope(
          root: root.path,
          child: const Column(
            children: [
              ReadingProgressMark(path: 'half.pdf'),
              ReadingProgressMark(path: 'done.epub'),
              ReadingProgressMark(path: 'unsaid.cbz'),
              ReadingProgressMark(path: 'never.pdf'),
            ],
          ),
        ),
      ),
    );
    // The scope reads the positions on an isolate, in real time.
    for (var i = 0; i < 100; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      if (find
          .byKey(const Key('reading-progress-half.pdf'))
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }
  }

  testWidgets('a ring to how far, a check when read through, else nothing', (
    tester,
  ) async {
    await pump(tester);
    final ring = tester.widget<CircularProgressIndicator>(
      find.descendant(
        of: find.byKey(const Key('reading-progress-half.pdf')),
        matching: find.byType(CircularProgressIndicator),
      ),
    );
    expect(ring.value, 0.5);
    expect(
      find.descendant(
        of: find.byKey(const Key('reading-progress-done.epub')),
        matching: find.byIcon(Icons.check_circle_outline),
      ),
      findsOneWidget,
    );
    // A place with no progress said, and a file never read: no mark.
    expect(find.byKey(const Key('reading-progress-unsaid.cbz')), findsNothing);
    expect(find.byKey(const Key('reading-progress-never.pdf')), findsNothing);
  });

  testWidgets('with no library there is no mark', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ReadingProgressScope(
          root: null,
          child: ReadingProgressMark(path: 'half.pdf'),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
