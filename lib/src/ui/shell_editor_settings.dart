/// The library settings the shell paints with (issue #100, split out of
/// `shell.dart`): fourteen loose fields and the eighty-line read that
/// filled them, now one value the shell holds and swaps.
///
/// They are per library and refresh on session events — the settings
/// screen calls `notify()` after a change — so an open editor picks a
/// change up without the note being reopened. Holding them as one value
/// is what makes that cheap to check: the shell rebuilds only when the
/// value it holds is not the value it just read.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/editor/note_column.dart';
import 'package:niman/src/editor/toolbar_layout.dart';
import 'package:niman/src/library/new_item_folder.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/lint/lint_rule.dart';
import 'package:niman/src/ui/note_editor_options.dart';

/// What the shell needs to know about the open library to draw it.
@immutable
final class ShellEditorSettings {
  /// Creates a settings value; every field defaults to what a library
  /// that has never been configured reads back as.
  const new({
    this.lineNumbers = true,
    this.noteColumn = const NoteColumn(),
    this.typewriter = false,
    this.autofocusEditor = false,
    this.editorKind = EditorKind.source,
    this.editorsEnabled = const {EditorKind.source, EditorKind.wysiwyg},
    this.linkType = LinkType.wikilink,
    this.newItemLocation = NewItemLocation.openNoteFolder,
    this.attachmentsFolder = defaultAttachmentsFolder,
    this.templateFolder = defaultTemplateFolder,
    this.indentWidth = 2,
    this.sourceFont = defaultSourceFont,
    this.treeSort = TreeSort.nameAsc,
    this.treeView = TreeView.list,
    this.treeBoxes = false,
    this.treeWidth = defaultTreeWidth,
    this.dockWidth = defaultDockWidth,
    this.toolbarLayout = ToolbarLayout.defaults,
    this.tidyOnClose = true,
    this.cascadeChecklist = true,
    this.linkPreview = true,
    this.frontmatterPanel = true,
    this.frontmatterPanelInSource = true,
    this.lintRulesOff = LintRule.offByDefaultIds,
    this.findOptions = '',
    this.convertHtmlOnPaste = false,
    this.smartTypography = false,
  });

  /// What the shell shows before the first read lands.
  static const ShellEditorSettings defaults = ShellEditorSettings();

  /// Whether the editor shows the row-number column.
  final bool lineNumbers;

  /// Where the note's text sits across its pane (issue #171).
  final NoteColumn noteColumn;

  /// Whether the caret's row keeps to the middle of the editor (#70).
  final bool typewriter;

  /// Whether opening a note raises the keyboard.
  final bool autofocusEditor;

  /// Which editor the library writes in (T-WYS-05).
  final EditorKind editorKind;

  /// Which editors the library offers (T-WYS-03): both, or one alone.
  /// The note's status row switches editors only when both are on.
  final Set<EditorKind> editorsEnabled;

  /// What the editor's link button inserts.
  final LinkType linkType;

  /// Where a dead link's new note lands (issue #78).
  final NewItemLocation newItemLocation;

  /// The folder new attachments are copied into (issue #56).
  final String attachmentsFolder;

  /// The folder of the library's templates, whose notes have their
  /// commands coloured in the source.
  final String templateFolder;

  /// Spaces added per indent level.
  final int indentWidth;

  /// The face the source editor is set in (issue #259).
  final SourceFont sourceFont;

  /// The library tree's sort order (T-UI-03).
  final TreeSort treeSort;

  /// How the Files pane shows a folder on this device (#727).
  final TreeView treeView;

  /// Whether a desktop's Files list shows a check box on every row (#1549).
  final bool treeBoxes;

  /// The tree pane's width in the wide layout, dragged and persisted per
  /// library (T-PP-21).
  final double treeWidth;

  /// The right dock's width, dragged and persisted like [treeWidth]
  /// (#297).
  final double dockWidth;

  /// The editor toolbar the user arranged (T-TB-04).
  final ToolbarLayout toolbarLayout;

  /// Whether a note edited and then closed has its Markdown tidied, as
  /// the "Tidy the Markdown" command does.
  final bool tidyOnClose;

  /// Whether ticking a checklist item also ticks the tasks nested under it
  /// (#326).
  final bool cascadeChecklist;

  /// Whether hovering a link previews the note it points at (#846).
  final bool linkPreview;

  /// Whether a note's properties panel shows above it (#157).
  final bool frontmatterPanel;

  /// Whether source mode shows the properties panel too.
  final bool frontmatterPanelInSource;

  /// The #72 rules turned off, by id; see [lintRules] for the ones that
  /// run.
  final Set<String> lintRulesOff;

  /// The find bar's toggles that are on, as this device keeps them (#1394).
  final String findOptions;

  /// Whether a plain paste of a web page's HTML goes in as Markdown (#1397).
  final bool convertHtmlOnPaste;

  /// Whether typing sets quotes, dashes and ellipses typographically
  /// (#1469).
  final bool smartTypography;

  /// What of these the note views take (#1257).
  NoteEditorOptions get noteOptions => NoteEditorOptions(
    showLineNumbers: lineNumbers,
    autofocusEditor: autofocusEditor,
    noteColumn: noteColumn,
    linkType: linkType,
    newItemLocation: newItemLocation,
    attachmentsFolder: attachmentsFolder,
    templateFolder: templateFolder,
    indentWidth: indentWidth,
    sourceFont: sourceFont,
    toolbarLayout: toolbarLayout,
    typewriter: typewriter,
    cascadeChecklist: cascadeChecklist,
    frontmatterPanel: frontmatterPanel,
    frontmatterPanelInSource: frontmatterPanelInSource,
    linkPreview: linkPreview,
    findOptions: findOptions,
    convertHtmlOnPaste: convertHtmlOnPaste,
    smartTypography: smartTypography,
  );

  /// The rules a tidy applies: every rule but the ones turned off.
  Set<LintRule> get lintRules => <LintRule>{
    for (final rule in LintRule.values)
      if (!lintRulesOff.contains(rule.id)) rule,
  };

  /// Reads the open library's settings.
  ///
  /// Two of them are answered rather than reported: an `editorsEnabled`
  /// a hand-edited file left empty reads back as both editors, the way
  /// the store reads it, and an `editorKind` the settings screen has
  /// since switched off falls back to an editor the library still
  /// offers — better than stranding the note on a surface that is gone.
  static Future<ShellEditorSettings> read(LibrarySession session) async {
    // The reads go out together, not one after another (#362): the mount
    // path awaited nineteen settings in sequence, and each await is a turn
    // of the event loop between the mount and the frame the settings land
    // in. Every one is started before the first is awaited.
    final ops = session.ops;
    final settings = session.librarySettings;
    final head = (
      settings.lineNumbersEnabled,
      settings.readableLineLength,
      settings.noteColumnWidth,
      settings.typewriter,
      settings.editorAutofocusEnabled,
      settings.linkType,
      settings.newItemLocation,
      settings.indentWidth,
      settings.sourceFont,
    ).wait;
    // Started here with the rest, awaited below: a record's `wait` covers
    // nine futures, and this one makes the group ten (#157).
    final panel = settings.frontmatterPanel;
    final panelInSource = settings.frontmatterPanelInSource;
    final preview = settings.linkPreview;
    final findOptions = settings.findOptions;
    final htmlOnPaste = settings.convertHtmlOnPaste;
    final typography = settings.smartTypography;
    final body = (
      settings.treeSort,
      settings.treeWidth,
      settings.dockWidth,
      settings.editorToolbar,
      settings.tidyOnClose,
      settings.cascadeChecklist,
      settings.lintRulesOff,
      settings.editorKind,
      settings.enabledEditors,
    ).wait;
    // Started with the rest, awaited below: a record's `wait` covers nine
    // futures, and this one makes the group ten (#727).
    final treeView = settings.treeView;
    final treeBoxes = settings.treeBoxes;
    final folders = (
      ops?.attachmentsFolder ?? Future<String>.value(defaultAttachmentsFolder),
      ops?.templateFolder ?? Future<String>.value(defaultTemplateFolder),
    ).wait;
    final (
      lineNumbers,
      readableLineLength,
      noteColumnWidth,
      typewriter,
      autofocus,
      linkType,
      newItemLocation,
      indentWidth,
      sourceFont,
    ) = await head;
    final (
      treeSort,
      treeWidth,
      dockWidth,
      toolbar,
      tidyOnClose,
      cascadeChecklist,
      lintRulesOff,
      editorKind,
      editorsEnabled,
    ) = await body;
    final (attachmentsFolder, templateFolder) = await folders;
    final frontmatterPanel = await panel;
    final frontmatterPanelInSource = await panelInSource;
    final linkPreview = await preview;
    final find = await findOptions;
    final convertHtml = await htmlOnPaste;
    final smart = await typography;
    final enabled = editorsEnabled.isEmpty
        ? const {EditorKind.source, EditorKind.wysiwyg}
        : editorsEnabled;
    return ShellEditorSettings(
      lineNumbers: lineNumbers,
      noteColumn: NoteColumn(
        enabled: readableLineLength,
        width: noteColumnWidth,
      ),
      typewriter: typewriter,
      autofocusEditor: autofocus,
      editorKind: enabled.contains(editorKind)
          ? editorKind
          : enabled.contains(EditorKind.source)
          ? EditorKind.source
          : EditorKind.wysiwyg,
      editorsEnabled: {...enabled},
      linkType: linkType,
      newItemLocation: newItemLocation,
      attachmentsFolder: attachmentsFolder,
      templateFolder: templateFolder,
      indentWidth: indentWidth,
      sourceFont: sourceFont,
      treeSort: treeSort,
      treeView: await treeView,
      treeBoxes: await treeBoxes,
      treeWidth: treeWidth,
      dockWidth: dockWidth,
      toolbarLayout: ToolbarLayout.parse(toolbar),
      tidyOnClose: tidyOnClose,
      cascadeChecklist: cascadeChecklist,
      linkPreview: linkPreview,
      frontmatterPanel: frontmatterPanel,
      frontmatterPanelInSource: frontmatterPanelInSource,
      lintRulesOff: lintRulesOff,
      findOptions: find,
      convertHtmlOnPaste: convertHtml,
      smartTypography: smart,
    );
  }

  /// A copy with the given fields replaced: what the controls that change
  /// one setting on the spot (the tree sort, the editor switch) hand back
  /// to the shell.
  ///
  /// Every other field is carried over: one that was not came back as its
  /// default, and switching typewriter on once swapped the editor under
  /// the writer (a 246 MB note froze the app).
  ShellEditorSettings copyWith({
    EditorKind? editorKind,
    TreeSort? treeSort,
    TreeView? treeView,
    bool? treeBoxes,
    double? treeWidth,
    double? dockWidth,
    bool? typewriter,
    bool? tidyOnClose,
    Set<String>? lintRulesOff,
    SourceFont? sourceFont,
    String? findOptions,
  }) {
    return ShellEditorSettings(
      lineNumbers: lineNumbers,
      noteColumn: noteColumn,
      typewriter: typewriter ?? this.typewriter,
      autofocusEditor: autofocusEditor,
      editorKind: editorKind ?? this.editorKind,
      editorsEnabled: editorsEnabled,
      linkType: linkType,
      newItemLocation: newItemLocation,
      attachmentsFolder: attachmentsFolder,
      templateFolder: templateFolder,
      indentWidth: indentWidth,
      sourceFont: sourceFont ?? this.sourceFont,
      treeSort: treeSort ?? this.treeSort,
      treeView: treeView ?? this.treeView,
      treeBoxes: treeBoxes ?? this.treeBoxes,
      treeWidth: treeWidth ?? this.treeWidth,
      dockWidth: dockWidth ?? this.dockWidth,
      toolbarLayout: toolbarLayout,
      tidyOnClose: tidyOnClose ?? this.tidyOnClose,
      cascadeChecklist: cascadeChecklist,
      linkPreview: linkPreview,
      frontmatterPanel: frontmatterPanel,
      frontmatterPanelInSource: frontmatterPanelInSource,
      lintRulesOff: lintRulesOff ?? this.lintRulesOff,
      findOptions: findOptions ?? this.findOptions,
      convertHtmlOnPaste: convertHtmlOnPaste,
      smartTypography: smartTypography,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShellEditorSettings &&
        lineNumbers == other.lineNumbers &&
        noteColumn == other.noteColumn &&
        typewriter == other.typewriter &&
        autofocusEditor == other.autofocusEditor &&
        editorKind == other.editorKind &&
        setEquals(editorsEnabled, other.editorsEnabled) &&
        linkType == other.linkType &&
        newItemLocation == other.newItemLocation &&
        attachmentsFolder == other.attachmentsFolder &&
        templateFolder == other.templateFolder &&
        indentWidth == other.indentWidth &&
        sourceFont == other.sourceFont &&
        treeSort == other.treeSort &&
        treeView == other.treeView &&
        treeBoxes == other.treeBoxes &&
        treeWidth == other.treeWidth &&
        dockWidth == other.dockWidth &&
        tidyOnClose == other.tidyOnClose &&
        cascadeChecklist == other.cascadeChecklist &&
        linkPreview == other.linkPreview &&
        frontmatterPanel == other.frontmatterPanel &&
        frontmatterPanelInSource == other.frontmatterPanelInSource &&
        setEquals(lintRulesOff, other.lintRulesOff) &&
        findOptions == other.findOptions &&
        convertHtmlOnPaste == other.convertHtmlOnPaste &&
        smartTypography == other.smartTypography &&
        // The layout compares by what it is written as: two parses of the
        // same string are two objects.
        toolbarLayout.encode() == other.toolbarLayout.encode();
  }

  @override
  int get hashCode => Object.hash(
    lineNumbers,
    noteColumn,
    typewriter,
    autofocusEditor,
    editorKind,
    Object.hashAllUnordered(editorsEnabled),
    linkType,
    newItemLocation,
    attachmentsFolder,
    templateFolder,
    indentWidth,
    sourceFont,
    // One slot for the pair past [Object.hash]'s twenty: the two enums
    // travel together.
    Object.hash(treeSort, treeView, treeBoxes),
    treeWidth,
    dockWidth,
    toolbarLayout.encode(),
    tidyOnClose,
    cascadeChecklist,
    // One slot for the three, past [Object.hash]'s twenty.
    Object.hash(frontmatterPanel, frontmatterPanelInSource, linkPreview),
    Object.hash(
      Object.hashAllUnordered(lintRulesOff),
      findOptions,
      convertHtmlOnPaste,
      smartTypography,
    ),
  );
}
