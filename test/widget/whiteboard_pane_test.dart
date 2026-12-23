// The whiteboard surface (#1609): a `.canvas` opens on cards that pan and
// zoom, a text card can be edited and saved, a broken file is shown as text,
// and the zoom and place are remembered in the tab's memento.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/links/library_links.dart';
import 'package:niman/src/links/note_preview_text.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_pane.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/workspace/note_memento.dart';

const _board = '''
{
  "nodes": [
    {"id":"a","type":"text","text":"First card","x":40,"y":40,"width":180,"height":90,"color":"2"},
    {"id":"b","type":"file","file":"Notes/Other.md","x":300,"y":120,"width":220,"height":120},
    {"id":"g","type":"group","label":"Ideas","x":0,"y":0,"width":600,"height":400,"color":"4"}
  ],
  "edges": [
    {"id":"e","fromNode":"a","toNode":"b","label":"so","color":"1"}
  ]
}
''';

final class _Services {
  new({Features features = const Features()})
    : featureListenable = ValueNotifier(features) {
    services = NoteServices(
      features: featureListenable,
      unsavedTracker: tracker,
      onOpenNote: (path, anchor) => opened.add(path),
      linkSource: _Links(),
      saveNote: (path, content, {required editSession, expected}) async {
        saved.add((path, content));
        return null;
      },
      writeNote: (path, content) async {
        saved.add((path, content));
      },
    );
  }

  final ValueNotifier<Features> featureListenable;
  final UnsavedTracker tracker = UnsavedTracker();
  final List<(String, String)> saved = [];
  final List<String> opened = [];
  late final NoteServices services;
}

final class _Links extends Fake implements LibraryLinks {
  @override
  Future<NotePreviewText?> previewText(String path) async =>
      NotePreviewText.of('# Other\n\nThe rest of the note.');
}

Widget _host(WhiteboardPane pane) => MaterialApp(
  home: Scaffold(body: SizedBox(width: 900, height: 600, child: pane)),
);

void main() {
  testWidgets('a whiteboard opens on its cards, previews and arrows', (
    tester,
  ) async {
    final h = _Services();
    addTearDown(h.tracker.dispose);
    await tester.pumpWidget(
      _host(
        WhiteboardPane(
          path: '/lib/Board.canvas',
          libraryPath: 'Board.canvas',
          root: '/lib',
          services: h.services,
          load: () async =>
              WhiteboardRead.read(WhiteboardDocument.parse(_board)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('whiteboard-pane')), findsOne);
    expect(find.byKey(const Key('whiteboard-card-a')), findsOne);
    expect(find.byKey(const Key('whiteboard-card-b')), findsOne);
    expect(find.byKey(const Key('whiteboard-group-g')), findsOne);
    expect(find.text('First card'), findsOne);
    expect(find.textContaining('The rest of the note'), findsOne);
    expect(find.byKey(const Key('whiteboard-arrows')), findsOne);
    // A file card opens its note.
    await tester.tap(find.byKey(const Key('whiteboard-card-b')));
    await tester.pump();
    expect(h.opened, ['Notes/Other.md']);
  });

  testWidgets('a text card is edited and saved through the library', (
    tester,
  ) async {
    final h = _Services();
    addTearDown(h.tracker.dispose);
    await tester.pumpWidget(
      _host(
        WhiteboardPane(
          path: '/lib/Board.canvas',
          libraryPath: 'Board.canvas',
          root: '/lib',
          services: h.services,
          load: () async =>
              WhiteboardRead.read(WhiteboardDocument.parse(_board)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('whiteboard-card-a')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('whiteboard-text-field')),
      'Changed card',
    );
    await tester.tap(find.byKey(const Key('whiteboard-text-save')));
    await tester.pumpAndSettle();
    expect(find.text('Changed card'), findsOne);
    // Saves are debounced; the text reaches the writer.
    await tester.pump(const Duration(milliseconds: 600));
    expect(h.saved, isNotEmpty);
    final text = h.saved.last.$2;
    expect(WhiteboardDocument.parse(text).node('a')!.text, 'Changed card');
    // The rest of the file is still there.
    expect(text, contains('"id":"b"'));
    expect(text, contains('"label":"so"'));
  });

  testWidgets('a broken file is shown as text with its reason and not saved', (
    tester,
  ) async {
    final h = _Services();
    addTearDown(h.tracker.dispose);
    final read = await tester.runAsync(() async {
      return const WhiteboardRead.failed(
        'line 1, column 1: bad JSON',
        text: '{bad',
      );
    });
    await tester.pumpWidget(
      _host(
        WhiteboardPane(
          path: '/lib/Broken.canvas',
          libraryPath: 'Broken.canvas',
          root: '/lib',
          services: h.services,
          load: () async => read!,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('whiteboard-unreadable')), findsOne);
    expect(find.text('line 1, column 1: bad JSON'), findsOne);
    expect(find.text('{bad'), findsOne);
    expect(h.saved, isEmpty);
  });

  testWidgets('with Whiteboards off the file is not a whiteboard surface', (
    tester,
  ) async {
    final h = _Services(
      features: const Features().withSwitch(
        LibraryFeature.whiteboards,
        on: false,
      ),
    );
    addTearDown(h.tracker.dispose);
    await tester.pumpWidget(
      _host(
        WhiteboardPane(
          path: '/lib/Board.canvas',
          libraryPath: 'Board.canvas',
          root: '/lib',
          services: h.services,
          load: () async =>
              WhiteboardRead.read(WhiteboardDocument.parse(_board)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('whiteboard-pane')), findsNothing);
  });

  testWidgets('the place and zoom are handed to the tab memento', (
    tester,
  ) async {
    final h = _Services();
    addTearDown(h.tracker.dispose);
    NoteMemento? kept;
    await tester.pumpWidget(
      _host(
        WhiteboardPane(
          path: '/lib/Board.canvas',
          libraryPath: 'Board.canvas',
          root: '/lib',
          services: h.services,
          initialMemento: const NoteMemento(
            selectionExtent: 4,
            canvasX: 10,
            canvasY: 20,
            canvasZoom: 1.5,
          ),
          onMemento: (memento) => kept = memento,
          load: () async =>
              WhiteboardRead.read(WhiteboardDocument.parse(_board)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('whiteboard-zoom-in')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(kept, isNotNull);
    expect(kept!.canvasZoom, greaterThan(1.5));
    expect(kept!.selectionExtent, 4);
  });
}
