/// A timeline where there is no room for two rails (#1596): one of the two,
/// down the page, moved by the handle or from the sheet a press opens.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/projects/manuscript.dart';
import 'package:niman/src/projects/project_sections.dart';
import 'package:niman/src/projects/timeline.dart';
import 'package:niman/src/ui/projects/timeline/timeline_actions.dart';
import 'package:niman/src/ui/projects/timeline/timeline_card.dart';
import 'package:niman/src/ui/projects/timeline/timeline_panel.dart';
import 'package:niman/src/ui/strings.dart';

sealed class _Row {
  const new();
}

final class _Day extends _Row {
  const new(this.item);

  final TimelineItem item;
}

final class _Told extends _Row {
  const new(this.scene);

  final ToldScene scene;
}

final class _Chapter extends _Row {
  const new(this.chapter);

  final ManuscriptChapter chapter;
}

final class _Undated extends _Row {
  const new();
}

/// The list.
final class TimelineList extends StatelessWidget {
  /// The days of [actions]' timeline, or its book with [plot].
  const new({
    required this.actions,
    this.plot = false,
    this.only,
    this.say,
    super.key,
  });

  /// What is done to the timeline.
  final TimelineActions actions;

  /// Whether the list is the book.
  final bool plot;

  /// The days it is about; null for all, and those without one.
  final Set<TimelineItem>? only;

  /// What more is said of a day.
  final String? Function(TimelineItem item)? say;

  List<_Row> get _rows {
    final timeline = actions.timeline;
    if (only case final only?) {
      return [
        for (final item in timeline.dated)
          if (only.contains(item)) _Day(item),
      ];
    }
    if (!plot) {
      return [
        for (final item in timeline.dated) _Day(item),
        if (timeline.undated.isNotEmpty) const _Undated(),
        for (final item in timeline.undated) _Day(item),
      ];
    }
    final told = <int, List<ToldScene>>{};
    for (final scene in timeline.told) {
      (told[scene.line.chapter] ??= []).add(scene);
    }
    return [
      for (final chapter in actions.chapters) ...[
        _Chapter(chapter),
        for (final scene in told[chapter.index] ?? const <ToldScene>[])
          _Told(scene),
      ],
    ];
  }

  /// Where the row at [from] of [rows] goes when dropped at [to], counted
  /// without it.
  void _dropped(BuildContext context, List<_Row> rows, int from, int to) {
    if (from == to) return;
    final rest = [...rows]..removeAt(from);
    final before = to > 0 ? rest[to - 1] : null;
    final after = to < rest.length ? rest[to] : null;
    switch (rows[from]) {
      case _Day(:final item):
        final (left, right) = (_dayOf(before), _dayOf(after));
        final marker = rest.indexWhere((row) => row is _Undated);
        if (marker >= 0 && to > marker) {
          unawaited(actions.setDate(context, item, null));
        } else if (left == null && right == null) {
          unawaited(actions.askDate(context, item));
        } else {
          final days = left == null
              ? (right! - 2, right)
              : right == null
              ? (left, left + 2)
              : right - left < 2
              ? (left, left)
              : (left, right);
          unawaited(actions.putOn(context, item, (from: days.$1, to: days.$2)));
        }
      case _Told(:final scene):
        final item = scene.item;
        if (item == null) return;
        final spot = switch (before) {
          _Told(scene: final over) => spotBeside(
            over.line,
            moved: scene.line,
            after: true,
          ),
          _Chapter(:final chapter) => (chapter: chapter.index, index: 0),
          _ => null,
        };
        if (spot != null) unawaited(actions.moveTold(context, item, spot));
      case _Chapter() || _Undated():
        break;
    }
  }

  int? _dayOf(_Row? row) => switch (row) {
    _Day(:final item) => item.day,
    _ => null,
  };

  void _details(BuildContext context, TimelineItem item) => unawaited(
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 12, 20),
          child: TimelineDetails(
            actions: actions,
            item: item,
            onDone: () {
              if (sheet.mounted) Navigator.pop(sheet);
            },
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final rows = _rows;
    return ReorderableListView.builder(
      key: Key('timeline-list-${plot ? 'plot' : 'days'}'),
      buildDefaultDragHandles: false,
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: rows.length,
      onReorderItem: (from, to) => _dropped(context, rows, from, to),
      itemBuilder: (context, at) => switch (rows[at]) {
        _Day(:final item) => _item(context, rows, at, item),
        _Told(:final scene) => _scene(context, at, scene),
        _Chapter(:final chapter) => _heading(
          context,
          Key('timeline-row-chapter-${chapter.index}'),
          '${chapter.index + 1}. ${chapter.name}',
        ),
        _Undated() => _heading(
          context,
          const Key('timeline-row-undated'),
          AppStrings.timelineNoDate,
        ),
      },
    );
  }

  Widget _heading(BuildContext context, Key key, String text) => Padding(
    key: key,
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );

  Widget _item(
    BuildContext context,
    List<_Row> rows,
    int at,
    TimelineItem item,
  ) {
    final before = at > 0 ? rows[at - 1] : null;
    final last = before is _Day ? before.item.date : null;
    final date = item.date;
    final timeline = actions.timeline;
    final told = timeline.toldAt(item.note.path);
    return _row(
      context,
      at,
      Key('timeline-row-${item.id}'),
      day: date == null
          ? ''
          : date.year == last?.year
          ? date.compareTo(last!) == 0
                ? ''
                : actions.dateText(date, year: false)
          : actions.dateText(date),
      name: item.note.name,
      event: !item.isScene,
      about: [
        _kindOf(item),
        if (told != null) '${told.line.number}',
        if (date == null && item.written.isNotEmpty) item.written,
        if (item.book case final book?) '· ${book.name}',
      ].join(' '),
      other: say == null ? timelineKindText(timeline, item) : say!(item),
      onTap: () => _details(context, item),
    );
  }

  /// What a day is: a scene, an event, or a day of a note by its name.
  static String _kindOf(TimelineItem item) => switch (item.note.type) {
    _ when !item.happens => item.field.label,
    sceneNoteType => AppStrings.novelScene,
    'event' => AppStrings.novelEvent,
    final type => type,
  };

  Widget _scene(BuildContext context, int at, ToldScene scene) {
    final item = scene.item;
    return _row(
      context,
      at,
      Key('timeline-row-told-${scene.line.number}'),
      day: '${scene.line.number}',
      name: scene.note?.name ?? scene.line.text,
      event: false,
      about: item?.date == null ? '' : actions.dateText(item!.date!),
      other: item == null ? null : timelineKindText(actions.timeline, item),
      onTap: item == null ? null : () => _details(context, item),
    );
  }

  Widget _row(
    BuildContext context,
    int at,
    Key key, {
    required String day,
    required String name,
    required bool event,
    required String about,
    required String? other,
    required VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return InkWell(
      key: key,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 16),
        child: Row(
          children: [
            SizedBox(
              width: plot ? 28 : 92,
              child: Text(day, style: muted),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: event ? scheme.happening : null,
                      ),
                    ),
                    if (about.isNotEmpty || other != null)
                      Text.rich(
                        TextSpan(
                          text: about,
                          children: [
                            if (other != null)
                              TextSpan(
                                text: about.isEmpty ? other : ' · $other',
                                style: TextStyle(color: scheme.outOfOrder),
                              ),
                          ],
                        ),
                        style: muted,
                      ),
                  ],
                ),
              ),
            ),
            ReorderableDragStartListener(
              index: at,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Icon(
                  Icons.drag_indicator,
                  size: 20,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
