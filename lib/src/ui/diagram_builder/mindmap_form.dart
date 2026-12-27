import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/kept_lines.dart';
import 'package:niman/src/diagrams/builder/mindmap_draft.dart';
import 'package:niman/src/ui/diagram_builder/add_button.dart';
import 'package:niman/src/ui/diagram_builder/builder_action_bar.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/builder_deletes.dart';
import 'package:niman/src/ui/diagram_builder/draft_text_field.dart';
import 'package:niman/src/ui/diagram_builder/kept_lines_section.dart';
import 'package:niman/src/ui/diagram_builder/mindmap_actions.dart';
import 'package:niman/src/ui/diagram_builder/row_action.dart';
import 'package:niman/src/ui/diagram_builder/row_drag_handle.dart';
import 'package:niman/src/ui/diagram_builder/row_frame.dart';
import 'package:niman/src/ui/diagram_builder/row_menu.dart';
import 'package:niman/src/ui/diagram_builder/row_moves.dart';
import 'package:niman/src/ui/diagram_builder/row_revealer.dart';
import 'package:niman/src/ui/diagram_builder/selection_action.dart';
import 'package:niman/src/ui/strings.dart';

/// The mind map builder's form (#1585): the outline, a topic a row, each as
/// far in as it is deep, and what adds to it and moves the selected one a
/// level in or out.
final class MindMapForm extends StatefulWidget {
  /// A form over [controller]'s mind map.
  const new({required this.controller, super.key});

  /// What is being built.
  final DiagramBuilderController controller;

  @override
  State<MindMapForm> createState() => _MindMapFormState();
}

final class _MindMapFormState extends State<MindMapForm> {
  final RowRevealer _rows = RowRevealer();
  late int _seenReveal = _controller.revealTick;

  /// The topic added from the form, whose field takes the focus.
  String? _fresh;

  DiagramBuilderController get _controller => widget.controller;

  MindMapDraft get _map => _controller.draft as MindMapDraft;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onController);
  }

  @override
  void dispose() {
    _controller.removeListener(_onController);
    _rows.dispose();
    super.dispose();
  }

  void _onController() {
    final ids = [for (final topic in _map.topics) topic.id];
    _rows.keepOnly(ids);
    if (_controller.revealTick == _seenReveal) return;
    _seenReveal = _controller.revealTick;
    if (_controller.selected case final id?) {
      _rows.reveal(ids, ids.indexOf(id));
    }
  }

  void _add(void Function(DiagramBuilderController, String?) add, String? id) {
    add(_controller, id);
    setState(() => _fresh = _controller.selected);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) {
      final map = _map;
      final fresh = _fresh;
      _fresh = null;
      final [outdent, indent] = mindLevelActions(
        _controller,
        _controller.selected,
      );
      return Column(
        children: [
          Expanded(
            child: ReorderableListView.builder(
              key: const Key('mindmap-topics'),
              scrollController: _rows.scroll,
              buildDefaultDragHandles: false,
              padding: const EdgeInsets.symmetric(vertical: 8),
              footer: KeptLinesSection(
                lines: keptByTopic(map),
                controller: _controller,
              ),
              itemCount: map.topics.length,
              onReorderItem: (from, to) =>
                  _controller.update(_map.moveRow(from, to)),
              itemBuilder: (context, index) => _TopicRow(
                key: _rows.keyOf(map.topics[index].id),
                controller: _controller,
                index: index,
                autofocus: fresh == map.topics[index].id,
                onAddUnder: () => _add(addTopicUnder, map.topics[index].id),
                onAddAfter: () => _add(addTopicAfter, map.topics[index].id),
              ),
            ),
          ),
          BuilderActionBar(
            children: [
              AddButton(
                key: const Key('mindmap-add-topic'),
                label: AppStrings.courseTopic,
                onPressed: () => _add(addTopicAfter, _controller.selected),
              ),
              AddButton(
                key: const Key('mindmap-outdent'),
                label: outdent.label,
                icon: Icons.format_indent_decrease,
                onPressed: outdent.onPressed,
              ),
              AddButton(
                key: const Key('mindmap-indent'),
                label: indent.label,
                icon: Icons.format_indent_increase,
                onPressed: indent.onPressed,
              ),
            ],
          ),
        ],
      );
    },
  );
}

/// One topic of the outline: its handle, its outline, its text and its menu.
final class _TopicRow extends StatelessWidget {
  const new({
    required this.controller,
    required this.index,
    required this.autofocus,
    required this.onAddUnder,
    required this.onAddAfter,
    super.key,
  });

  final DiagramBuilderController controller;
  final int index;
  final bool autofocus;
  final VoidCallback onAddUnder;
  final VoidCallback onAddAfter;

  /// How far in one level is, and how many levels still show: past them a
  /// phone's row would have no room for its text.
  static const double _level = 18;
  static const int _levels = 7;

  @override
  Widget build(BuildContext context) {
    final map = controller.draft as MindMapDraft;
    final topic = map.topics[index];
    final part = DraftBox(topic.id);
    final color = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: math.min(topic.depth, _levels) * _level,
      ),
      child: RowFrame(
        selected: controller.part == part,
        onTap: () => controller.select(part),
        child: Row(
          children: [
            // The root stays first: its place is kept, for the rows to line
            // up.
            if (index == 0)
              const SizedBox(width: 40)
            else
              RowDragHandle(index: index),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: DraftTextField(
                  fieldKey: Key('topic-text-$index'),
                  value: topic.label,
                  label: AppStrings.diagramBuilderText,
                  autofocus: autofocus,
                  onFocus: () => controller.select(part),
                  onChanged: (text) => controller.update(
                    (controller.draft as MindMapDraft).withTextAt(index, text),
                    typing: part,
                  ),
                  // An outline goes on with the next one.
                  onSubmitted: onAddAfter,
                ),
              ),
            ),
            RowMenu(
              key: Key('topic-menu-$index'),
              actions: [if (index > 0) RowAction.delete],
              moves: index == 0
                  ? null
                  : () => rowMoves(controller, part, index),
              more: [
                SelectionAction(
                  name: 'under',
                  label: AppStrings.diagramBuilderAddTopicUnder,
                  icon: const Icon(Icons.subdirectory_arrow_right, size: 20),
                  onPressed: onAddUnder,
                ),
                if (index > 0) ...mindLevelActions(controller, topic.id),
                mindShapeAction(controller, topic.id, color),
              ],
              onAction: (_) => unawaited(deletePart(context, controller, part)),
            ),
          ],
        ),
      ),
    );
  }
}
