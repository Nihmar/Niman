/// The Manuscript as a list (#1592): a table on a wide window, two lines a
/// scene on a phone; filtered, ordered and grouped, and, as the book is, its
/// scenes moved by their handle.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/projects/manuscript.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_move_sheet.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_places.dart';
import 'package:niman/src/ui/name_dialog.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/projects/manuscript/manuscript_actions.dart';
import 'package:niman/src/ui/projects/manuscript/manuscript_rows.dart';
import 'package:niman/src/ui/projects/manuscript/manuscript_scenes.dart';
import 'package:niman/src/ui/projects/manuscript/scene_facts.dart';
import 'package:niman/src/ui/strings.dart';

/// The list, read as [view].
final class ManuscriptList extends StatelessWidget {
  /// The list of [scenes]; [wide] draws a table.
  const new({
    required this.scenes,
    required this.actions,
    required this.view,
    required this.onView,
    required this.wide,
    super.key,
  });

  /// The scenes on screen.
  final ManuscriptScenes scenes;

  /// What is done to them.
  final ManuscriptActions actions;

  /// How the list is read.
  final ManuscriptView view;

  /// Reads it another way.
  final ValueChanged<ManuscriptView> onView;

  /// Whether there is room for a table.
  final bool wide;

  static const double _numberWidth = 40;
  static const double _wordsWidth = 76;
  static const double _endWidth = 48;

  Manuscript get _manuscript => scenes.manuscript;

  @override
  Widget build(BuildContext context) {
    final rows = manuscriptRows(scenes, view);
    final book = showsBook(view);
    final foot = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (book)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const Key('manuscript-add-chapter'),
              icon: const Icon(Icons.add, size: 18),
              label: Text(AppStrings.manuscriptAddChapter),
              onPressed: () => unawaited(
                _ask(
                  context,
                  AppStrings.manuscriptChapterHint,
                  actions.addChapter,
                ),
              ),
            ),
          ),
        if (scenes.notPlaced.isNotEmpty) ..._notPlaced(context),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (wide) _heads(context),
        Expanded(
          child: book
              ? ReorderableListView.builder(
                  key: const Key('manuscript-list'),
                  buildDefaultDragHandles: false,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  itemCount: rows.length,
                  footer: foot,
                  onReorderItem: (from, to) {
                    final at = droppedAt(rows, from, to);
                    if (at != null) actions.move(at.line, at.chapter, at.index);
                  },
                  itemBuilder: (context, index) => KeyedSubtree(
                    key: ValueKey(index),
                    child: _row(context, rows[index], index),
                  ),
                )
              : ListView.builder(
                  key: const Key('manuscript-list'),
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  itemCount: rows.length + 1,
                  itemBuilder: (context, index) => index == rows.length
                      ? foot
                      : _row(context, rows[index], null),
                ),
        ),
      ],
    );
  }

  Future<void> _ask(
    BuildContext context,
    String title,
    void Function(String name) then, {
    String initial = '',
  }) async {
    final name = await showNameDialog(context, title: title, initial: initial);
    if (name != null && name.isNotEmpty) then(name);
  }

  TextStyle? _muted(BuildContext context) {
    final theme = Theme.of(context);
    return theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
  }

  /// The heads of the table: a press orders by it, another turns it round.
  Widget _heads(BuildContext context) {
    Widget head(SceneKey key, String label, String name) {
      final on = sameKey(key, view.order);
      return InkWell(
        key: Key('manuscript-by-$name'),
        onTap: () => onView((
          filter: view.filter,
          order: key,
          descending: on && !view.descending,
          group: view.group,
        )),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _muted(context),
                ),
              ),
              // It keeps its room, so a head does not move when it is on.
              Icon(
                view.descending ? Icons.arrow_downward : Icons.arrow_upward,
                size: 14,
                color: on
                    ? Theme.of(context).colorScheme.primary
                    : Colors.transparent,
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: _cells(
        number: head(const ByBook(), '#', 'book'),
        name: head(const ByName(), AppStrings.novelScene, 'name'),
        chapter: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(AppStrings.manuscriptChapter, style: _muted(context)),
        ),
        fields: [
          for (final field in scenes.fields)
            head(ByField(field), field.label, field.key),
        ],
        words: head(const ByWords(), AppStrings.manuscriptWords, 'words'),
        end: const SizedBox.shrink(),
      ),
    );
  }

  /// One line of the table. The chapter has a column of its own where the
  /// scenes are not under it.
  Widget _cells({
    required Widget number,
    required Widget name,
    required Widget chapter,
    required List<Widget> fields,
    required Widget words,
    required Widget end,
  }) => Row(
    children: [
      SizedBox(width: _numberWidth, child: number),
      Expanded(flex: 5, child: name),
      if (view.group is! ByBook) Expanded(flex: 3, child: chapter),
      for (final field in fields)
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: field,
          ),
        ),
      SizedBox(width: _wordsWidth, child: words),
      SizedBox(width: _endWidth, child: end),
    ],
  );

  Widget _row(BuildContext context, ManuscriptRow row, int? drag) =>
      switch (row) {
        PartRow(:final name) => Padding(
          padding: const EdgeInsets.only(top: 24),
          child: Text(name, style: Theme.of(context).textTheme.titleLarge),
        ),
        ChapterRow(:final chapter) => _chapter(context, chapter, drag != null),
        GroupRow(:final value, :final count) => Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 6),
          child: Text(
            '${value.isEmpty ? '—' : value} ($count)',
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        AsideRow(:final text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            text,
            style: _muted(context)?.copyWith(fontStyle: FontStyle.italic),
          ),
        ),
        OtherRow(:final line) => _item(
          context,
          line: line,
          drag: drag,
          onTap: null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              line.text,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontStyle: FontStyle.italic),
            ),
          ),
        ),
        SceneRow(:final entry) => _item(
          context,
          line: entry.line!,
          drag: drag,
          onTap: () => actions.open(context, entry),
          child: wide
              ? _table(context, entry)
              : Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: SceneFacts(entry: entry, scenes: scenes),
                ),
        ),
      };

  Widget _table(BuildContext context, SceneEntry entry) {
    final theme = Theme.of(context);
    Widget text(String text, [TextStyle? style]) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style ?? _muted(context),
    );
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          SizedBox(width: _numberWidth, child: text('${entry.line!.number}')),
          Expanded(
            flex: 5,
            child: text(
              entry.name,
              theme.textTheme.bodyMedium?.copyWith(
                color: entry.note == null ? theme.colorScheme.outline : null,
              ),
            ),
          ),
          if (view.group is! ByBook)
            Expanded(
              flex: 3,
              child: text(_manuscript.chapters[entry.line!.chapter].name),
            ),
          for (final field in scenes.fields)
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 10),
                child: text(entry.value(field)),
              ),
            ),
          SizedBox(width: _wordsWidth, child: text('${entry.words ?? ''}')),
        ],
      ),
    );
  }

  /// An item of the book: a long press or a right click opens what can be done
  /// with it, and its handle moves it.
  Widget _item(
    BuildContext context, {
    required ManuscriptLine line,
    required int? drag,
    required VoidCallback? onTap,
    required Widget child,
  }) {
    void menu() => unawaited(_menu(context, line));
    return Semantics(
      container: true,
      child: InkWell(
        key: Key('manuscript-item-${line.chapter}-${line.index}'),
        onTap: onTap,
        onLongPress: menu,
        onSecondaryTap: menu,
        child: Row(
          children: [
            Expanded(child: child),
            // Its room is kept where the rows do not move.
            SizedBox(
              width: _endWidth,
              child: drag == null
                  ? null
                  : ReorderableDragStartListener(
                      index: drag,
                      child: SizedBox(
                        height: 40,
                        child: Icon(
                          Icons.drag_handle,
                          key: Key(
                            'manuscript-handle-${line.chapter}-${line.index}',
                          ),
                          size: 20,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _menu(BuildContext context, ManuscriptLine line) async {
    final chapter = _manuscript.chapters[line.chapter];
    final choice = await showKanbanMoveSheet(
      context,
      cardTitle: scenes.entries[line]?.name ?? line.text,
      columnNames: [for (final chapter in _manuscript.chapters) chapter.name],
      column: line.chapter,
      canMoveUp: line.index > 0,
      canMoveDown: line.index < chapter.lines.length - 1,
      editable: false,
      deleteLabel: AppStrings.manuscriptTakeOut,
    );
    switch (choice) {
      case KanbanMoveToColumn(:final column):
        actions.move(line, column, _manuscript.chapters[column].lines.length);
      case KanbanMoveWithin(:final direction):
        actions.move(
          line,
          line.chapter,
          line.index + (direction == KanbanDirection.up ? -1 : 1),
        );
      case KanbanDeleteChoice():
        actions.takeOut(line);
      case KanbanEditChoice() || null:
        break;
    }
  }

  Widget _chapter(BuildContext context, ManuscriptChapter chapter, bool book) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              chapter.name,
              key: Key('manuscript-chapter-${chapter.index}'),
              style: theme.textTheme.titleMedium,
            ),
          ),
          Text('${scenes.wordsOf(chapter)}', style: _muted(context)),
          if (book) ...[
            IconButton(
              key: Key('manuscript-add-scene-${chapter.index}'),
              icon: const Icon(Icons.add),
              tooltip: AppStrings.manuscriptAddScene,
              onPressed: actions.project == null
                  ? null
                  : () => unawaited(
                      _ask(
                        context,
                        AppStrings.manuscriptSceneHint,
                        (title) => unawaited(
                          actions.addScene(context, chapter.index, title),
                        ),
                      ),
                    ),
            ),
            PopupMenuButton<void Function()>(
              key: Key('manuscript-chapter-menu-${chapter.index}'),
              onSelected: (run) => run(),
              itemBuilder: (context) => [
                menuItem(
                  context,
                  key: const Key('manuscript-chapter-rename'),
                  value: () => unawaited(
                    _ask(
                      context,
                      AppStrings.manuscriptChapterHint,
                      (name) => actions.renameChapter(chapter.index, name),
                      initial: chapter.name,
                    ),
                  ),
                  child: Text(AppStrings.actionRename),
                ),
                for (final later in [false, true])
                  menuItem(
                    context,
                    key: Key('manuscript-chapter-${later ? 'down' : 'up'}'),
                    value: () =>
                        actions.stepChapter(chapter.index, later: later),
                    enabled: actions.canStep(chapter.index, later: later),
                    child: Text(
                      later
                          ? AppStrings.kanbanMoveDown
                          : AppStrings.kanbanMoveUp,
                    ),
                  ),
                menuItem(
                  context,
                  key: const Key('manuscript-chapter-delete'),
                  value: () => actions.deleteChapter(chapter.index),
                  child: Text(AppStrings.manuscriptDeleteChapter),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _notPlaced(BuildContext context) => [
    const SizedBox(height: 18),
    Text(
      AppStrings.manuscriptNotPlaced,
      key: const Key('manuscript-not-placed'),
      style: Theme.of(context).textTheme.titleMedium,
    ),
    Text(AppStrings.manuscriptNotPlacedAbout, style: _muted(context)),
    for (final entry in scenes.notPlaced)
      Row(
        children: [
          Expanded(
            child: InkWell(
              key: Key('manuscript-unplaced-${entry.note!.path}'),
              onTap: () => actions.open(context, entry),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: SceneFacts(entry: entry, scenes: scenes),
              ),
            ),
          ),
          PopupMenuButton<int>(
            key: Key('manuscript-place-${entry.note!.path}'),
            icon: const Icon(Icons.add),
            tooltip: AppStrings.kanbanMoveTo,
            enabled: _manuscript.chapters.isNotEmpty,
            onSelected: (chapter) => unawaited(actions.place(entry, chapter)),
            itemBuilder: (context) => [
              for (final chapter in _manuscript.chapters)
                menuItem(
                  context,
                  key: Key('manuscript-place-${chapter.index}'),
                  value: chapter.index,
                  child: Text(chapter.name),
                ),
            ],
          ),
        ],
      ),
  ];
}
