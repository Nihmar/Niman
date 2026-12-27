import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_groups.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/diagram_builder/draft_text_field.dart';
import 'package:niman/src/ui/diagram_builder/step_shape_glyph.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/strings.dart';

/// The name a person knows an arrow's [line] by.
String arrowLineLabel(ArrowLine line) => switch (line) {
  ArrowLine.solid => AppStrings.diagramBuilderLineSolid,
  ArrowLine.dotted => AppStrings.diagramBuilderLineDotted,
  ArrowLine.thick => AppStrings.diagramBuilderLineThick,
  ArrowLine.invisible => AppStrings.diagramBuilderLineHidden,
};

/// The name a person knows an arrow's [ends] by, after a picture of them.
String arrowEndsLabel(ArrowEnds ends) => switch (ends) {
  ArrowEnds.arrow => '→ ${AppStrings.diagramBuilderEndsArrow}',
  ArrowEnds.both => '↔ ${AppStrings.diagramBuilderEndsBoth}',
  ArrowEnds.none => '— ${AppStrings.diagramBuilderEndsNone}',
  ArrowEnds.circle => '○ ${AppStrings.diagramBuilderEndsCircle}',
  ArrowEnds.cross => '× ${AppStrings.diagramBuilderEndsCross}',
};

/// Asks for a new arrow of [chart], leaving [from] by default, or — with
/// [initial] — for that arrow edited: a bottom sheet on a phone, a small
/// dialog on the desktop. The arrow made, or null when it was dismissed.
Future<ArrowDraft?> showArrowEditor(
  BuildContext context, {
  required FlowchartDraft chart,
  ArrowDraft? initial,
  String? from,
}) {
  ArrowEditor editor(BuildContext sheet) => ArrowEditor(
    chart: chart,
    initial: initial,
    from: from,
    onDone: (arrow) => Navigator.pop(sheet, arrow),
    onCancel: () => Navigator.pop(sheet),
  );
  if (isPhone(context)) {
    return showModalBottomSheet<ArrowDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheet) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheet).bottom),
        child: editor(sheet),
      ),
    );
  }
  return showDialog<ArrowDraft>(
    context: context,
    builder: (dialog) => Dialog(
      key: const Key('arrow-dialog'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: editor(dialog),
      ),
    ),
  );
}

/// The form of one arrow (#1415): which steps it joins, its label, its
/// line and its ends.
final class ArrowEditor extends StatefulWidget {
  /// An editor for a new arrow, or for [initial].
  const new({
    required this.chart,
    required this.onDone,
    required this.onCancel,
    this.initial,
    this.from,
    super.key,
  });

  /// The chart whose steps and groups the arrow joins.
  final FlowchartDraft chart;

  /// The arrow being edited, or null for a new one.
  final ArrowDraft? initial;

  /// The step a new arrow leaves, or null for the last.
  final String? from;

  /// Called with the arrow when it is done.
  final ValueChanged<ArrowDraft> onDone;

  /// Called to leave without it.
  final VoidCallback onCancel;

  @override
  State<ArrowEditor> createState() => _ArrowEditorState();
}

final class _ArrowEditorState extends State<ArrowEditor> {
  late String _from;
  late String _to;
  late String _label;
  late ArrowLine _line;
  late ArrowEnds _ends;

  @override
  void initState() {
    super.initState();
    final chart = widget.chart;
    final initial = widget.initial;
    final from = widget.from;
    final starts = chart.arrowStarts;
    _from =
        initial?.from ??
        (starts.contains(from)
            ? from!
            // The last step, or a group where a state diagram has no step.
            : starts.lastWhere(
                (id) => chart.step(id) != null,
                orElse: () => starts.last,
              ));
    _to =
        initial?.to ??
        chart.arrowEnds.firstWhere(
          (id) => id != _from && chart.canJoin(_from, id),
          orElse: () => _from,
        );
    _label = initial?.label ?? '';
    _line = initial?.line ?? ArrowLine.solid;
    _ends = initial?.ends ?? ArrowEnds.arrow;
  }

  /// Whether what it joins can be: a chart may hold an arrow that could not
  /// be made here, and keeps it.
  bool get _canJoin =>
      widget.chart.canJoin(_from, _to) ||
      (_from == widget.initial?.from && _to == widget.initial?.to);

  /// Leaves [id], and reaches what it reached where that can be joined to it.
  void _leave(String id) => setState(() {
    _from = id;
    if (widget.chart.canJoin(id, _to)) return;
    _to = widget.chart.arrowEnds.firstWhere(
      (other) => other != id && widget.chart.canJoin(id, other),
      orElse: () => id,
    );
  });

  Widget _picker(
    String name,
    String id,
    Iterable<String> ids,
    ValueChanged<String> onChanged,
  ) => MenuChoiceButton<String>(
    key: ValueKey('$name-$id'),
    value: id,
    decoration: InputDecoration(
      labelText: name,
      isDense: true,
      border: const OutlineInputBorder(),
    ),
    options: [for (final id in ids) (id, stepName(widget.chart, id))],
    onChanged: onChanged,
  );

  void _done() => widget.onDone(
    (widget.initial ?? ArrowDraft(from: _from, to: _to)).copyWith(
      from: _from,
      to: _to,
      label: _label,
      clearLabel: _label.isEmpty,
      line: _line,
      ends: _ends,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              editing
                  ? AppStrings.diagramBuilderEditArrow
                  : AppStrings.diagramBuilderNewArrow,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 12),
          _picker(
            AppStrings.diagramBuilderFrom,
            _from,
            widget.chart.arrowStarts,
            _leave,
          ),
          Align(
            child: IconButton(
              key: const Key('arrow-swap'),
              tooltip: AppStrings.diagramBuilderSwap,
              icon: const Icon(Icons.swap_vert),
              // Nothing leaves an end or reaches a start.
              onPressed:
                  widget.chart.isState && !widget.chart.canJoin(_to, _from)
                  ? null
                  : () => setState(() {
                      final from = _from;
                      _from = _to;
                      _to = from;
                    }),
            ),
          ),
          _picker(
            AppStrings.diagramBuilderTo,
            _to,
            widget.chart.arrowEnds.where(
              (id) => id == _to || widget.chart.canJoin(_from, id),
            ),
            (id) => setState(() => _to = id),
          ),
          const SizedBox(height: 12),
          DraftTextField(
            fieldKey: const Key('arrow-label'),
            value: _label,
            label: AppStrings.diagramBuilderLabel,
            onChanged: (text) => _label = text,
          ),
          const SizedBox(height: 12),
          if (!widget.chart.isState) ...[
            _choices<ArrowLine>(
              AppStrings.diagramBuilderLine,
              ArrowLine.values,
              _line,
              arrowLineLabel,
              (line) => setState(() => _line = line),
            ),
            _choices<ArrowEnds>(
              AppStrings.diagramBuilderEnds,
              ArrowEnds.values,
              _ends,
              arrowEndsLabel,
              _line == ArrowLine.invisible
                  ? null
                  : (ends) => setState(() => _ends = ends),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                key: const Key('arrow-cancel'),
                onPressed: widget.onCancel,
                child: Text(AppStrings.actionCancel),
              ),
              const SizedBox(width: 8),
              FilledButton(
                key: const Key('arrow-done'),
                onPressed: _canJoin ? _done : null,
                child: Text(
                  editing
                      ? AppStrings.diagramBuilderArrowSave
                      : AppStrings.diagramBuilderArrowAdd,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _choices<T extends Enum>(
    String name,
    List<T> values,
    T current,
    String Function(T) label,
    ValueChanged<T>? onChanged,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 4),
        child: Semantics(
          header: true,
          child: Text(name, style: Theme.of(context).textTheme.labelLarge),
        ),
      ),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final value in values)
            ChoiceChip(
              key: Key('${T.toString().toLowerCase()}-${value.name}'),
              label: Text(label(value)),
              selected: value == current,
              onSelected: onChanged == null ? null : (_) => onChanged(value),
            ),
        ],
      ),
    ],
  );
}
