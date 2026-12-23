import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/slice_value.dart';
import 'package:niman/src/diagrams/diagram_style.dart';
import 'package:niman/src/ui/app_switch_list_tile.dart';
import 'package:niman/src/ui/diagram_builder/add_button.dart';
import 'package:niman/src/ui/diagram_builder/builder_action_bar.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/builder_deletes.dart';
import 'package:niman/src/ui/diagram_builder/builder_heading.dart';
import 'package:niman/src/ui/diagram_builder/draft_text_field.dart';
import 'package:niman/src/ui/diagram_builder/pie_slice_row.dart';
import 'package:niman/src/ui/diagram_builder/row_keys.dart';
import 'package:niman/src/ui/diagram_builder/row_moves.dart';
import 'package:niman/src/ui/diagram_builder/row_revealer.dart';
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
  late final RowKeys _keys = RowKeys(_pie.slices);
  final RowRevealer _rows = RowRevealer();
  int _seenReveal = 0;
  int? _fresh;

  DiagramBuilderController get _controller => widget.controller;

  PieDraft get _pie => widget.controller.draft as PieDraft;

  @override
  void initState() {
    super.initState();
    _seenReveal = _controller.revealTick;
    _controller.addListener(_onController);
  }

  @override
  void dispose() {
    _controller.removeListener(_onController);
    _rows.dispose();
    super.dispose();
  }

  void _onController() {
    _keys.follow(_pie.slices);
    final ids = [for (var i = 0; i < _keys.length; i++) _keys[i]];
    _rows.keepOnly(ids);
    if (_controller.revealTick == _seenReveal) return;
    _seenReveal = _controller.revealTick;
    switch (_controller.part) {
      case DraftRow(:final index):
        _rows.reveal(ids, index);
      case DraftTitle():
        _rows.revealTop();
      case _:
    }
  }

  void _set(PieDraft pie, {Object? typing}) =>
      _controller.update(pie, typing: typing);

  void _add() {
    final index = _pie.slices.length;
    _fresh = index;
    _controller.update(_pie.addSlice(), select: DraftRow(index), reveal: true);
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
              scrollController: _rows.scroll,
              buildDefaultDragHandles: false,
              padding: const EdgeInsets.only(bottom: 8),
              header: _header(pie),
              itemCount: pie.slices.length,
              onReorderItem: (from, to) => _set(_pie.moveSlice(from, to)),
              itemBuilder: (context, index) {
                final slice = pie.slices[index];
                return PieSliceRow(
                  key: _rows.keyOf(_keys[index]),
                  index: index,
                  slice: slice,
                  color:
                      series[index < series.length ? index : series.length - 1],
                  selected: _controller.part == DraftRow(index),
                  autofocus: fresh == index,
                  onSelect: () => _controller.select(DraftRow(index)),
                  onLabel: (label) => _set(
                    _pie.updateSlice(index, label: label),
                    typing: DraftRow(index),
                  ),
                  onValue: (value) =>
                      _set(_pie.updateSlice(index, value: value)),
                  onTypedValue: (value) => _set(
                    _pie.updateSlice(index, value: value),
                    typing: ('value', index),
                  ),
                  onDelete: () => unawaited(
                    deletePart(context, _controller, DraftRow(index)),
                  ),
                  moves: () => rowMoves(_controller, DraftRow(index), index),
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
            onFocus: () => _controller.select(const DraftTitle()),
            onChanged: (title) =>
                _set(_pie.withTitle(title), typing: const DraftTitle()),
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
