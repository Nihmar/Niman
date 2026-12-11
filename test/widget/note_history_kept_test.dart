// A named, kept version and the comparison of two (#1467): the history page
// lists the names a person gave, lets one go, and compares any two versions.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/history/history_manifest.dart';
import 'package:niman/src/ui/dock/history_dock_pane.dart';
import 'package:niman/src/ui/history/keep_version_flow.dart';
import 'package:niman/src/ui/history/note_history_screen.dart';
import 'package:niman/src/ui/history/versions_compare_screen.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';

void main() {
  final now = DateTime(2026, 9, 15, 9);
  late FakeLibrarySession session;

  setUp(() async {
    session = FakeLibrarySession();
    await session.open('/lib', create: false);
    await session.seedFile('Plan.md', content: 'current\ntext\n');
    session
      ..seedVersion(
        'Plan.md',
        number: 1,
        savedAt: DateTime(2026, 9, 14, 9, 15),
        text: 'one\n',
      )
      ..seedVersion(
        'Plan.md',
        number: 2,
        savedAt: DateTime(2026, 9, 14, 18, 2),
        text: 'one\ntwo\n',
        reason: HistoryReason.kept,
        pin: '${keptPinPrefix}Before the rewrite',
      )
      ..seedVersion(
        'Plan.md',
        number: 3,
        savedAt: DateTime(2026, 9, 15, 8, 24),
        text: 'one\ntwo\nthree\n',
      );
  });

  tearDown(() async {
    await session.close();
    await session.dispose();
  });

  Future<void> pumpHistory(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: NoteHistoryScreen(
          ops: session,
          path: 'Plan.md',
          limit: 10,
          now: () => now,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a kept version shows its name, and lets it go', (tester) async {
    await pumpHistory(tester);
    expect(find.byKey(const Key('history-kept-Before the rewrite')), findsOne);
    expect(find.text('kept by hand'), findsOneWidget);
    // Only a person's pin is named: the sync base's tag is not shown.
    expect(find.byKey(const Key('history-sync-base')), findsNothing);

    await tester.tap(find.byKey(const Key('history-kept-menu-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.historyKeptRelease));
    await tester.pumpAndSettle();
    expect(session.releases, [('Plan.md', 'Before the rewrite')]);
  });

  testWidgets('any two versions are compared, the older first', (tester) async {
    await pumpHistory(tester);
    await tester.tap(find.byKey(const Key('history-compare-toggle')));
    await tester.pump();
    expect(find.text(AppStrings.historyComparePick), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('history-compare-run')))
          .onPressed,
      isNull,
    );

    // Picked newest first: the older of the two still leads.
    await tester.tap(find.byKey(const ValueKey('history-version-3')));
    await tester.tap(find.byKey(const ValueKey('history-version-1')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('history-compare-run')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('history-versions-diff')), findsOneWidget);
    expect(find.text(AppStrings.historyCompareVersionsSubtitle), findsOne);
    // From "one" to "one two three": two lines added.
    expect(find.text('two'), findsOneWidget);
    expect(find.text('three'), findsOneWidget);
  });

  testWidgets('a third pick lets go of the first', (tester) async {
    await pumpHistory(tester);
    await tester.tap(find.byKey(const Key('history-compare-toggle')));
    await tester.pump();
    for (final n in [1, 2, 3]) {
      await tester.tap(find.byKey(ValueKey('history-version-$n')));
      await tester.pump();
    }
    final first = tester.widget<Icon>(find.byKey(const Key('history-pick-1')));
    final third = tester.widget<Icon>(find.byKey(const Key('history-pick-3')));
    expect(first.icon, Icons.check_box_outline_blank);
    expect(third.icon, Icons.check_box);
  });

  testWidgets('Keep this version asks a name and keeps the note as it is', (
    tester,
  ) async {
    var saved = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => keepNoteVersionFlow(
                context,
                session,
                'Plan.md',
                saveOpen: () async => saved++,
              ),
              child: const Text('keep'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('keep'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  Draft one ');
    await tester.tap(find.text(AppStrings.actionOk));
    await tester.pumpAndSettle();
    expect(saved, 1);
    expect(session.keeps, [('Plan.md', 'Draft one')]);
    expect(find.text(AppStrings.historyKeptDone('Draft one')), findsOne);

    // An empty name keeps nothing.
    await tester.pump(const Duration(seconds: 5));
    await tester.tap(find.text('keep'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.actionOk));
    await tester.pumpAndSettle();
    expect(session.keeps, hasLength(1));
  });

  group('the dock\'s History pane', () {
    Future<void> pumpDock(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HistoryDockPane(
              ops: session,
              path: 'Plan.md',
              onOpenHistory: () {},
              now: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('names a kept version', (tester) async {
      await pumpDock(tester);
      expect(
        find.textContaining('kept by hand · Before the rewrite'),
        findsOneWidget,
      );
    });

    testWidgets('compares any two versions as the history page does', (
      tester,
    ) async {
      await pumpDock(tester);
      await tester.tap(find.byKey(const Key('history-compare-toggle')));
      await tester.pump();
      // Picking, a tap picks instead of opening.
      await tester.tap(find.byKey(const Key('dock-history-3')));
      await tester.tap(find.byKey(const Key('dock-history-1')));
      await tester.pump();
      expect(
        tester.widget<Icon>(find.byKey(const Key('dock-history-pick-1'))).icon,
        Icons.check_box,
      );
      await tester.tap(find.byKey(const Key('history-compare-run')));
      await tester.pumpAndSettle();
      expect(find.byType(VersionsCompareScreen), findsOneWidget);
      expect(find.byKey(const Key('history-versions-diff')), findsOneWidget);
      expect(find.text('three'), findsOneWidget);
    });
  });
}
