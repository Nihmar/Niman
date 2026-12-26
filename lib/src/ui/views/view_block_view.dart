import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_query_store.dart';
import 'package:niman/src/ui/projects/overview/overview_parts.dart';
import 'package:niman/src/ui/projects/overview/overview_series.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/todo_block_parts.dart';
import 'package:niman/src/ui/todo_block_text.dart';
import 'package:niman/src/ui/views/view_cards.dart';
import 'package:niman/src/ui/views/view_columns.dart';
import 'package:niman/src/ui/views/view_counts.dart';
import 'package:niman/src/ui/views/view_table.dart';
import 'package:niman/src/ui/views/view_timeline.dart';
import 'package:niman/src/views/view_answer.dart';
import 'package:niman/src/views/view_block.dart';
import 'package:niman/src/views/view_grouping.dart';
import 'package:niman/src/views/view_picture_path.dart';

/// A `view` fence drawn as the notes it asks for (#1599).
///
/// The index is asked behind it: the note opens with the block's head and the
/// last answer there was, and the block is drawn again when the answer comes,
/// and at every change of the index after that. Drawing it never writes the
/// note it is in; moving a card of its columns writes the field in the card's
/// own note.
final class ViewBlockView extends StatefulWidget {
  /// What the fence whose body is [source] asks for, in the note at
  /// library-relative [notePath].
  const new({
    required this.sheets,
    required this.notePath,
    required this.source,
    this.spacing = 0,
    this.onTapSource,
    this.onEdit,
    super.key,
  });

  /// The library.
  final ProjectSheets sheets;

  /// The note the fence is in.
  final String notePath;

  /// The fence's body.
  final String source;

  /// The space the block keeps above and below it.
  final double spacing;

  /// Called with a line of [source] (1-based) to show the source again; null
  /// where there is none to show.
  final void Function(int line)? onTapSource;

  /// Opens the block in its editor; null where nothing is edited.
  final VoidCallback? onEdit;

  @override
  State<ViewBlockView> createState() => _ViewBlockViewState();
}

final class _ViewBlockViewState extends State<ViewBlockView> {
  late ViewBlock _block;
  ViewAnswer? _answer;
  StreamSubscription<void>? _events;
  bool _reading = false;
  bool _again = false;

  /// The cards moved here that the index has not read again: where to, and
  /// when it had seen the note change. A card keeps its new place until then.
  final Map<String, ({List<String> groups, DateTime was})> _moved = {};

  ProjectSheets get _sheets => widget.sheets;

  @override
  void initState() {
    super.initState();
    _bind();
  }

  @override
  void didUpdateWidget(ViewBlockView old) {
    super.didUpdateWidget(old);
    if (old.sheets != _sheets ||
        old.notePath != widget.notePath ||
        old.source != widget.source) {
      _unbind(old.sheets);
      _bind();
    }
  }

  @override
  void dispose() {
    _unbind(_sheets);
    super.dispose();
  }

  void _bind() {
    _block = ViewBlock.parse(widget.source);
    _answer = _sheets.views.last(widget.notePath, widget.source);
    _moved.clear();
    _events = _sheets.state.session.events.listen((_) => _read());
    _sheets.state.addListener(_read);
    _read();
  }

  void _unbind(ProjectSheets sheets) {
    unawaited(_events?.cancel());
    sheets.state.removeListener(_read);
  }

  /// Asks again, one question at a time: changes that come while one is on are
  /// one more.
  void _read() {
    if (_block.errors.isNotEmpty) return;
    if (_reading) {
      _again = true;
      return;
    }
    _reading = true;
    unawaited(_ask());
  }

  Future<void> _ask() async {
    do {
      _again = false;
      final (path, source) = (widget.notePath, widget.source);
      final answer = await _sheets.views.read(path, source);
      if (!mounted) return;
      // The block was typed in meanwhile.
      if (path != widget.notePath || source != widget.source) {
        _again = true;
        continue;
      }
      if (answer == null) continue;
      _moved.removeWhere((path, move) {
        final row = answer.rows.where((row) => row.path == path).firstOrNull;
        return row == null || row.modified != move.was;
      });
      setState(() => _answer = answer);
    } while (_again);
    _reading = false;
  }

  Future<void> _move(ViewRow row, String from, String value) async {
    final store = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(kanbanQueryStoreProvider);
    if (store == null) return;
    final groups = movedGroups(row.groups, from, value);
    setState(() => _moved[row.path] = (groups: groups, was: row.modified));
    try {
      await store.setField(
        row.path,
        _block.group!,
        value,
        from: groupWritten(row.groups, from),
      );
    } on Object catch (error) {
      const AppLogger(name: 'views').warning('"${row.path}" not moved: $error');
      _moved.remove(row.path);
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(AppStrings.audioTranscriptNoteFailed)),
      );
    }
    if (mounted) _read();
  }

  Future<String?> _picture(ViewRow row, String value) =>
      viewPicturePath(_sheets.state.session, row, value);

  VoidCallback? _tapSource(int line) {
    final tap = widget.onTapSource;
    return tap == null ? null : () => tap(line);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final failed = _block.errors.isNotEmpty;
    final answer = _answer?.placed(
      (row) => switch (_moved[row.path]) {
        final move? => row.inGroups(move.groups),
        null => row,
      },
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: widget.spacing / 2),
      child: Material(
        key: const Key('view-block'),
        color: scheme.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: failed
                ? scheme.error.withValues(alpha: 0.55)
                : scheme.outlineVariant,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TodoBlockHead(
              icon: viewShowIcon(_block.show),
              text: failed || answer == null
                  ? viewBlockName(_block)
                  : answer.head,
              onTap: _tapSource(1),
              trailing: widget.onEdit == null
                  ? null
                  : IconButton(
                      key: const Key('view-block-edit'),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      tooltip: AppStrings.viewEdit,
                      onPressed: widget.onEdit,
                    ),
            ),
            if (failed) ...[
              for (final error in _block.errors)
                TodoBlockProblem(
                  text: todoBlockErrorText(error),
                  line: error.line,
                  onTap: _tapSource(error.line),
                ),
              if (widget.onEdit case final onEdit?)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
                    child: TextButton(
                      key: const Key('view-block-fix'),
                      onPressed: onEdit,
                      child: Text(AppStrings.viewFix),
                    ),
                  ),
                ),
            ] else if (answer != null)
              if (answer.isEmpty)
                TodoBlockEmpty(
                  text: viewEmptyText(answer),
                  onTap: _tapSource(1),
                )
              else
                _body(answer),
          ],
        ),
      ),
    );
  }

  Widget _body(ViewAnswer answer) => switch (_block.show) {
    ViewShow.table => ViewTable(
      answer: answer,
      onOpen: _sheets.openNote,
      picture: _picture,
    ),
    ViewShow.cards => ViewCards(
      answer: answer,
      onOpen: _sheets.openNote,
      picture: _picture,
    ),
    ViewShow.columns => ViewColumns(
      answer: answer,
      onOpen: _sheets.openNote,
      picture: _picture,
      onMove: (row, from, value) => unawaited(_move(row, from, value)),
    ),
    ViewShow.counts => ViewCounts(answer: answer),
    ViewShow.progress => Padding(
      padding: const EdgeInsets.all(12),
      child: OverviewProgress(overview: answer.overview!),
    ),
    ViewShow.projects => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: OverviewProjects(overview: answer.overview!, sheets: _sheets),
    ),
    ViewShow.chapters => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: OverviewChapters(
        overview: answer.overview!,
        onOpen: switch (answer.overview!.manuscript) {
          final path? => () => _sheets.openNote(path),
          null => null,
        },
      ),
    ),
    ViewShow.timeline => ViewTimeline(answer: answer, onOpen: _sheets.openNote),
    ViewShow.checks => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: OverviewChecks(
        overview: answer.overview!,
        onOpen: _sheets.openNote,
      ),
    ),
  };
}

/// The icon of a block that shows its notes as [show].
IconData viewShowIcon(ViewShow show) => switch (show) {
  ViewShow.table => Icons.table_rows_outlined,
  ViewShow.cards => Icons.grid_view_outlined,
  ViewShow.columns => Icons.view_column_outlined,
  ViewShow.counts => Icons.bar_chart_outlined,
  ViewShow.progress => Icons.flag_outlined,
  ViewShow.projects => Icons.account_tree_outlined,
  ViewShow.chapters => Icons.menu_book_outlined,
  ViewShow.timeline => Icons.timeline_outlined,
  ViewShow.checks => Icons.rule_outlined,
};

/// What heads [block] while it has no answer: its query, as written.
String viewBlockName(ViewBlock block) => block.show.ofProject
    ? block.show.name
    : block.find.isEmpty
    ? AppStrings.paletteNotes
    : block.find;

/// What a block says when [answer] is empty.
String viewEmptyText(ViewAnswer answer) => answer.noProject
    ? AppStrings.viewNoProject
    : answer.block.show.ofProject
    ? AppStrings.catalogEmpty
    : AppStrings.homeSearchEmpty;
