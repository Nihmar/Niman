// The unified source pane inside the shell: what the shell does to the note
// has to reach the note, and what reaches the note has to reach the disk. So
// each test ends where a writer's work ends: in the text handed to
// `writeNote`.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/diagram_kind.dart';
import 'package:niman/src/editor/diagram_starters.dart';
import 'package:niman/src/editor/toolbar.dart';
import 'package:niman/src/markdown/edit/cursor_keys.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/ui/cheatsheet/cheatsheet_entries.dart';
import 'package:niman/src/ui/cheatsheet/cheatsheet_screen.dart';
import 'package:niman/src/ui/key_map.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/note_view_handle.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_embedder.dart';

/// A shell-sized note view over the unified source pane.
NoteView _view({
  required Future<String> Function(String) readNote,
  required List<String> writes,
  int reloadToken = 0,
  bool showWysiwyg = false,
  Key? key,
}) => NoteView(
  key: key,
  path: '/notes/a.md',
  options: const NoteEditorOptions(
    showLineNumbers: false,
    autofocusEditor: false,
  ),
  toolbarTop: true,
  showWysiwyg: showWysiwyg,
  services: NoteServices(
    readNote: readNote,
    writeNote: (_, text) async => writes.add(text),
  ),
  reloadToken: reloadToken,
);

Future<void> _pump(WidgetTester tester, NoteView view) async {
  tester.view.physicalSize = const Size(1200, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // Pointer-dense, as a desktop's theme is: the toolbar sits above the
  // note, where these tests press it (#1266).
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(visualDensity: VisualDensity.compact),
      home: Scaffold(body: view),
    ),
  );
  await tester.pumpAndSettle();
}

MarkdownSourceViewState _surface(WidgetTester tester) =>
    tester.state<MarkdownSourceViewState>(find.byType(MarkdownSourceView));

/// Lets the save debounce run out.
Future<void> _settleSave(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}

void main() {
  for (final showWysiwyg in [false, true]) {
    testWidgets('a rebound cursor key moves the caret in the '
        '${showWysiwyg ? 'WYSIWYG' : 'source'} editor (#1404)', (tester) async {
      addTearDown(() => AppKeyMap.current.value = KeyMap.defaults);
      await _pump(
        tester,
        _view(
          readNote: (_) async => 'one two three',
          writes: [],
          showWysiwyg: showWysiwyg,
        ),
      );
      final state = _surface(tester);
      await tester.tap(find.byType(MarkdownSourceView));
      await tester.pump();
      Future<void> press(
        LogicalKeyboardKey key, {
        bool control = false,
        bool alt = false,
      }) async {
        if (control) {
          await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
        }
        if (alt) await tester.sendKeyDownEvent(LogicalKeyboardKey.alt);
        await tester.sendKeyEvent(key);
        if (alt) await tester.sendKeyUpEvent(LogicalKeyboardKey.alt);
        if (control) await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
        await tester.pump();
      }

      state.placeCaret(13);
      await tester.pump();
      await press(LogicalKeyboardKey.arrowLeft, control: true);
      expect(state.selection.extent, 8, reason: 'the shipped key');
      AppKeyMap.current.value = KeyMap.defaults.withCursorBinding(
        CursorKey.wordLeft,
        const SingleActivator(LogicalKeyboardKey.keyJ, alt: true),
      );
      await tester.pump();
      state.placeCaret(13);
      await press(LogicalKeyboardKey.keyJ, alt: true);
      expect(state.selection.extent, 8, reason: 'the new key');
      state.placeCaret(13);
      await press(LogicalKeyboardKey.arrowLeft, control: true);
      expect(state.selection.extent, 13, reason: 'the old key is free');
    });
  }

  testWidgets('a note of tens of megabytes waits for a real pause to save', (
    tester,
  ) async {
    // Its save stalls the window for 0.4 s: after every half-second breath
    // that was typing that stuttered.
    final line = '${List.filled(180, 'word').join(' ')}\n';
    final note = line * 20000;
    expect(note.length, greaterThan(16 << 20));
    final writes = <String>[];
    await _pump(tester, _view(readNote: (_) async => note, writes: writes));
    _surface(tester).select(const SelectionModel(anchor: 0, extent: 4));
    await tester.pump();
    await tester.tap(find.byKey(const Key('toolbar-bold')));
    await tester.pump(const Duration(seconds: 2));
    expect(writes, isEmpty, reason: 'two seconds is not a pause here');
    await tester.pump(const Duration(seconds: 4));
    expect(writes, hasLength(1));
    expect(writes.single, startsWith('**word** word'));
  });

  testWidgets("a pointer's heading menu grows from the toolbar button "
      '(#780)', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        // Pointer-dense, as a desktop's theme is: the picker is a menu.
        theme: ThemeData(visualDensity: VisualDensity.compact),
        home: Scaffold(
          body: _view(readNote: (_) async => 'una riga\n', writes: []),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final button = find.byKey(const Key('toolbar-heading'));
    await tester.tap(button);
    await tester.pumpAndSettle();
    final menu = tester.getRect(find.byKey(const Key('heading-level-sheet')));
    final at = tester.getRect(button);
    // From the button's corner — kept off the window's top edge, the
    // menu's own padding above its rows — not the third of the window down
    // it opened at with no anchor.
    expect(menu.left, closeTo(at.left, 1));
    expect(menu.top, lessThan(at.bottom + 16));
  });

  testWidgets('a toolbar command edits the note and the note is saved', (
    tester,
  ) async {
    final writes = <String>[];
    await _pump(
      tester,
      _view(readNote: (_) async => 'una parola qui', writes: writes),
    );
    _surface(tester).select(const SelectionModel(anchor: 4, extent: 10));
    await tester.pump();
    await tester.tap(find.byKey(const Key('toolbar-bold')));
    await tester.pump();
    expect(_surface(tester).widget.buffer.text, 'una **parola** qui');
    await _settleSave(tester);
    expect(writes, isNotEmpty);
    expect(writes.last, 'una **parola** qui');
  });

  testWidgets('what the keyboard types is what is saved', (tester) async {
    final writes = <String>[];
    final platform = FakeEmbedder(tester, EmbedderProfile.android)..install();
    await _pump(tester, _view(readNote: (_) async => 'ciao', writes: writes));
    _surface(tester).placeCaret(4);
    await tester.tap(find.byType(MarkdownSourceView));
    await tester.pump();
    _surface(tester).placeCaret(4);
    await tester.pump();
    await platform.type(' mondo');
    await platform.backspace();
    await _settleSave(tester);
    expect(writes.last, 'ciao mond');
  });

  testWidgets('a change on disk is adopted, and edits build on it', (
    tester,
  ) async {
    var disk = '- [ ] uno';
    final writes = <String>[];
    await _pump(tester, _view(readNote: (_) async => disk, writes: writes));
    disk = '- [x] uno';
    await _pump(
      tester,
      _view(readNote: (_) async => disk, writes: writes, reloadToken: 1),
    );
    expect(
      _surface(tester).widget.buffer.text,
      '- [x] uno',
      reason: 'the surface shows what the disk now says',
    );
    expect(writes, isEmpty, reason: 'adopting the disk is not an edit');
    _surface(tester)
      ..placeCaret(9)
      ..deleteBackward();
    await _settleSave(tester);
    expect(
      writes.last,
      '- [x] un',
      reason: 'the edit is on the disk text, not on the one it replaced',
    );
  });

  testWidgets('the WYSIWYG opens with what the unified pane holds', (
    tester,
  ) async {
    final writes = <String>[];
    await _pump(tester, _view(readNote: (_) async => 'prima', writes: writes));
    _surface(tester)
      ..placeCaret(5)
      ..replaceText(5, 5, ' e dopo');
    await tester.pump();
    await _pump(
      tester,
      _view(readNote: (_) async => 'prima', writes: writes, showWysiwyg: true),
    );
    expect(
      find.textContaining('prima e dopo', findRichText: true),
      findsWidgets,
      reason: 'the WYSIWYG got the edited text, not the text at load',
    );
    await _settleSave(tester);
    if (writes.isNotEmpty) expect(writes.last, 'prima e dopo');
  });

  testWidgets('the WYSIWYG pane is the unified surface in live mode', (
    tester,
  ) async {
    // Phase 4's wiring (#246): the WYSIWYG pane is the *same* surface in
    // `live` mode — the markers hidden by style and the caret's own
    // revealed. One engine, two modes.
    final writes = <String>[];
    await _pump(
      tester,
      _view(
        readNote: (_) async => '# Titolo\n\ntesto\n',
        writes: writes,
        showWysiwyg: true,
      ),
    );
    expect(
      tester
          .widget<MarkdownSourceView>(find.byType(MarkdownSourceView))
          .look
          .hideMarkers,
      isTrue,
      reason: 'the WYSIWYG pane is live: the markers are hidden',
    );
    // A command from the shell reaches the pane it is looking at, as it does
    // in source mode: the toolbar is the same toolbar over the same surface.
    _surface(tester).select(const SelectionModel(anchor: 0, extent: 8));
    await tester.pump();
    await tester.tap(find.byKey(const Key('toolbar-bold')));
    await tester.pump();
    expect(_surface(tester).widget.buffer.text, '**# Titolo**\n\ntesto\n');
    await _settleSave(tester);
    expect(writes.last, '**# Titolo**\n\ntesto\n');
  });

  testWidgets('an edit made in live mode survives the switch to source', (
    tester,
  ) async {
    // The two modes are one surface over one buffer, so a kind switch hands
    // nothing over — and must hand nothing over: the Quill hand-off this used
    // to run would copy `_wysiwygText`, taken when `live` opened and never
    // updated since, over the writer's edits.
    final writes = <String>[];
    await _pump(
      tester,
      _view(readNote: (_) async => 'prima', writes: writes, showWysiwyg: true),
    );
    _surface(tester)
      ..placeCaret(5)
      ..replaceText(5, 5, ' e dopo');
    await tester.pump();
    await _pump(tester, _view(readNote: (_) async => 'prima', writes: writes));
    expect(
      _surface(tester).widget.buffer.text,
      'prima e dopo',
      reason: 'the source pane is the same buffer, with the edit still in it',
    );
    await _settleSave(tester);
    expect(writes.last, 'prima e dopo');
  });

  testWidgets('the toolbar lights the format the caret is in, in live mode', (
    tester,
  ) async {
    // #246: the pressed state is published by the surface, read off the caret's
    // own line, so the toolbar says what is on where the writer is — the same
    // answer the legacy WYSIWYG gave, from the engine that replaces it.
    final writes = <String>[];
    await _pump(
      tester,
      _view(
        readNote: (_) async => 'a **bold** b\n',
        writes: writes,
        showWysiwyg: true,
      ),
    );
    EditorToolbarButton button() => tester
        .widget<EditorToolbar>(find.byType(EditorToolbar))
        .buttons
        .firstWhere((item) => item.key == const Key('toolbar-bold'));
    expect(button().tooltip, contains('Ctrl+B'), reason: '#712');
    expect(
      button().active,
      isFalse,
      reason: 'the caret is at the start, in the plain word',
    );
    _surface(tester).placeCaret(5);
    await tester.pump();
    expect(button().active, isTrue, reason: 'the caret is inside `**bold**`');
    _surface(tester).placeCaret(0);
    await tester.pump();
    expect(button().active, isFalse, reason: 'and one word back, it is off');
  });

  testWidgets('an example from the cheatsheet lands at the caret (#265)', (
    tester,
  ) async {
    final key = GlobalKey<State<NoteView>>();
    final writes = <String>[];
    await _pump(
      tester,
      NoteView(
        key: key,
        path: '/notes/a.md',
        options: const NoteEditorOptions(
          showLineNumbers: false,
          autofocusEditor: false,
        ),
        showWysiwyg: true,
        services: NoteServices(
          readNote: (_) async => 'una riga\n',
          writeNote: (_, text) async => writes.add(text),
        ),
      ),
    );
    final handle = key.currentState! as NoteViewHandle;
    expect(handle.canInsert, isTrue);
    _surface(tester).placeCaret(3);
    await tester.pump();
    handle.insertAtCaret('**x**');
    await tester.pump();
    expect(_surface(tester).widget.buffer.text, 'una**x** riga\n');
    handle.insertAtCaret('> a\n> b');
    await tester.pump();
    expect(_surface(tester).widget.buffer.text, 'una**x** riga\n\n> a\n> b\n');
  });

  testWidgets('an insert from the cheatsheet window leaves the window the '
      'keyboard: Esc closes it (#772)', (tester) async {
    final key = GlobalKey<State<NoteView>>();
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        // Pointer-dense, as a desktop's theme is: the cheatsheet is a window.
        theme: ThemeData(visualDensity: VisualDensity.compact),
        home: Scaffold(
          body: NoteView(
            key: key,
            path: '/notes/a.md',
            options: const NoteEditorOptions(
              showLineNumbers: false,
              autofocusEditor: true,
            ),
            services: NoteServices(
              readNote: (_) async => 'una riga\n',
              writeNote: (_, _) async {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final handle = key.currentState! as NoteViewHandle;
    _surface(tester).placeCaret(3);
    await tester.pump();
    unawaited(
      showMarkdownCheatsheet(
        key.currentContext!,
        onInsert: handle.insertAtCaret,
      ),
    );
    await tester.pumpAndSettle();
    final window = find.byKey(const Key('cheatsheet-window'));
    expect(window, findsOne);

    await tester.tap(find.byKey(const Key('cheat-emphasis-insert')));
    await tester.pumpAndSettle();
    expect(
      _surface(tester).widget.buffer.text,
      contains(cheatsheetEntries[1].source),
    );
    expect(window, findsOne, reason: 'the window stays for the next example');
    final focused = FocusManager.instance.primaryFocus!.context!;
    expect(
      find.descendant(of: window, matching: find.byWidget(focused.widget)),
      findsWidgets,
      reason: 'the keyboard stays in the window, not in the note behind it',
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(window, findsNothing);
  });

  for (final live in <bool>[false, true]) {
    testWidgets('the table button writes a table, one undo step '
        '(${live ? 'live' : 'source'})', (tester) async {
      // #262: an empty table at the caret, on lines of its own, the caret
      // in its first header cell.
      final writes = <String>[];
      await _pump(
        tester,
        _view(
          readNote: (_) async => 'una riga\n',
          writes: writes,
          showWysiwyg: live,
        ),
      );
      final surface = _surface(tester)..placeCaret(8);
      await tester.pump();
      await tester.tap(find.byKey(const Key('toolbar-table')));
      await tester.pump();
      const table = '|    |    |\n| --- | --- |\n|    |    |';
      expect(surface.widget.buffer.text, 'una riga\n\n$table\n');
      expect(surface.selection.extent, 'una riga\n\n'.length + 2);
      expect(surface.undo(), isTrue);
      expect(surface.widget.buffer.text, 'una riga\n');
    });
  }

  for (final live in <bool>[false, true]) {
    testWidgets('the diagram button asks the kind and writes its starter, '
        'one undo step (${live ? 'live' : 'source'})', (tester) async {
      // #1415: the picker's choice lands at the caret on lines of its own,
      // the starter's first label selected.
      final writes = <String>[];
      await _pump(
        tester,
        _view(
          readNote: (_) async => 'una riga\n',
          writes: writes,
          showWysiwyg: live,
        ),
      );
      final surface = _surface(tester)..placeCaret(8);
      await tester.pump();
      await tester.tap(find.byKey(const Key('toolbar-diagram')));
      await tester.pumpAndSettle();
      // A kind with no builder: its starter goes in as it is.
      await tester.tap(find.byKey(const Key('diagram-kind-classDiagram')));
      await tester.pumpAndSettle();
      final fence = '```mermaid\n${DiagramKind.classDiagram.starter}\n```';
      expect(surface.widget.buffer.text, 'una riga\n\n$fence\n');
      final label = DiagramKind.classDiagram.firstLabel;
      final start = surface.widget.buffer.text.indexOf(label, 9);
      expect(surface.selection.start, start);
      expect(surface.selection.end, start + label.length);
      expect(surface.undo(), isTrue);
      expect(surface.widget.buffer.text, 'una riga\n');
    });

    testWidgets('the diagram button opens the builder of a kind that has one '
        'and Insert writes its fence, one undo step '
        '(${live ? 'live' : 'source'})', (tester) async {
      final writes = <String>[];
      await _pump(
        tester,
        _view(
          readNote: (_) async => 'una riga\n',
          writes: writes,
          showWysiwyg: live,
        ),
      );
      final surface = _surface(tester)..placeCaret(8);
      await tester.pump();
      await tester.tap(find.byKey(const Key('toolbar-diagram')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('diagram-kind-flowchart')));
      await tester.pumpAndSettle();
      // Nothing is written until Insert.
      expect(find.text('New flowchart'), findsOneWidget);
      expect(surface.widget.buffer.text, 'una riga\n');
      await tester.tap(find.byKey(const Key('builder-insert')));
      await tester.pumpAndSettle();
      expect(
        surface.widget.buffer.text,
        startsWith('una riga\n\n```mermaid\nflowchart TD\n'),
      );
      expect(surface.undo(), isTrue);
      expect(surface.widget.buffer.text, 'una riga\n');
    });
  }

  for (final live in <bool>[false, true]) {
    testWidgets('the columns button writes two columns, one undo step '
        '(${live ? 'live' : 'source'})', (tester) async {
      // #729: two equal columns at the caret, on lines of their own, the
      // first column's text selected so typing replaces it.
      final writes = <String>[];
      await _pump(
        tester,
        _view(
          readNote: (_) async => 'una riga\n',
          writes: writes,
          showWysiwyg: live,
        ),
      );
      final surface = _surface(tester)..placeCaret(8);
      await tester.pump();
      await tester.tap(find.byKey(const Key('toolbar-columns')));
      await tester.pump();
      const columns =
          ':::: columns\n::: column\nLeft column\n:::\n\n'
          '::: column\nRight column\n:::\n::::';
      expect(surface.widget.buffer.text, 'una riga\n\n$columns\n');
      const start = 'una riga\n\n:::: columns\n::: column\n';
      expect(surface.selection.start, start.length);
      expect(surface.selection.end, start.length + 'Left column'.length);
      expect(surface.undo(), isTrue);
      expect(surface.widget.buffer.text, 'una riga\n');
    });
  }

  for (final live in <bool>[false, true]) {
    testWidgets('the checkbox list button toggles a task, one undo step '
        '(${live ? 'live' : 'source'})', (tester) async {
      // #263: the toolbar's checkbox list, in both unified modes.
      final writes = <String>[];
      await _pump(
        tester,
        _view(
          readNote: (_) async => 'comprare il latte\n- pane\n',
          writes: writes,
          showWysiwyg: live,
        ),
      );
      EditorToolbarButton button() => tester
          .widget<EditorToolbar>(find.byType(EditorToolbar))
          .buttons
          .firstWhere((item) => item.key == const Key('toolbar-checklist'));
      final surface = _surface(tester)
        ..select(const SelectionModel(anchor: 3, extent: 22));
      await tester.pump();
      expect(button().active, isFalse);
      await tester.tap(find.byKey(const Key('toolbar-checklist')));
      await tester.pump();
      expect(
        surface.widget.buffer.text,
        '- [ ] comprare il latte\n- [ ] pane\n',
      );
      expect(button().active, isTrue, reason: 'the caret is on a task now');
      expect(surface.undo(), isTrue);
      expect(
        surface.widget.buffer.text,
        'comprare il latte\n- pane\n',
        reason: 'the two lines are one step',
      );
    });
  }

  for (final live in <bool>[false, true]) {
    testWidgets('the tools count the list the caret is in '
        '(${live ? 'live' : 'source'})', (tester) async {
      // #246's parity: the tools sheet is the toolbar's, and what it writes
      // goes through the same edit whichever unified mode draws the note. The
      // sheet asks the pane whether there is a list to count, so a pane that
      // answered for the wrong surface would grey the tool out.
      final writes = <String>[];
      await _pump(
        tester,
        _view(
          readNote: (_) async => '- caffè\n- tè\n- caffè\n',
          writes: writes,
          showWysiwyg: live,
        ),
      );
      expect(
        tester
            .widget<MarkdownSourceView>(find.byType(MarkdownSourceView))
            .look
            .hideMarkers,
        live,
      );
      _surface(tester).placeCaret(3);
      await tester.pump();
      await tester.tap(find.byKey(const Key('toolbar-tools')));
      await tester.pumpAndSettle();
      final tool = find.byKey(const Key('editor-tool-countList'));
      expect(
        tester.widget<ListTile>(tool).enabled,
        isTrue,
        reason: 'the note has a list',
      );
      await tester.tap(tool);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tally-apply')));
      await tester.pumpAndSettle();
      final text = _surface(tester).widget.buffer.text;
      expect(text, contains('caffè'));
      expect(text, isNot('- caffè\n- tè\n- caffè\n'), reason: 'counted');
      await _settleSave(tester);
      expect(writes.last, text);
    });
  }

  for (final live in <bool>[false, true]) {
    testWidgets('the tools insert an Eisenhower matrix '
        '(${live ? 'live' : 'source'})', (tester) async {
      // #1139: the matrix goes through the same insertion whichever
      // unified mode draws the note, in the app's language, the caret in
      // the first quadrant — and it is what the note saves.
      final writes = <String>[];
      await _pump(
        tester,
        _view(
          readNote: (_) async => 'una nota\n',
          writes: writes,
          showWysiwyg: live,
        ),
      );
      _surface(tester).placeCaret(9);
      await tester.pump();
      await tester.tap(find.byKey(const Key('toolbar-tools')));
      await tester.pumpAndSettle();
      final tool = find.byKey(const Key('editor-tool-eisenhower'));
      expect(tester.widget<ListTile>(tool).enabled, isTrue);
      await tester.tap(tool);
      await tester.pumpAndSettle();

      final surface = _surface(tester);
      final text = surface.widget.buffer.text;
      expect(
        text,
        'una nota\n\n'
        '|  | ${AppStrings.eisenhowerUrgent} | '
        '${AppStrings.eisenhowerNotUrgent} |\n'
        '| --- | --- | --- |\n'
        '| **${AppStrings.eisenhowerImportant}** |  |  |\n'
        '| **${AppStrings.eisenhowerNotImportant}** |  |  |',
      );
      // The caret is in the first quadrant, ready to type a task.
      expect(
        text.substring(0, surface.selection.extent),
        endsWith('| **${AppStrings.eisenhowerImportant}** | '),
      );
      await _settleSave(tester);
      expect(writes.last, text);
    });
  }

  testWidgets("the handle the palette's command calls writes the matrix "
      '(#1139)', (tester) async {
    // What `AppCommand.insertEisenhower` runs: the shell hands the note
    // `insertEisenhower`, and the note writes it through its editor as one
    // edit.
    final writes = <String>[];
    final key = GlobalKey<State<NoteView>>();
    await _pump(
      tester,
      _view(key: key, readNote: (_) async => 'una nota', writes: writes),
    );
    (key.currentState! as NoteViewHandle).insertEisenhower();
    await tester.pumpAndSettle();
    final text = _surface(tester).widget.buffer.text;
    // A caret at the head of a line puts the block above it, a blank line
    // between the grid and the prose.
    expect(text, startsWith('|  | ${AppStrings.eisenhowerUrgent} | '));
    expect(text, endsWith('\n\nuna nota'));
    expect(
      text,
      contains('| **${AppStrings.eisenhowerNotImportant}** |  |  |'),
    );
    await _settleSave(tester);
    expect(writes.last, text);
  });
}
