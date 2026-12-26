import 'dart:async';
import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/editor/context_menu_items.dart';
import 'package:niman/src/editor/editor_context_menu.dart';
import 'package:niman/src/editor/editor_tool.dart';
import 'package:niman/src/editor/list_indent.dart';
import 'package:niman/src/editor/list_tally.dart';
import 'package:niman/src/editor/list_tally_edit.dart';
import 'package:niman/src/editor/list_window.dart';
import 'package:niman/src/editor/md_editing.dart';
import 'package:niman/src/editor/task_items.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/editor/toolbar_layout.dart';
import 'package:niman/src/links/attachment_embed.dart';
import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/block_scanner.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/surface_controller.dart';
import 'package:niman/src/ui/editor_menu.dart';
import 'package:niman/src/ui/editor_tools_sheet.dart';
import 'package:niman/src/ui/heading_level_sheet.dart';
import 'package:niman/src/ui/list_tally_sheet.dart';
import 'package:niman/src/ui/note_clipboard_link.dart';
import 'package:niman/src/ui/note_diagram_edit.dart';
import 'package:niman/src/ui/note_diagram_insert.dart';
import 'package:niman/src/ui/note_mind_map.dart';
import 'package:niman/src/ui/note_task_items.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The open note's editing commands: what the formatting toolbar, the
/// format keys and the editor's context menu run (T-UI-08, #174, #205,
/// #260), the Tools sheet's (#136) and the image picker's (T-M2-09); the
/// spelling review and the mind-map conversion have collaborators of their
/// own (`NoteSpelling`, `NoteMindMap`).
///
/// Every one goes through the editor surface's own door, as one undoable
/// edit; the note view owns this and hands it the surface, its panes and
/// the settings the commands read, each through a callback read when a
/// command runs.
final class NoteEditCommands {
  /// Commands over the note [surface] holds.
  ///
  /// [focus] gives the editor the keyboard back after a command; [context]
  /// and [mounted] are the note view's, for the sheets and dialogs a
  /// command opens. [canInsert] says whether the note takes an edit at all
  /// (it is loaded, and no kind GUI stands in front of it).
  new({
    required this.surface,
    required this.focus,
    required this.context,
    required this.mounted,
    required this.canInsert,
    required this.text,
    required this.sourceView,
    required this.readView,
    required this.activeFormats,
    required this.linkType,
    required this.notePath,
    required this.indentWidth,
    required this.toolbarLayout,
    required this.pasteAsMarkdown,
    required this.taskItems,
    required this.moveToTasks,
    required this.libraryRoot,
    required this.pickImage,
    required this.importImage,
    required this.onInserted,
    required this.mindMap,
    required this.diagram,
    required this.diagramEdit,
    required this.insertView,
    this.lookUpAction,
    this.pastesPlain = _never,
    this.insertTemplate = _noTemplate,
  });

  static bool _never() => false;

  /// The note on the editor surface, or null before one is open.
  final MarkdownSurfaceController? Function() surface;

  /// Gives the editor the focus back.
  final VoidCallback focus;

  /// The note view's context.
  final BuildContext Function() context;

  /// Whether the note view is still mounted.
  final bool Function() mounted;

  /// Whether the note takes an edit from outside the editor.
  final bool Function() canInsert;

  /// The note's text, joined.
  final String Function() text;

  /// The source pane's state, when it is built.
  final MarkdownSourceViewState? Function() sourceView;

  /// The read pane's state, when it is built.
  final MarkdownReadViewState? Function() readView;

  /// The formats on at the caret: the toolbar's pressed state.
  final ValueListenable<Set<ToolbarItem>> activeFormats;

  /// The link format the link button inserts (settings).
  final LinkType Function() linkType;

  /// The note's path in the library, slash-separated; null for a note
  /// opened from outside one. A Markdown image is linked from its folder.
  final String? Function() notePath;

  /// The indent/outdent width in spaces (settings).
  final int Function() indentWidth;

  /// The toolbar the user arranged (settings).
  final ToolbarLayout Function() toolbarLayout;

  /// Paste as Markdown, for the context menu (#531); null leaves it out.
  final VoidCallback? Function() pasteAsMarkdown;

  /// The note's checkbox items (#1152), for Move to tasks' menu entries.
  final NoteTaskItems taskItems;

  /// Move to tasks, for the context menu and the Tools sheet (#1152); null
  /// leaves it out.
  final VoidCallback? Function() moveToTasks;

  /// Insert template, for the context menu (#1466); null leaves it out.
  final VoidCallback? Function() insertTemplate;

  static VoidCallback? _noTemplate() => null;

  /// The library root images are imported into; null disables insert and
  /// leaves the Image command out of [toolbarActions].
  final String? Function() libraryRoot;

  /// Picks an image file, or null when the pick was cancelled.
  final Future<String?> Function() pickImage;

  /// Imports the picked file at `source` into the library at `root`, and
  /// returns its library-relative path.
  final Future<String> Function(String root, String source) importImage;

  /// Text was inserted from outside the editor (an image): the statistics
  /// and the preview are brought up to date.
  final VoidCallback onInserted;

  /// Look up as the context menu's entry (#1385), read as the menu opens;
  /// null leaves it out.
  final ContextMenuAction? Function()? lookUpAction;

  /// The list-to-mind-map conversion, which the Tools sheet offers.
  final NoteMindMap mindMap;

  /// The Diagram command: its picker and the starter it drops (#1415).
  final NoteDiagramInsert diagram;

  /// The Edit diagram command: the menu entry when the caret is in one
  /// (#1415).
  final NoteDiagramEdit diagramEdit;

  /// The view command: a `view` block made in its editor (#1599); null where
  /// there is no library to look in.
  final VoidCallback? Function() insertView;

  /// Whether the library converts HTML on every paste, which makes the
  /// menu's Paste as Markdown paste the plain text (#1397).
  final bool Function() pastesPlain;

  /// The link button over a line of text with a URL on the clipboard.
  late final NoteClipboardLink clipboardLink = NoteClipboardLink(
    surface: surface,
    canInsert: canInsert,
    activeFormats: activeFormats,
  );

  /// What each toolbar button does. The catalogue and the order live in
  /// `editor/toolbar_item.dart`; the commands stay here, with the
  /// controller they act on.
  Map<ToolbarItem, VoidCallback> toolbarActions() {
    return {
      ToolbarItem.bold: () => _wrapSelection(left: '**', right: '**'),
      ToolbarItem.italic: () => _wrapSelection(left: '*', right: '*'),
      ToolbarItem.strikethrough: () => _wrapSelection(left: '~~', right: '~~'),
      ToolbarItem.highlight: () => _wrapSelection(left: '==', right: '=='),
      ToolbarItem.superscript: () =>
          _wrapSelection(left: '<sup>', right: '</sup>'),
      ToolbarItem.subscript: () =>
          _wrapSelection(left: '<sub>', right: '</sub>'),
      ToolbarItem.underline: () => _wrapSelection(left: '<u>', right: '</u>'),
      ToolbarItem.inlineCode: () => _wrapSelection(left: '`', right: '`'),
      ToolbarItem.inlineMath: () => _wrapSelection(left: r'$', right: r'$'),
      ToolbarItem.link: _insertLink,
      ToolbarItem.embedNote: () => _wrapSelection(left: '![[', right: ']]'),
      ToolbarItem.code: _insertCodeBlock,
      // Without a library to copy into the command is not offered at all.
      if (libraryRoot() != null) ToolbarItem.image: insertImage,
      ToolbarItem.table: () => run(
        (text, selection) => insertTable(text: text, selection: selection),
        // The lines either side: the table keeps a blank line from them.
        context: 1,
      ),
      ToolbarItem.columns: insertColumnsAtCaret,
      ToolbarItem.diagram: () => unawaited(diagram.open()),
      ToolbarItem.view: ?insertView(),
      ToolbarItem.eisenhower: insertEisenhowerMatrixAtCaret,
      ToolbarItem.mathBlock: () =>
          _insertBlockAt(const [r'$$', '', r'$$'], caret: (line: 1, column: 0)),
      ToolbarItem.footnote: _insertFootnote,
      ToolbarItem.rule: () => _insertBlockAt(const ['---']),
      ToolbarItem.heading: _showHeadingDialog,
      ToolbarItem.body: () => run(
        (text, selection) => removeHeading(text: text, selection: selection),
      ),
      for (final item in ToolbarItem.values)
        if (item.headingLevel case final level?)
          item: () => run(
            (text, selection) =>
                setHeading(text: text, selection: selection, level: level),
          ),
      ToolbarItem.list: () => run(
        (text, selection) => toggleBulletList(text: text, selection: selection),
      ),
      ToolbarItem.orderedList: _insertOrderedList,
      ToolbarItem.checklist: () => run(
        (text, selection) => toggleTaskList(text: text, selection: selection),
      ),
      ToolbarItem.quote: () => run(
        (text, selection) => toggleQuote(text: text, selection: selection),
      ),
      ToolbarItem.outdent: () => _indentLines(outdent: true),
      ToolbarItem.indent: () => _indentLines(outdent: false),
      ToolbarItem.tools: () => unawaited(_openTools()),
    };
  }

  /// [markdown] at the caret, as a block that keeps a blank line from the
  /// lines either side: the palette's and the shell's inserts.
  void insertSnippetAtCaret(String markdown) {
    if (!canInsert()) return;
    // A template or an example: words nobody wrote here.
    surface()?.notWritten(
      () => run(
        (text, selection) =>
            insertSnippet(text: text, selection: selection, snippet: markdown),
        context: 1,
      ),
    );
  }

  /// One step more of the note selected, in either editor (#1398): the
  /// palette's Expand selection and its key.
  void expandSelection() {
    final view = sourceView();
    if (view == null) return;
    view.expandSelection();
    focus();
  }

  /// The last Expand selection taken back (#1398).
  void shrinkSelection() {
    final view = sourceView();
    if (view == null) return;
    view.shrinkSelection();
    focus();
  }

  /// Two columns at the caret, on lines of their own, the first column's
  /// text selected (#729): the toolbar's Columns, the palette's Insert
  /// columns.
  void insertColumnsAtCaret() {
    if (!canInsert()) return;
    run(
      (text, selection) => insertColumns(
        text: text,
        selection: selection,
        left: AppStrings.columnsLeft,
        right: AppStrings.columnsRight,
      ),
      // The lines either side: the block keeps a blank line from them.
      context: 1,
    );
  }

  /// An Eisenhower matrix at the caret, in the app's language, the caret
  /// in its first quadrant (#1139): the Tools sheet's Insert Eisenhower
  /// matrix, the Insert menu's and the palette's.
  void insertEisenhowerMatrixAtCaret() {
    if (!canInsert()) return;
    run(
      (text, selection) => insertEisenhowerMatrix(
        text: text,
        selection: selection,
        urgent: AppStrings.eisenhowerUrgent,
        notUrgent: AppStrings.eisenhowerNotUrgent,
        important: AppStrings.eisenhowerImportant,
        notImportant: AppStrings.eisenhowerNotImportant,
      ),
      // The lines either side: the table keeps a blank line from them.
      context: 1,
    );
  }

  /// The toolbar buttons that open a menu, run with the button's place on
  /// screen so a pointer's menu grows from it (#780). A key runs the same
  /// command through [toolbarActions], with no button to grow from.
  Map<ToolbarItem, ValueChanged<Rect?>> toolbarMenus() => {
    ToolbarItem.heading: (anchor) =>
        unawaited(_showHeadingDialog(anchor: anchor)),
    ToolbarItem.tools: (anchor) => unawaited(_openTools(anchor: anchor)),
  };

  /// The toolbar's buttons as context-menu entries (#174): the same
  /// visible items in the same order, the same actions, and the same
  /// pressed state — read when the menu opens, so it is the caret's now.
  List<FormatMenuEntry> formatMenu() {
    final actions = toolbarActions();
    final active = activeFormats.value;
    return [
      for (final item in toolbarLayout().visible)
        if (actions[item] case final action?)
          FormatMenuEntry(
            item: item,
            onPressed: action,
            active: active.contains(item),
          ),
    ];
  }

  /// The unified surface's context menu, grouped (#260): read as it
  /// opens, so its lit entries are the caret's now.
  ContextMenuPart contextMenu() {
    final surface = this.surface();
    var level = 0;
    if (surface != null) {
      final buffer = surface.buffer;
      final line = buffer.lineOf(surface.selection.extent);
      final text = buffer.lineAt(line);
      while (level < text.length && level < 7 && text[level] == '#') {
        level++;
      }
      if (level > 6 || (level < text.length && text[level] != ' ')) level = 0;
    }
    return editorMenu(
      active: activeFormats.value,
      headingLevel: level,
      run: run,
      onImage: libraryRoot() == null ? null : insertImage,
      onFootnote: _insertFootnote,
      onDiagram: () => unawaited(diagram.open()),
      onView: insertView(),
      onEditDiagram: diagramEdit.caretInDiagram
          ? () => unawaited(diagramEdit.editAtCaret())
          : null,
      onPasteMarkdown: pasteAsMarkdown(),
      pastesPlain: pastesPlain(),
      onMoveToTasks: moveToTasks(),
      onInsertTemplate: insertTemplate(),
      moves: moveToTasks() == null
          ? MoveAvailability.none
          : taskItems.availability(),
      lookUp: lookUpAction?.call(),
    );
  }

  /// Runs a Markdown [command] on the source pane on screen.
  ///
  /// It is handed the lines the selection touches, not the note
  /// ([MarkdownSurfaceController.applyLineCommand]).
  void run(
    MarkdownEdit Function(String text, TextSelection selection) command, {
    int context = 0,
    ({int first, int last}) Function(SourceBuffer buffer, int first, int last)?
    reach,
  }) {
    surface()?.applyLineCommand(command, context: context, reach: reach);
    focus();
  }

  /// T-M2-09: pick an image, copy it into the library's attachments
  /// folder, insert a link to it at the caret — in the library's link
  /// format: a wikilink embed by its library path, or a Markdown image
  /// from the note's folder (#1282).
  Future<void> insertImage() async {
    final root = libraryRoot();
    if (root == null) return;
    final source = await pickImage();
    if (source == null || !mounted()) return;
    final relative = await importImage(root, source);
    if (!mounted()) return;
    // Alt text comes from the picked file's name; the link itself is the
    // content-addressed library path, so `photo.png` keeps a readable label.
    final label = p.basenameWithoutExtension(source);
    final snippet = attachmentEmbed(
      relativePath: relative,
      label: label,
      linkType: linkType(),
      note: notePath() ?? '',
    );
    surface()?.replaceSelection(snippet);
    focus();
    onInserted();
  }

  /// The platform's image picker (file_picker).
  static Future<String?> pickImageFile() async {
    // Picker returns [] when canceled: static API (v12).
    final result = await FilePicker.pickFiles(type: FileType.image);
    final file = result.isEmpty ? null : result.first;
    return file?.path;
  }

  /// A footnote cited at the caret, defined under its paragraph, numbered
  /// one past the note's highest (#260).
  void _insertFootnote() {
    final surface = this.surface();
    if (surface != null) {
      final labels = sourceView()?.footnoteLabels;
      final label = nextFootnoteLabel(labels ?? const <String>[]);
      // The caret's paragraph, as far as its first blank line: the lines
      // the definition goes under.
      final buffer = surface.buffer;
      final start = buffer.lineOf(surface.selection.extent);
      var last = start;
      while (last + 1 < buffer.lineCount &&
          last - start < _footnoteReach &&
          buffer.lineAt(last + 1).trim().isNotEmpty) {
        last++;
      }
      surface.applyLineCommand(
        (text, selection) =>
            insertFootnote(text: text, selection: selection, label: label),
        through: last + 1,
      );
      focus();
    }
  }

  /// How far down a paragraph the footnote's definition is looked for a
  /// place under it: a paragraph longer than that has it here.
  static const int _footnoteReach = 2000;

  /// Opens the editor's Tools sheet (#136) and runs whatever was picked.
  ///
  /// The availability is worked out here rather than in the sheet: only
  /// this side knows which surface is showing, and each one finds its
  /// lists its own way.
  Future<void> _openTools({Rect? anchor}) async {
    final move = moveToTasks();
    final moves = move == null
        ? MoveAvailability.none
        : taskItems.availability();
    final tool = await showEditorToolsSheet(
      context(),
      available: <EditorTool>{
        if (_hasListToCount) EditorTool.countList,
        if (mindMap.listAtCaret) EditorTool.mindMap,
        if (moves == MoveAvailability.ready) EditorTool.moveToTasks,
        if (canInsert()) EditorTool.eisenhower,
      },
      reasons: {
        if (moves == MoveAvailability.blocked)
          EditorTool.moveToTasks: AppStrings.moveToTasksHasSubItems,
      },
      hidden: <EditorTool>{if (move == null) EditorTool.moveToTasks},
      anchor: anchor,
    );
    if (!mounted() || tool == null) return;
    switch (tool) {
      case EditorTool.countList:
        await _countList();
      case EditorTool.mindMap:
        mindMap.convert();
      case EditorTool.moveToTasks:
        move?.call();
      case EditorTool.eisenhower:
        insertEisenhowerMatrixAtCaret();
    }
  }

  /// Whether the note has a list the count could run on.
  ///
  /// Asks the pane's own scan rather than reading the note: the tool sheet
  /// lists every tool and greys the ones that cannot run, so this used to
  /// join a 246 MB note and tokenize it every time the sheet opened
  /// (`tallyTargetsIn` builds a whole `HighlightDocument`). The scan is what
  /// the colours are drawn from, and it already knows a list item when it
  /// makes one (see `blockList`).
  bool get _hasListToCount {
    // The pane on screen has the note scanned; a hidden one does not, and
    // then the source pane's own copy is asked for its blocks rather than
    // the text being read again.
    final scanned = sourceView()?.blocks ?? readView()?.blocks;
    final buffer = surface()?.buffer;
    if (scanned != null) return blockList(scanned);
    if (buffer != null) return _listNearTop(buffer);
    return blockList(scannedBlocksOf(text()));
  }

  /// How many lines of a note nobody has scanned are looked at for a list
  /// item: what a frame reads of it (#1357).
  static const int _listLookahead = 4096;

  /// Whether the top of [buffer] holds a list item, scanned here and now for
  /// no more than [_listLookahead] lines — the whole note was a scan on the UI
  /// isolate, which for a long note is what the pane is still reading in the
  /// background. A note longer than that is given the benefit of the doubt:
  /// the count then says there is no list when there is none.
  bool _listNearTop(SourceBuffer buffer) {
    final lines = math.min(buffer.lineCount, _listLookahead);
    final scanner = BlockScanner(buffer, firstLines: lines);
    for (var line = 0; line < lines;) {
      final block = scanner.blockAt(line);
      if (block == null) break;
      if (block.kind == BlockKind.listItem) return true;
      line = block.endLine;
    }
    return buffer.lineCount > lines;
  }

  /// Counts a list into a checklist.
  Future<void> _countList() async {
    final buffer = surface()?.buffer;
    final revision = buffer?.revision;
    final text = this.text();
    final targets = tallyTargetsIn(text);
    if (targets.isEmpty) return;
    final here = tallyTargetAt(text, _caretLine);
    final choice = await showListTallySheet(
      context(),
      candidates: <TallyCandidate>[
        for (final target in targets)
          TallyCandidate(
            rows: target.rows,
            checks: tallyChecksAt(text, target),
            replaces: target.replaces,
          ),
      ],
      initialIndex: here == null
          ? 0
          : targets.indexWhere((t) => t.sourceStart == here.sourceStart),
    );
    if (!mounted() || choice == null) return;
    // The sheet is not modal to the note's text: an outside change adopted
    // while it was open, a sync, an edit from another pane. The tally was
    // worked out on the text read before it, and applied to this one it
    // would put that text back over the change (#1375).
    final now = surface()?.buffer;
    if (!identical(now, buffer) || now?.revision != revision) return;
    final target = targets[choice.index];
    _applyMarkdownEdit(
      applyTally(
        text: text,
        target: target,
        rows: tallyList(
          rows: target.rows,
          cut: choice.cut,
          sort: choice.sort,
          checked: tallyChecksAt(text, target),
        ),
      ),
    );
  }

  /// Applies a pure markdown command's result: the whole text is set
  /// (undoable) and the selection lands where the command put it — inside
  /// the markers for wraps, the same lines for line edits. The editor
  /// keeps its focus (the IME stays up); focus is re-requested
  /// defensively.
  void _applyMarkdownEdit(MarkdownEdit edit) {
    // Through the surface: one undoable edit, the platform told, the save
    // scheduled.
    surface()?.applyEdit(edit.text, edit.selection);
    focus();
  }

  /// The line the command's caret is on (0-based).
  int get _caretLine {
    final surface = this.surface();
    if (surface == null) return 0;
    return surface.buffer.lineOf(surface.selection.anchor);
  }

  void _wrapSelection({required String left, required String right}) {
    run(
      (text, selection) => wrapSelection(
        text: text,
        selection: selection,
        left: left,
        right: right,
      ),
    );
  }

  /// [block] on lines of its own at the caret, which lands at [caret] in it
  /// or after it.
  void _insertBlockAt(List<String> block, {({int line, int column})? caret}) {
    run(
      (text, selection) => insertBlock(
        text: text,
        selection: selection,
        block: block,
        caret: caret,
      ),
      context: 1,
    );
  }

  void _insertCodeBlock() {
    run((text, selection) => codeBlock(text: text, selection: selection));
  }

  /// Inserts a link in the format chosen in settings (wikilink `[[…]]`
  /// or markdown `[…](…)`).
  ///
  /// A line of text selected with a URL on the clipboard becomes a link to
  /// it, in the Markdown format whatever the setting (#1397).
  void _insertLink() {
    if (clipboardLink.offered) {
      unawaited(_linkFromClipboard());
    } else {
      _wrapLink();
    }
  }

  Future<void> _linkFromClipboard() async {
    if (await clipboardLink.insert()) {
      focus();
      onInserted();
    } else {
      _wrapLink();
    }
  }

  void _wrapLink() {
    final markdown = linkType() == LinkType.markdown;
    run(
      (text, selection) => wrapSelection(
        text: text,
        selection: selection,
        left: markdown ? '[' : '[[',
        right: markdown ? '](...)' : ']]',
      ),
    );
  }

  /// Numbers the selected line(s) as an ordered list, or takes the numbers
  /// off when they all have one.
  void _insertOrderedList() {
    run((text, selection) => orderedList(text: text, selection: selection));
  }

  /// Indents (or outdents, [outdent] true) the selected line(s): a list item
  /// to where its list says, any other line by the width chosen in settings
  /// ([indentLines]). It is handed the list block around the selection.
  void _indentLines({required bool outdent}) {
    run(
      (text, selection) => indentLines(
        text: text,
        selection: selection,
        width: indentWidth(),
        outdent: outdent,
      ),
      reach: (buffer, first, last) =>
          listIndentWindow(buffer.lineAt, buffer.lineCount, first, last),
    );
  }

  /// Shows the heading-level picker (H1..H6) and applies the chosen level
  /// to the selected line(s); a pointer's menu grows from [anchor].
  Future<void> _showHeadingDialog({Rect? anchor}) async {
    final level = await showHeadingLevelDialog(context(), anchor: anchor);
    if (level == null) return;
    run(
      (text, selection) =>
          setHeading(text: text, selection: selection, level: level),
    );
  }
}
