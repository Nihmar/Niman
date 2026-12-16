// The dialog a conversion shows while it runs closes itself when it ends —
// its own route, even when the caller has opened another dialog over it by
// then (a quick page ends before the first frame draws this one).
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/import_progress_dialog.dart';

void main() {
  Future<BuildContext> pumpHost(WidgetTester tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            context = c;
            return const Scaffold();
          },
        ),
      ),
    );
    return context;
  }

  void showProgress(BuildContext context, Future<void> done) =>
      ImportProgressDialog.show(
        context,
        // A determinate bar settles; the spinner of an unknown one never does.
        progress: ValueNotifier<ImportProgress?>((
          done: 1,
          total: 2,
          what: 'a.png',
        )),
        done: done,
        cancel: () async {},
        reading: 'Reading',
        title: 'Import',
        key: const Key('progress'),
      );

  testWidgets('closes when the conversion ends', (tester) async {
    final context = await pumpHost(tester);
    final done = Completer<void>();
    showProgress(context, done.future);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('progress')), findsOne);

    done.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('progress')), findsNothing);
  });

  testWidgets('the system Back does not close it', (tester) async {
    final context = await pumpHost(tester);
    final done = Completer<void>();
    showProgress(context, done.future);
    await tester.pumpAndSettle();
    // A run that goes on with no dialog on screen has no way to be stopped.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('progress')), findsOne);
    done.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('progress')), findsNothing);
  });

  testWidgets('leaves a dialog opened over it open', (tester) async {
    final context = await pumpHost(tester);
    final done = Completer<void>();
    showProgress(context, done.future);
    await tester.pumpAndSettle();
    unawaited(
      showDialog<void>(
        context: context,
        builder: (_) =>
            const AlertDialog(key: Key('next'), title: Text('Next')),
      ),
    );
    await tester.pumpAndSettle();

    done.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('progress')), findsNothing);
    expect(find.byKey(const Key('next')), findsOne);
  });
}
