import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/ui/diagram_builder/add_button.dart';
import 'package:niman/src/ui/diagram_builder/builder_action_bar.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/builder_deletes.dart';
import 'package:niman/src/ui/diagram_builder/builder_empty.dart';
import 'package:niman/src/ui/diagram_builder/flowchart_arrow_row.dart';
import 'package:niman/src/ui/diagram_builder/flowchart_arrow_sheet.dart';
import 'package:niman/src/ui/diagram_builder/flowchart_step_row.dart';
import 'package:niman/src/ui/diagram_builder/row_action.dart';
import 'package:niman/src/ui/diagram_builder/row_keys.dart';
import 'package:niman/src/ui/diagram_builder/row_revealer.dart';
import 'package:niman/src/ui/strings.dart';

enum _Tab { steps, arrows }

/// The flowchart builder's form (#1415): a direction, the steps and the
/// arrows as two lists, and what adds to them.
final class FlowchartForm extends StatefulWidget {
  /// A form over [controller]'s flowchart.
  const new({required this.controller, super.key});

  /// What is being built.
  final DiagramBuilderController controller;

  @override
  State<FlowchartForm> createState() => _FlowchartFormState();
}

final class _FlowchartFormState extends State<FlowchartForm> {
  _Tab _tab = _Tab.steps;
  late final RowKeys _arrowKeys = RowKeys(_chart.arrows);
  final RowRevealer _stepRows = RowRevealer();
  final RowRevealer _arrowRows = RowRevealer();
  int _seenReveal = 0;
  String? _fresh;

  DiagramBuilderController get _controller => widget.controller;

  FlowchartDraft get _chart => widget.controller.draft as FlowchartDraft;

  @override
  void initState() {
    super.initState();
    _seenReveal = _controller.revealTick;
    _controller.addListener(_onController);
  }

  @override
  void dispose() {
    _controller.removeListener(_onController);
    _stepRows.dispose();
    _arrowRows.dispose();
    super.dispose();
  }

  void _onController() {
    final chart = _chart;
    _arrowKeys.follow(chart.arrows);
    _stepRows.keepOnly(chart.steps.map((step) => step.id));
    _arrowRows.keepOnly(_arrowIds);
    if (_controller.revealTick == _seenReveal) return;
    _seenReveal = _controller.revealTick;
    switch (_controller.part) {
      case DraftBox(:final id):
        _show(_Tab.steps);
        final ids = [for (final step in chart.steps) step.id];
        _stepRows.reveal(ids, ids.indexOf(id));
      case DraftRow(:final index):
        _show(_Tab.arrows);
        _arrowRows.reveal(_arrowIds, index);
      case _:
    }
  }

  List<Object> get _arrowIds => [
    for (var i = 0; i < _arrowKeys.length; i++) _arrowKeys[i],
  ];

  void _show(_Tab tab) {
    if (_tab != tab) setState(() => _tab = tab);
  }

  void _addStep(StepShape shape) {
    final next = _chart.addStep(shape: shape);
    final id = next.steps.last.id;
    _fresh = id;
    _controller.update(next, select: DraftBox(id), reveal: true);
  }

  Future<void> _addArrow() async {
    final chart = _chart;
    if (chart.steps.isEmpty) return;
    final arrow = await showArrowEditor(
      context,
      chart: chart,
      from: _controller.selected,
    );
    if (arrow == null || !mounted) return;
    final next = _chart.addArrow(arrow);
    _controller.update(
      next,
      select: DraftRow(next.arrows.length - 1),
      reveal: true,
    );
  }

  Future<void> _editArrow(int index) async {
    _controller.select(DraftRow(index));
    final chart = _chart;
    final arrow = await showArrowEditor(
      context,
      chart: chart,
      initial: chart.arrows[index],
    );
    if (arrow == null || !mounted) return;
    _controller.update(_chart.updateArrow(index, arrow));
  }

  void _delete(DraftPart part) =>
      unawaited(deletePart(context, _controller, part));

  void _duplicate(StepDraft step) {
    final next = _chart.addStep(label: step.label, shape: step.shape);
    _controller.update(
      next,
      select: DraftBox(next.steps.last.id),
      reveal: true,
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) {
      final chart = _chart;
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: Row(
              children: [
                Text(
                  AppStrings.diagramBuilderDirection,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(width: 12),
                Expanded(child: _direction(chart)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
            child: SegmentedButton<_Tab>(
              key: const Key('flowchart-tabs'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: _Tab.steps,
                  label: Text(
                    AppStrings.diagramBuilderStepsTab(chart.steps.length),
                  ),
                ),
                ButtonSegment(
                  value: _Tab.arrows,
                  label: Text(
                    AppStrings.diagramBuilderArrowsTab(chart.arrows.length),
                  ),
                ),
              ],
              selected: {_tab},
              onSelectionChanged: (set) => _show(set.first),
            ),
          ),
          Expanded(child: _tab == _Tab.steps ? _steps(chart) : _arrows(chart)),
          BuilderActionBar(
            children: [
              AddButton(
                key: const Key('flowchart-add-step'),
                label: AppStrings.diagramBuilderAddStep,
                onPressed: () => _addStep(StepShape.box),
              ),
              AddButton(
                key: const Key('flowchart-add-choice'),
                label: AppStrings.diagramBuilderAddChoice,
                onPressed: () => _addStep(StepShape.choice),
              ),
              AddButton(
                key: const Key('flowchart-add-arrow'),
                label: AppStrings.diagramBuilderAddArrow,
                onPressed: chart.steps.isEmpty
                    ? null
                    : () => unawaited(_addArrow()),
              ),
            ],
          ),
        ],
      );
    },
  );

  Widget _direction(FlowchartDraft chart) =>
      SegmentedButton<FlowchartDirection>(
        key: const Key('flowchart-direction'),
        showSelectedIcon: false,
        segments: [
          ButtonSegment(
            value: FlowchartDirection.down,
            icon: const Icon(Icons.arrow_downward),
            tooltip: AppStrings.diagramBuilderDirectionDown,
          ),
          ButtonSegment(
            value: FlowchartDirection.right,
            icon: const Icon(Icons.arrow_forward),
            tooltip: AppStrings.diagramBuilderDirectionRight,
          ),
          ButtonSegment(
            value: FlowchartDirection.up,
            icon: const Icon(Icons.arrow_upward),
            tooltip: AppStrings.diagramBuilderDirectionUp,
          ),
          ButtonSegment(
            value: FlowchartDirection.left,
            icon: const Icon(Icons.arrow_back),
            tooltip: AppStrings.diagramBuilderDirectionLeft,
          ),
        ],
        selected: {chart.direction},
        onSelectionChanged: (set) =>
            _controller.update(chart.withDirection(set.first)),
      );

  Widget _steps(FlowchartDraft chart) {
    if (chart.steps.isEmpty) {
      return BuilderEmpty(text: AppStrings.diagramBuilderNoSteps);
    }
    final fresh = _fresh;
    _fresh = null;
    return ReorderableListView.builder(
      key: const Key('flowchart-steps'),
      scrollController: _stepRows.scroll,
      buildDefaultDragHandles: false,
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: chart.steps.length,
      onReorderItem: (from, to) =>
          _controller.update(_chart.moveStep(from, to)),
      itemBuilder: (context, index) {
        final step = chart.steps[index];
        return FlowchartStepRow(
          key: _stepRows.keyOf(step.id),
          index: index,
          step: step,
          selected: _controller.selected == step.id,
          autofocus: fresh == step.id,
          onSelect: () => _controller.select(DraftBox(step.id)),
          onLabel: (label) => _controller.update(
            _chart.updateStep(step.id, label: label),
            typing: DraftBox(step.id),
          ),
          onShape: (shape) =>
              _controller.update(_chart.updateStep(step.id, shape: shape)),
          onAction: (action) => action == RowAction.delete
              ? _delete(DraftBox(step.id))
              : _duplicate(step),
        );
      },
    );
  }

  Widget _arrows(FlowchartDraft chart) {
    if (chart.arrows.isEmpty) {
      return BuilderEmpty(text: AppStrings.diagramBuilderNoArrows);
    }
    return ReorderableListView.builder(
      key: const Key('flowchart-arrows'),
      scrollController: _arrowRows.scroll,
      buildDefaultDragHandles: false,
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: chart.arrows.length,
      onReorderItem: (from, to) =>
          _controller.update(_chart.moveArrow(from, to)),
      itemBuilder: (context, index) => FlowchartArrowRow(
        key: _arrowRows.keyOf(_arrowKeys[index]),
        index: index,
        arrow: chart.arrows[index],
        chart: chart,
        selected: _controller.part == DraftRow(index),
        onEdit: () => unawaited(_editArrow(index)),
        onDelete: () => _delete(DraftRow(index)),
      ),
    );
  }
}
