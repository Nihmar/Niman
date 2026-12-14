import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/core/frame_log.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/search/query/query_matches.dart';
import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/search/replace.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/search/task_events.dart';
import 'package:niman/src/ui/indexing_notice.dart';
import 'package:niman/src/ui/note_menu_source.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/search_box_query.dart';
import 'package:niman/src/ui/search_hint.dart';
import 'package:niman/src/ui/search_hit_actions.dart';
import 'package:niman/src/ui/search_hit_cursor.dart';
import 'package:niman/src/ui/search_hit_menu.dart';
import 'package:niman/src/ui/search_hit_row.dart';
import 'package:niman/src/ui/search_inside_words_notice.dart';
import 'package:niman/src/ui/search_keys.dart';
import 'package:niman/src/ui/search_memory.dart';
import 'package:niman/src/ui/search_memory_lists.dart';
import 'package:niman/src/ui/search_notices.dart';
import 'package:niman/src/ui/search_pages.dart';
import 'package:niman/src/ui/search_passage_reads.dart';
import 'package:niman/src/ui/search_query_bar.dart';
import 'package:niman/src/ui/search_query_pager.dart';
import 'package:niman/src/ui/search_query_rules.dart';
import 'package:niman/src/ui/search_replace_flow.dart';
import 'package:niman/src/ui/search_replace_panel.dart';
import 'package:niman/src/ui/search_replace_preview.dart';
import 'package:niman/src/ui/search_request.dart';
import 'package:niman/src/ui/search_results_list.dart';
import 'package:niman/src/ui/search_row_reveal.dart';
import 'package:niman/src/ui/search_runner.dart';
import 'package:niman/src/ui/search_save_button.dart';
import 'package:niman/src/ui/search_sources.dart';
import 'package:niman/src/ui/search_suggestions.dart';
import 'package:niman/src/ui/search_task_events.dart';
import 'package:niman/src/ui/unsaved_notes.dart';

export 'package:niman/src/ui/search_hit_actions.dart' show SearchHitOpens;

/// The Search tab/screen (T-M3-05/T-M3-08 toggle, T-M3-10 replace).
///
/// Query box (debounced ~150 ms) — words, phrases, exclusions and filters
/// in one small grammar (#1502), the filters shown as chips under it — with
/// the Words/Contains mode toggle over ranked FTS results — path + snippet with `<mark>` highlighting, paged
/// (50 at a time, "Show more") — and click-to-open. Results of a superseded
/// query are dropped by the source's invocation id; an empty (or too
/// short) query shows a hint instead of results.
///
/// A results list also offers the optional Replace action: a replace of the
/// query term across every matching note (or, by long-press, in one
/// result's note) — whole words, any occurrence in Contains mode, or a
/// regular expression (#1463). In
/// replace mode an inline panel appears under the query box with the
/// replacement text and a live per-note preview of the matches; the
/// confirm button rewrites the notes.
///
/// A lone `+project` or `@context` (#730) asks the tasks and events the
/// library already holds, above the notes and in a group of its own: the
/// index has the notes' words and nothing else, so the two files are read
/// from the snapshots in memory ([taskEvents]).
final class SearchScreen extends StatefulWidget {
  /// Creates the search screen.
  const new({
    required this.controller,
    required this.onOpenNote,
    this.onOpenHit,
    this.onOpenTags,
    this.requests,
    this.commands,
    this.source,
    this.replaceSource,
    this.taskEvents,
    this.onOpenTaskEvent,
    this.eventTimesClock = false,
    this.hitOpens,
    this.noteMenu,
    this.unsavedTracker,
    super.key,
  });

  /// The open library session (for the search source).
  final LibrarySession controller;

  /// Called with the note's library-relative path when a result is tapped.
  final void Function(String path) onOpenNote;

  /// Called instead of [onOpenNote] when a hit is opened for words it
  /// matched (#1045): the note opens with the first of them found and
  /// shown. Null opens every hit as [onOpenNote] does.
  final void Function(String path, List<String> terms)? onOpenHit;

  /// Opens the Tags screen (shell-provided; the tags button shows only
  /// when set).
  final VoidCallback? onOpenTags;

  /// What another part of the app asks Search to show (#535): a query is
  /// typed into the box, as if by hand.
  final ValueListenable<SearchRequest?>? requests;

  /// What the shell asks the screen to do besides showing a request
  /// (#712): focus the field, step through the hits.
  final SearchCommands? commands;

  /// Optional source override (widget tests inject a fake); when null the
  /// screen resolves it from [controller].
  final SearchSource? source;

  /// Optional replace-source override (widget tests inject a fake); when
  /// null the screen resolves it from [controller].
  final ReplaceSource? replaceSource;

  /// The tasks and events already in memory (#730): a lone `+project` or
  /// `@context` in the box answers with them, in a group above the notes.
  /// Null — a host that holds neither file — draws the notes alone.
  final TaskEvents? taskEvents;

  /// Opens a row of the tasks-and-events group: a task (the task list), an
  /// event or a goal (its line in `calendar.txt`).
  final void Function(TaskEventHit hit)? onOpenTaskEvent;

  /// Whether an event's time is read as a clock rather than as written
  /// (#730), the journal's own setting.
  final bool eventTimesClock;

  /// The other ways a hit opens, offered in its menu (#712); null — a
  /// phone, with one screen at a time — offers the hit's own open alone.
  final SearchHitOpens? hitOpens;

  /// The note actions the tree row's menu has too (#1454), in a hit's menu;
  /// null leaves a hit's menu to the search's own entries.
  final NoteMenuSource? noteMenu;

  /// The open notes' unsaved edits (#1042): a Replace all saves them first,
  /// so the run rewrites what is on screen, and tells the editors afterwards
  /// to adopt the rewritten files. Null — a test — runs the replace alone.
  final UnsavedTracker? unsavedTracker;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

final class _SearchScreenState extends State<SearchScreen> {
  static const Duration _debounce = Duration(milliseconds: 150);
  static const Duration _stepScroll = Duration(milliseconds: 150);

  final TextEditingController _query = TextEditingController();

  /// The query field's focus, for `Ctrl+Shift+F` (#712); its keys step
  /// through the hits.
  late final FocusNode _queryFocus = FocusNode(onKeyEvent: _cursor.onKey);

  /// The hit last opened, from a tap or `F4`/`Shift+F4` (#712), and the
  /// keys that move it.
  late final SearchHitCursor _cursor = SearchHitCursor(
    hits: () => _hits,
    stale: () => _stale,
    blocked: () => _replace.active,
    mark: _markHit,
    open: _openHit,
  );

  /// The results list's scroll, to bring a row that is not built yet into
  /// range by its index (#768).
  final ScrollController _resultsScroll = ScrollController();

  /// The text and mode the list now showing was searched for: a result
  /// set for another one starts at the top (#1044), while a re-run of the
  /// same query (after a replace) keeps its place.
  String? _resultsFor;

  /// Replace mode (T-M3-10): the panel under the query box and the match
  /// preview replace the results list while active.
  late final SearchReplaceFlow _replace = SearchReplaceFlow(
    term: () => _replaceTerm ?? '',
    scope: () => _parsed,
    contains: () => _contains,
    replaceSource: () => widget.replaceSource,
    session: () => widget.controller,
    unsavedTracker: () => widget.unsavedTracker,
    snack: _snack,
    onReplaced: _replaced,
  );

  /// Where the screen reads from, the overrides first.
  late final SearchSources _sources = SearchSources(
    session: () => widget.controller,
    searchOverride: () => widget.source,
  );

  SearchSource? _source;
  Timer? _debounceTimer;
  Timer? _replaceRefresh;
  bool _contains = false;
  bool _searched = false;

  /// The note hits held, and how many of them are listed.
  final SearchPages _pages = SearchPages();
  List<SearchHit> get _hits => _pages.hits;

  /// How far a contains scan has got, while it runs (#1038); null when no
  /// scan is running.
  ContainsProgress? _scan;

  /// Whether the results are those of a word search that found no whole word
  /// and was run again inside words by itself, or the offer to do it when the
  /// index could not (#1504).
  InsideWords _insideWords = InsideWords.off;

  /// The order the results are asked for in (#1506).
  SearchOrder _order = SearchOrder.relevance;

  /// Whether they are in it: a Contains scan gives them as it reads the notes.
  bool _ordered = true;

  /// The words the hits on screen matched: what a hit opens at (#1045).
  List<String> _hitTerms = const [];

  /// True from the moment a runnable query is typed until its results land
  /// (#1038): the list on screen is the previous query's, and is shown as
  /// such; Enter waits for the new one instead of opening a row of the old.
  bool _stale = false;

  /// The lone `+project`/`@context` the results were searched for, when
  /// the box held one (#730): the Tasks and events group answers it, and
  /// null whenever the results are notes only.
  String? _taskEventToken;

  /// The passages of the hits, read from the notes as their rows are built
  /// (#1505), and the rows that have their other passages open.
  late final SearchPassageReads _passages = SearchPassageReads(
    source: () => widget.source ?? _source,
  );

  @override
  void initState() {
    super.initState();
    // Timed because entering this tab is reported as stuttering, and the
    // two suspects leave different traces: acquiring the source (the
    // background isolate and a second SQLite connection) shows up here as
    // milliseconds, while the cost of building and painting the screen
    // shows up as slow frames after a mount that took no time at all.
    final started = DateTime.now();
    // A request made before the first visit mounted this screen: typed in
    // before the box listens, and searched once the source is ready.
    _requested();
    widget.requests?.addListener(_requested);
    widget.commands?.addListener(_commanded);
    // Asked before this screen mounted (Ctrl+Shift+F as the sidebar built
    // it): take the focus once there is a frame to give it in. The ask is
    // taken, so a later remount does not answer it again (#768); a step
    // asked of no screen has no hits to step and is dropped.
    if (widget.commands case final commands?) {
      commands.takeStep();
      if (commands.takeFocus()) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _queryFocus.requestFocus();
        });
      }
    }
    _query.addListener(_onQueryChanged);
    // The box may hold a query from the start, whose bookmark is to be right.
    unawaited(_memory.load());
    _replace.addListener(_replaceChanged);
    if (widget.source == null) unawaited(_loadSource(since: started));
    _keys.start();
    const AppLogger(name: 'search.ui')
        .debug('mount: ${DateTime.now().difference(started).inMilliseconds}ms');
  }

  @override
  void dispose() {
    const AppLogger(name: 'search.ui').debug('dispose');
    widget.commands?.removeListener(_commanded);
    _queryFocus.dispose();
    _resultsScroll.dispose();
    _keys.dispose();
    _debounceTimer?.cancel();
    _passages.dispose();
    _suggestions.dispose();
    _memory.dispose();
    _replaceRefresh?.cancel();
    widget.requests?.removeListener(_requested);
    _query.removeListener(_onQueryChanged);
    _replace
      ..removeListener(_replaceChanged)
      ..dispose();
    _query.dispose();
    super.dispose();
  }

  /// Types a requested query into the box; a tag is the Tags screen's.
  void _requested() {
    if (widget.requests?.value case final request? when request.tag == null) {
      request.typeInto(_query, _queryFocus, alive: () => mounted);
    }
  }

  /// Resolves the search source once; a failed load leaves [_source] null
  /// and [_runSearch] retries on the next query — a transient startup
  /// failure must not wedge the box into issuing queries that go nowhere.
  Future<void> _loadSource({DateTime? since}) async {
    final source = await _sources.search(cached: _source);
    if (since != null) {
      // Near zero means the session had it already (the shell warms it
      // after a library opens); anything larger is this tab paying for
      // the background connection on the frame that animates it in.
      const AppLogger(name: 'search.ui').info(
        'source ready ${DateTime.now().difference(since).inMilliseconds}ms '
        'after mount',
      );
    }
    // Applied straight away, even mid-fade. An earlier round deferred the
    // apply 200 ms so the fade would finish first; the frame log proved
    // the rebuild it guarded costs nothing (0 ms build, a few ms to the
    // first frame) while the wait was itself the whole perceived lag of
    // the first search visit, so the defer went.
    if (!mounted || source == null) return;
    setState(() => _source = source);
    unawaited(_keys.refresh());
    if (since != null) {
      const AppLogger(name: 'search.ui').debug(
        'source applied ${DateTime.now().difference(since).inMilliseconds}ms '
        'after mount',
      );
    }
    logNextFrame('search.ui', 'source applied first frame');
    if (_query.text.trim().isNotEmpty) unawaited(_runSearch());
  }

  /// The box's text read as a query (#1502).
  late final SearchBoxQuery _box = SearchBoxQuery(_query, _queryFocus);
  SearchQuery get _parsed => _box.parsed;

  /// The frontmatter keys of the library: what a `name:value` can filter by.
  late final SearchKeys _keys = SearchKeys(
    source: () => widget.source ?? _source,
    events: () => widget.controller.events,
    onChanged: (keys) {
      if (!mounted) return;
      _box.fieldKeys = keys;
      if (_query.text.contains(':')) _onQueryChanged();
    },
  );

  /// What a replace puts its replacement in place of: the words of the box.
  String? get _replaceTerm => _box.replaceTerm(contains: _contains);

  void _onQueryChanged() {
    _debounceTimer?.cancel();
    _suggestions.cancel();
    _cursor.openWhenFresh = false;
    // A keystroke ends a scan or a lookup that is on, at once: the results
    // of the query being typed replace its.
    if (_scan != null) _source?.begin();
    final text = _query.text.trim();
    if (text.isEmpty || !_canSearch()) {
      // Nothing will be (re)searched: clear the results and supersede any
      // in-flight query, so its results cannot land on the hint state.
      _source?.begin();
      setState(() {
        _stale = false;
        _scan = null;
        _clearResults();
      });
      return;
    }
    // Editing the term invalidates the replace preview: leave the mode.
    _replace.leave();
    const AppLogger(name: 'search.ui')
        .debug('debouncing "$text" (${_debounce.inMilliseconds}ms)');
    _debounceTimer = Timer(_debounce, () => unawaited(_runSearch()));
    if (!_stale) setState(() => _stale = true);
  }

  void _replaceChanged() {
    if (mounted) setState(() {});
  }

  void _setContains(bool value) {
    if (_contains == value) return;
    _replace.leave();
    setState(() => _contains = value);
    final text = _query.text.trim();
    if (text.isEmpty) return;
    if (!_canSearch()) {
      _source?.begin();
      setState(_clearResults);
      return;
    }
    unawaited(_runSearch());
  }

  void _setOrder(SearchOrder order) {
    if (_order == order) return;
    setState(() => _order = order);
    unawaited(_runSearch());
  }

  void _clearQuery() {
    _query.clear();
    setState(_clearResults);
  }

  /// Back to the hint: no results, and no line about them.
  void _clearResults() {
    _searched = false;
    _insideWords = InsideWords.off;
    _ordered = true;
    _pages.clear();
    _taskEventToken = null;
  }

  Future<void> _runSearch() async {
    final text = _query.text.trim();
    if (text.isEmpty || !_canSearch()) return;
    _suggestions.cancel();
    if (!_stale) setState(() => _stale = true);
    var source = _source;
    if (source == null) {
      source = await _sources.search(cached: _source);
      if (source == null || !mounted) {
        if (mounted) setState(() => _stale = false);
        return;
      }
      setState(() => _source = source);
    }
    await _runner.run(source, _parsed, contains: _contains, order: _order);
  }

  /// What runs a query and brings its results here.
  late final SearchRunner _runner = SearchRunner(
    land: _land,
    alive: () => mounted,
    rebuild: () => setState(() {}),
    isShown: (pager) => identical(pager, _pages.pager),
    groupRows: () => _taskEventRows().length,
    // The line and the bar are up from the start, not at the source's first
    // word.
    retrying: () => setState(() {
      _insideWords = InsideWords.retry;
      _scan = const ContainsProgress(
        hits: [],
        scanned: 0,
        total: 0,
        looking: true,
      );
    }),
    abandoned: () => setState(() {
      _insideWords = InsideWords.off;
      _scan = null;
    }),
    settled: (source, id, query) =>
        _suggestions.consider(source, query, _hits.length),
  );

  /// "Did you mean…": a correction of a query that found little (#1503).
  late final SearchSuggestions _suggestions = SearchSuggestions(
    onChanged: () {
      if (mounted) setState(() {});
    },
  );

  /// The saved and the recent searches (#1462).
  late final SearchMemory _memory = SearchMemory(
    settings: () => widget.controller.librarySettings,
    text: () => _query.text,
    canSearch: _canSearch,
  );

  /// Enter on a touch keyboard's search key, or in a field with no hit.
  void _submitted() {
    _memory.meant();
    _cursor.openMarkedOrFirst();
  }

  /// Puts the correction in the box, which runs it as any typed query.
  void _useSuggestion(String text) {
    _query.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _queryFocus.requestFocus();
  }

  /// Puts [results] on screen for [query] issued as [id]; with [scan] set,
  /// more are still to come (#1038).
  void _land({
    required int id,
    required String mode,
    required SearchQuery query,
    required List<SearchHit> results,
    required Stopwatch clock,
    QueryPager? pager,
    ContainsProgress? scan,
    InsideWords insideWords = InsideWords.off,
    bool ordered = true,
  }) {
    final text = query.text.trim();
    final matches = queryMatchesOf(
      query,
      filters: mode == 'filters',
      contains: mode == 'contains',
      insideWords: insideWords != InsideWords.off,
    );
    // The repo already logs the SQL time; this is issue → results landed,
    // i.e. what a keystroke waits for on the UI side (debounce included
    // in the gap back to the 'debouncing' line).
    const AppLogger(name: 'search.ui').debug(
      'id $id landed in ${clock.elapsedMilliseconds}ms '
      '(${results.length} hits)',
    );
    final resultsFor = '$mode:${_order.name}:$text';
    final fresh = resultsFor != _resultsFor;
    _resultsFor = resultsFor;
    // Enter pressed while the results were out opens the first of them, once
    // there is one.
    final open = _cursor.openWhenFresh && (scan == null || results.isNotEmpty);
    if (open) _cursor.openWhenFresh = false;
    setState(() {
      _stale = false;
      _scan = scan;
      _insideWords = insideWords;
      _ordered = ordered;
      // A new result set starts at its top, with nothing marked: the old
      // offset and mark belong to rows that are gone (#1044).
      if (fresh) {
        _cursor.current = null;
        if (_resultsScroll.hasClients) _resultsScroll.jumpTo(0);
      }
      _searched = true;
      _hitTerms = matches.terms;
      _pages.land(results, pager: pager, fresh: fresh);
      _passages.landed(matches.needles, fresh: fresh);
      _taskEventToken = mode == 'words' ? taskEventQuery(text) : null;
    });
    logNextFrame('search.ui', 'results first frame (id $id)');
    if (open) _cursor.openMarkedOrFirst();
  }

  /// The shell's `F4`/`Shift+F4` and `Ctrl+Shift+F` land here (#712): the
  /// screen owns the hits and the field, so it acts on the ask.
  void _commanded() {
    final commands = widget.commands;
    if (commands == null) return;
    if (commands.takeFocus()) _queryFocus.requestFocus();
    final step = commands.takeStep();
    if (step != 0) _cursor.step(step);
  }

  /// Opens the hit at [index] in the shell (#712) and makes it the
  /// current one: the list keeps it highlighted, and the steps continue
  /// from it. A hit under the page's cut is listed first.
  void _openHit(int index) {
    _markHit(index);
    _open(_hits[index].path);
  }

  /// Opens the note at [path] — at the words the hits matched and the forms
  /// of them the note holds, where the shell can show them (#1045, #1508).
  void _open(String path) {
    _memory.meant();
    final open = widget.onOpenHit;
    final hit = _hits.where((hit) => hit.path == path).firstOrNull;
    if (open == null || hit == null || _hitTerms.isEmpty) {
      return widget.onOpenNote(path);
    }
    unawaited(_passages.openTerms(hit, _hitTerms).then((t) => open(path, t)));
  }

  /// Makes the hit at [index] the current one, highlighted and in view,
  /// without opening it.
  void _markHit(int index) {
    setState(() {
      _cursor.current = _hits[index].path;
      _pages.showThrough(index);
    });
    unawaited(_revealHit(index));
  }

  /// Brings the hit at [index] into view (#768), by [revealSearchRow].
  Future<void> _revealHit(int index) => revealSearchRow(
    rowKey: _cursor.key,
    scroll: _resultsScroll,
    duration: _stepScroll,
    target: () {
      // Another step or a new search since: that one reveals its own.
      if (!mounted ||
          index >= _hits.length ||
          _cursor.current != _hits[index].path) {
        return null;
      }
      // The group's rows sit above the notes: the estimate counts them,
      // or a step would land short by exactly their number.
      final lead = searchGroupLead(
        _taskEventRows().length,
        hasNotes: _hits.isNotEmpty,
      );
      return (
        index: index + lead,
        rows: lead + _pages.shown + (_pages.hasMore ? 1 : 0),
      );
    },
  );

  /// Show more: the next page of the hits held, and the filter's next
  /// page read once they run out (#1037).
  void _loadMore() {
    var read = false;
    setState(() => read = _pages.showMore());
    if (read) unawaited(_readMore());
  }

  Future<void> _readMore() async {
    if (await _pages.readMore() && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final started = DateTime.now();
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        // The field toggles where the platform is a pointer, and where
        // the pane is too narrow for the segmented row — the sidebar
        // island is, at around 300 px (#712).
        final dense = pointerDense(theme) || constraints.maxWidth < 360;
        final child = Column(
          children: [
            const IndexingNotice(),
            SearchQueryBar(
              query: _query,
              focusNode: _queryFocus,
              dense: dense,
              contains: _contains,
              order: _order,
              onOrder: _ordered ? _setOrder : null,
              session: widget.controller,
              filters: _parsed.filters,
              onAddFilter: _box.add,
              onRemoveFilter: _box.remove,
              canReplace:
                  _replaceTerm != null &&
                  _hits.isNotEmpty &&
                  _insideWords == InsideWords.off,
              onSubmitted: _submitted,
              save: SearchSaveButton(query: _query, memory: _memory),
              onClear: _clearQuery,
              onContainsChanged: _setContains,
              onReplace: _openReplaceAll,
              onOpenTags: widget.onOpenTags,
              panel: !_replace.active
                  ? null
                  : SearchReplacePanel(
                      flow: _replace,
                      term: _replaceTerm ?? '',
                    ),
            ),
            if (!_replace.active)
              SearchNotices(
                insideWords: _insideWords,
                hasHits: _hits.isNotEmpty,
                scan: _scan,
                mean: _suggestions.current,
                busy: _stale,
                onContains: () => _setContains(true),
                onStop: _stopScan,
                onMean: _useSuggestion,
              ),
            Expanded(
              child: _replace.active
                  ? SearchReplacePreview(
                      notes: _replace.preview,
                      busy: _replace.busy,
                      term: _replaceTerm ?? '',
                      onlyPath: _replace.onlyPath,
                      replacement: _replace.replacement.text,
                    )
                  : Opacity(
                      opacity: _stale && _hits.isNotEmpty ? 0.5 : 1,
                      child: _resultsWithEvents(),
                    ),
            ),
          ],
        );
        const AppLogger(name: 'search.ui').debug(
          'build: ${DateTime.now().difference(started).inMilliseconds}ms',
        );
        return child;
      },
    );
  }

  /// The results, re-read whenever the tasks or the calendar move: the
  /// group is what is in memory, not what a query landed with (#730).
  Widget _resultsWithEvents() {
    final events = widget.taskEvents;
    if (events == null) return _results();
    return ListenableBuilder(
      listenable: events.changes,
      builder: (context, _) => _results(),
    );
  }

  /// The Tasks and events rows for the query the results were searched
  /// for, or empty: a lone `+project`/`@context` in Words mode, read from
  /// the files in memory.
  List<TaskEventHit> _taskEventRows() {
    final events = widget.taskEvents;
    final token = _taskEventToken;
    if (events == null || token == null) return const [];
    return events.hits(token);
  }

  /// Ends the contains scan with the hits it has found so far (#1038): the
  /// source is told the query is over, and its stream ends.
  void _stopScan() {
    _source?.begin();
    setState(() {
      _scan = null;
      // A retry stopped has no line to show over nothing.
      _insideWords = InsideWords.off;
    });
  }

  Widget _results() {
    if (!_searched) {
      final hint = SearchHint(
        query: _query.text.trim(),
        searchable: _canSearch(),
      );
      if (_query.text.trim().isNotEmpty) return hint;
      return SearchMemoryLists(
        memory: _memory,
        onRun: _useSuggestion,
        empty: hint,
      );
    }
    return SearchResultsList(
      group: _taskEventRows(),
      hitCount: _hits.length,
      shown: _pages.shown,
      hasMore: _pages.hasMore,
      pager: _pages.pager,
      scanning: _scan != null,
      scroll: _resultsScroll,
      eventTimesClock: widget.eventTimesClock,
      onOpenTaskEvent: widget.onOpenTaskEvent,
      onLoadMore: _loadMore,
      hitRow: _hitRow,
    );
  }

  /// The row of the note hit at [at], keyed for the reveal when it is the
  /// current one.
  Widget _hitRow(int at) {
    final hit = _hits[at];
    final current = hit.path == _cursor.current;
    return KeyedSubtree(
      key: current ? _cursor.key : null,
      child: SearchHitRow(
        hit: hit,
        current: current,
        passages: hit.snippet.isEmpty ? _passages.of(hit) : null,
        passagesExpanded: _passages.isOpen(hit.path),
        onTogglePassages: () => setState(() => _passages.toggle(hit.path)),
        onTap: () => _tapHit(at),
        onLongPress: () => _showNoteActions(at),
        onMenu: (anchor) => _showNoteActions(at, anchor: anchor),
        onNewTab: () => _newTabHit(at),
      ),
    );
  }

  /// A tap on a hit opens it; with `Ctrl` held, in a new tab (#712).
  void _tapHit(int at) {
    if (HardwareKeyboard.instance.isControlPressed && _newTabHit(at)) return;
    _openHit(at);
  }

  /// Opens the hit at [at] in a new tab, where there are tabs; false when
  /// there are none.
  bool _newTabHit(int at) {
    final opens = widget.hitOpens;
    if (opens == null) return false;
    _memory.meant();
    _markHit(at);
    opens.newTab(_hits[at].path);
    return true;
  }

  /// A result row's menu ([showSearchHitMenu]): a long press on a phone;
  /// a right click, at [anchor], where a pointer aims.
  Future<void> _showNoteActions(int at, {Rect? anchor}) {
    if (!mounted) return Future.value();
    return showSearchHitActions(
      context,
      path: _hits[at].path,
      opens: widget.hitOpens,
      menu: widget.noteMenu,
      anchor: anchor,
      // The list may have changed under the menu: the hit is found again.
      mark: (path) {
        final now = _hits.indexWhere((hit) => hit.path == path);
        if (now >= 0) _markHit(now);
      },
      open: _open,
      replace: (path) => _replace.enter(onlyPath: path),
    );
  }

  /// The header Replace action: replace across every matching note.
  Future<void> _openReplaceAll() => _replace.enter();

  /// The watcher re-indexes the files a replace of [term] rewrote: once
  /// it has, re-run the query so the results reflect the new content.
  void _replaced(String term) {
    _replaceRefresh?.cancel();
    _replaceRefresh = Timer(const Duration(milliseconds: 900), () {
      if (mounted && _replaceTerm == term && !_contains) {
        // The notes were rewritten: what was read of them is old.
        _passages.forget();
        unawaited(_runSearch());
      }
    });
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// Whether the box holds a search worth running ([canSearchQuery]).
  bool _canSearch() => canSearchQuery(_parsed, contains: _contains);
}
