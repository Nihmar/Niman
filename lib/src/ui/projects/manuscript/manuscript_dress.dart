import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/kanban/kanban_card.dart';
import 'package:niman/src/projects/manuscript.dart';
import 'package:niman/src/ui/kinds/kanban/board_dress.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_places.dart';
import 'package:niman/src/ui/projects/manuscript/manuscript_actions.dart';
import 'package:niman/src/ui/projects/manuscript/manuscript_scenes.dart';
import 'package:niman/src/ui/projects/manuscript/scene_facts.dart';
import 'package:niman/src/ui/strings.dart';

/// The Manuscript as a board (#1592): a chapter is a column, a scene a card.
final class ManuscriptDress implements BoardDress {
  /// The dress over [scenes], whose edits are [actions].
  const new({required this.scenes, required this.actions});

  /// The scenes on screen.
  final ManuscriptScenes scenes;

  /// What is done to them.
  final ManuscriptActions actions;

  SceneEntry? _entryAt(CardPos at) => switch (scenes.manuscript.chapters
      .elementAtOrNull(at.column)
      ?.lines
      .elementAtOrNull(at.card)) {
    final ManuscriptLine line => scenes.entries[line],
    null => null,
  };

  @override
  Widget face(BuildContext context, KanbanCard card, CardPos at) =>
      switch (_entryAt(at)) {
        final entry? => SceneFacts(entry: entry, scenes: scenes),
        // A line of the writer's own, as it is written.
        null => Text(
          card.title,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(fontStyle: FontStyle.italic),
        ),
      };

  @override
  bool open(BuildContext context, CardPos at) {
    final entry = _entryAt(at);
    if (entry == null) return false;
    actions.open(context, entry);
    return true;
  }

  @override
  bool get canAdd => actions.project != null;

  @override
  void add(BuildContext context, int column, String title) =>
      unawaited(actions.addScene(context, column, title));

  @override
  void place(int from, CardPos to) => unawaited(
    actions.place(scenes.notPlaced[from], to.column, index: to.card),
  );

  @override
  Widget count(BuildContext context, int column) {
    final theme = Theme.of(context);
    return Text(
      '${scenes.wordsOf(scenes.manuscript.chapters[column])}',
      key: Key('manuscript-words-$column'),
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }

  @override
  Widget? under(BuildContext context, int column) {
    final chapter = scenes.manuscript.chapters[column];
    if (chapter.part < 0 && chapter.asides.isEmpty) return null;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (chapter.part >= 0)
            Text(scenes.manuscript.parts[chapter.part].name, style: muted),
          for (final aside in chapter.asides)
            Text(
              aside,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: muted?.copyWith(fontStyle: FontStyle.italic),
            ),
        ],
      ),
    );
  }

  @override
  bool canMoveColumn(int column, {required bool right}) =>
      actions.canStep(column, later: right);

  @override
  void stepColumn(int column, {required bool right}) =>
      actions.stepChapter(column, later: right);

  @override
  ({
    String addCard,
    String cardHint,
    String removeCard,
    String addColumn,
    String columnHint,
    String removeColumn,
  })
  get words => (
    addCard: AppStrings.manuscriptAddScene,
    cardHint: AppStrings.manuscriptSceneHint,
    removeCard: AppStrings.manuscriptTakeOut,
    addColumn: AppStrings.manuscriptAddChapter,
    columnHint: AppStrings.manuscriptChapterHint,
    removeColumn: AppStrings.manuscriptDeleteChapter,
  );
}
