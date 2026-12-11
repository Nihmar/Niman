import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niman/src/frontmatter/note_kind.dart';
import 'package:niman/src/kanban/kanban_query.dart';
import 'package:niman/src/kanban/kanban_settings.dart';
import 'package:niman/src/kanban/query_column.dart';
import 'package:niman/src/kanban/query_grouping.dart';
import 'package:niman/src/kanban/query_note.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_edits.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_palette.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_query_actions.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_query_lane.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_query_store.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_query_tabs.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/unsaved_notes.dart' show SaveUnderFailed;

/// A board over a tag query (#1489): the notes carrying the tag, in columns
/// by the value of one of their frontmatter fields. Moving a card writes the
/// field in the card's own note; the board note holds the query, the
/// columns, and the limits and collapsed columns of its frontmatter.
///
/// [narrow] is the shape of a phone or a body too narrow for lanes side by
/// side: one column at a time, in tabs, and a card moved from its ⋮ menu.
final class KanbanQueryView extends ConsumerStatefulWidget {
  /// The board [query] of the note [host] holds, whose text is [text].
  const new({
    required this.text,
    required this.host,
    required this.query,
    required this.narrow,
    super.key,
  });

  /// The full note text.
  final String text;

  /// The board note's window.
  final NoteKindHost host;

  /// The query the note declares.
  final KanbanQuery query;

  /// Whether to draw one column at a time.
  final bool narrow;

  @override
  ConsumerState<KanbanQueryView> createState() => _KanbanQueryViewState();
}

final class _KanbanQueryViewState extends ConsumerState<KanbanQueryView> {
  List<QueryNote> _notes = const <QueryNote>[];

  /// How many notes carry the tag in all: more than [_notes] when the list
  /// was cut.
  int _total = 0;
  bool _loaded = false;
  int _reads = 0;
  StreamSubscription<void>? _changes;

  /// The cards moved here whose notes the index has not read again: the
  /// column asked for, and the time the index had the note at. A card keeps
  /// its new place until its row changes, which is the index catching up.
  final Map<String, ({String value, DateTime was})> _moved = {};

  KanbanQueryStore? get _store => ref.read(kanbanQueryStoreProvider);

  @override
  void initState() {
    super.initState();
    _changes = _store?.changes.listen((_) => unawaited(_load()));
    unawaited(_load());
  }

  @override
  void didUpdateWidget(KanbanQueryView old) {
    super.didUpdateWidget(old);
    if (old.query.tag != widget.query.tag ||
        old.query.field != widget.query.field) {
      _moved.clear();
      unawaited(_load());
    }
  }

  @override
  void dispose() {
    unawaited(_changes?.cancel());
    super.dispose();
  }

  Future<void> _load() async {
    final store = _store;
    final at = ++_reads;
    final found = store == null
        ? (notes: const <QueryNote>[], total: 0)
        : await store.notes(widget.query);
    final notes = found.notes;
    if (!mounted || at != _reads) return;
    _moved.removeWhere((path, move) {
      final now = notes.where((n) => n.path == path).firstOrNull;
      return now == null || now.modified != move.was;
    });
    setState(() {
      _notes = notes;
      _total = found.total;
      _loaded = true;
    });
  }

  /// The notes as the board shows them: the index's, with the moves it has
  /// not caught up with applied.
  List<QueryNote> get _shown => [
    for (final note in _notes)
      if (_moved[note.path] case final move?)
        note.withValue(move.value)
      else
        note,
  ];

  Future<void> _move(QueryNote note, String column) async {
    final store = _store;
    if (store == null) return;
    setState(() => _moved[note.path] = (value: column, was: note.modified));
    try {
      await store.setField(note.path, widget.query.field, column);
    } on Object catch (error) {
      // The note was not written: the board goes back to what it holds, and
      // says so when it was an open note that would not save.
      _moved.remove(note.path);
      if (error is SaveUnderFailed && mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(content: Text(AppStrings.noteSaveFailedSnack)),
        );
      }
    }
    if (mounted) unawaited(_load());
  }

  void _open(BuildContext context, QueryNote note) {
    final path = note.path;
    widget.host.openWikiLink(
      context,
      path.toLowerCase().endsWith('.md')
          ? path.substring(0, path.length - 3)
          : path,
    );
  }

  @override
  Widget build(BuildContext context) {
    final columns = groupQueryCards(widget.query, _shown);
    final settings = readKanbanSettings(widget.text);
    final actions = KanbanQueryActions(
      columns: columns,
      settings: settings,
      edits: KanbanEdits(text: widget.text, host: widget.host),
      open: _open,
      move: (note, column) => unawaited(_move(note, column)),
    );
    final body = !_loaded
        ? const SizedBox.shrink()
        : widget.narrow
        ? KanbanQueryTabs(columns: columns, actions: actions)
        : _Lanes(columns: columns, actions: actions);
    return Column(
      children: [
        if (_loaded && widget.query.columns.isEmpty)
          _Hint(
            key: const Key('kanban-query-no-columns'),
            text: AppStrings.kanbanQueryNoColumns,
          )
        else if (_loaded && _notes.isEmpty)
          _Hint(
            key: const Key('kanban-query-empty'),
            text: AppStrings.kanbanQueryEmpty(widget.query.tag),
          ),
        if (_loaded && _total > _notes.length)
          _Hint(
            key: const Key('kanban-query-capped'),
            text: AppStrings.searchShowingFirst(_notes.length, _total),
          ),
        Expanded(child: body),
      ],
    );
  }
}

/// A line of explanation over the board.
final class _Hint extends StatelessWidget {
  const new({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: KanbanPalette.of(context).muted),
      ),
    );
  }
}

/// The lanes side by side, the board scrolling sideways.
final class _Lanes extends StatelessWidget {
  const new({required this.columns, required this.actions});

  final List<QueryColumn> columns;
  final KanbanQueryActions actions;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const Key('kanban-board'),
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final column in columns) ...[
            KanbanQueryLane(column: column, actions: actions),
            const SizedBox(width: 12),
          ],
        ],
      ),
    );
  }
}
