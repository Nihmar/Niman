// The end of a test that edits a book in its pane (#1535): the pane writes the
// draft on its way out, and the folder it is in must not go before that.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meta/meta.dart';
import 'package:niman/src/ui/epub_pane.dart';

/// Takes the pane away, as closing the app does, and waits until the draft it
/// had still to write is on disk.
Future<void> closeEpubPane(WidgetTester tester) async {
  // Offstage too: the review covers the pane on a phone.
  final pane = find.byType(EpubPane, skipOffstage: false);
  final session = tester.any(pane)
      ? tester.state<EpubPaneState>(pane).edit.session
      : null;
  await tester.pumpWidget(const SizedBox());
  if (session == null) return;
  var written = false;
  unawaited(session.kept.whenComplete(() => written = true));
  // The write runs on an isolate, in real time, and what it answers is
  // handled by the frames of the test.
  while (!written) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump();
  }
}

/// A [testWidgets] that ends with [closeEpubPane].
@isTest
void testEpubPane(String description, WidgetTesterCallback body) =>
    testWidgets(description, (tester) async {
      await body(tester);
      await closeEpubPane(tester);
    });
