import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/draft_reader.dart';
import 'package:niman/src/diagrams/builder/draft_writer.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/gantt_draft.dart';
import 'package:niman/src/diagrams/builder/mindmap_draft.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/timeline_draft.dart';
import 'package:niman/src/diagrams/diagram_style.dart';
import 'package:niman/src/editor/diagram_kind.dart';
import 'package:niman/src/editor/diagram_starters.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/builder_history.dart';
import 'package:niman/src/ui/diagram_builder/builder_phone_body.dart';
import 'package:niman/src/ui/diagram_builder/builder_preview.dart';
import 'package:niman/src/ui/diagram_builder/builder_text_view.dart';
import 'package:niman/src/ui/diagram_builder/flowchart_form.dart';
import 'package:niman/src/ui/diagram_builder/flowchart_handles.dart';
import 'package:niman/src/ui/diagram_builder/gantt_actions.dart';
import 'package:niman/src/ui/diagram_builder/gantt_form.dart';
import 'package:niman/src/ui/diagram_builder/mindmap_actions.dart';
import 'package:niman/src/ui/diagram_builder/mindmap_form.dart';
import 'package:niman/src/ui/diagram_builder/pie_form.dart';
import 'package:niman/src/ui/diagram_builder/sequence_form.dart';
import 'package:niman/src/ui/diagram_builder/sequence_handles.dart';
import 'package:niman/src/ui/diagram_builder/timeline_form.dart';
import 'package:niman/src/ui/strings.dart';

/// Whether [kind] has a builder: pie, flowchart and sequence (#1415), mind
/// map, Gantt chart and timeline (#1585).
bool diagramKindHasBuilder(DiagramKind kind) => switch (kind) {
  DiagramKind.pie ||
  DiagramKind.flowchart ||
  DiagramKind.sequence ||
  DiagramKind.mindMap ||
  DiagramKind.gantt ||
  DiagramKind.timeline ||
  DiagramKind.stateDiagram => true,
  _ => false,
};

/// Opens the builder for [kind] over the note: a full-screen page on a
/// phone, a dialog on the desktop. The Mermaid text to put in the fence
/// when the person chose Insert, or null when they left.
///
/// With [initial] it opens that draft, a block read back from the note, and
/// its primary button is Save rather than Insert.
Future<String?> showDiagramBuilder(
  BuildContext context, {
  required DiagramKind kind,
  DiagramDraft? initial,
}) {
  assert(diagramKindHasBuilder(kind), '$kind has no builder');
  if (isPhone(context)) {
    return Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        fullscreenDialog: true,
        builder: (_) =>
            DiagramBuilder(kind: kind, dialog: false, initial: initial),
      ),
    );
  }
  return showDialog<String>(
    context: context,
    builder: (_) => Dialog(
      key: const Key('diagram-builder-dialog'),
      insetPadding: const EdgeInsets.all(24),
      child: DiagramBuilder(kind: kind, dialog: true, initial: initial),
    ),
  );
}

/// The draft a builder for [kind] starts from: the kind's starter read
/// back, a small example to edit.
DiagramDraft starterDraft(DiagramKind kind) {
  final read = readDraft(kind.starter);
  if (read is DraftOk) return read.draft;
  return switch (kind) {
    DiagramKind.pie => const PieDraft(),
    DiagramKind.sequence => const SequenceDraft(),
    _ => FlowchartDraft(isState: kind == DiagramKind.stateDiagram),
  };
}

/// The builder: a form for the diagram's parts, the preview of what they
/// draw and, on the desktop, the Mermaid text written.
final class DiagramBuilder extends StatefulWidget {
  /// A builder for [kind]; [dialog] when it is the desktop's dialog.
  const new({
    required this.kind,
    required this.dialog,
    this.initial,
    super.key,
  });

  /// The kind being made.
  final DiagramKind kind;

  /// Whether it sits in a dialog rather than on a page of its own.
  final bool dialog;

  /// The draft of a block being reopened, or null for a new diagram.
  final DiagramDraft? initial;

  @override
  State<DiagramBuilder> createState() => _DiagramBuilderState();
}

final class _DiagramBuilderState extends State<DiagramBuilder> {
  late final DiagramBuilderController _controller = DiagramBuilderController(
    widget.initial ?? starterDraft(widget.kind),
  );

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_onFocusMoved);
  }

  /// A field left is a step of the history done: typing in it again is
  /// another. The text open on the drawing is one until it is closed, also
  /// across a look at another window.
  void _onFocusMoved() {
    if (!_controller.isEditingText) _controller.seal();
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_onFocusMoved);
    _controller.dispose();
    super.dispose();
  }

  bool get _editing => widget.initial != null;

  String get _title => switch (widget.kind) {
    DiagramKind.pie =>
      _editing
          ? AppStrings.diagramBuilderEditTitlePie
          : AppStrings.diagramBuilderTitlePie,
    DiagramKind.sequence =>
      _editing
          ? AppStrings.diagramBuilderEditTitleSequence
          : AppStrings.diagramBuilderTitleSequence,
    DiagramKind.mindMap =>
      _editing
          ? AppStrings.diagramBuilderEditTitleMindMap
          : AppStrings.diagramBuilderTitleMindMap,
    DiagramKind.gantt =>
      _editing
          ? AppStrings.diagramBuilderEditTitleGantt
          : AppStrings.diagramBuilderTitleGantt,
    DiagramKind.timeline =>
      _editing
          ? AppStrings.diagramBuilderEditTitleTimeline
          : AppStrings.diagramBuilderTitleTimeline,
    DiagramKind.stateDiagram =>
      _editing
          ? AppStrings.diagramBuilderEditTitleState
          : AppStrings.diagramBuilderTitleState,
    _ =>
      _editing
          ? AppStrings.diagramBuilderEditTitleFlowchart
          : AppStrings.diagramBuilderTitleFlowchart,
  };

  DiagramStyle _style(BuildContext context) {
    final theme = markdownThemeOf(context);
    return DiagramStyle(
      fontSize: theme.body.fontSize ?? 14,
      fontFamily: theme.body.fontFamily,
      palette: DiagramPalette.of(Theme.of(context).brightness),
    );
  }

  void _insert() {
    if (!_controller.draft.isComplete) return;
    Navigator.of(context).pop(writeDraft(_controller.draft));
  }

  Future<void> _askDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(AppStrings.diagramBuilderDiscardTitle),
        content: Text(AppStrings.diagramBuilderDiscardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(AppStrings.diagramBuilderKeepEditing),
          ),
          TextButton(
            key: const Key('builder-discard'),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(AppStrings.diagramBuilderDiscard),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.of(context).pop();
  }

  Widget _form() => switch (widget.kind) {
    DiagramKind.pie => PieForm(controller: _controller),
    DiagramKind.sequence => SequenceForm(controller: _controller),
    DiagramKind.mindMap => MindMapForm(controller: _controller),
    DiagramKind.gantt => GanttForm(controller: _controller),
    DiagramKind.timeline => TimelineForm(controller: _controller),
    _ => FlowchartForm(controller: _controller),
  };

  Widget _preview(BuildContext context) => DiagramBuilderPreview(
    controller: _controller,
    style: _style(context),
    bar: widget.dialog,
    handlesFor: switch (widget.kind) {
      DiagramKind.flowchart ||
      DiagramKind.stateDiagram => (_) => flowchartHandles(_controller),
      DiagramKind.sequence => (_) => sequenceHandles(_controller),
      DiagramKind.mindMap => (_) => mindMapHandles(_controller),
      DiagramKind.gantt => (_) => ganttHandles(_controller),
      _ => null,
    },
  );

  Widget _insertButton() => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) => FilledButton(
      key: const Key('builder-insert'),
      onPressed: _controller.draft.isComplete ? _insert : null,
      child: Text(
        _editing
            ? AppStrings.diagramBuilderSave
            : AppStrings.diagramBuilderInsert,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final body = widget.dialog ? _dialogBody(context) : _pageBody(context);
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, child) => PopScope<Object?>(
        canPop: !_controller.isDirty,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) unawaited(_askDiscard());
        },
        child: child!,
      ),
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.enter, control: true):
              _insert,
          const SingleActivator(LogicalKeyboardKey.enter, meta: true): _insert,
        },
        // A scope of its own: with no field focused the keys above still
        // hear, which they would not from the route's.
        child: BuilderHistoryKeys(
          controller: _controller,
          child: FocusScope(autofocus: true, child: body),
        ),
      ),
    );
  }

  Widget _pageBody(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('builder-close'),
          tooltip: AppStrings.diagramBuilderClose,
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(_title),
        actions: [
          BuilderHistoryButtons(controller: _controller),
          _insertButton(),
          const SizedBox(width: 12),
        ],
      ),
      body: widget.kind == DiagramKind.pie
          ? _pieBody(context)
          : BuilderPhoneBody(
              controller: _controller,
              preview: _preview(context),
              form: _form(),
              // Asked here: the page's Scaffold takes the insets away.
              typing: MediaQuery.viewInsetsOf(context).bottom > 0,
            ),
    );
  }

  /// A pie is made of its values, which only the form has: the drawing
  /// stays over it, and has its labels to tap.
  Widget _pieBody(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
          child: SizedBox(
            height: (height * 0.34).clamp(140.0, 320.0),
            child: _preview(context),
          ),
        ),
        Expanded(child: _form()),
      ],
    );
  }

  Widget _dialogBody(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final theme = Theme.of(context);
    return SizedBox(
      key: const Key('diagram-builder-body'),
      width: math.min(1100, size.width - 48),
      height: math.min(760, size.height - 48),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
            child: Row(
              children: [
                IconButton(
                  key: const Key('builder-close'),
                  tooltip: AppStrings.diagramBuilderClose,
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(_title, style: theme.textTheme.titleLarge),
                  ),
                ),
                BuilderHistoryButtons(controller: _controller),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Row(
              children: [
                Expanded(flex: 2, child: _form()),
                const VerticalDivider(width: 1),
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Expanded(child: _preview(context)),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 112,
                          child: BuilderTextView(controller: _controller),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text(AppStrings.actionCancel),
                ),
                const SizedBox(width: 8),
                _insertButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The kind of diagram [draft] is.
DiagramKind diagramKindOfDraft(DiagramDraft draft) => switch (draft) {
  PieDraft() => DiagramKind.pie,
  SequenceDraft() => DiagramKind.sequence,
  MindMapDraft() => DiagramKind.mindMap,
  GanttDraft() => DiagramKind.gantt,
  TimelineDraft() => DiagramKind.timeline,
  FlowchartDraft(isState: true) => DiagramKind.stateDiagram,
  _ => DiagramKind.flowchart,
};
