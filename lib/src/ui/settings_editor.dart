import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/library/new_item_folder.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/lint/lint_rule.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_editor_column.dart';
import 'package:niman/src/ui/settings_editor_kinds.dart';
import 'package:niman/src/ui/settings_editor_links.dart';
import 'package:niman/src/ui/settings_editor_spelling.dart';
import 'package:niman/src/ui/settings_editor_text.dart';
import 'package:niman/src/ui/settings_editor_tidy.dart';
import 'package:niman/src/ui/settings_editor_writing.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/toolbar_settings.dart';

/// The Editor area of the settings home (issue #104): which editors the
/// library offers, what the toolbar can do, and the editor's own
/// behaviour — line numbers, links, text size, indentation, spelling.
final class SettingsEditorScreen extends StatefulWidget {
  /// Creates the screen for [controller]'s library session.
  const new({
    required this.controller,
    required this.spellCheck,
    this.highlight,
    super.key,
  });

  /// The session holding the settings.
  final LibrarySession controller;

  /// The row the settings search landed on, flashed once.
  final Key? highlight;

  /// The editor's spelling state (T-PP-09), for its toggle; null hides it.
  final EditorSpellCheck? spellCheck;

  @override
  State<SettingsEditorScreen> createState() => _SettingsEditorScreenState();
}

final class _SettingsEditorScreenState extends State<SettingsEditorScreen> {
  Set<EditorKind> _enabledEditors = const {
    EditorKind.source,
    EditorKind.wysiwyg,
  };
  bool? _lineNumbers;
  bool _readableLineLength = true;
  double _noteColumnWidth = defaultNoteColumnWidth;
  bool _typewriter = false;
  bool _cascadeChecklist = false;
  bool _linkPreview = true;
  bool _frontmatterPanel = true;
  bool _frontmatterPanelInSource = true;
  bool _convertHtmlOnPaste = false;
  bool _smartTypography = false;
  bool _tidyOnClose = true;
  Set<String> _lintRulesOff = LintRule.offByDefaultIds;
  bool? _autofocusEditor;
  LinkType _linkType = LinkType.wikilink;
  LinkUpdate _linkUpdate = LinkUpdate.automatic;
  NewItemLocation _newItemLocation = NewItemLocation.openNoteFolder;
  double _noteTextScale = defaultTextScale;
  SourceFont _sourceFont = defaultSourceFont;
  int _indentWidth = 2;
  List<String> _spellDictionaries = const <String>[];

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final settings = widget.controller.librarySettings;
    final lineNumbers = await settings.lineNumbersEnabled;
    final readableLineLength = await settings.readableLineLength;
    final noteColumnWidth = await settings.noteColumnWidth;
    final typewriter = await settings.typewriter;
    final cascadeChecklist = await settings.cascadeChecklist;
    final linkPreview = await settings.linkPreview;
    final frontmatterPanel = await settings.frontmatterPanel;
    final frontmatterPanelInSource = await settings.frontmatterPanelInSource;
    final convertHtmlOnPaste = await settings.convertHtmlOnPaste;
    final smartTypography = await settings.smartTypography;
    final tidyOnClose = await settings.tidyOnClose;
    final lintRulesOff = await settings.lintRulesOff;
    final autofocus = await settings.editorAutofocusEnabled;
    final linkType = await settings.linkType;
    final linkUpdate = await settings.linkUpdate;
    final newItemLocation = await settings.newItemLocation;
    final noteTextScale = await settings.noteTextScale;
    final sourceFont = await settings.sourceFont;
    final indentWidth = await settings.indentWidth;
    final spellDictionaries = await settings.spellDictionaries;
    final enabledEditors = await settings.enabledEditors;
    if (!mounted) return;
    setState(() {
      _lineNumbers = lineNumbers;
      _readableLineLength = readableLineLength;
      _noteColumnWidth = noteColumnWidth;
      _typewriter = typewriter;
      _cascadeChecklist = cascadeChecklist;
      _linkPreview = linkPreview;
      _frontmatterPanel = frontmatterPanel;
      _frontmatterPanelInSource = frontmatterPanelInSource;
      _convertHtmlOnPaste = convertHtmlOnPaste;
      _smartTypography = smartTypography;
      _tidyOnClose = tidyOnClose;
      _lintRulesOff = lintRulesOff;
      _autofocusEditor = autofocus;
      _linkType = linkType;
      _linkUpdate = linkUpdate;
      _newItemLocation = newItemLocation;
      _noteTextScale = noteTextScale;
      _sourceFont = sourceFont;
      _indentWidth = indentWidth;
      _spellDictionaries = spellDictionaries;
      _enabledEditors = {...enabledEditors};
    });
  }

  /// Persists the line-numbers toggle (T-WYS-02).
  ///
  /// The editor shows the change without reopening the note: the
  /// notification reaches the shell, which re-lays the open surface.
  Future<void> _toggleLineNumbers(bool value) async {
    final controller = widget.controller;
    await controller.librarySettings.setLineNumbersEnabled(enabled: value);
    // Notify so the shell refreshes its cached value — an open editor
    // shows/hides the column without reopening the note.
    controller.notify();
    if (mounted) {
      setState(() => _lineNumbers = value);
    }
  }

  /// Persists the readable-line-length toggle (issue #171); an open note
  /// takes the column on the spot, through the shell's refresh.
  Future<void> _toggleReadableLineLength(bool value) async {
    final controller = widget.controller;
    await controller.librarySettings.setReadableLineLength(enabled: value);
    controller.notify();
    if (mounted) setState(() => _readableLineLength = value);
  }

  /// Persists typewriter mode (#70); an open note takes it on the spot,
  /// through the shell's refresh.
  Future<void> _toggleTypewriter(bool value) async {
    final controller = widget.controller;
    await controller.librarySettings.setTypewriter(enabled: value);
    controller.notify();
    if (mounted) setState(() => _typewriter = value);
  }

  /// Persists the cascade-checklist setting (#326); an open note takes it
  /// on the spot, through the shell's refresh.
  Future<void> _toggleCascadeChecklist(bool value) async {
    final controller = widget.controller;
    await controller.librarySettings.setCascadeChecklist(enabled: value);
    controller.notify();
    if (mounted) setState(() => _cascadeChecklist = value);
  }

  /// Persists the link-preview setting (#846); an open note takes it on the
  /// spot, through the shell's refresh.
  Future<void> _toggleLinkPreview(bool value) async {
    final controller = widget.controller;
    await controller.librarySettings.setLinkPreview(enabled: value);
    controller.notify();
    if (mounted) setState(() => _linkPreview = value);
  }

  /// Persists the properties-panel setting (#157); an open note takes it on
  /// the spot, through the shell's refresh.
  Future<void> _toggleFrontmatterPanel(bool value) async {
    final controller = widget.controller;
    await controller.librarySettings.setFrontmatterPanel(enabled: value);
    controller.notify();
    if (mounted) setState(() => _frontmatterPanel = value);
  }

  /// Persists whether source mode shows that panel too; an open note takes
  /// it on the spot, through the shell's refresh.
  Future<void> _toggleFrontmatterPanelInSource(bool value) async {
    final controller = widget.controller;
    await controller.librarySettings.setFrontmatterPanelInSource(
      enabled: value,
    );
    controller.notify();
    if (mounted) setState(() => _frontmatterPanelInSource = value);
  }

  /// Persists converting HTML on paste (#1397); an open note takes it on the
  /// spot, through the shell's refresh.
  Future<void> _toggleConvertHtmlOnPaste(bool value) async {
    final controller = widget.controller;
    await controller.librarySettings.setConvertHtmlOnPaste(enabled: value);
    controller.notify();
    if (mounted) setState(() => _convertHtmlOnPaste = value);
  }

  /// Persists smart typography (#1469); an open note takes it on the spot,
  /// through the shell's refresh.
  Future<void> _toggleSmartTypography(bool value) async {
    final controller = widget.controller;
    await controller.librarySettings.setSmartTypography(enabled: value);
    controller.notify();
    if (mounted) setState(() => _smartTypography = value);
  }

  /// Persists tidy-on-close; the shell picks it up through its refresh,
  /// so the next note closed after an edit follows it.
  Future<void> _toggleTidyOnClose(bool value) async {
    final controller = widget.controller;
    await controller.librarySettings.setTidyOnClose(enabled: value);
    controller.notify();
    if (mounted) setState(() => _tidyOnClose = value);
  }

  /// Persists the rules a tidy skips (#72); the shell picks them up
  /// through its refresh.
  Future<void> _setLintRulesOff(Set<String> off) async {
    await widget.controller.librarySettings.setLintRulesOff(off);
    widget.controller.notify();
    if (mounted) setState(() => _lintRulesOff = off);
  }

  Future<void> _setNoteColumnWidth(double width) async {
    final controller = widget.controller;
    await controller.librarySettings.setNoteColumnWidth(width.roundToDouble());
    controller.notify();
    if (mounted) setState(() => _noteColumnWidth = width.roundToDouble());
  }

  Future<void> _toggleAutofocusEditor(bool value) async {
    final controller = widget.controller;
    await controller.librarySettings.setEditorAutofocusEnabled(enabled: value);
    // Notify so the shell picks the value up; the next opened note
    // focuses (an already-open note keeps its current keyboard state).
    controller.notify();
    if (mounted) {
      setState(() => _autofocusEditor = value);
    }
  }

  Future<void> _setLinkType(LinkType type) async {
    final controller = widget.controller;
    await controller.librarySettings.setLinkType(type);
    controller.notify();
    if (mounted) {
      setState(() => _linkType = type);
    }
  }

  Future<void> _setLinkUpdate(LinkUpdate mode) async {
    final controller = widget.controller;
    await controller.librarySettings.setLinkUpdate(mode);
    controller.notify();
    if (mounted) {
      setState(() => _linkUpdate = mode);
    }
  }

  Future<void> _setNewItemLocation(NewItemLocation location) async {
    final controller = widget.controller;
    await controller.librarySettings.setNewItemLocation(location);
    controller.notify();
    if (mounted) {
      setState(() => _newItemLocation = location);
    }
  }

  Future<void> _setIndentWidth(int width) async {
    final controller = widget.controller;
    await controller.librarySettings.setIndentWidth(width);
    controller.notify();
    if (mounted) {
      setState(() => _indentWidth = width);
    }
  }

  Future<void> _setNoteTextScale(double scale) async {
    await widget.controller.librarySettings.setNoteTextScale(scale);
    if (mounted) setState(() => _noteTextScale = scale);
  }

  /// Persists the source editor's face (issue #259).
  Future<void> _setSourceFont(SourceFont font) async {
    await widget.controller.librarySettings.setSourceFont(font);
    // Notify so the shell re-reads the value and an open source pane takes
    // the new face without the note being reopened.
    widget.controller.notify();
    if (mounted) setState(() => _sourceFont = font);
  }

  /// Enables or disables one of the library's editors (T-WYS-03).
  ///
  /// The last enabled editor cannot be switched off: the callback arrives
  /// null for it, so its switch reads as disabled rather than opening a
  /// dead end with no editor at all.
  Future<void> _toggleEditorEnabled(EditorKind kind, bool enabled) async {
    final next = {..._enabledEditors};
    if (enabled) {
      next.add(kind);
    } else {
      if (next.length < 2) return;
      next.remove(kind);
    }
    await widget.controller.librarySettings.setEnabledEditors(next);
    // Notify so the shell refreshes its cached value — the open note swaps
    // surfaces, and the status row gains or loses its switch, without
    // reopening it.
    widget.controller.notify();
    if (mounted) setState(() => _enabledEditors = next);
  }

  /// Asks which dictionaries the editor should use (T-PP-09, revised).
  /// Choosing none means the locale default.
  Future<void> _chooseSpellDictionaries(EditorSpellCheck spell) async {
    final choice = await showSpellDictionariesDialog(
      context,
      _spellDictionaries,
    );
    if (choice == null) return;
    await widget.controller.librarySettings.setSpellDictionaries(choice);
    spell.setDictionaries(choice);
    if (mounted) setState(() => _spellDictionaries = choice);
  }

  @override
  Widget build(BuildContext context) {
    final spell = widget.spellCheck;
    return SettingsAreaShell(
      title: AppStrings.settingsSectionEditor,
      controller: widget.controller,
      highlight: widget.highlight,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          // The toolbar is an editor setting, not an appearance one: it
          // decides what the editor can do, not how the app looks.
          HighlightRow(
            key: SettingsKeys.toolbar,
            child: SettingsValueRow(
              title: AppStrings.toolbarSettingsTitle,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) =>
                      ToolbarSettingsScreen(controller: widget.controller),
                ),
              ),
            ),
          ),
          // Which editors the library offers: both, or one alone. The
          // last one on cannot be switched off (its switch disables
          // itself), so the choice never resolves to no editor.
          SettingsEditorKinds(
            enabledEditors: _enabledEditors,
            onToggle: (kind, {required enabled}) =>
                unawaited(_toggleEditorEnabled(kind, enabled)),
          ),
          // Switches keep their subtitle: a switch has no dialog to move
          // the explanation into, and "off = on first tap" is exactly
          // what someone reads the row for.
          HighlightRow(
            key: SettingsKeys.lineNumbers,
            child: SettingsSwitchRow(
              title: AppStrings.lineNumbersTitle,
              description: AppStrings.lineNumbersSubtitle,
              value: _lineNumbers ?? true,
              onChanged: _toggleLineNumbers,
            ),
          ),
          SettingsEditorColumn(
            readableLineLength: _readableLineLength,
            noteColumnWidth: _noteColumnWidth,
            onReadableLineLength: (value) =>
                unawaited(_toggleReadableLineLength(value)),
            onNoteColumnWidth: (width) => unawaited(_setNoteColumnWidth(width)),
          ),
          SettingsEditorWriting(
            typewriter: _typewriter,
            cascadeChecklist: _cascadeChecklist,
            linkPreview: _linkPreview,
            frontmatterPanel: _frontmatterPanel,
            frontmatterPanelInSource: _frontmatterPanelInSource,
            convertHtmlOnPaste: _convertHtmlOnPaste,
            smartTypography: _smartTypography,
            autofocusEditor: _autofocusEditor,
            onTypewriter: (value) => unawaited(_toggleTypewriter(value)),
            onCascadeChecklist: (value) =>
                unawaited(_toggleCascadeChecklist(value)),
            onLinkPreview: (value) => unawaited(_toggleLinkPreview(value)),
            onFrontmatterPanel: (value) =>
                unawaited(_toggleFrontmatterPanel(value)),
            onFrontmatterPanelInSource: (value) =>
                unawaited(_toggleFrontmatterPanelInSource(value)),
            onConvertHtmlOnPaste: (value) =>
                unawaited(_toggleConvertHtmlOnPaste(value)),
            onSmartTypography: (value) =>
                unawaited(_toggleSmartTypography(value)),
            onAutofocusEditor: _toggleAutofocusEditor,
          ),
          SettingsEditorLinks(
            linkType: _linkType,
            linkUpdate: _linkUpdate,
            newItemLocation: _newItemLocation,
            onLinkType: (type) => unawaited(_setLinkType(type)),
            onLinkUpdate: (mode) => unawaited(_setLinkUpdate(mode)),
            onNewItemLocation: (location) =>
                unawaited(_setNewItemLocation(location)),
          ),
          SettingsEditorText(
            noteTextScale: _noteTextScale,
            sourceFont: _sourceFont,
            indentWidth: _indentWidth,
            onNoteTextScale: (scale) => unawaited(_setNoteTextScale(scale)),
            onSourceFont: (font) => unawaited(_setSourceFont(font)),
            onIndentWidth: (width) => unawaited(_setIndentWidth(width)),
          ),
          // Next to the indentation: both decide how the library's
          // Markdown is written out.
          SettingsEditorTidy(
            tidyOnClose: _tidyOnClose,
            lintRulesOff: _lintRulesOff,
            onTidyOnClose: (value) => unawaited(_toggleTidyOnClose(value)),
            onLintRulesOff: (off) => unawaited(_setLintRulesOff(off)),
          ),
          if (spell != null)
            SettingsEditorSpelling(
              spell: spell,
              dictionaries: _spellDictionaries,
              onEnabled: (value) =>
                  setState(() => spell.setEnabled(enabled: value)),
              onChooseDictionaries: () =>
                  unawaited(_chooseSpellDictionaries(spell)),
            ),
        ],
      ),
    );
  }
}
