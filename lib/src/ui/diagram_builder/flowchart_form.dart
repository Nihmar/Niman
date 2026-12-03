import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/ui/diagram_builder/add_button.dart';
import 'package:niman/src/ui/diagram_builder/builder_action_bar.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/builder_empty.dart';
import 'package:niman/src/ui/diagram_builder/confirm_builder_dialog.dart';
import 'package:niman/src/ui/diagram_builder/flowchart_arrow_row.dart';
import 'package:niman/src/ui/diagram_builder/flowchart_arrow_sheet.dart';
import 'package:niman/src/ui/diagram_builder/flowchart_step_row.dart';
import 'package:niman/src/ui/diagram_builder/row_action.dart';
import 'package:niman/src/ui/diagram_builder/row_keys.dart';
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
  late RowKeys _arrowKeys = RowKeys(_chart.arrows.length);
  final Map<String, GlobalKey> _stepKeys = {};
  final ScrollController _scroll = ScrollController();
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
    _scroll.dispose();
    super.dispose();
  }

  void _onController() {
    if (_controller.revealTick == _seenReveal) return;
    _seenReveal = _controller.revealTick;
    if (_tab != _Tab.steps) setState(() => _tab = _Tab.steps);
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  /// Brings the selected step's row into view; a row not built yet (the
  /// list is lazy) is reached by a jump to where it should be.
  void _reveal({bool retry = true}) {
    final id = _controller.selected;
    if (!mounted || id == null) return;
    final context = _stepKeys[id]?.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(context, alignment: 0.3);
      return;
    }
    if (!retry || !_scroll.hasClients) return;
    final index = _chart.steps.indexWhere((s) => s.id == id);
    if (index < 0) return;
    _scroll.jumpTo((index * 84.0).clamp(0, _scroll.position.maxScrollExtent));
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal(retry: false));
  }

  void _set(FlowchartDraft chart, {String? select, bool reveal = false}) =>
      _controller.update(chart, select: select, reveal: reveal);

  void _addStep(StepShape shape) {
    final next = _chart.addStep(shape: shape);
    _fresh = next.steps.last.id;
    _tab = _Tab.steps;
    _set(next, select: _fresh, reveal: true);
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
    _arrowKeys.add();
    setState(() => _tab = _Tab.arrows);
    _set(_chart.addArrow(arrow));
  }

  Future<void> _editArrow(int index) async {
    final chart = _chart;
    final arrow = await showArrowEditor(
      context,
      chart: chart,
      initial: chart.arrows[index],
    );
    if (arrow == null || !mounted) return;
    _set(_chart.updateArrow(index, arrow));
  }

  void _deleteArrow(int index) {
    _arrowKeys.removeAt(index);
    _set(_chart.removeArrow(index));
  }

  Future<void> _deleteStep(StepDraft step) async {
    final touching = _chart.arrows
        .where((a) => a.from == step.id || a.to == step.id)
        .length;
    if (touching > 0) {
      final go = await confirmBuilderDialog(
        context,
        title: AppStrings.diagramBuilderDeleteStepTitle,
        body: AppStrings.diagramBuilderDeleteStepBody(touching),
        confirm: AppStrings.actionDelete,
      );
      if (!go || !mounted) return;
    }
    final next = _chart.removeStep(step.id);
    _stepKeys.remove(step.id);
    _arrowKeys = RowKeys(next.arrows.length);
    if (_controller.selected == step.id) _controller.select(null);
    _set(next);
  }

  void _duplicate(StepDraft step) {
    final next = _chart.addStep(label: step.label, shape: step.shape);
    _set(next, select: next.steps.last.id, reveal: true);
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
              onSelectionChanged: (set) => setState(() => _tab = set.first),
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
        onSelectionChanged: (set) => _set(chart.withDirection(set.first)),
      );

  Widget _steps(FlowchartDraft chart) {
    if (chart.steps.isEmpty) {
      return BuilderEmpty(text: AppStrings.diagramBuilderNoSteps);
    }
    final fresh = _fresh;
    _fresh = null;
    return ReorderableListView.builder(
      key: const Key('flowchart-steps'),
      scrollController: _scroll,
      buildDefaultDragHandles: false,
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: chart.steps.length,
      onReorderItem: (from, to) => _set(_chart.moveStep(from, to)),
      itemBuilder: (context, index) {
        final step = chart.steps[index];
        return FlowchartStepRow(
          key: _stepKeys.putIfAbsent(step.id, GlobalKey.new),
          index: index,
          step: step,
          selected: _controller.selected == step.id,
          autofocus: fresh == step.id,
          onSelect: () => _controller.select(step.id),
          onLabel: (label) => _set(_chart.updateStep(step.id, label: label)),
          onShape: (shape) => _set(_chart.updateStep(step.id, shape: shape)),
          onAction: (action) => action == RowAction.delete
              ? unawaited(_deleteStep(step))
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
      buildDefaultDragHandles: false,
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: chart.arrows.length,
      onReorderItem: (from, to) {
        _arrowKeys.move(from, to);
        _set(_chart.moveArrow(from, to));
      },
      itemBuilder: (context, index) => FlowchartArrowRow(
        key: ValueKey(_arrowKeys[index]),
        index: index,
        arrow: chart.arrows[index],
        chart: chart,
        onEdit: () => unawaited(_editArrow(index)),
        onDelete: () => _deleteArrow(index),
      ),
    );
  }
}
