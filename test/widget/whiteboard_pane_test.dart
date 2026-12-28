// The whiteboard in its tab (#1609, #1610, #1611): cards, groups and arrows
// drawn and hit in the right order, moved, joined and added with a mouse, with
// fingers and with the keyboard alone, and the bars that do the rest.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/library/note_gone.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/spellcheck/spell_checker.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_file_row.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_pane.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_spelling.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';
import 'package:niman/src/whiteboard/whiteboard_outline.dart';
import 'package:niman/src/workspace/note_memento.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_link_source.dart';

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

Map<String, Object?> _text(
  String id,
  double x,
  double y, {
  double width = 160,
  double height = 96,
}) => {
  'id': id,
  'type': 'text',
  'text': id,
  'x': x,
  'y': y,
  'width': width,
  'height': height,
};

Map<String, Object?> _group(
  String id,
  double x,
  double y,
  double width,
  double height,
) => {
  'id': id,
  'type': 'group',
  'label': id,
  'x': x,
  'y': y,
  'width': width,
  'height': height,
};

String _file(
  List<Map<String, Object?>> nodes, [
  List<Map<String, Object?>> edges = const [],
]) => jsonEncode({'nodes': nodes, 'edges': edges});

/// Knows every word but one.
final class _Wrold implements SpellChecker {
  const new();

  @override
  bool get available => true;

  @override
  bool isCorrect(String word) => word != 'wrold';

  @override
  List<String> suggest(String word) => const ['world'];

  @override
  void dispose() {}
}

/// A whiteboard open in a window of its own, looked at one to one from its
/// origin unless told otherwise.
final class _Board {
  new(
    this.tester,
    this.file, {
    this.touch = false,
    this.size = const Size(1000, 700),
    this.features = const Features(),
    this.missingNotes = false,
    this.memento = const NoteMemento(canvasX: 0, canvasY: 0, canvasZoom: 1),
    this.text = TextScaler.noScaling,
    EditorSpellCheck? spell,
  }) {
    services = NoteServices(
      libraryRoot: '/lib',
      spellCheck: spell,
      features: ValueNotifier(features),
      unsavedTracker: tracker,
      onOpenNote: (path, anchor) => opened.add(path),
      findNotes: (query) async => ['Notes/Other.md'],
      recentFiles: () async => [
        'Trips/Board.canvas',
        'Notes/Costs.md',
        'Notes/Other.md',
      ],
      createMissingNote: (path) async {
        created.add(path);
        return path;
      },
      linkSource: missingNotes
          ? FakeLinkSource()
          : (FakeLinkSource(
              notes: ['Notes/Other.md', 'Notes/Costs.md'],
            )..previews['Notes/Other.md'] = '# Other\n\nThe rest of the note.'),
      readClipboardFiles: () async => copiedFiles,
      importImage: (root, path) async => 'assets/${p.basename(path)}',
      saveNote: (path, content, {required editSession, expected}) async {
        if (missing) throw NoteGoneException(path);
        saved.add((path, content));
        return null;
      },
    );
    addTearDown(tracker.dispose);
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  final WidgetTester tester;
  String file;
  final bool touch;
  final Size size;
  final Features features;
  final bool missingNotes;

  /// The file is no longer there to be written.
  bool missing = false;
  final NoteMemento? memento;
  final TextScaler text;
  final UnsavedTracker tracker = UnsavedTracker();
  final List<(String, String)> saved = [];
  final List<String> opened = [];
  final List<String> created = [];
  final List<NoteMemento> mementos = [];
  late final NoteServices services;
  int reloads = 0;
  String path = '/lib/Trips/Board.canvas';

  /// The path it had, when it was just renamed.
  String? movedFrom;
  String? anchor;
  int anchorRequests = 0;

  /// The path of a row of the tree beside the whiteboard, or null for none.
  String? row;

  /// The files on the clipboard.
  List<String> copiedFiles = const [];

  Widget get _app => MaterialApp(
    theme: ThemeData(
      visualDensity: touch ? VisualDensity.standard : VisualDensity.compact,
      platform: touch ? TargetPlatform.android : TargetPlatform.windows,
    ),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: text),
      child: child!,
    ),
    home: Scaffold(
      body: Column(
        children: [
          if (row case final path?)
            Draggable<List<String>>(
              data: [path],
              dragAnchorStrategy: pointerDragAnchorStrategy,
              feedback: const SizedBox(width: 20, height: 20),
              child: const Text('a row of the tree'),
            ),
          Expanded(child: _pane),
        ],
      ),
    ),
  );

  Widget get _pane => WhiteboardPane(
    path: path,
    libraryPath: p.posix.relative(path, from: '/lib'),
    movedFrom: movedFrom,
    root: '/lib',
    services: services,
    initialMemento: memento,
    initialAnchor: anchor,
    anchorRequests: anchorRequests,
    reloadToken: reloads,
    onMemento: mementos.add,
    load: () async => switch (file) {
      '{bad' => const WhiteboardRead.failed(
        'line 1, column 1: bad JSON',
        text: '{bad',
      ),
      _ => WhiteboardRead.read(WhiteboardDocument.parse(file)),
    },
  );

  Future<void> open() async {
    await tester.pumpWidget(_app);
    await tester.pumpAndSettle();
  }

  /// The file as it is written now; as it was opened when nothing was.
  Future<WhiteboardDocument> read() async {
    // The save's own delay, on the test's clock.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    final boards = saved.where((s) => s.$1.endsWith('.canvas'));
    return WhiteboardDocument.parse(boards.isEmpty ? file : boards.last.$2);
  }

  Offset get _origin =>
      tester.getTopLeft(find.byKey(const Key('whiteboard-background')));

  /// The whiteboard point ([x], [y]) on screen, seen one to one from the
  /// origin.
  Offset at(double x, double y) => _origin + Offset(x, y);

  Future<void> click(double x, double y, {bool settle = true}) async {
    await tester.tapAt(
      at(x, y),
      kind: touch ? PointerDeviceKind.touch : PointerDeviceKind.mouse,
    );
    settle ? await tester.pumpAndSettle() : await tester.pump();
  }

  /// Drags from one point to another in a few steps, as a hand does.
  Future<void> drag(Offset from, Offset to) async {
    final gesture = await tester.startGesture(
      at(from.dx, from.dy),
      kind: touch ? PointerDeviceKind.touch : PointerDeviceKind.mouse,
    );
    final step = (to - from) / 5;
    for (var i = 0; i < 5; i++) {
      await gesture.moveBy(step);
      await tester.pump();
    }
    await gesture.up();
    await tester.pumpAndSettle();
  }

  Future<void> press(String key) async {
    await tester.tap(find.byKey(Key('whiteboard-$key')));
    await tester.pumpAndSettle();
  }

  Future<void> key(LogicalKeyboardKey key, {LogicalKeyboardKey? hold}) async {
    if (hold != null) await tester.sendKeyDownEvent(hold);
    await tester.sendKeyEvent(key);
    if (hold != null) await tester.sendKeyUpEvent(hold);
    await tester.pumpAndSettle();
  }

  /// Answers the one-line question called [name].
  Future<void> answer(String name, String text) async {
    await tester.enterText(find.byKey(Key('whiteboard-$name-field')), text);
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  Finder get handles => find.byWidgetPredicate(
    (w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('whiteboard-handle-'),
  );

  Finder get writing => find.byWidgetPredicate(
    (w) =>
        w is TextField &&
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith(
          'whiteboard-inline-field-',
        ),
  );
}

const LogicalKeyboardKey _ctrl = LogicalKeyboardKey.controlLeft;
const LogicalKeyboardKey _shift = LogicalKeyboardKey.shiftLeft;

void main() {
  /// What the tests put on the clipboard and find there.
  String? clipboard;
  setUp(() {
    clipboard = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            clipboard =
                (call.arguments as Map<Object?, Object?>)['text'] as String?;
          }
          if (call.method == 'Clipboard.getData') {
            return clipboard == null ? null : {'text': clipboard};
          }
          return null;
        });
  });
  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null),
  );

  group('opening', () {
    testWidgets('its cards, previews and arrows are there', (tester) async {
      final board = _Board(tester, _board);
      await board.open();
      expect(find.byKey(const Key('whiteboard-card-a')), findsOne);
      expect(find.byKey(const Key('whiteboard-group-g')), findsOne);
      expect(find.text('First card'), findsOne);
      expect(find.textContaining('The rest of the note'), findsOne);
      expect(find.byKey(const Key('whiteboard-arrows')), findsOne);
      // A tap selects the card; a second tap opens its note.
      await board.press('card-b');
      expect(board.opened, isEmpty);
      await board.press('card-b');
      expect(board.opened, ['Notes/Other.md']);
    });

    testWidgets('a broken file is its text with the reason, never saved', (
      tester,
    ) async {
      final board = _Board(tester, '{bad');
      await board.open();
      expect(find.byKey(const Key('whiteboard-unreadable')), findsOne);
      expect(find.text('line 1, column 1: bad JSON'), findsOne);
      expect(find.text('{bad'), findsOne);
      expect(board.saved, isEmpty);
    });

    testWidgets('with Whiteboards off it is no surface', (tester) async {
      final board = _Board(
        tester,
        _board,
        features: const Features().withSwitch(
          LibraryFeature.whiteboards,
          on: false,
        ),
      );
      await board.open();
      expect(find.byKey(const Key('whiteboard-pane')), findsNothing);
    });

    testWidgets('a note that has gone is said, and chosen again', (
      tester,
    ) async {
      final board = _Board(tester, _board, missingNotes: true);
      await board.open();
      expect(find.text('Note not found'), findsOne);
      await tester.tap(find.text('Look for it'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('whiteboard-note-picker')), findsOne);
    });
  });

  group('the view', () {
    testWidgets('its place and zoom go to the tab, and the file stays', (
      tester,
    ) async {
      final board = _Board(
        tester,
        _board,
        memento: const NoteMemento(
          selectionExtent: 4,
          canvasX: -10,
          canvasY: 20,
          canvasZoom: 1.5,
        ),
      );
      await board.open();
      await board.press('zoom-in');
      await tester.pump(const Duration(milliseconds: 300));
      expect(board.mementos.last.canvasZoom, greaterThan(1.5));
      expect(board.mementos.last.selectionExtent, 4);
      await board.read();
      expect(board.saved, isEmpty);
    });

    testWidgets('the wheel with Ctrl zooms where the pointer is', (
      tester,
    ) async {
      final board = _Board(tester, _file([_text('a', 320, 160)]));
      await board.open();
      final card = find.byKey(const Key('whiteboard-card-a'));
      final corner = tester.getTopLeft(card);
      await tester.sendKeyDownEvent(_ctrl);
      await tester.sendEventToBinding(
        PointerScrollEvent(
          position: corner,
          scrollDelta: const Offset(0, -200),
        ),
      );
      await tester.sendKeyUpEvent(_ctrl);
      await tester.pumpAndSettle();
      expect(tester.getSize(card), const Size(160, 96));
      expect(tester.getRect(card).width, greaterThan(200));
      expect(
        (tester.getTopLeft(card) - corner).distance,
        moreOrLessEquals(0, epsilon: 0.01),
      );
    });

    testWidgets('Fit counts the groups and puts it all in the middle', (
      tester,
    ) async {
      final board = _Board(
        tester,
        _file([_group('far', 3000, 3000, 400, 200), _text('a', 0, 0)]),
      );
      await board.open();
      await board.press('fit');
      await tester.pump(const Duration(milliseconds: 300));
      final kept = board.mementos.last;
      final surface = tester.getSize(
        find.byKey(const Key('whiteboard-background')),
      );
      final right = (3400 - kept.canvasX!) * kept.canvasZoom!;
      final left = (0 - kept.canvasX!) * kept.canvasZoom!;
      expect(left, greaterThanOrEqualTo(48));
      expect(right, lessThanOrEqualTo(surface.width - 48));
      expect(left, moreOrLessEquals(surface.width - right, epsilon: 0.01));
    });

    testWidgets('a link goes to its card, twice when followed twice', (
      tester,
    ) async {
      final board = _Board(
        tester,
        _file([_text('a', 0, 0), _text('z', 4000, 0)]),
      )..anchor = 'z';
      await board.open();
      final card = find.byKey(const Key('whiteboard-card-z'));
      final surface = tester.getRect(
        find.byKey(const Key('whiteboard-background')),
      );
      expect((tester.getCenter(card) - surface.center).distance, lessThan(1));
      expect(board.handles, findsNWidgets(4));
      await board.drag(const Offset(500, 450), const Offset(300, 450));
      expect(
        (tester.getCenter(card) - surface.center).distance,
        greaterThan(100),
      );
      board.anchorRequests++;
      await board.open();
      expect((tester.getCenter(card) - surface.center).distance, lessThan(1));
      // From the List it is the surface that shows it.
      await board.press('list-toggle');
      expect(card, findsNothing);
      board.anchorRequests++;
      await board.open();
      expect((tester.getCenter(card) - surface.center).distance, lessThan(1));
    });

    testWidgets(
      'read again while a text is written, it goes on being written',
      (tester) async {
        final board = _Board(
          tester,
          _file([_text('a', 0, 0), _text('b', 320, 0)]),
        );
        await board.open();
        await board.click(80, 48);
        await board.click(80, 48);
        board
          ..file = _file([_text('a', 0, 0), _text('b', 320, 64)])
          ..reloads += 1;
        await board.open();
        expect(board.writing, findsOne);
        await tester.enterText(board.writing, 'Still here');
        final doc = await board.read();
        expect((doc.node('a')!.text, doc.node('b')!.y), ('Still here', 64));
      },
    );

    testWidgets('read again, it keeps what is selected and drops what went', (
      tester,
    ) async {
      final board = _Board(
        tester,
        _file([_text('a', 0, 0), _text('b', 320, 0)]),
      );
      await board.open();
      await board.click(80, 48);
      expect(board.handles, findsNWidgets(4));
      board
        ..file = _file([_text('a', 32, 0), _text('b', 320, 0)])
        ..reloads += 1;
      await board.open();
      expect(board.handles, findsNWidgets(4));
      board
        ..file = _file([_text('b', 320, 0)])
        ..reloads += 1;
      await board.open();
      expect(board.handles, findsNothing);
      expect(find.byKey(const Key('whiteboard-card-a')), findsNothing);
    });

    testWidgets('one pane shown another whiteboard reads that one', (
      tester,
    ) async {
      // The phone has one place for the file on screen, whichever it is.
      final board = _Board(tester, _file([_text('a', 0, 0)]));
      await board.open();
      await board.click(80, 48);
      await board.key(LogicalKeyboardKey.arrowRight);
      board
        ..path = '/lib/Trips/Other.canvas'
        ..file = _file([_text('z', 0, 0)]);
      await board.open();
      expect(find.byKey(const Key('whiteboard-card-a')), findsNothing);
      expect(find.byKey(const Key('whiteboard-card-z')), findsOne);
      expect(board.handles, findsNothing);
      // The edit of the one before went to its own file.
      expect(board.saved.single.$1, '/lib/Trips/Board.canvas');
      expect(WhiteboardDocument.parse(board.saved.single.$2).node('z'), isNull);
    });

    testWidgets('renamed, it stays as it was, with its undo', (tester) async {
      final board = _Board(tester, _file([_text('a', 0, 0)]));
      await board.open();
      await board.click(80, 48);
      await board.key(LogicalKeyboardKey.arrowRight);
      final before = await board.read();
      expect(before.node('a')!.x, 10);
      board
        ..movedFrom = board.path
        ..path = '/lib/Trips/Way.canvas'
        ..file = board.saved.last.$2;
      await board.open();
      expect(board.handles, findsNWidgets(4));
      await board.press('undo');
      final after = await board.read();
      expect(after.node('a')!.x, 0);
      expect(board.saved.last.$1, '/lib/Trips/Way.canvas');
    });

    testWidgets('a text kept twice is told, with the whiteboard’s name', (
      tester,
    ) async {
      final file = _file([_text('a', 0, 0)]);
      final board = _Board(tester, file);
      await board.open();
      await board.click(80, 48);
      await board.click(80, 48);
      await tester.enterText(board.writing, 'mine');
      await tester.pump();
      board
        ..file = setNodeFields(file, 'a', {'text': 'theirs'})
        ..reloads += 1;
      await board.open();
      expect(find.text(AppStrings.whiteboardKeptTwice('Board')), findsOne);
      expect(
        (await board.read()).nodes.map((n) => n.text),
        containsAll(['mine', 'theirs']),
      );
    });
  });

  group('a text kept twice (#1616)', () {
    /// `a` rewritten here and in the file, `b` moved in the file.
    Future<_Board> twice(
      WidgetTester tester, {
      bool touch = false,
      Size size = const Size(1000, 700),
    }) async {
      final file = _file([_text('a', 0, 100), _text('b', 400, 100)]);
      final board = _Board(tester, file, touch: touch, size: size);
      await board.open();
      if (touch) {
        await tester.tapAt(board.at(80, 148));
        await tester.pumpAndSettle();
        await tester.tapAt(board.at(80, 148));
        await tester.pumpAndSettle();
      } else {
        await board.click(80, 148);
        await board.click(80, 148);
      }
      await tester.enterText(board.writing, 'mine');
      await tester.pump();
      board
        ..file = setNodesFields(file, {
          'a': {'text': 'theirs'},
          'b': {'y': 300},
        })
        ..reloads += 1;
      await board.open();
      return board;
    }

    final chooser = find.byKey(const Key('whiteboard-text-chooser'));
    final button = find.byKey(const Key('whiteboard-texts-twice'));
    Finder option(String name) => find.byWidgetPredicate(
      (widget) => switch (widget.key) {
        ValueKey<String>(:final value) =>
          value.startsWith('whiteboard-twice-a~') && value.endsWith(name),
        _ => false,
      },
    );
    Future<void> save(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('whiteboard-texts-save')));
      await tester.pumpAndSettle();
    }

    testWidgets('the notice asks, and undo gives both back', (tester) async {
      final board = await twice(tester);
      await tester.tap(find.byType(SnackBarAction));
      await tester.pumpAndSettle();
      expect(chooser, findsOne);
      // Where each came from, and what was merged by itself.
      expect(
        find.textContaining(AppStrings.whiteboardFromElsewhere),
        findsWidgets,
      );
      expect(find.text(AppStrings.whiteboardMergedAlready), findsOne);
      expect(find.byKey(const Key('whiteboard-compare-card-b')), findsOne);
      expect(find.byKey(const Key('whiteboard-compare-card-a')), findsNothing);

      await tester.tap(option('second'));
      await tester.pumpAndSettle();
      await save(tester);
      expect((await board.read()).nodes.map((n) => n.text), ['theirs', 'b']);
      expect(button, findsNothing);
      await board.press('undo');
      expect((await board.read()).nodes, hasLength(3));
      expect(button, findsOne);
    });

    testWidgets('left for later it stays at the head, in the List too', (
      tester,
    ) async {
      final board = await twice(
        tester,
        touch: true,
        size: const Size(390, 780),
      );
      await tester.tap(button);
      await tester.pumpAndSettle();
      // Nothing chosen, nothing to save.
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const Key('whiteboard-texts-save')),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.byKey(const Key('whiteboard-texts-later')));
      await tester.pumpAndSettle();
      expect((await board.read()).nodes, hasLength(3));

      await tester.tap(find.byIcon(Icons.view_list_outlined));
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.ensureVisible(option('both'));
      await tester.tap(option('both'));
      await tester.pumpAndSettle();
      await save(tester);
      expect((await board.read()).nodes, hasLength(3));
      expect(button, findsNothing);
    });
  });

  testWidgets('a file that is gone is said at the head, and saved '
      'again', (tester) async {
    final board = _Board(tester, _file([_text('a', 32, 128)]));
    await board.open();
    const gone = Key('whiteboard-gone');
    board.missing = true;
    await board.drag(const Offset(112, 176), const Offset(176, 176));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(board.saved, isEmpty);
    expect(find.byKey(gone), findsOne);
    board.missing = false;
    await tester.tap(find.byKey(gone));
    await tester.pumpAndSettle();
    expect(board.saved, hasLength(1));
    expect(find.byKey(gone), findsNothing);
  });

  group('the spelling of a card', () {
    testWidgets('underlines what no dictionary has, and its menu mends '
        'it', (tester) async {
      final spell = EditorSpellCheck(createChecker: (_) => const _Wrold());
      addTearDown(spell.dispose);
      final board = _Board(
        tester,
        _file([
          {
            ..._text('a', 32, 128),
            'text': 'The wrold `wrold`\n[[wrold]] wrold',
          },
        ]),
        spell: spell,
      );
      await board.open();
      await board.click(112, 176);
      await board.click(112, 176);
      final field = find.byKey(const Key('whiteboard-inline-field-a'));
      final text =
          tester.widget<TextField>(field).controller!
                as WhiteboardTextController
            ..selection = const TextSelection.collapsed(offset: 33);
      // Neither the code nor the link; and the last word is still being typed.
      expect(text.misspelled, const [TextRange(start: 4, end: 9)]);
      text.selection = const TextSelection.collapsed(offset: 6);
      expect(text.misspelled, hasLength(2));
      await tester.pump();
      final state = tester.state<EditableTextState>(
        find.descendant(of: field, matching: find.byType(EditableText)),
      );
      final underlined = <String>[];
      state.renderEditable.text!.visitChildren((span) {
        if (span is TextSpan &&
            span.style?.decorationStyle == TextDecorationStyle.wavy) {
          underlined.add(span.text!);
        }
        return true;
      });
      expect(underlined, ['wrold', 'wrold']);

      // Nothing beside the card: no note is offered.
      expect(
        find.byWidgetPredicate((it) => it is Material && it.elevation == 6),
        findsNothing,
      );
      expect(state.showToolbar(), isTrue);
      await tester.pumpAndSettle();
      await tester.tap(find.text('world'));
      await tester.pumpAndSettle();
      expect(text.text, 'The world `wrold`\n[[wrold]] wrold');
    });
  });

  group('a finger held on a card', () {
    final three = _file([
      _text('a', 32, 128),
      _text('b', 232, 128),
      _text('c', 32, 328),
    ]);
    const chosen = Key('whiteboard-chosen');

    Future<_Board> hold(WidgetTester tester) async {
      final board = _Board(
        tester,
        three,
        touch: true,
        size: const Size(800, 700),
      );
      await board.open();
      await tester.longPressAt(board.at(100, 176));
      await tester.pumpAndSettle();
      return board;
    }

    testWidgets('starts choosing: a tap takes one more, or lets it go', (
      tester,
    ) async {
      final board = await hold(tester);
      expect(find.text(AppStrings.whiteboardChosen(1)), findsOne);
      await board.click(300, 176);
      await board.click(100, 376);
      expect(find.text(AppStrings.whiteboardChosen(3)), findsOne);
      await board.click(100, 376);
      expect(find.text(AppStrings.whiteboardChosen(2)), findsOne);

      // The ones chosen move together, by any of them.
      await board.drag(const Offset(300, 176), const Offset(364, 176));
      final doc = await board.read();
      // By the grid, their distance kept.
      expect([for (final node in doc.nodes) node.x], [88, 288, 32]);

      await board.press('delete');
      expect((await board.read()).nodes.single.id, 'c');
      expect(find.byKey(chosen), findsNothing);
    });

    testWidgets('and the count leaves it, as the last one let go', (
      tester,
    ) async {
      final board = await hold(tester);
      await tester.tap(find.byKey(chosen));
      await tester.pumpAndSettle();
      expect(find.byKey(chosen), findsNothing);
      // A tap selects again, one at a time.
      await board.click(100, 176);
      await board.click(300, 176);
      expect(find.byKey(chosen), findsNothing);
      await tester.longPressAt(board.at(300, 176));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.whiteboardChosen(1)), findsOne);
      await board.click(300, 176);
      expect(find.byKey(chosen), findsNothing);
      expect(find.byKey(const Key('whiteboard-selection-bar')), findsNothing);
    });
  });

  group('the order', () {
    testWidgets('the last card of the file is on top and hit first', (
      tester,
    ) async {
      final board = _Board(
        tester,
        _file([
          _text('under', 32, 32),
          _text('over', 96, 64),
          _group('g', 0, 0, 400, 300),
        ]),
      );
      await board.open();
      await board.click(128, 96);
      await board.press('delete');
      final doc = await board.read();
      expect(doc.node('over'), isNull);
      expect(doc.node('under'), isNotNull);
    });

    testWidgets('a card brought to the front is hit first, then sent back', (
      tester,
    ) async {
      final board = _Board(
        tester,
        _file([_text('under', 32, 32), _text('over', 96, 64)]),
      );
      await board.open();
      await board.click(40, 40);
      await board.press('more');
      await tester.tap(find.text('Bring to front'));
      await tester.pumpAndSettle();
      expect((await board.read()).nodes.last.id, 'under');
      await board.press('more');
      await tester.tap(find.text('Send to back'));
      await tester.pumpAndSettle();
      expect((await board.read()).nodes.first.id, 'under');
    });
  });

  group('arrows', () {
    final joined = _file(
      [_text('a', 32, 128), _text('b', 512, 128)],
      [
        {'id': 'e', 'fromNode': 'a', 'toNode': 'b'},
      ],
    );

    testWidgets('one is selected by its line, labelled, coloured, turned', (
      tester,
    ) async {
      final board = _Board(tester, joined);
      await board.open();
      // From the middle of a's right side to the middle of b's left one.
      await board.click(350, 176);
      await board.press('arrow-label');
      await board.answer('arrow', 'or else');
      await board.press('color');
      await board.press('color-3');
      await board.press('arrow-start');
      await board.press('arrow-end');
      final edge = (await board.read()).edge('e')!;
      expect(edge.label, 'or else');
      expect(edge.color, '3');
      expect(edge.fromEnd, 'arrow');
      expect(edge.toEnd, 'none');
      await board.press('delete');
      final doc = await board.read();
      expect(doc.edges, isEmpty);
      expect(doc.nodes, hasLength(2));
    });

    testWidgets('a finger selects one and deletes it', (tester) async {
      final board = _Board(
        tester,
        joined,
        touch: true,
        size: const Size(800, 700),
      );
      await board.open();
      await board.click(350, 190);
      expect(find.byKey(const Key('whiteboard-arrow-label')), findsOne);
      await board.press('delete');
      expect((await board.read()).edges, isEmpty);
    });

    testWidgets('one dragged from a side is shown, and lands on a side', (
      tester,
    ) async {
      final board = _Board(
        tester,
        _file([_text('a', 32, 128), _text('b', 512, 128)]),
      );
      await board.open();
      await board.click(112, 176);
      final from = tester.getCenter(
        find.byKey(const ValueKey('whiteboard-connect-handle-right')),
      );
      final gesture = await tester.startGesture(
        from,
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(100, 0));
      await tester.pump();
      expect(find.byKey(const Key('whiteboard-pull')), findsOne);
      // Over b, near its top.
      await gesture.moveTo(board.at(590, 134));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('whiteboard-pull')), findsNothing);
      final edge = (await board.read()).edges.single;
      expect(
        (edge.fromNode, edge.fromSide, edge.toNode, edge.toSide),
        ('a', 'right', 'b', 'top'),
      );
    });

    testWidgets('Connect asks for the second card, and can be given up', (
      tester,
    ) async {
      final board = _Board(tester, joined);
      await board.open();
      await board.click(112, 176);
      await board.press('connect');
      expect(find.byKey(const Key('whiteboard-connect-prompt')), findsOne);
      await board.press('connect-cancel');
      expect(find.byKey(const Key('whiteboard-connect-prompt')), findsNothing);
      await board.press('connect');
      await board.click(590, 176);
      expect(find.byKey(const Key('whiteboard-connect-prompt')), findsNothing);
      final edges = (await board.read()).edges;
      expect(edges, hasLength(2));
      expect((edges.last.fromNode, edges.last.toNode), ('a', 'b'));
    });
  });

  group('groups', () {
    final nested = _file([
      _group('outer', 32, 32, 512, 384),
      _group('inner', 64, 128, 256, 224),
      _text('card', 96, 192),
      _text('out', 608, 64),
    ]);

    testWidgets('one is selected by its bare area, named, coloured, resized', (
      tester,
    ) async {
      final board = _Board(tester, nested);
      await board.open();
      await board.click(440, 300);
      await board.press('edit');
      await board.answer('group', 'Week one');
      await board.press('color');
      await board.press('color-5');
      final corner = tester.getCenter(
        find.byKey(const ValueKey('whiteboard-handle-bottomRight')),
      );
      final origin = board.at(0, 0);
      await board.drag(corner - origin, corner - origin + const Offset(64, 32));
      var outer = (await board.read()).node('outer')!;
      expect(outer.label, 'Week one');
      expect(outer.color, '5');
      expect((outer.width, outer.height), (576, 416));
      await board.press('delete');
      final doc = await board.read();
      outer = doc.node('inner')!;
      expect(doc.node('outer'), isNull);
      expect((outer.x, outer.y), (64, 128));
    });

    testWidgets('one moves with all it holds, by mouse, finger and keys', (
      tester,
    ) async {
      for (final touch in [false, true]) {
        final board = _Board(tester, nested, touch: touch);
        await board.open();
        await board.click(440, 60);
        await board.drag(const Offset(440, 300), const Offset(504, 332));
        var doc = await board.read();
        expect((doc.node('outer')!.x, doc.node('outer')!.y), (96, 64));
        expect((doc.node('inner')!.x, doc.node('inner')!.y), (128, 160));
        expect((doc.node('card')!.x, doc.node('card')!.y), (160, 224));
        expect((doc.node('out')!.x, doc.node('out')!.y), (608, 64));
        await board.key(LogicalKeyboardKey.arrowRight);
        doc = await board.read();
        expect(doc.node('outer')!.x, 106);
        expect(doc.node('card')!.x, 170);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a finger on the bare area of one not selected pans', (
      tester,
    ) async {
      final board = _Board(tester, nested, touch: true);
      await board.open();
      final before = tester.getTopLeft(
        find.byKey(const Key('whiteboard-card-card')),
      );
      await board.drag(const Offset(440, 300), const Offset(340, 250));
      final after = tester.getTopLeft(
        find.byKey(const Key('whiteboard-card-card')),
      );
      expect(after.dx, lessThan(before.dx - 60));
      await board.read();
      expect(board.saved, isEmpty);
    });

    testWidgets('a new one goes around what is selected and asks its name', (
      tester,
    ) async {
      final board = _Board(
        tester,
        _file([_text('a', 64, 64), _text('b', 320, 192)]),
      );
      await board.open();
      await board.click(140, 110);
      await tester.sendKeyDownEvent(_ctrl);
      await board.click(400, 240);
      await tester.sendKeyUpEvent(_ctrl);
      await board.press('group');
      await board.answer('group', 'Both');
      final group = (await board.read()).nodes.singleWhere((n) => n.isGroup);
      expect(group.label, 'Both');
      expect((group.x, group.y, group.width, group.height), (32, 32, 480, 288));
      // One step of undo takes it away.
      await board.press('undo');
      expect((await board.read()).nodes, hasLength(2));
    });
  });

  group('dragging', () {
    testWidgets('a card follows the grid while it is dragged, and resized', (
      tester,
    ) async {
      final board = _Board(tester, _file([_text('a', 40, 40)]));
      await board.open();
      final card = find.byKey(const Key('whiteboard-card-a'));
      final gesture = await tester.startGesture(
        board.at(100, 80),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(45, 45));
      await tester.pump();
      // Where it will be let go, before it is.
      expect(tester.getTopLeft(card), board.at(96, 96));
      await gesture.up();
      await tester.pumpAndSettle();
      var node = (await board.read()).node('a')!;
      expect((node.x, node.y), (96, 96));
      await board.drag(const Offset(256, 192), const Offset(300, 230));
      node = (await board.read()).node('a')!;
      expect((node.x, node.y, node.width, node.height), (96, 96, 192, 128));
    });

    testWidgets('several keep their distances: the one held is on the grid', (
      tester,
    ) async {
      final board = _Board(
        tester,
        _file([_text('a', 40, 40), _text('b', 303, 57)]),
      );
      await board.open();
      await board.click(100, 80);
      await tester.sendKeyDownEvent(_shift);
      await board.click(380, 100);
      await tester.sendKeyUpEvent(_shift);
      await board.drag(const Offset(100, 80), const Offset(160, 80));
      final doc = await board.read();
      final (a, b) = (doc.node('a')!, doc.node('b')!);
      expect((a.x, a.y), (96, 32));
      expect((b.x - a.x, b.y - a.y), (263, 17));
    });

    testWidgets('Escape puts back what is being dragged, then deselects', (
      tester,
    ) async {
      final board = _Board(tester, _file([_text('a', 32, 32)]));
      await board.open();
      final card = find.byKey(const Key('whiteboard-card-a'));
      final rest = tester.getTopLeft(card);
      final gesture = await tester.startGesture(
        board.at(100, 80),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(40, 0));
      await gesture.moveBy(const Offset(60, 0));
      await tester.pump();
      expect(tester.getTopLeft(card).dx, greaterThan(rest.dx + 60));
      await board.key(LogicalKeyboardKey.escape);
      expect(tester.getTopLeft(card), rest);
      expect(board.handles, findsNWidgets(4));
      await gesture.moveBy(const Offset(60, 0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(card), rest);
      await board.read();
      expect(board.saved, isEmpty);
      await board.key(LogicalKeyboardKey.escape);
      expect(board.handles, findsNothing);
    });

    testWidgets('Alt frees the card from the grid', (tester) async {
      final board = _Board(tester, _file([_text('a', 40, 40)]));
      await board.open();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await board.drag(const Offset(100, 80), const Offset(145, 95));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      final node = (await board.read()).node('a')!;
      expect((node.x, node.y), (85, 55));
    });

    testWidgets('deleting takes the arrows too, and undo brings all back', (
      tester,
    ) async {
      final board = _Board(tester, _board);
      await board.open();
      await board.press('card-a');
      await board.press('delete');
      var doc = await board.read();
      expect(doc.node('a'), isNull);
      expect(doc.edges, isEmpty);
      await board.press('undo');
      doc = await board.read();
      expect(doc.node('a'), isNotNull);
      expect(doc.edges, hasLength(1));
    });
  });

  group('adding', () {
    testWidgets('a text goes in the middle of what is seen, on the grid', (
      tester,
    ) async {
      final board = _Board(
        tester,
        _file([]),
        memento: const NoteMemento(canvasX: 1000, canvasY: 2000, canvasZoom: 1),
      );
      await board.open();
      expect(find.byKey(const Key('whiteboard-empty')), findsOne);
      final surface = tester.getSize(
        find.byKey(const Key('whiteboard-background')),
      );
      await board.press('tool-text');
      expect(board.writing, findsOne);
      await tester.enterText(board.writing, 'Two more days');
      final node = (await board.read()).nodes.single;
      expect(node.text, 'Two more days');
      expect((node.x % 32, node.y % 32), (0, 0));
      final middle = Offset(node.x + node.width / 2, node.y + node.height / 2);
      expect(
        (middle - const Offset(1000, 2000) - surface.center(Offset.zero))
            .distance,
        lessThan(32),
      );
    });

    testWidgets('a double tap writes a text there, in a group as well', (
      tester,
    ) async {
      final board = _Board(tester, _file([_group('g', 32, 32, 640, 480)]));
      await board.open();
      await board.click(400, 300, settle: false);
      await tester.pump(const Duration(milliseconds: 50));
      await board.click(400, 300);
      expect(board.writing, findsOne);
      final node = (await board.read()).nodes.last;
      expect(node.isText, isTrue);
      expect(
        Rect.fromLTWH(node.x, node.y, node.width, node.height),
        predicate<Rect>((box) => box.contains(const Offset(400, 300))),
      );
    });

    testWidgets('a note of the library, a new note and a page', (tester) async {
      final board = _Board(tester, _file([]));
      await board.open();
      await board.press('tool-note');
      await tester.tap(find.byKey(const Key('whiteboard-note-Notes/Other.md')));
      await tester.pumpAndSettle();
      await board.press('tool-new-note');
      await board.answer('new-note', 'Costs');
      await board.press('tool-link');
      await board.answer('link', 'roads.example');
      final doc = await board.read();
      expect(board.created, ['Trips/Costs.md']);
      expect(
        [for (final node in doc.nodes) node.file ?? node.url],
        ['Notes/Other.md', 'Trips/Costs.md', 'https://roads.example'],
      );
      // None is under another.
      expect({for (final node in doc.nodes) (node.x, node.y)}, hasLength(3));
    });

    testWidgets("the library's files open beside a desktop's surface", (
      tester,
    ) async {
      final board = _Board(tester, _file([]));
      await board.open();
      await board.press('tool-note');
      final panel = find.byKey(const Key('whiteboard-side-panel'));
      expect(panel, findsOne);
      // The files changed last, without the whiteboard itself.
      expect(find.byType(WhiteboardFileRow), findsNWidgets(2));
      Finder rowOf(String path) => find.ancestor(
        of: find.byKey(Key('whiteboard-note-$path')),
        matching: find.byType(WhiteboardFileRow),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(rowOf('Notes/Costs.md')),
      );
      // A finger holds the row first, and so does the test's platform.
      await tester.pump(kLongPressTimeout);
      await gesture.moveTo(board.at(300, 200));
      await tester.pump();
      await gesture.moveTo(board.at(304, 208));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      final node = (await board.read()).nodes.single;
      expect(node.file, 'Notes/Costs.md');
      expect(
        Rect.fromLTWH(node.x, node.y, node.width, node.height),
        predicate<Rect>((box) => box.contains(const Offset(304, 208))),
      );
      // It is marked as there, and the other is chosen with a click.
      expect(
        tester.widget<WhiteboardFileRow>(rowOf('Notes/Costs.md')).here,
        isTrue,
      );
      expect(
        tester.widget<WhiteboardFileRow>(rowOf('Notes/Other.md')).here,
        isFalse,
      );
      await tester.tap(rowOf('Notes/Other.md'));
      await tester.pumpAndSettle();
      expect((await board.read()).nodes, hasLength(2));
      expect(panel, findsOne);
      await board.press('side-panel-close');
      expect(panel, findsNothing);
    });

    testWidgets('where there is no room beside, a dialog asks for the file', (
      tester,
    ) async {
      final board = _Board(
        tester,
        _file([
          {
            'id': 'n',
            'type': 'file',
            // Its name alone, as Obsidian may write it: found, it is marked.
            'file': 'Other.md',
            'x': 32,
            'y': 32,
            'width': 160,
            'height': 96,
          },
        ]),
        size: const Size(560, 700),
      );
      await board.open();
      await board.press('tool-note');
      expect(find.byKey(const Key('whiteboard-side-panel')), findsNothing);
      expect(find.byKey(const Key('whiteboard-note-picker')), findsOne);
      final rows = tester.widgetList<WhiteboardFileRow>(
        find.byType(WhiteboardFileRow),
      );
      expect(
        [for (final row in rows) (row.path, row.here)],
        [('Notes/Costs.md', false), ('Notes/Other.md', true)],
      );
    });

    testWidgets('a pasted address of another kind stays a text', (
      tester,
    ) async {
      final board = _Board(tester, _file([]));
      await board.open();
      for (final (address, isLink) in [
        ('https://roads.example', true),
        ('mailto:teo@roads.example', true),
        ('ftp://roads.example', false),
        ('file:///C:/secret.txt', false),
      ]) {
        clipboard = address;
        await board.key(LogicalKeyboardKey.keyV, hold: _ctrl);
        final node = (await board.read()).nodes.last;
        expect(node.isLink, isLink, reason: address);
        expect(node.isLink ? node.url : node.text, address);
      }
    });

    testWidgets('a row of the tree lands where it is let go', (tester) async {
      final board = _Board(tester, _file([]))..row = 'Notes/Costs.md';
      await board.open();
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('a row of the tree')),
      );
      await gesture.moveTo(board.at(300, 200));
      await tester.pump();
      await gesture.moveTo(board.at(304, 208));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      final node = (await board.read()).nodes.single;
      expect(node.file, 'Notes/Costs.md');
      expect((node.x + node.width / 2 - 304).abs(), lessThanOrEqualTo(16));
      expect((node.y + node.height / 2 - 208).abs(), lessThanOrEqualTo(16));
    });

    testWidgets('files dropped on the window or copied go in the library', (
      tester,
    ) async {
      final folder = Directory.systemTemp.createTempSync('niman_board');
      addTearDown(() => folder.deleteSync(recursive: true));
      final picture = File(p.join(folder.path, 'falls.png'))
        ..writeAsBytesSync([1]);
      final board = _Board(tester, _file([]))..copiedFiles = [picture.path];
      await board.open();
      final pane = tester.state<WhiteboardPaneState>(
        find.byType(WhiteboardPane),
      );
      expect(pane.canAttach, isTrue);
      await tester.runAsync(() => pane.attachFiles([picture.path]));
      await tester.pumpAndSettle();
      // The card is there and selected; moving it has the file written on the
      // test's clock, which the copy was not on.
      await board.key(LogicalKeyboardKey.arrowRight);
      final node = (await board.read()).nodes.single;
      expect(node.file, 'assets/falls.png');
    });

    testWidgets('pasting: a text, an address, cards of a whiteboard', (
      tester,
    ) async {
      final board = _Board(
        tester,
        _file(
          [_text('a', 32, 32), _text('b', 320, 32)],
          [
            {'id': 'e', 'fromNode': 'a', 'toNode': 'b', 'label': 'so'},
          ],
        ),
      );
      await board.open();
      await board.key(LogicalKeyboardKey.keyA, hold: _ctrl);
      await board.key(LogicalKeyboardKey.keyC, hold: _ctrl);
      expect(WhiteboardDocument.parse(clipboard!).nodes, hasLength(2));
      await board.key(LogicalKeyboardKey.keyV, hold: _ctrl);
      var doc = await board.read();
      expect(doc.nodes, hasLength(4));
      expect(doc.edges, hasLength(2));
      expect(doc.hasRepeatedIds, isFalse);
      expect(doc.nodes[3].x - doc.nodes[2].x, 288);
      expect(doc.edges.last.fromNode, doc.nodes[2].id);
      clipboard = 'https://roads.example/north';
      await board.key(LogicalKeyboardKey.keyV, hold: _ctrl);
      clipboard = 'Fill up before the bridge.';
      await board.key(LogicalKeyboardKey.keyV, hold: _ctrl);
      doc = await board.read();
      expect(doc.nodes[4].url, 'https://roads.example/north');
      expect(doc.nodes[5].text, 'Fill up before the bridge.');
      await board.key(LogicalKeyboardKey.keyX, hold: _ctrl);
      doc = await board.read();
      expect(doc.nodes, hasLength(5));
      expect(clipboard, contains('Fill up before the bridge.'));
    });

    testWidgets('a group is cut with what it holds, and pasted once', (
      tester,
    ) async {
      final board = _Board(
        tester,
        _file([
          {
            'id': 'g',
            'type': 'group',
            'x': 0,
            'y': 0,
            'width': 700,
            'height': 500,
          },
          _text('in', 32, 64),
        ]),
      );
      await board.open();
      await board.click(500, 350);
      await board.key(LogicalKeyboardKey.keyX, hold: _ctrl);
      expect((await board.read()).nodes, isEmpty);
      await board.key(LogicalKeyboardKey.keyV, hold: _ctrl);
      expect((await board.read()).nodes, hasLength(2));
    });

    testWidgets('many cards are pasted at the cost of a few, as one step', (
      tester,
    ) async {
      final board = _Board(tester, _file([]));
      await board.open();
      Future<int> paste(int cards) async {
        clipboard = _file(
          [
            for (var i = 0; i < cards; i++)
              _text('c$i', (i % 10) * 200, (i ~/ 10) * 120),
          ],
          [
            for (var i = 0; i < cards ~/ 2; i++)
              {'id': 'e$i', 'fromNode': 'c$i', 'toNode': 'c${i + cards ~/ 2}'},
          ],
        );
        final before = WhiteboardDocument.reads;
        await board.key(LogicalKeyboardKey.keyV, hold: _ctrl);
        return WhiteboardDocument.reads - before;
      }

      final few = await paste(2);
      await board.key(LogicalKeyboardKey.keyZ, hold: _ctrl);
      expect((await board.read()).nodes, isEmpty);
      expect(await paste(60), few);
      var doc = await board.read();
      expect(doc.nodes.map((n) => n.text), [
        for (var i = 0; i < 60; i++) 'c$i',
      ]);
      expect(doc.hasRepeatedIds, isFalse);
      expect(doc.edges, hasLength(30));
      for (final (i, edge) in doc.edges.indexed) {
        expect(edge.fromNode, doc.nodes[i].id);
        expect(edge.toNode, doc.nodes[i + 30].id);
      }
      await board.key(LogicalKeyboardKey.keyZ, hold: _ctrl);
      doc = await board.read();
      expect(doc.nodes, isEmpty);
      expect(doc.edges, isEmpty);
    });

    testWidgets('the colour ticked is the one all the selected have', (
      tester,
    ) async {
      final board = _Board(
        tester,
        _file([
          {..._text('a', 0, 0), 'color': '1'},
          {..._text('b', 200, 0), 'color': '1'},
          _text('c', 400, 0),
        ]),
      );
      await board.open();
      Finder ticked(String color) => find.descendant(
        of: find.byKey(Key('whiteboard-color-$color')),
        matching: find.byIcon(Icons.check),
      );
      await board.click(20, 20);
      await tester.sendKeyDownEvent(_ctrl);
      await board.click(220, 20);
      await tester.sendKeyUpEvent(_ctrl);
      await board.press('color');
      expect(ticked('1'), findsOne);
      expect(ticked('none'), findsNothing);
      await board.press('color-1');

      await tester.sendKeyDownEvent(_ctrl);
      await board.click(420, 20);
      await tester.sendKeyUpEvent(_ctrl);
      await board.press('color');
      expect(find.byIcon(Icons.check), findsNothing);
    });

    testWidgets('several brought to the front keep their order, as one step', (
      tester,
    ) async {
      final file = _file([
        for (final (i, id) in ['a', 'b', 'c', 'd'].indexed)
          _text(id, 32 + i * 200, 96),
      ]);
      final board = _Board(tester, file);
      await board.open();
      await board.click(500, 140);
      await tester.sendKeyDownEvent(_shift);
      await board.click(100, 140);
      await tester.sendKeyUpEvent(_shift);
      await board.press('more');
      await board.press('bring-front');
      expect((await board.read()).nodes.map((n) => n.id), ['b', 'd', 'a', 'c']);
      await board.key(LogicalKeyboardKey.keyZ, hold: _ctrl);
      expect((await board.read()).text, file);
    });

    testWidgets('a text becomes a note, keeping its place and arrows', (
      tester,
    ) async {
      final board = _Board(tester, _board);
      await board.open();
      await board.press('card-a');
      await board.press('more');
      await tester.tap(find.text('Turn into a note'));
      await tester.pumpAndSettle();
      var doc = await board.read();
      expect(board.saved.map((s) => s.$2), contains('First card'));
      var card = doc.node('a')!;
      expect((card.type, card.file), ('file', 'Trips/First card.md'));
      expect((card.x, card.y), (40, 40));
      expect(doc.edge('e')!.fromNode, 'a');
      await board.press('undo');
      expect(find.byKey(const Key('whiteboard-turn-undo-notice')), findsOne);
      doc = await board.read();
      card = doc.node('a')!;
      expect((card.type, card.text), ('text', 'First card'));
    });
  });

  group('the keyboard', () {
    testWidgets('while a text is written its keys are the text’s', (
      tester,
    ) async {
      final board = _Board(tester, _file([_text('a', 32, 32)]));
      await board.open();
      await board.click(100, 80);
      await board.click(100, 80);
      expect(board.writing, findsOne);
      for (final key in [
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowUp,
        LogicalKeyboardKey.delete,
        LogicalKeyboardKey.backspace,
        LogicalKeyboardKey.keyT,
        LogicalKeyboardKey.home,
      ]) {
        await board.key(key);
      }
      await board.key(LogicalKeyboardKey.keyA, hold: _ctrl);
      await board.key(LogicalKeyboardKey.backspace);
      await board.key(LogicalKeyboardKey.keyZ, hold: _ctrl);
      // A press in the text stays in the text.
      await board.click(110, 60);
      expect(board.writing, findsOne);
      final doc = await board.read();
      expect(doc.nodes, hasLength(1));
      expect((doc.node('a')!.x, doc.node('a')!.y), (32, 32));
      // Escape leaves one thing at a time: the text, then the card.
      await board.key(LogicalKeyboardKey.escape);
      expect(board.writing, findsNothing);
      expect(board.handles, findsNWidgets(4));
      await board.key(LogicalKeyboardKey.escape);
      expect(board.handles, findsNothing);
    });

    testWidgets('the arrows move ten units, one with Shift, and undo once', (
      tester,
    ) async {
      final board = _Board(tester, _file([_text('a', 40, 40)]));
      await board.open();
      await board.key(LogicalKeyboardKey.tab);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
      expect((await board.read()).node('a')!.x, 70);
      await board.key(LogicalKeyboardKey.arrowDown, hold: _shift);
      expect((await board.read()).node('a')!.y, 41);
      await board.key(LogicalKeyboardKey.keyZ, hold: _ctrl);
      await board.key(LogicalKeyboardKey.keyZ, hold: _ctrl);
      final node = (await board.read()).node('a')!;
      expect((node.x, node.y), (40, 40));
      await board.key(LogicalKeyboardKey.keyY, hold: _ctrl);
      expect((await board.read()).node('a')!.x, 70);
    });

    testWidgets('Enter opens a note, and Shift+F10 the card’s menu', (
      tester,
    ) async {
      final board = _Board(
        tester,
        _file([
          {
            'id': 'n',
            'type': 'file',
            'file': 'Notes/Other.md',
            'x': 32,
            'y': 32,
            'width': 256,
            'height': 128,
          },
          _text('a', 32, 320),
        ]),
      );
      await board.open();
      await board.key(LogicalKeyboardKey.tab);
      await board.key(LogicalKeyboardKey.enter);
      expect(board.opened, ['Notes/Other.md']);
      await board.key(LogicalKeyboardKey.f10, hold: _shift);
      expect(find.byKey(const Key('whiteboard-menu-delete')), findsOne);
      await board.key(LogicalKeyboardKey.escape);
      expect(find.byKey(const Key('whiteboard-menu-delete')), findsNothing);
      // The menu gave the keyboard back to the surface.
      await board.key(LogicalKeyboardKey.arrowRight);
      expect((await board.read()).node('n')!.x, 42);
    });

    testWidgets('Tab goes in reading order and then out to the bars', (
      tester,
    ) async {
      final board = _Board(
        tester,
        _file([_text('low', 32, 320), _text('high', 32, 32)]),
      );
      await board.open();
      await board.key(LogicalKeyboardKey.tab);
      await board.key(LogicalKeyboardKey.arrowRight);
      var doc = await board.read();
      expect((doc.node('high')!.x, doc.node('low')!.x), (42, 32));
      await board.key(LogicalKeyboardKey.space);
      await board.key(LogicalKeyboardKey.tab);
      await board.key(LogicalKeyboardKey.arrowRight);
      doc = await board.read();
      expect((doc.node('high')!.x, doc.node('low')!.x), (52, 42));
      await board.key(LogicalKeyboardKey.tab);
      final focused = FocusManager.instance.primaryFocus!.context!;
      expect(focused.findAncestorWidgetOfExactType<IconButton>(), isNotNull);
      await board.key(LogicalKeyboardKey.escape);
      await board.key(LogicalKeyboardKey.delete);
      expect((await board.read()).nodes, isEmpty);
    });

    testWidgets('a whiteboard is built from nothing with keys alone', (
      tester,
    ) async {
      final board = _Board(tester, _file([]));
      await board.open();
      // Two texts, the first in a group with a name.
      await board.key(LogicalKeyboardKey.keyT);
      await tester.enterText(board.writing, 'Boots, not trainers');
      await board.key(LogicalKeyboardKey.escape);
      await board.key(LogicalKeyboardKey.keyG);
      await board.answer('group', 'First week');
      await board.key(LogicalKeyboardKey.escape);
      await board.key(LogicalKeyboardKey.keyT);
      await tester.enterText(board.writing, 'Back by the north?');
      await board.key(LogicalKeyboardKey.escape);
      for (var i = 0; i < 3; i++) {
        await board.key(LogicalKeyboardKey.arrowDown);
      }
      // Its colour, from the bar and back.
      await board.key(LogicalKeyboardKey.f6);
      await board.key(LogicalKeyboardKey.tab);
      await board.key(LogicalKeyboardKey.enter);
      await board.key(LogicalKeyboardKey.arrowDown);
      await board.key(LogicalKeyboardKey.enter);
      await board.key(LogicalKeyboardKey.escape);
      // A page and a note.
      await board.key(LogicalKeyboardKey.keyW);
      await board.answer('link', 'roads.example');
      await board.key(LogicalKeyboardKey.keyN);
      await board.key(LogicalKeyboardKey.arrowDown);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      // Back from the library's files.
      await board.key(LogicalKeyboardKey.escape);
      expect(find.byKey(const Key('whiteboard-side-panel')), findsNothing);
      // From the note to the first card before it, and that arrow's label.
      await board.key(LogicalKeyboardKey.keyC);
      await board.key(LogicalKeyboardKey.tab);
      await board.key(LogicalKeyboardKey.tab);
      await board.key(LogicalKeyboardKey.enter);
      await board.key(LogicalKeyboardKey.enter);
      await board.answer('arrow', 'or else');
      // And another, from the first card.
      await board.key(LogicalKeyboardKey.escape);
      await board.key(LogicalKeyboardKey.tab);
      await board.key(LogicalKeyboardKey.keyC);
      await board.key(LogicalKeyboardKey.tab);
      await board.key(LogicalKeyboardKey.enter);
      _expectBuilt(await board.read());
    });

    testWidgets('and again with the mouse', (tester) async {
      final board = _Board(tester, _file([]));
      await board.open();
      Future<void> write(double x, double y, String text) async {
        await board.click(x, y, settle: false);
        await tester.pump(const Duration(milliseconds: 50));
        await board.click(x, y);
        await tester.enterText(board.writing, text);
        await tester.pump();
      }

      await write(200, 200, 'Boots, not trainers');
      await board.click(700, 60);
      await board.click(200, 200);
      await board.press('group');
      await board.answer('group', 'First week');
      await write(700, 200, 'Back by the north?');
      await board.click(700, 500);
      await board.click(700, 200);
      await board.press('color');
      await board.press('color-6');
      await board.press('tool-link');
      await board.answer('link', 'roads.example');
      await board.drag(const Offset(500, 330), const Offset(700, 450));
      await board.press('tool-note');
      await tester.tap(find.byKey(const Key('whiteboard-note-Notes/Other.md')));
      await tester.pumpAndSettle();
      // The note's top point, to the text above on the right.
      final origin = board.at(0, 0);
      Offset side(String name) =>
          tester.getCenter(
            find.byKey(ValueKey('whiteboard-connect-handle-$name')),
          ) -
          origin;
      await board.drag(side('right'), const Offset(700, 200));
      await board.press('arrow-label');
      await board.answer('arrow', 'or else');
      await board.click(200, 200);
      await board.drag(side('right'), const Offset(610, 200));
      _expectBuilt(await board.read());
    });
  });

  group('fingers', () {
    final two = _file([_text('a', 64, 96), _text('b', 64, 320)]);

    testWidgets('one on a card not selected moves the surface', (tester) async {
      final board = _Board(
        tester,
        two,
        touch: true,
        size: const Size(400, 700),
      );
      await board.open();
      final card = find.byKey(const Key('whiteboard-card-a'));
      final before = tester.getTopLeft(card);
      await board.drag(const Offset(140, 140), const Offset(240, 200));
      expect(tester.getTopLeft(card).dx, greaterThan(before.dx + 60));
      await board.read();
      expect(board.saved, isEmpty);
      expect(board.handles, findsNothing);
    });

    testWidgets('a tap selects, a drag moves it alone, a second tap writes', (
      tester,
    ) async {
      final board = _Board(
        tester,
        two,
        touch: true,
        size: const Size(400, 700),
      );
      await board.open();
      await board.click(140, 140);
      expect(board.handles, findsNWidgets(4));
      await board.drag(const Offset(140, 140), const Offset(204, 140));
      final doc = await board.read();
      expect(doc.node('a')!.x, 128);
      expect(doc.node('b')!.x, 64);
      expect(board.writing, findsNothing);
      await board.click(220, 140);
      expect(board.writing, findsOne);
    });

    testWidgets('a second one takes the drag back and zooms, without a jump', (
      tester,
    ) async {
      final board = _Board(
        tester,
        two,
        touch: true,
        size: const Size(400, 700),
      );
      await board.open();
      await board.click(140, 140);
      final card = find.byKey(const Key('whiteboard-card-a'));
      final rest = tester.getRect(card);
      final first = await tester.startGesture(board.at(140, 140));
      await first.moveBy(const Offset(40, 0));
      await first.moveBy(const Offset(40, 0));
      await tester.pump();
      expect(tester.getRect(card).left, greaterThan(rest.left + 30));
      final second = await tester.startGesture(board.at(140, 400), pointer: 7);
      await tester.pump();
      // Back where the file has it, at the zoom it was.
      expect(tester.getRect(card), rest);
      await second.moveBy(const Offset(0, 130));
      await tester.pump();
      expect(tester.getRect(card).width, greaterThan(rest.width * 1.2));
      await second.up();
      await first.moveBy(const Offset(30, 30));
      await first.up();
      await tester.pumpAndSettle();
      await board.read();
      expect(board.saved, isEmpty);
      expect(board.writing, findsNothing);
    });

    testWidgets('two on two cards move neither', (tester) async {
      final board = _Board(
        tester,
        two,
        touch: true,
        size: const Size(400, 700),
      );
      await board.open();
      final first = await tester.startGesture(board.at(140, 140));
      final second = await tester.startGesture(board.at(140, 360), pointer: 7);
      await first.moveBy(const Offset(0, -40));
      await second.moveBy(const Offset(0, 60));
      await tester.pump();
      await first.up();
      await second.up();
      await tester.pumpAndSettle();
      await board.read();
      expect(board.saved, isEmpty);
      expect(board.handles, findsNothing);
    });
  });

  group('the bars', () {
    testWidgets('on a phone the card’s commands take the Add button’s place', (
      tester,
    ) async {
      final board = _Board(
        tester,
        _file([_text('a', 64, 96)]),
        touch: true,
        size: const Size(360, 700),
      );
      await board.open();
      expect(find.byKey(const Key('whiteboard-add')), findsOne);
      await board.click(140, 140);
      expect(find.byKey(const Key('whiteboard-add')), findsNothing);
      for (final name in ['Edit', 'Color', 'Connect', 'Group', 'Delete']) {
        expect(find.text(name), findsOne);
      }
      await board.press('connect');
      expect(find.text('Tap the card it leads to'), findsOne);
      await board.press('connect-cancel');
      await board.click(300, 500);
      await board.press('add');
      await board.press('add-text');
      expect(board.writing, findsOne);
      expect((await board.read()).nodes, hasLength(2));
    });

    testWidgets('each button says what it does, each colour its name', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final board = _Board(tester, _file([_text('a', 64, 96)]));
      await board.open();
      await board.click(140, 140);
      final names = {
        for (final tooltip in tester.widgetList<Tooltip>(find.byType(Tooltip)))
          tooltip.message,
      };
      expect(
        names,
        containsAll([
          'Text',
          'Note or file of the library',
          'New note',
          'Picture or file',
          'Web page',
          'Group',
          'Undo',
          'Redo',
          'Zoom in',
          'Zoom out',
          'Fit to screen',
          'Whiteboard',
          'List',
          'Edit',
          'Color',
          'Connect',
          'Delete',
        ]),
      );
      await board.press('color');
      for (final name in ['Red', 'Yellow', 'Green', 'Cyan', 'Purple']) {
        expect(find.text(name), findsOne);
      }
      await board.press('color-none');
      // Delete in the menu is the error colour, as in every menu.
      await board.press('more');
      final delete = find.byKey(const Key('whiteboard-menu-delete'));
      final scheme = Theme.of(tester.element(delete)).colorScheme;
      expect(
        tester
            .widget<Text>(
              find.descendant(of: delete, matching: find.text('Delete')),
            )
            .style
            ?.color,
        scheme.error,
      );
      expect(
        tester
            .widget<Icon>(
              find.descendant(
                of: delete,
                matching: find.byIcon(Icons.delete_outline),
              ),
            )
            .color,
        scheme.error,
      );
      semantics.dispose();
    });

    testWidgets('they fit a narrow window in every language, letters large', (
      tester,
    ) async {
      addTearDown(AppLanguages.reset);
      for (final touch in [false, true]) {
        final board = _Board(
          tester,
          _file(
            [_text('a', 64, 96), _text('b', 64, 320)],
            [
              {'id': 'e', 'fromNode': 'a', 'toNode': 'b'},
            ],
          ),
          touch: touch,
          size: const Size(360, 720),
          text: const TextScaler.linear(2),
        );
        for (final language in AppLanguages.supported) {
          AppLanguages.choice = language;
          await tester.pumpWidget(const SizedBox());
          await board.open();
          expect(tester.takeException(), isNull, reason: '$language $touch');
          await board.click(140, 140);
          expect(tester.takeException(), isNull, reason: '$language card');
          await board.press('connect');
          expect(tester.takeException(), isNull, reason: '$language connect');
          await board.press('connect-cancel');
          await board.click(144, 256);
          expect(find.byKey(const Key('whiteboard-arrow-label')), findsOne);
          expect(tester.takeException(), isNull, reason: '$language arrow');
        }
      }
    });

    testWidgets('the List is a tap away, and a card moves out of its group', (
      tester,
    ) async {
      final board = _Board(tester, _board);
      await board.open();
      await board.press('list-toggle');
      expect(find.byKey(const Key('whiteboard-list')), findsOne);
      expect(find.text('so: Other'), findsOne);
      await board.press('list-menu-a');
      await board.press('list-move-a');
      await board.press('move-outside');
      expect((await board.read()).node('a')!.x, greaterThan(600));
      await board.press('surface');
      expect(find.byKey(const Key('whiteboard-pane')), findsOne);
    });

    testWidgets('outside the groups is in none: not the larger one, nor the '
        'one beside it', (tester) async {
      final board = _Board(
        tester,
        _file([
          _group('outer', 0, 0, 640, 480),
          _group('inner', 32, 32, 320, 240),
          _group('next', 660, 0, 400, 480),
          _text('a', 64, 64),
        ]),
      );
      await board.open();
      await board.press('list-toggle');
      await board.press('list-menu-a');
      await board.press('list-move-a');
      await board.press('move-outside');
      final doc = await board.read();
      expect(WhiteboardOutline.of(doc.nodes).groupOf('a'), isNull);
      expect((doc.node('a')!.x, doc.node('a')!.y), (1108, 48));
    });

    testWidgets('a group is renamed, added to and deleted from the List', (
      tester,
    ) async {
      final board = _Board(tester, _file([_group('g', 32, 32, 640, 480)]));
      await board.open();
      await board.press('list-toggle');
      await board.press('list-menu-g');
      await board.press('list-rename-g');
      await board.answer('group', 'Costs');
      expect((await board.read()).node('g')!.label, 'Costs');

      await board.press('list-menu-g');
      await board.press('list-add-g');
      await board.press('add-webPage');
      await board.answer('link', 'roads.example');
      final doc = await board.read();
      final page = doc.nodes.last;
      expect(page.url, 'https://roads.example');
      expect(WhiteboardOutline.of(doc.nodes).groupOf(page.id)?.id, 'g');

      await board.press('list-menu-g');
      await board.press('list-delete-g');
      expect((await board.read()).nodes.single.id, page.id);
    });

    testWidgets('a text written from the List outlives a tap outside', (
      tester,
    ) async {
      final board = _Board(tester, _board);
      await board.open();
      await board.press('list-toggle');
      Future<void> write(String text) async {
        await board.press('list-menu-a');
        await board.press('list-edit-a');
        await tester.enterText(
          find.byKey(const Key('whiteboard-text-field')),
          text,
        );
        await tester.pump();
      }

      await write('Rewritten');
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('whiteboard-text-dialog')), findsNothing);
      expect((await board.read()).node('a')!.text, 'Rewritten');

      await write('Given up');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect((await board.read()).node('a')!.text, 'Rewritten');
    });

    testWidgets('a card whose id is repeated says why it does not change', (
      tester,
    ) async {
      final board = _Board(
        tester,
        _file([_text('a', 0, 0), _text('a', 0, 200)]),
      );
      await board.open();
      final said = find.text(AppStrings.whiteboardIdTwice);
      Future<void> gone() async {
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(said, findsNothing);
      }

      await board.click(20, 20);
      await board.click(20, 20);
      expect(board.writing, findsNothing);
      expect(said, findsOne);
      await gone();
      await board.drag(const Offset(20, 20), const Offset(120, 20));
      expect(said, findsOne);
      await gone();
      await board.press('list-toggle');
      await tester.tap(find.byKey(const Key('whiteboard-list-menu-a')).first);
      await tester.pumpAndSettle();
      await board.press('list-edit-a');
      expect(find.byKey(const Key('whiteboard-text-dialog')), findsNothing);
      expect(said, findsOne);
      await board.read();
      expect(board.saved, isEmpty);
    });

    testWidgets('a text changed in the file while its dialog is open is not '
        'lost', (tester) async {
      Future<_Board> meanwhile(String was, String here, String there) async {
        final file = _file([_text('a', 0, 0)]);
        final before = setNodeFields(file, 'a', {'text': was});
        final board = _Board(tester, before);
        await board.open();
        await board.press('list-toggle');
        await board.press('list-menu-a');
        await board.press('list-edit-a');
        await tester.enterText(
          find.byKey(const Key('whiteboard-text-field')),
          here,
        );
        board
          ..file = setNodeFields(before, 'a', {'text': there})
          ..reloads += 1;
        await board.open();
        await board.press('text-save');
        return board;
      }

      final apart = await meanwhile(
        'one\n\ntwo\n\nthree',
        'ONE\n\ntwo\n\nthree',
        'one\n\ntwo\n\nTHREE',
      );
      expect((await apart.read()).nodes.single.text, 'ONE\n\ntwo\n\nTHREE');
      await tester.pumpWidget(const SizedBox());

      final same = await meanwhile('was', 'mine', 'theirs');
      expect(
        (await same.read()).nodes.map((n) => n.text),
        unorderedEquals(['mine', 'theirs']),
      );
      expect(find.text(AppStrings.whiteboardKeptTwice('Board')), findsOne);
    });
  });
}

/// The whiteboard of the mockup: a named group round a text, another text with
/// a colour, a page, a note, and two arrows, one with a label.
void _expectBuilt(WhiteboardDocument doc) {
  final group = doc.nodes.singleWhere((n) => n.isGroup);
  final texts = doc.nodes.where((n) => n.isText).toList();
  expect(group.label, 'First week');
  expect(texts.map((n) => n.text), [
    'Boots, not trainers',
    'Back by the north?',
  ]);
  expect(
    Rect.fromLTWH(
      group.x,
      group.y,
      group.width,
      group.height,
    ).contains(Offset(texts.first.x + 10, texts.first.y + 10)),
    isTrue,
  );
  expect(texts.last.color, isNotNull);
  expect(doc.nodes.where((n) => n.isLink).single.url, 'https://roads.example');
  expect(doc.nodes.where((n) => n.isFile).single.file, 'Notes/Other.md');
  expect(doc.edges, hasLength(2));
  expect(doc.edges.map((e) => e.label), contains('or else'));
}
