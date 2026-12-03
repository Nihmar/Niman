import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/slice_value.dart';
import 'package:niman/src/diagrams/diagram_style.dart';
import 'package:niman/src/ui/app_switch_list_tile.dart';
import 'package:niman/src/ui/diagram_builder/add_button.dart';
import 'package:niman/src/ui/diagram_builder/builder_action_bar.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/builder_heading.dart';
import 'package:niman/src/ui/diagram_builder/draft_text_field.dart';
import 'package:niman/src/ui/diagram_builder/pie_slice_row.dart';
import 'package:niman/src/ui/diagram_builder/row_keys.dart';
import 'package:niman/src/ui/strings.dart';

/// The pie builder's form (#1415): a title, whether the values show, and
/// the slices as rows that reorder by a handle.
final class PieForm extends StatefulWidget {
  /// A form over [controller]'s pie.
  const new({required this.controller, super.key});

  /// What is being built.
  final DiagramBuilderController controller;

  @override
  State<PieForm> createState() => _PieFormState();
}

final class _PieFormState extends State<PieForm> {
  late final RowKeys _keys = RowKeys(_pie.slices.length);
  int? _fresh;

  DiagramBuilderController get _controller => widget.controller;

  PieDraft get _pie => widget.controller.draft as PieDraft;

  void _set(PieDraft pie) => _controller.update(pie);

  void _add() {
    _fresh = _keys.add();
    _set(_pie.addSlice());
  }

  void _remove(int index) {
    _keys.removeAt(index);
    _set(_pie.removeSlice(index));
  }

  void _move(int from, int to) {
    _keys.move(from, to);
    _set(_pie.moveSlice(from, to));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) {
      final pie = _pie;
      final series = DiagramPalette.of(Theme.of(context).brightness).series;
      final fresh = _fresh;
      _fresh = null;
      return Column(
        children: [
          Expanded(
            child: ReorderableListView.builder(
              key: const Key('pie-slices'),
              buildDefaultDragHandles: false,
              padding: const EdgeInsets.only(bottom: 8),
              header: _header(pie),
              itemCount: pie.slices.length,
              onReorderItem: _move,
              itemBuilder: (context, index) {
                final slice = pie.slices[index];
                return PieSliceRow(
                  key: ValueKey(_keys[index]),
                  index: index,
                  slice: slice,
                  color:
                      series[index < series.length ? index : series.length - 1],
                  autofocus: fresh == _keys[index],
                  onLabel: (label) =>
                      _set(_pie.updateSlice(index, label: label)),
                  onValue: (value) =>
                      _set(_pie.updateSlice(index, value: value)),
                  onDelete: () => _remove(index),
                );
              },
            ),
          ),
          BuilderActionBar(
            children: [
              AddButton(
                key: const Key('pie-add-slice'),
                label: AppStrings.diagramBuilderAddSlice,
                onPressed: _add,
              ),
            ],
          ),
        ],
      );
    },
  );

  Widget _header(PieDraft pie) {
    final invalid = pie.slices.any((s) => !(s.value.isFinite && s.value > 0));
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: DraftTextField(
            fieldKey: const Key('pie-title'),
            value: pie.title ?? '',
            label: AppStrings.diagramBuilderTitle,
            onChanged: (title) => _set(_pie.withTitle(title)),
          ),
        ),
        AppSwitchListTile(
          key: const Key('pie-show-values'),
          title: Text(AppStrings.diagramBuilderShowValues),
          value: pie.showData,
          onChanged: (on) => _set(_pie.withShowData(showData: on)),
        ),
        BuilderHeading(
          text: AppStrings.diagramBuilderSlices,
          trailing: Text(
            AppStrings.diagramBuilderTotal(
              formatSliceTotal(pie.slices.map((s) => s.value)),
            ),
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
        if (invalid)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
            child: Text(
              AppStrings.diagramBuilderValueInvalid,
              key: const Key('pie-value-invalid'),
              style: text.bodySmall?.copyWith(color: scheme.error),
            ),
          ),
      ],
    );
  }
}
