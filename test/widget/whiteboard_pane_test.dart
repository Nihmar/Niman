// The whiteboard surface (#1609): a `.canvas` opens on cards that pan and
// zoom, a text card can be edited and saved, a broken file is shown as text,
// and the zoom and place are remembered in the tab's memento.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/links/library_links.dart';
import 'package:niman/src/links/note_preview_text.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_inline_editor.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_pane.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';
import 'package:niman/src/workspace/note_memento.dart';
import 'package:path/path.dart' as p;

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
  new({
    Features features = const Features(),
    Future<List<String>> Function(String query)? findNotes,
    LibraryLinks? linkSource,
    Future<String> Function(String path)? createMissingNote,
  }) : featureListenable = ValueNotifier(features) {
    services = NoteServices(
      features: featureListenable,
      unsavedTracker: tracker,
      onOpenNote: (path, anchor) => opened.add(path),
      findNotes: findNotes,
      createMissingNote: createMissingNote,
      linkSource: linkSource ?? _Links(),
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
  final List<String> created = [];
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
    // A tap selects the card; a second tap opens its note.
    await tester.tap(find.byKey(const Key('whiteboard-card-b')));
    await tester.pump();
    expect(h.opened, isEmpty);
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
    await tester.pump();
    await tester.tap(find.byKey(const Key('whiteboard-card-a')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('whiteboard-inline-field-a')),
      'Changed card',
    );
    await tester.pump();
    await tester.tapAt(const Offset(5, 5));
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

  testWidgets('a selected card is dragged and resized, snapping to the grid', (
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
    await tester.pump();
    await tester.drag(
      find.byKey(const Key('whiteboard-card-a')),
      const Offset(40, 40),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));
    expect(h.saved, isNotEmpty);
    var node = WhiteboardDocument.parse(h.saved.last.$2).node('a')!;
    expect(node.x, isNot(40));
    expect(node.x % 32, 0);
    expect(node.y % 32, 0);
    // Select again and drag the bottom right handle.
    await tester.tap(find.byKey(const Key('whiteboard-card-a')));
    await tester.pump();
    final handle = find.byKey(const ValueKey('whiteboard-handle-bottomRight'));
    expect(handle, findsOne);
    await tester.drag(handle, const Offset(40, 40));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));
    node = WhiteboardDocument.parse(h.saved.last.$2).node('a')!;
    expect(node.width, greaterThan(180));
    expect(node.height, greaterThan(90));
    expect(node.width % 32, 0);
  });

  testWidgets('delete removes the selected card and undo brings it back', (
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
    await tester.pump();
    await tester.tap(find.byKey(const Key('whiteboard-delete')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('whiteboard-card-a')), findsNothing);
    await tester.pump(const Duration(milliseconds: 600));
    final text = h.saved.last.$2;
    expect(WhiteboardDocument.parse(text).node('a'), isNull);
    expect(WhiteboardDocument.parse(text).edges, isEmpty);
    await tester.tap(find.byKey(const Key('whiteboard-undo')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('whiteboard-card-a')), findsOne);
    await tester.pump(const Duration(milliseconds: 600));
    expect(WhiteboardDocument.parse(h.saved.last.$2).node('a'), isNotNull);
  });

  testWidgets('connect asks for the second card and adds the arrow', (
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
    await tester.pump();
    await tester.tap(find.byKey(const Key('whiteboard-connect')));
    await tester.pump();
    expect(find.byKey(const Key('whiteboard-connect-prompt')), findsOne);
    await tester.tap(find.byKey(const Key('whiteboard-card-b')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('whiteboard-connect-prompt')), findsNothing);
    await tester.pump(const Duration(milliseconds: 600));
    final doc = WhiteboardDocument.parse(h.saved.last.$2);
    expect(doc.edges.length, 2);
    expect(doc.edges.last.fromNode, 'a');
    expect(doc.edges.last.toNode, 'b');
  });

  testWidgets('the selected cards change colour from the bar', (tester) async {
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
    await tester.pump();
    await tester.tap(find.byKey(const Key('whiteboard-color')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('whiteboard-color-3')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));
    final node = WhiteboardDocument.parse(h.saved.last.$2).node('a')!;
    expect(node.color, '3');
  });

  testWidgets('the List shows cards by group and the arrows written out', (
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
    await tester.tap(find.byKey(const Key('whiteboard-list-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('whiteboard-list')), findsOne);
    expect(find.byKey(const Key('whiteboard-list-card-a')), findsOne);
    expect(find.byKey(const Key('whiteboard-list-card-b')), findsOne);
    expect(find.text('so: Other'), findsOne);
    await tester.tap(find.byKey(const Key('whiteboard-list-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('whiteboard-pane')), findsOne);
  });

  testWidgets('a double tap on the empty surface adds a text card', (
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
    await tester.tapAt(const Offset(750, 480));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(const Offset(750, 480));
    await tester.pumpAndSettle();
    expect(find.byType(WhiteboardInlineEditor), findsOne);
  });

  testWidgets('the keyboard moves the selected card with the arrows', (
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
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));
    final node = WhiteboardDocument.parse(h.saved.last.$2).node('a')!;
    expect(node.x, 50);
  });

  testWidgets('a missing note card says so and offers to look for it', (
    tester,
  ) async {
    final h = _Services(linkSource: _MissingLinks());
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
    expect(find.text('Note not found'), findsOne);
    expect(find.text('Look for it'), findsOne);
  });
  testWidgets('a text card turns into a note keeping its id and place', (
    tester,
  ) async {
    late final _Services h;
    h = _Services(
      createMissingNote: (path) async {
        h.created.add(path);
        return 'Cards/First card.md';
      },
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
    await tester.tap(find.byKey(const Key('whiteboard-card-a')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('whiteboard-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('whiteboard-turn-note')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(h.created, ['First card.md']);
    final boardSave = h.saved.lastWhere(
      (entry) => entry.$1 == '/lib/Board.canvas',
      orElse: () => throw StateError('board not saved: ${h.saved}'),
    );
    final doc = WhiteboardDocument.parse(boardSave.$2);
    final card = doc.node('a')!;
    expect(card.type, 'file');
    expect(card.file, 'Cards/First card.md');
    expect(card.x, 40);
    expect(card.y, 40);
    expect(doc.edge('e')!.toNode, 'b');
    expect(doc.edge('e')!.fromNode, 'a');
    await tester.tap(find.byKey(const Key('whiteboard-undo')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('whiteboard-turn-undo-notice')), findsOne);
    await tester.pump(const Duration(milliseconds: 600));
    final undone = WhiteboardDocument.parse(
      h.saved.lastWhere((entry) => entry.$1 == '/lib/Board.canvas').$2,
    ).node('a')!;
    expect(undone.type, 'text');
    expect(undone.text, 'First card');
  });
  testWidgets('a note from the picker is added as a file card', (tester) async {
    final h = _Services(findNotes: (query) async => ['Notes/Other.md']);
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
    await tester.tap(find.byKey(const Key('whiteboard-add-note')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('whiteboard-note-picker')), findsOne);
    // The note already on a card is marked.
    expect(find.byIcon(Icons.check_circle_outline), findsOne);
    await tester.tap(find.byKey(const Key('whiteboard-note-Notes/Other.md')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));
    final doc = WhiteboardDocument.parse(h.saved.last.$2);
    expect(doc.nodes.length, 4);
    expect(doc.nodes.last.file, 'Notes/Other.md');
  });

  testWidgets('a card is moved out of its group from the List', (tester) async {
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
    await tester.tap(find.byKey(const Key('whiteboard-list-toggle')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('whiteboard-list-menu-a')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('whiteboard-list-move-a')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('whiteboard-move-outside')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));
    final node = WhiteboardDocument.parse(h.saved.last.$2).node('a')!;
    expect(node.x, greaterThan(600));
  });
  testWidgets('dragging from a card edge joins it to the card dropped on', (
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
    await tester.pump();
    final handle = find.byKey(
      const ValueKey('whiteboard-connect-handle-right'),
    );
    expect(handle, findsOne);
    await tester.drag(handle, const Offset(190, 95));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));
    final doc = WhiteboardDocument.parse(h.saved.last.$2);
    expect(doc.edges.length, 2);
    expect(doc.edges.last.fromNode, 'a');
    expect(doc.edges.last.toNode, 'b');
  });

  testWidgets('of two cards over each other the last one is on top', (
    tester,
  ) async {
    final h = _Services();
    addTearDown(h.tracker.dispose);
    const over =
        '{"nodes":['
        '{"id":"under","type":"text","text":"Under","x":0,"y":0,'
        '"width":320,"height":160},'
        '{"id":"over","type":"text","text":"Over","x":32,"y":32,'
        '"width":320,"height":160}]}';
    await tester.pumpWidget(
      _host(
        WhiteboardPane(
          path: '/lib/Board.canvas',
          libraryPath: 'Board.canvas',
          root: '/lib',
          services: h.services,
          load: () async => WhiteboardRead.read(WhiteboardDocument.parse(over)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // A place both cards cover: what is seen there is what is taken.
    final place = tester.getCenter(
      find.byKey(const Key('whiteboard-card-under')),
    );
    await tester.tapAt(place);
    await tester.pump();
    await tester.dragFrom(place, const Offset(64, 64));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));
    final doc = WhiteboardDocument.parse(h.saved.last.$2);
    expect(doc.node('under')!.x, 0);
    expect(doc.node('over')!.x, greaterThan(32));
  });

  testWidgets('one pane shown another whiteboard reads that one', (
    tester,
  ) async {
    // The phone has one place for the file on screen, whichever it is.
    final h = _Services();
    addTearDown(h.tracker.dispose);
    final other = _board.replaceFirst('"id":"a"', '"id":"z"');
    final files = {'/lib/Board.canvas': _board, '/lib/Other.canvas': other};
    Widget pane(String path) => _host(
      WhiteboardPane(
        path: path,
        libraryPath: p.basename(path),
        root: '/lib',
        services: h.services,
        load: () async =>
            WhiteboardRead.read(WhiteboardDocument.parse(files[path]!)),
      ),
    );
    await tester.pumpWidget(pane('/lib/Board.canvas'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('whiteboard-card-a')));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);

    await tester.pumpWidget(pane('/lib/Other.canvas'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('whiteboard-card-a')), findsNothing);
    expect(find.byKey(const Key('whiteboard-card-z')), findsOne);
    // The edit of the one before went to its own file.
    expect(h.saved.single.$1, '/lib/Board.canvas');
    expect(WhiteboardDocument.parse(h.saved.single.$2).node('z'), isNull);
  });

  testWidgets('a text kept twice is told, with the name of the whiteboard', (
    tester,
  ) async {
    final h = _Services();
    addTearDown(h.tracker.dispose);
    var file = _board;
    Widget pane(int token) => _host(
      WhiteboardPane(
        path: '/lib/Board.canvas',
        libraryPath: 'Board.canvas',
        root: '/lib',
        services: h.services,
        reloadToken: token,
        load: () async => WhiteboardRead.read(WhiteboardDocument.parse(file)),
      ),
    );
    await tester.pumpWidget(pane(0));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('whiteboard-card-a')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('whiteboard-card-a')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'mine');
    await tester.pump();
    file = setNodeFields(_board, 'a', {'text': 'theirs'});
    await tester.pumpWidget(pane(1));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.whiteboardKeptTwice('Board')), findsOne);
    await tester.pump(const Duration(milliseconds: 600));
    expect(
      WhiteboardDocument.parse(h.saved.last.$2).nodes.map((n) => n.text),
      containsAll(['mine', 'theirs']),
    );
  });
}

final class _MissingLinks extends Fake implements LibraryLinks {
  @override
  Future<NotePreviewText?> previewText(String path) async => null;
}
