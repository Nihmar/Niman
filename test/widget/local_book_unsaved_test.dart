// The review of a library book's page and the app's tracker of unsaved text
// (#1524): what is typed is registered under the book's path, written by the
// tracker, handed over when the page goes, given back when it opens, and
// dropped when the book is deleted.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/shelf/book/local_book_review.dart';
import 'package:niman/src/ui/unsaved_notes.dart';

import '../fakes/fake_shelf_timers.dart';

const _book = '/library/Books/Dune.epub';

void main() {
  late UnsavedTracker tracker;
  late FakeShelfTimers timers;
  late List<String> written;
  late ValueNotifier<bool> shown;
  Error? failure;

  Widget page(String note) => MaterialApp(
    home: Scaffold(
      body: ValueListenableBuilder<bool>(
        valueListenable: shown,
        builder: (context, on, _) => on
            ? LocalBookReview(
                saved: note,
                timer: timers.call,
                unsaved: tracker,
                bookPath: _book,
                onSave: (review) async {
                  written.add(review);
                  if (failure case final error?) throw error;
                },
              )
            : const SizedBox.shrink(),
      ),
    ),
  );

  Future<void> boot(WidgetTester tester, {String note = ''}) async {
    tracker = UnsavedTracker();
    timers = FakeShelfTimers();
    shown = ValueNotifier(true);
    written = [];
    failure = null;
    addTearDown(tracker.dispose);
    addTearDown(shown.dispose);
    await tester.pumpWidget(page(note));
  }

  final field = find.byKey(const Key('local-book-review'));

  String shownText(WidgetTester tester) =>
      tester.widget<TextField>(field).controller!.text;

  testWidgets('registers what is typed under the book, and only while it is '
      'not written', (tester) async {
    await boot(tester);
    expect(tracker.hasUnsaved, isFalse);
    await tester.enterText(field, 'Good');
    expect(tracker.unsavedPaths, [_book]);
    expect(tracker.unsavedTextOf(_book), 'Good');
    timers.fireNext();
    await tester.pump();
    expect(tracker.hasUnsaved, isFalse);
    expect(tracker.unsavedTextOf(_book), isNull);
  });

  testWidgets('is written by the tracker on a save of everything', (
    tester,
  ) async {
    await boot(tester);
    await tester.enterText(field, 'Good');
    await tracker.saveAll();
    expect(written, ['Good']);
    expect(tracker.hasUnsaved, isFalse);
  });

  testWidgets('says so to the tracker when it cannot be written', (
    tester,
  ) async {
    await boot(tester);
    failure = StateError('disk');
    await tester.enterText(field, 'Good');
    await expectLater(tracker.saveAll(), throwsStateError);
    expect(tracker.hasUnsaved, isTrue);
    failure = null;
    await tracker.saveAll();
    expect(tracker.hasUnsaved, isFalse);
    expect(written, ['Good', 'Good']);
  });

  testWidgets('is written before the book is deleted, and not after', (
    tester,
  ) async {
    await boot(tester);
    await tester.enterText(field, 'Good');
    await tracker.saveUnder('/library/Books');
    expect(written, ['Good']);
    await tester.enterText(field, 'Better');
    await tracker.discardUnder('/library/Books');
    expect(tracker.hasUnsaved, isFalse);
    timers.fireAll();
    await tester.pump();
    expect(written, ['Good']);
    shown.value = false;
    await tester.pump();
    await tester.pump();
    expect(written, ['Good']);
    expect(tracker.hasUnsaved, isFalse);
  });

  testWidgets('is written again when the delete did not happen', (
    tester,
  ) async {
    await boot(tester);
    await tester.enterText(field, 'Good');
    await tracker.discardUnder('/library/Books');
    tracker.restoreUnder('/library/Books');
    await tester.pump();
    expect(written, ['Good']);
  });

  testWidgets('hands text not written over to the tracker as the page goes', (
    tester,
  ) async {
    await boot(tester);
    await tester.enterText(field, 'Good');
    shown.value = false;
    await tester.pump();
    await tester.pump();
    expect(written, ['Good']);
    expect(tracker.hasUnsaved, isFalse);
  });

  testWidgets('a held text the disk would not take is given back on opening', (
    tester,
  ) async {
    await boot(tester, note: 'Old');
    failure = StateError('disk');
    await tester.enterText(field, 'Mine');
    shown.value = false;
    await tester.pump();
    await tester.pump();
    expect(tracker.unsavedPaths, [_book]);
    expect(tracker.unsavedTextOf(_book), 'Mine');
    failure = null;
    shown.value = true;
    await tester.pump();
    // The reader's own unsaved edit, not the disk's older text.
    expect(shownText(tester), 'Mine');
    expect(tracker.takeOver(_book), isNull);
    expect(tracker.unsavedTextOf(_book), 'Mine');
    expect(timers.pending, hasLength(1));
    timers.fireNext();
    await tester.pump();
    expect(written.last, 'Mine');
    expect(tracker.hasUnsaved, isFalse);
  });

  testWidgets('writes by itself when it has no tracker', (tester) async {
    timers = FakeShelfTimers();
    written = [];
    shown = ValueNotifier(true);
    addTearDown(shown.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ValueListenableBuilder<bool>(
            valueListenable: shown,
            builder: (context, on, _) => on
                ? LocalBookReview(
                    saved: '',
                    timer: timers.call,
                    onSave: (review) async => written.add(review),
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ),
    );
    await tester.enterText(field, 'Good');
    shown.value = false;
    await tester.pump();
    await tester.pump();
    expect(written, ['Good']);
  });
}
