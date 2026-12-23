import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/library/library_preferences.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/lint/lint_rule.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_editor_column.dart';
import 'package:niman/src/ui/settings_editor_kinds.dart';
import 'package:niman/src/ui/settings_editor_links.dart';
import 'package:niman/src/ui/settings_editor_spelling.dart';
import 'package:niman/src/ui/settings_editor_surface.dart';
import 'package:niman/src/ui/settings_editor_text.dart';
import 'package:niman/src/ui/settings_editor_tidy.dart';
import 'package:niman/src/ui/settings_editor_writing.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/toolbar_settings.dart';

/// The Editor area of the settings home (issue #104), in sections that say
/// where they are kept: how the editor looks on this device, then what the
/// library writes the same way on every one — writing, links, tidying — and
/// the spelling, which is a little of both.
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
  bool _lineNumbers = true;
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
  bool _autofocusEditor = false;
  LinkType _linkType = LinkType.wikilink;
  LinkUpdate _linkUpdate = LinkUpdate.automatic;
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
      _noteTextScale = noteTextScale;
      _sourceFont = sourceFont;
      _indentWidth = indentWidth;
      _spellDictionaries = spellDictionaries;
      _enabledEditors = {...enabledEditors};
    });
  }

  /// Persists a setting with [write] and [show]s it. The session's
  /// notification reaches the shell, which re-lays the open note: nothing
  /// is reopened to see the change.
  void _keep(
    Future<void> Function(LibraryPreferences settings) write,
    VoidCallback show,
  ) => unawaited(() async {
    final controller = widget.controller;
    await write(controller.librarySettings);
    controller.notify();
    if (mounted) setState(show);
  }());

  /// Enables or disables one of the library's editors (T-WYS-03).
  ///
  /// The last enabled editor cannot be switched off: its switch reads as
  /// disabled, and says why, rather than opening a dead end with no editor
  /// at all.
  void _toggleEditorEnabled(EditorKind kind, bool enabled) {
    final next = {..._enabledEditors};
    if (enabled) {
      next.add(kind);
    } else {
      if (next.length < 2) return;
      next.remove(kind);
    }
    _keep((s) => s.setEnabledEditors(next), () => _enabledEditors = next);
  }

  /// Persists the spell-check toggle for the library, on this device; the
  /// open note's underlines come and go with it.
  Future<void> _toggleSpellCheck(EditorSpellCheck spell, bool value) async {
    final controller = widget.controller;
    await controller.librarySettings.setSpellCheckEnabled(enabled: value);
    spell.setEnabled(enabled: value);
    controller.notify();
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
      library: true,
      highlight: widget.highlight,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          SettingsSection(
            AppStrings.settingsEditorLook,
            scope: SettingsScope.device,
          ),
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
          SettingsEditorKinds(
            enabledEditors: _enabledEditors,
            onToggle: (kind, {required enabled}) =>
                _toggleEditorEnabled(kind, enabled),
          ),
          SettingsEditorText(
            noteTextScale: _noteTextScale,
            sourceFont: _sourceFont,
            onNoteTextScale: (value) => _keep(
              (s) => s.setNoteTextScale(value),
              () => _noteTextScale = value,
            ),
            onSourceFont: (value) =>
                _keep((s) => s.setSourceFont(value), () => _sourceFont = value),
          ),
          SettingsEditorColumn(
            readableLineLength: _readableLineLength,
            noteColumnWidth: _noteColumnWidth,
            onReadableLineLength: (value) => _keep(
              (s) => s.setReadableLineLength(enabled: value),
              () => _readableLineLength = value,
            ),
            onNoteColumnWidth: (value) {
              final width = value.roundToDouble();
              _keep(
                (s) => s.setNoteColumnWidth(width),
                () => _noteColumnWidth = width,
              );
            },
          ),
          SettingsEditorSurface(
            lineNumbers: _lineNumbers,
            typewriter: _typewriter,
            convertHtmlOnPaste: _convertHtmlOnPaste,
            autofocusEditor: _autofocusEditor,
            onLineNumbers: (value) => _keep(
              (s) => s.setLineNumbersEnabled(enabled: value),
              () => _lineNumbers = value,
            ),
            onTypewriter: (value) => _keep(
              (s) => s.setTypewriter(enabled: value),
              () => _typewriter = value,
            ),
            onConvertHtmlOnPaste: (value) => _keep(
              (s) => s.setConvertHtmlOnPaste(enabled: value),
              () => _convertHtmlOnPaste = value,
            ),
            onAutofocusEditor: (value) => _keep(
              (s) => s.setEditorAutofocusEnabled(enabled: value),
              () => _autofocusEditor = value,
            ),
          ),
          SettingsEditorWriting(
            indentWidth: _indentWidth,
            smartTypography: _smartTypography,
            cascadeChecklist: _cascadeChecklist,
            frontmatterPanel: _frontmatterPanel,
            frontmatterPanelInSource: _frontmatterPanelInSource,
            onIndentWidth: (value) => _keep(
              (s) => s.setIndentWidth(value),
              () => _indentWidth = value,
            ),
            onSmartTypography: (value) => _keep(
              (s) => s.setSmartTypography(enabled: value),
              () => _smartTypography = value,
            ),
            onCascadeChecklist: (value) => _keep(
              (s) => s.setCascadeChecklist(enabled: value),
              () => _cascadeChecklist = value,
            ),
            onFrontmatterPanel: (value) => _keep(
              (s) => s.setFrontmatterPanel(enabled: value),
              () => _frontmatterPanel = value,
            ),
            onFrontmatterPanelInSource: (value) => _keep(
              (s) => s.setFrontmatterPanelInSource(enabled: value),
              () => _frontmatterPanelInSource = value,
            ),
          ),
          SettingsEditorLinks(
            linkPreview: _linkPreview,
            linkType: _linkType,
            linkUpdate: _linkUpdate,
            onLinkPreview: (value) => _keep(
              (s) => s.setLinkPreview(enabled: value),
              () => _linkPreview = value,
            ),
            onLinkType: (value) =>
                _keep((s) => s.setLinkType(value), () => _linkType = value),
            onLinkUpdate: (value) =>
                _keep((s) => s.setLinkUpdate(value), () => _linkUpdate = value),
          ),
          SettingsEditorTidy(
            tidyOnClose: _tidyOnClose,
            lintRulesOff: _lintRulesOff,
            onTidyOnClose: (value) => _keep(
              (s) => s.setTidyOnClose(enabled: value),
              () => _tidyOnClose = value,
            ),
            onLintRulesOff: (value) => _keep(
              (s) => s.setLintRulesOff(value),
              () => _lintRulesOff = value,
            ),
          ),
          if (spell != null)
            SettingsEditorSpelling(
              spell: spell,
              dictionaries: _spellDictionaries,
              onEnabled: (value) => unawaited(_toggleSpellCheck(spell, value)),
              onChooseDictionaries: () =>
                  unawaited(_chooseSpellDictionaries(spell)),
            ),
        ],
      ),
    );
  }
}
