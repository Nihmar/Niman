import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/flowchart_colours.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_groups.dart';
import 'package:niman/src/diagrams/builder/kept_lines.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/ui/diagram_builder/add_button.dart';
import 'package:niman/src/ui/diagram_builder/add_menu_button.dart';
import 'package:niman/src/ui/diagram_builder/builder_action_bar.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/builder_deletes.dart';
import 'package:niman/src/ui/diagram_builder/builder_empty.dart';
import 'package:niman/src/ui/diagram_builder/colour_actions.dart';
import 'package:niman/src/ui/diagram_builder/flowchart_arrow_row.dart';
import 'package:niman/src/ui/diagram_builder/flowchart_arrow_sheet.dart';
import 'package:niman/src/ui/diagram_builder/flowchart_group_row.dart';
import 'package:niman/src/ui/diagram_builder/flowchart_step_row.dart';
import 'package:niman/src/ui/diagram_builder/group_action.dart';
import 'package:niman/src/ui/diagram_builder/kept_lines_section.dart';
import 'package:niman/src/ui/diagram_builder/row_action.dart';
import 'package:niman/src/ui/diagram_builder/row_keys.dart';
import 'package:niman/src/ui/diagram_builder/row_moves.dart';
import 'package:niman/src/ui/diagram_builder/row_revealer.dart';
import 'package:niman/src/ui/diagram_builder/selection_action.dart';
import 'package:niman/src/ui/diagram_builder/state_actions.dart';
import 'package:niman/src/ui/diagram_builder/step_shape_glyph.dart';
import 'package:niman/src/ui/strings.dart';

enum _Tab { steps, arrows, groups }

/// The flowchart builder's form (#1415): a direction, the steps, the arrows
/// and the groups as three lists, and what adds to them.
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
  final RowRevealer _groupRows = RowRevealer();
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
    _groupRows.dispose();
    super.dispose();
  }

  void _onController() {
    final chart = _chart;
    _arrowKeys.follow(chart.arrows);
    _stepRows.keepOnly(chart.steps.map((step) => step.id));
    _arrowRows.keepOnly(_arrowIds);
    _groupRows.keepOnly(chart.groups.map((group) => group.id));
    if (_controller.revealTick == _seenReveal) return;
    _seenReveal = _controller.revealTick;
    switch (_controller.part) {
      case DraftBox(:final id) when chart.group(id) != null:
        _show(_Tab.groups);
        final ids = [for (final group in chart.groups) group.id];
        _groupRows.reveal(ids, ids.indexOf(id));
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

  void _addStep(StepShape? shape) {
    // Beside the selected one: in its group, or in the group itself.
    final at = _controller.selected;
    final id = _chart.freshId;
    final next = _chart.addStep(
      shape: shape,
      group: at == null ? null : _chart.group(at)?.id ?? _chart.step(at)?.group,
    );
    _fresh = id;
    _controller.update(next, select: DraftBox(id), reveal: true);
  }

  /// Puts the selected step in a new group, or, with none selected, adds an
  /// empty one.
  void _addGroup() {
    final at = _controller.selected;
    final step = at == null ? null : _chart.step(at);
    final id = _chart.freshId;
    final next = _chart.addGroup(parent: step?.group);
    _fresh = id;
    _controller.update(
      step == null ? next : next.withStepIn(step.id, id),
      select: DraftBox(id),
      reveal: true,
    );
  }

  Future<void> _addArrow() async {
    final chart = _chart;
    if (chart.arrowStarts.isEmpty) return;
    final arrow = await showArrowEditor(
      context,
      chart: chart,
      from: _controller.selected,
    );
    if (arrow == null || !mounted) return;
    final next = _chart.addArrow(arrow);
    _controller.update(
      next,
      select: DraftRow(next.placeOf(arrow)),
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
    final next = _chart.updateArrow(index, arrow);
    _controller.update(next, select: DraftRow(next.placeOf(arrow)));
  }

  void _delete(DraftPart part) =>
      unawaited(deletePart(context, _controller, part));

  void _duplicate(StepDraft step) {
    final id = _chart.freshId;
    _controller.update(
      _chart.duplicateStep(step.id),
      select: DraftBox(id),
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
                    chart.isState
                        ? AppStrings.diagramBuilderStatesTab(chart.steps.length)
                        : AppStrings.diagramBuilderStepsTab(chart.steps.length),
                  ),
                ),
                ButtonSegment(
                  value: _Tab.arrows,
                  label: Text(
                    AppStrings.diagramBuilderArrowsTab(chart.arrows.length),
                  ),
                ),
                ButtonSegment(
                  value: _Tab.groups,
                  label: Text(
                    AppStrings.diagramBuilderGroupsTab(chart.groups.length),
                  ),
                ),
              ],
              selected: {_tab},
              onSelectionChanged: (set) => _show(set.first),
            ),
          ),
          Expanded(
            child: switch (_tab) {
              _Tab.steps => _steps(chart),
              _Tab.arrows => _arrows(chart),
              _Tab.groups => _groups(chart),
            },
          ),
          BuilderActionBar(
            children: [
              AddButton(
                key: const Key('flowchart-add-step'),
                label: chart.isState
                    ? AppStrings.diagramBuilderAddState
                    : AppStrings.diagramBuilderAddStep,
                onPressed: () => _addStep(null),
              ),
              AddButton(
                key: const Key('flowchart-add-choice'),
                label: AppStrings.diagramBuilderAddChoice,
                onPressed: () => _addStep(StepShape.choice),
              ),
              AddButton(
                key: const Key('flowchart-add-arrow'),
                label: AppStrings.diagramBuilderAddArrow,
                onPressed: chart.arrowStarts.isEmpty
                    ? null
                    : () => unawaited(_addArrow()),
              ),
              AddButton(
                key: const Key('flowchart-add-group'),
                label: AppStrings.diagramBuilderGroup,
                onPressed: _addGroup,
              ),
              if (chart.isState)
                AddMenuButton(
                  key: const Key('state-add-more'),
                  icon: Icons.more_horiz,
                  isCompact: true,
                  action: _more(chart),
                ),
            ],
          ),
        ],
      );
    },
  );

  /// The rest of what a state diagram is made of.
  SelectionAction _more(FlowchartDraft chart) {
    final at = _controller.selected;
    final on = at == null ? null : chart.step(at);
    return SelectionAction.menu(
      name: 'add',
      label: AppStrings.diagramBuilderMore,
      icon: const Icon(Icons.more_horiz),
      value: '',
      choices: [
        SelectionChoice(
          label: AppStrings.diagramBuilderShapeFork,
          isCurrent: false,
          onChosen: () => _addStep(StepShape.fork),
        ),
        for (final action in [
          for (final isEnd in const [false, true])
            terminalAction(
              _controller,
              on == null || chart.isStep(on) ? at : null,
              isEnd: isEnd,
            ),
          addNoteAction(
            _controller,
            on == null || chart.isStep(on) ? at : null,
          ),
        ])
          if (action.onPressed case final add?)
            SelectionChoice(
              label: action.label,
              isCurrent: false,
              onChosen: add,
            ),
      ],
    );
  }

  Widget _direction(FlowchartDraft chart) =>
      SegmentedButton<FlowchartDirection>(
        key: const Key('flowchart-direction'),
        showSelectedIcon: false,
        segments: [
          for (final direction in FlowchartDirection.values)
            ButtonSegment(
              value: direction,
              icon: Icon(directionIcon(direction)),
              tooltip: directionLabel(direction),
            ),
        ],
        selected: {chart.direction},
        onSelectionChanged: (set) =>
            _controller.update(chart.withDirection(set.first)),
      );

  Widget _kept(List<KeptLine> lines) =>
      KeptLinesSection(lines: lines, controller: _controller);

  Widget _groups(FlowchartDraft chart) {
    final kept = keptByGroup(chart);
    if (chart.groups.isEmpty) {
      return BuilderEmpty(
        text: chart.isState
            ? AppStrings.diagramBuilderNoStateGroups
            : AppStrings.diagramBuilderNoGroups,
      );
    }
    final fresh = _fresh;
    _fresh = null;
    return ListView(
      key: const Key('flowchart-groups'),
      controller: _groupRows.scroll,
      padding: const EdgeInsets.only(bottom: 8),
      children: [
        for (final group in chart.groups)
          FlowchartGroupRow(
            key: _groupRows.keyOf(group.id),
            controller: _controller,
            group: group,
            autofocus: fresh == group.id,
          ),
        _kept(kept),
      ],
    );
  }

  Widget _steps(FlowchartDraft chart) {
    final kept = keptByStep(chart);
    if (chart.steps.isEmpty && kept.isEmpty) {
      return BuilderEmpty(
        text: chart.isState
            ? AppStrings.diagramBuilderNoStates
            : AppStrings.diagramBuilderNoSteps,
      );
    }
    final fresh = _fresh;
    _fresh = null;
    return ReorderableListView.builder(
      key: const Key('flowchart-steps'),
      scrollController: _stepRows.scroll,
      buildDefaultDragHandles: false,
      padding: const EdgeInsets.only(bottom: 8),
      footer: _kept(kept),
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
          group: step.group == null ? null : chart.shownNameOf(step.group!),
          isState: chart.isState,
          noteOn: step.noteOn == null
              ? null
              : AppStrings.diagramBuilderNoteOn(stepName(chart, step.noteOn!)),
          more: chart.isState
              ? stateActions(context, _controller, step.id)
              : [
                  flowColourAction(context, _controller, step.id),
                  groupAction(context, _controller, step.id),
                ],
          moves: () => rowMoves(_controller, DraftBox(step.id), index),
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
      return BuilderEmpty(
        text: chart.isState
            ? AppStrings.diagramBuilderNoStateArrows
            : AppStrings.diagramBuilderNoArrows,
      );
    }
    return ReorderableListView.builder(
      key: const Key('flowchart-arrows'),
      scrollController: _arrowRows.scroll,
      buildDefaultDragHandles: false,
      padding: const EdgeInsets.only(bottom: 8),
      footer: _kept(keptByArrow(chart)),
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
        moves: () => rowMoves(_controller, DraftRow(index), index),
      ),
    );
  }
}
