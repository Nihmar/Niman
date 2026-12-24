/// The scenes of the project no chapter names (#1592), under the columns: a
/// scene is dragged from here into a chapter, and out of one to here.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_board_controller.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_card_draggable.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_places.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/projects/manuscript/manuscript_actions.dart';
import 'package:niman/src/ui/projects/manuscript/manuscript_scenes.dart';
import 'package:niman/src/ui/strings.dart';

/// The strip under the columns.
final class NotPlaced extends StatelessWidget {
  /// The scenes out of the book of [scenes], over [controller]'s board.
  const new({
    required this.scenes,
    required this.actions,
    required this.controller,
    super.key,
  });

  /// The scenes on screen.
  final ManuscriptScenes scenes;

  /// What is done to them.
  final ManuscriptActions actions;

  /// The board they are dragged over.
  final KanbanBoardController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DragTarget<CardPos>(
      onWillAcceptWithDetails: (details) => details.data.column >= 0,
      onAcceptWithDetails: (details) => controller.delete(details.data),
      builder: (context, over, _) => DecoratedBox(
        key: const Key('manuscript-not-placed'),
        decoration: BoxDecoration(
          color: over.isEmpty
              ? null
              : theme.colorScheme.primary.withValues(alpha: 0.08),
          border: Border(
            top: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppStrings.manuscriptNotPlaced,
                style: theme.textTheme.titleSmall,
              ),
              Text(
                AppStrings.manuscriptNotPlacedAbout,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 96),
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final (index, entry) in scenes.notPlaced.indexed)
                        _scene(context, index, entry),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _scene(BuildContext context, int index, SceneEntry entry) {
    final chip = InputChip(
      key: Key('manuscript-unplaced-${entry.note!.path}'),
      label: Text(entry.name),
      onPressed: () => actions.open(context, entry),
      onDeleted: scenes.manuscript.chapters.isEmpty
          ? null
          : () => unawaited(_placeIn(context, entry)),
      deleteIcon: const Icon(Icons.add, size: 18),
      deleteButtonTooltipMessage: AppStrings.kanbanMoveTo,
    );
    return KanbanCardDraggable(
      data: (column: -1, card: index),
      feedback: (_) => Material(color: Colors.transparent, child: chip),
      onStart: () => controller.dragging.value = (column: -1, card: index),
      onUpdate: controller.dragUpdate,
      onEnd: controller.dragEnd,
      child: chip,
    );
  }

  /// The chapters, in a menu: the scene goes at the end of the one picked.
  Future<void> _placeIn(BuildContext context, SceneEntry entry) async {
    final box = context.findRenderObject()! as RenderBox;
    final at = box.localToGlobal(Offset.zero) & box.size;
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final chapter = await showMenu<int>(
      context: context,
      position: RelativeRect.fromRect(at, Offset.zero & overlay.size),
      items: [
        for (final chapter in scenes.manuscript.chapters)
          menuItem(
            context,
            key: Key('manuscript-place-${chapter.index}'),
            value: chapter.index,
            child: Text(chapter.name),
          ),
      ],
    );
    if (chapter != null) await actions.place(entry, chapter);
  }
}
