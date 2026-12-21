// #266: the shell really claims the controls the tour points at — the
// unit test knows the ids, not that a widget registers them.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/welcome.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/tour/tour_steps.dart';
import 'package:niman/src/ui/tour/tour_targets.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/shell_harness.dart';

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker picker;

  setUp(() {
    controller = FakeLibrarySession();
    picker = useFakeFilePicker();
  });

  Widget buildApp() => ProviderScope(
    overrides: [
      librarySessionProvider.overrideWithValue(controller),
      welcomeStoreProvider.overrideWith(
        (ref) async => MemoryWelcomeStore()..deckSeen = true,
      ),
    ],
    child: const NimanApp(),
  );

  // A hidden column stays mounted, and points at nothing.
  testWidgets('a hidden column is not a target', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await openLibrary(tester, picker);
    expect(tourTargetRect(TourTargets.tree), isNotNull);
    expect(tourTargetRect(TourTargets.column), isNotNull);

    await tester.tap(find.byKey(const Key('rail-files')));
    await settle(tester);
    expect(tourTargetRect(TourTargets.tree), isNull);
    expect(tourTargetRect(TourTargets.column), isNull);

    await tester.tap(find.byKey(const Key('rail-files')));
    await settle(tester);
    expect(tourTargetRect(TourTargets.tree), isNotNull);
    expect(tourTargetRect(TourTargets.column), isNotNull);
  });

  testWidgets('the wide shell claims the targets it shows', (tester) async {
    setSurfaceSize(tester, const Size(1280, 800));
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await openLibrary(tester, picker);

    for (final id in [
      TourTargets.library,
      TourTargets.nav,
      TourTargets.column,
      TourTargets.search,
      TourTargets.create,
    ]) {
      expect(tourTargetRect(id), isNotNull, reason: '$id is not claimed');
    }
    // The library step points at the rail's head, the search step at the
    // box in the title bar.
    expect(
      tourTargetRect(TourTargets.library)!
          .contains(tester.getCenter(find.byKey(const Key('rail-library')))),
      isTrue,
    );
    expect(
      tourTargetRect(TourTargets.search)!
          .contains(tester.getCenter(find.byKey(const Key('search-box')))),
      isTrue,
    );
    // The step that points at New points at the rail's.
    expect(
      tourTargetRect(TourTargets.create),
      tester.getRect(find.byKey(const Key('rail-new'))),
    );

    // A note open in the pane claims the pane; the chrome it builds —
    // the editor switch and the toolbar — is the note chrome's own test.
    await openNewItemMenu(tester);
    await tester.tap(find.byKey(const Key('new-note-action')));
    await settle(tester);
    await tester.enterText(dialogField(), 'Targets');
    await tester.tap(find.text('OK'));
    await settle(tester);
    await tester.tap(noteRow('Targets.md'));
    await settle(tester);

    expect(
      tourTargetRect(TourTargets.note),
      isNotNull,
      reason: '${TourTargets.note} is not claimed',
    );

    await controller.close();
    await controller.dispose();
  });

  testWidgets('the note chrome claims its switch and toolbar', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        // A desktop's density: the toolbar is in the row above (#1266).
        theme: ThemeData(visualDensity: VisualDensity.compact),
        home: Scaffold(
          body: NoteView(
            options: const NoteEditorOptions(
              showLineNumbers: true,
              autofocusEditor: false,
            ),
            // The desktop shape: the toolbar sits above the note rather
            // than riding a keyboard that a bare test does not raise.
            toolbarTop: true,
            path: '/notes/a.md',
            services: NoteServices(
              readNote: (_) async => 'plain note body',
              writeNote: (_, _) async {},
            ),
            onEditorKindChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    for (final id in [TourTargets.modeSwitch, TourTargets.toolbar]) {
      expect(tourTargetRect(id), isNotNull, reason: '$id is not claimed');
    }
  });

  testWidgets('the phone shell claims its bar, More, + and Search', (
    tester,
  ) async {
    setSurfaceSize(tester, const Size(390, 844));
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await openLibrary(tester, picker);

    for (final id in [
      TourTargets.tree,
      TourTargets.create,
      TourTargets.search,
      TourTargets.nav,
      TourTargets.more,
    ]) {
      expect(tourTargetRect(id), isNotNull, reason: '$id is not claimed');
    }
    expect(
      tourTargetRect(TourTargets.more),
      tester.getRect(find.byKey(const Key('tab-more'))),
    );
    expect(
      tourTargetRect(TourTargets.search),
      tester.getRect(find.byKey(const Key('phone-search'))),
    );
    // The rail's targets are not here, and the column is the page's.
    expect(tourTargetRect(TourTargets.library), isNull);
    expect(tourTargetRect(TourTargets.column), isNull);

    await controller.close();
    await controller.dispose();
  });
}
