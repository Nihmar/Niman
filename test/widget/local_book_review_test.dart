// The review of a library book's page (#1524): when it is written and when it
// is not, what the note says under the reader's hands, and the failures.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/shelf/book/local_book_review.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_shelf_timers.dart';

void main() {
  late FakeShelfTimers timers;
  late ValueNotifier<String> saved;
  late List<String> written;
  late List<Completer<void>> holds;
  late bool hold;
  Error? failure;
  late ValueNotifier<bool> shown;

  Future<void> boot(WidgetTester tester, {String note = ''}) async {
    timers = FakeShelfTimers();
    saved = ValueNotifier(note);
    shown = ValueNotifier(true);
    written = [];
    holds = [];
    hold = false;
    failure = null;
    addTearDown(saved.dispose);
    addTearDown(shown.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              const TextField(key: Key('elsewhere')),
              ValueListenableBuilder<bool>(
                valueListenable: shown,
                builder: (context, on, _) => on
                    ? ValueListenableBuilder<String>(
                        valueListenable: saved,
                        builder: (context, text, _) => LocalBookReview(
                          saved: text,
                          timer: timers.call,
                          onSave: (review) async {
                            written.add(review);
                            if (hold) {
                              final held = Completer<void>();
                              holds.add(held);
                              await held.future;
                            }
                            if (failure case final error?) throw error;
                          },
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  final field = find.byKey(const Key('local-book-review'));
  final elsewhere = find.byKey(const Key('elsewhere'));

  String shownText(WidgetTester tester) =>
      tester.widget<TextField>(field).controller!.text;

  testWidgets('shows what the note says', (tester) async {
    await boot(tester, note: 'Fine');
    expect(shownText(tester), 'Fine');
  });

  testWidgets('writes about two seconds after the last key', (tester) async {
    await boot(tester);
    await tester.enterText(field, 'Good');
    expect(timers.delays, [const Duration(seconds: 2)]);
    expect(written, isEmpty);
    await tester.enterText(field, 'Good book');
    // The first wait is given up for the second.
    expect(timers.pending, hasLength(1));
    timers.fireNext();
    await tester.pump();
    expect(written, ['Good book']);
  });

  testWidgets('does not write what the note already has', (tester) async {
    await boot(tester, note: 'Fine');
    await tester.enterText(field, 'Fine!');
    await tester.enterText(field, 'Fine');
    timers.fireAll();
    await tester.pump();
    expect(written, isEmpty);
  });

  testWidgets('a new line just begun is nothing to write, and stays', (
    tester,
  ) async {
    await boot(tester, note: 'Fine');
    await tester.enterText(field, 'Fine\n');
    timers.fireAll();
    await tester.pump();
    expect(written, isEmpty);

    // What the note says is the same review: the line is not taken away.
    saved.value = 'Fine ';
    await tester.pump();
    expect(shownText(tester), 'Fine\n');
  });

  testWidgets('writes when the field loses focus', (tester) async {
    await boot(tester);
    await tester.tap(field);
    await tester.enterText(field, 'Good');
    await tester.tap(elsewhere);
    await tester.pump();
    expect(written, ['Good']);
    expect(timers.pending, isEmpty);
  });

  testWidgets('writes once when focus goes with nothing new typed', (
    tester,
  ) async {
    await boot(tester);
    await tester.tap(field);
    await tester.enterText(field, 'Good');
    await tester.tap(elsewhere);
    await tester.pump();
    await tester.tap(field);
    await tester.tap(elsewhere);
    await tester.pump();
    expect(written, ['Good']);
  });

  for (final state in [AppLifecycleState.hidden, AppLifecycleState.paused]) {
    testWidgets('writes when the app is $state', (tester) async {
      await boot(tester);
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );
      await tester.enterText(field, 'Good');
      tester.binding.handleAppLifecycleStateChanged(state);
      await tester.pump();
      expect(written, ['Good']);
    });
  }

  testWidgets('does not write when the app only goes inactive', (tester) async {
    await boot(tester);
    await tester.enterText(field, 'Good');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(written, isEmpty);
  });

  testWidgets('writes when the page goes away', (tester) async {
    await boot(tester);
    await tester.enterText(field, 'Good');
    shown.value = false;
    await tester.pump();
    expect(written, ['Good']);
    expect(timers.pending, isEmpty);
  });

  testWidgets('a write under way when the page goes still ends', (
    tester,
  ) async {
    await boot(tester);
    hold = true;
    await tester.enterText(field, 'Good');
    timers.fireNext();
    await tester.pump();
    await tester.enterText(field, 'Good book');
    shown.value = false;
    await tester.pump();
    expect(written, ['Good']);
    holds.single.complete();
    await tester.pump();
    expect(written, ['Good', 'Good book']);
  });

  testWidgets('a note changed elsewhere shows when nothing is being typed', (
    tester,
  ) async {
    await boot(tester, note: 'One');
    saved.value = 'Two';
    await tester.pump();
    expect(shownText(tester), 'Two');
    expect(written, isEmpty);
  });

  testWidgets('a note changed elsewhere shows in a field that has focus', (
    tester,
  ) async {
    await boot(tester, note: 'One');
    await tester.tap(field);
    saved.value = 'Two';
    await tester.pump();
    expect(shownText(tester), 'Two');
  });

  testWidgets('a note changed elsewhere never overwrites text not saved', (
    tester,
  ) async {
    await boot(tester, note: 'One');
    await tester.enterText(field, 'Mine');
    saved.value = 'Two';
    await tester.pump();
    expect(shownText(tester), 'Mine');
    // What is typed wins when it is written.
    timers.fireNext();
    await tester.pump();
    expect(written, ['Mine']);
  });

  testWidgets('a note changed to what is typed writes nothing', (tester) async {
    await boot(tester, note: 'One');
    await tester.enterText(field, 'Two');
    saved.value = 'Two';
    await tester.pump();
    timers.fireAll();
    await tester.pump();
    expect(written, isEmpty);
  });

  testWidgets('what is typed while a write is under way is written too', (
    tester,
  ) async {
    await boot(tester);
    hold = true;
    await tester.enterText(field, 'Good');
    timers.fireNext();
    await tester.pump();
    expect(written, ['Good']);
    await tester.enterText(field, 'Good book');
    timers.fireNext();
    await tester.pump();
    expect(written, ['Good']);
    holds.single.complete();
    await tester.pump();
    expect(written, ['Good', 'Good book']);
    holds.last.complete();
    await tester.pump();
    expect(shownText(tester), 'Good book');
  });

  testWidgets('the note read back while writing does not take the text', (
    tester,
  ) async {
    await boot(tester);
    hold = true;
    await tester.enterText(field, 'Good');
    timers.fireNext();
    await tester.pump();
    saved.value = 'Older';
    await tester.pump();
    expect(shownText(tester), 'Good');
    holds.single.complete();
    await tester.pump();
    saved.value = 'Good';
    await tester.pump();
    expect(shownText(tester), 'Good');
    expect(written, ['Good']);
  });

  testWidgets('a write that fails keeps the text and says so', (tester) async {
    await boot(tester);
    failure = StateError('disk');
    await tester.enterText(field, 'Good');
    timers.fireNext();
    await tester.pump();
    await tester.pump();
    expect(shownText(tester), 'Good');
    expect(find.text(AppStrings.shelfVerdictFailed), findsOneWidget);
  });

  testWidgets('tries again at the next occasion, and the message goes', (
    tester,
  ) async {
    await boot(tester);
    failure = StateError('disk');
    await tester.enterText(field, 'Good');
    timers.fireNext();
    await tester.pump();
    expect(written, ['Good']);
    // Nothing tries again by itself.
    expect(timers.pending, isEmpty);
    failure = null;
    await tester.tap(field);
    await tester.tap(elsewhere);
    await tester.pump();
    await tester.pump();
    expect(written, ['Good', 'Good']);
    expect(find.text(AppStrings.shelfVerdictFailed), findsNothing);
  });

  testWidgets('a failed write is tried again as the page goes away', (
    tester,
  ) async {
    await boot(tester);
    failure = StateError('disk');
    await tester.enterText(field, 'Good');
    timers.fireNext();
    await tester.pump();
    shown.value = false;
    await tester.pump();
    expect(written, ['Good', 'Good']);
  });

  testWidgets('is disabled when told so', (tester) async {
    timers = FakeShelfTimers();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LocalBookReview(
            saved: '',
            enabled: false,
            timer: timers.call,
            onSave: (_) async {},
          ),
        ),
      ),
    );
    expect(tester.widget<TextField>(field).enabled, isFalse);
  });
}
