/// The editor of a `view` block (#1599): the questions it answers and, beside
/// them, what it shows of the notes there are. It writes nothing: what it
/// answers is the text of the block, for who opened it to put in the note.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/diagram_builder/builder_history.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/views/editor/view_editing.dart';
import 'package:niman/src/ui/views/editor/view_editor_form.dart';
import 'package:niman/src/ui/views/view_block_view.dart';
import 'package:niman/src/views/view_block.dart';
import 'package:niman/src/views/view_choices.dart';

/// Opens the editor on the block [source] of the note at library-relative
/// [notePath], or on a new one for null: a page on a phone, a dialog anywhere
/// else. The body of the fence, or null when it was left.
///
/// With [onShowText] there is a way from here to the lines themselves.
Future<String?> showViewEditor(
  BuildContext context, {
  required ProjectSheets sheets,
  required String notePath,
  List<ProjectTemplate>? templates,
  String? source,
  VoidCallback? onShowText,
}) {
  ViewEditor editor({required bool dialog}) => ViewEditor(
    sheets: sheets,
    notePath: notePath,
    templates: templates,
    source: source,
    dialog: dialog,
    onShowText: onShowText,
  );
  if (isPhone(context)) {
    return Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        fullscreenDialog: true,
        builder: (_) => editor(dialog: false),
      ),
    );
  }
  return showDialog<String>(
    context: context,
    builder: (_) => Dialog(
      insetPadding: const EdgeInsets.all(24),
      child: editor(dialog: true),
    ),
  );
}

/// The editor itself.
final class ViewEditor extends StatefulWidget {
  /// Edits the block [source] of the note at [notePath]; [dialog] when it is
  /// in one and not a page.
  const new({
    required this.sheets,
    required this.notePath,
    required this.source,
    required this.dialog,
    this.templates,
    this.onShowText,
    super.key,
  });

  /// The library.
  final ProjectSheets sheets;

  /// The note the block is in, library-relative.
  final String notePath;

  /// Those of the type it is made for, where the note is of no project.
  final List<ProjectTemplate>? templates;

  /// The body of the fence; null for a new block.
  final String? source;

  /// Whether it is in a dialog.
  final bool dialog;

  /// Goes to the block's lines in the note; null where they are not shown.
  final VoidCallback? onShowText;

  @override
  State<ViewEditor> createState() => _ViewEditorState();
}

final class _ViewEditorState extends State<ViewEditor> {
  ViewEditing? _editing;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  Future<void> _open() async {
    final choices = await ViewChoices.read(
      widget.sheets.state,
      widget.notePath,
      templates: widget.templates,
    );
    if (!mounted) return;
    setState(() => _editing = ViewEditing(widget.source ?? '', choices));
  }

  @override
  void dispose() {
    _editing?.dispose();
    super.dispose();
  }

  void _save() {
    final editing = _editing!;
    // A block that says nothing is one that shows every note.
    Navigator.of(context)
        .pop(widget.source == null || editing.isDirty ? editing.source : null);
  }

  /// Whether what was changed can be given up.
  Future<bool> _discards() async {
    if (!_editing!.canUndo) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(AppStrings.epubEditDiscardTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(AppStrings.diagramBuilderKeepEditing),
          ),
          TextButton(
            key: const Key('view-editor-discard'),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(AppStrings.epubEditDiscard),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  Future<void> _leave({VoidCallback? then}) async {
    if (!await _discards() || !mounted) return;
    Navigator.of(context).pop();
    then?.call();
  }

  @override
  Widget build(BuildContext context) {
    final editing = _editing;
    if (editing == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: editing,
      builder: (context, child) => PopScope<Object?>(
        canPop: !editing.canUndo,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) unawaited(_leave());
        },
        child: child!,
      ),
      child: BuilderHistoryKeys(
        controller: editing,
        child: FocusScope(
          autofocus: true,
          child: widget.dialog ? _inDialog(editing) : _onPage(editing),
        ),
      ),
    );
  }

  String get _title =>
      widget.source == null ? AppStrings.viewInsert : AppStrings.viewEdit;

  Widget get _close => IconButton(
    key: const Key('view-editor-close'),
    tooltip: AppStrings.diagramBuilderClose,
    icon: const Icon(Icons.close),
    onPressed: () => Navigator.of(context).maybePop(),
  );

  Widget get _done => FilledButton(
    key: const Key('view-editor-save'),
    onPressed: _save,
    child: Text(
      widget.source == null
          ? AppStrings.diagramBuilderInsert
          : AppStrings.actionSave,
    ),
  );

  Widget? get _asText => widget.onShowText == null
      ? null
      : TextButton(
          key: const Key('view-editor-text'),
          onPressed: () => unawaited(_leave(then: widget.onShowText)),
          child: Text(AppStrings.viewShowText),
        );

  Widget _form(ViewEditing editing) => ViewEditorForm(
    editing: editing,
    session: widget.sheets.state.session,
    wrong: ViewEditorForm.wrongIn(ViewBlock.parse(widget.source ?? '')),
  );

  /// The block as it is so far. It is there to be looked at: a press on a note
  /// would leave the editor behind it.
  Widget _preview(ViewEditing editing) => SingleChildScrollView(
    key: const Key('view-editor-preview'),
    padding: const EdgeInsets.all(12),
    child: IgnorePointer(
      child: ListenableBuilder(
        listenable: editing,
        builder: (context, _) => ViewBlockView(
          sheets: widget.sheets,
          notePath: widget.notePath,
          source: editing.source,
        ),
      ),
    ),
  );

  Widget _onPage(ViewEditing editing) => Scaffold(
    appBar: AppBar(
      leading: _close,
      titleSpacing: 0,
      title: FittedBox(fit: BoxFit.scaleDown, child: Text(_title)),
      actions: [
        BuilderHistoryButtons(controller: editing),
        _done,
        const SizedBox(width: 12),
      ],
    ),
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: (MediaQuery.sizeOf(context).height * 0.3).clamp(120, 280),
            child: _preview(editing),
          ),
          const Divider(height: 1),
          Expanded(child: _form(editing)),
          ?_asText,
        ],
      ),
    ),
  );

  Widget _inDialog(ViewEditing editing) {
    final size = MediaQuery.sizeOf(context);
    return SizedBox(
      key: const Key('view-editor-dialog'),
      width: math.min(1100, size.width - 48),
      height: math.min(780, size.height - 48),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
            child: Row(
              children: [
                _close,
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      _title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
                BuilderHistoryButtons(controller: editing),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 2, child: _form(editing)),
                const VerticalDivider(width: 1),
                Expanded(flex: 3, child: _preview(editing)),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ?_asText,
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text(AppStrings.actionCancel),
                ),
                const SizedBox(width: 8),
                _done,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
