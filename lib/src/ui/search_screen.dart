import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/core/frame_log.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/search/replace.dart';
import 'package:niman/src/search/search_excerpt.dart' show wordTermsOf;
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/search/task_events.dart';
import 'package:niman/src/ui/indexing_notice.dart';
import 'package:niman/src/ui/note_menu_source.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/search_box_query.dart';
import 'package:niman/src/ui/search_hint.dart';
import 'package:niman/src/ui/search_hit_actions.dart';
import 'package:niman/src/ui/search_hit_menu.dart';
import 'package:niman/src/ui/search_hit_row.dart';
import 'package:niman/src/ui/search_keys.dart';
import 'package:niman/src/ui/search_pages.dart';
import 'package:niman/src/ui/search_query_bar.dart';
import 'package:niman/src/ui/search_query_pager.dart';
import 'package:niman/src/ui/search_query_rules.dart';
import 'package:niman/src/ui/search_replace_flow.dart';
import 'package:niman/src/ui/search_replace_panel.dart';
import 'package:niman/src/ui/search_replace_preview.dart';
import 'package:niman/src/ui/search_request.dart';
import 'package:niman/src/ui/search_results_list.dart';
import 'package:niman/src/ui/search_row_reveal.dart';
import 'package:niman/src/ui/search_scan_bar.dart';
import 'package:niman/src/ui/search_sources.dart';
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
  late final FocusNode _queryFocus = FocusNode(onKeyEvent: _queryKey);

  /// The hit last opened, from a tap or `F4`/`Shift+F4` (#712): the row
  /// stays highlighted and the steps continue from it.
  String? _currentHit;

  /// The key of that row, to bring it back into view when the steps run.
  final GlobalKey _currentHitKey = GlobalKey();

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

  /// The words the hits on screen matched: what a hit opens at (#1045).
  List<String> _hitTerms = const [];

  /// True from the moment a runnable query is typed until its results land
  /// (#1038): the list on screen is the previous query's, and is shown as
  /// such; Enter waits for the new one instead of opening a row of the old.
  bool _stale = false;

  /// Enter was pressed while [_stale]: the first hit of the fresh results
  /// opens when they land.
  bool _openWhenFresh = false;

  /// The lone `+project`/`@context` the results were searched for, when
  /// the box held one (#730): the Tasks and events group answers it, and
  /// null whenever the results are notes only.
  String? _taskEventToken;

  /// The words [_hits] were searched for, when they came from a word
  /// search: its excerpts are read from the notes as their rows are built
  /// ([SearchSource.excerpt]), and null for results that carry their own.
  String? _excerptWords;

  /// The excerpts asked for so far, by path, for [_hits].
  final Map<String, Future<String>> _excerpts = {};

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
    if (widget.requests?.value case SearchRequest(tag: null, :final text)) {
      _query.text = text;
    }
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
    if (widget.requests?.value case SearchRequest(tag: null, :final text)) {
      _query.text = text;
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
    _openWhenFresh = false;
    final text = _query.text.trim();
    if (text.isEmpty || !_canSearch()) {
      // Nothing will be (re)searched: clear the results and supersede any
      // in-flight query, so its results cannot land on the hint state.
      _source?.begin();
      setState(() {
        _stale = false;
        _scan = null;
        _searched = false;
        _pages.clear();
        _taskEventToken = null;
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
      setState(() {
        _searched = false;
        _pages.clear();
        _taskEventToken = null;
      });
      return;
    }
    unawaited(_runSearch());
  }

  void _clearQuery() {
    _query.clear();
    setState(() {
      _searched = false;
      _pages.clear();
      _taskEventToken = null;
    });
  }

  Future<void> _runSearch() async {
    final text = _query.text.trim();
    if (text.isEmpty || !_canSearch()) return;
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
    final id = source.begin();
    final query = _parsed;
    final scan = scansNotes(query, contains: _contains);
    final mode = scan
        ? 'contains'
        : query.hasWords
        ? 'words'
        : 'filters';
    const AppLogger(name: 'search.ui').debug('issue id $id ($mode) "$text"');
    final clock = Stopwatch()..start();
    if (scan) {
      // A scan of the notes themselves: hits and progress are shown as the
      // batches come in, and Stop ends it with what it has (#1038). The
      // filters narrow the notes it reads.
      await for (final progress in source.searchContainsStream(
        query.containsText,
        id: id,
        within: query,
      )) {
        if (!source.isCurrent(id) || !mounted) return;
        _land(
          id: id,
          mode: mode,
          query: query,
          results: progress.hits,
          scan: progress.done ? null : progress,
          clock: clock,
        );
      }
      return;
    }
    // A query of filters is read a page at a time (#1037).
    final pager = query.hasWords ? null : QueryPager(source, query);
    final results = pager != null
        ? await pager.first(id: id)
        : await source.search(query, id: id);
    if (!source.isCurrent(id)) return; // a newer query superseded this one
    if (!mounted) return;
    _land(
      id: id,
      mode: mode,
      query: query,
      results: results,
      pager: pager,
      clock: clock,
    );
    if (pager != null && await pager.loadTotal() && mounted) {
      if (identical(pager, _pages.pager)) setState(() {});
    }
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
  }) {
    final text = query.text.trim();
    final contains = mode == 'contains';
    final filters = mode == 'filters';
    // The repo already logs the SQL time; this is issue → results landed,
    // i.e. what a keystroke waits for on the UI side (debounce included
    // in the gap back to the 'debouncing' line).
    const AppLogger(name: 'search.ui').debug(
      'id $id landed in ${clock.elapsedMilliseconds}ms '
      '(${results.length} hits)',
    );
    final resultsFor = '$mode:$text';
    final fresh = resultsFor != _resultsFor;
    _resultsFor = resultsFor;
    // Enter pressed while the results were out opens the first of them, once
    // there is one.
    final open = _openWhenFresh && (scan == null || results.isNotEmpty);
    if (open) _openWhenFresh = false;
    setState(() {
      _stale = false;
      _scan = scan;
      // A new result set starts at its top, with nothing marked: the old
      // offset and mark belong to rows that are gone (#1044).
      if (fresh) {
        _currentHit = null;
        if (_resultsScroll.hasClients) _resultsScroll.jumpTo(0);
      }
      _searched = true;
      _hitTerms = filters
          ? const []
          : contains
          ? [query.containsText]
          : wordTermsOf(query.wordsText);
      _pages.land(results, pager: pager, fresh: fresh);
      if (fresh) _excerpts.clear();
      _excerptWords = mode == 'words' ? query.wordsText : null;
      _taskEventToken = mode == 'words' ? taskEventQuery(text) : null;
    });
    logNextFrame('search.ui', 'results first frame (id $id)');
    if (open) _openMarkedOrFirst();
  }

  /// The shell's `F4`/`Shift+F4` and `Ctrl+Shift+F` land here (#712): the
  /// screen owns the hits and the field, so it acts on the ask.
  void _commanded() {
    final commands = widget.commands;
    if (commands == null) return;
    if (commands.takeFocus()) _queryFocus.requestFocus();
    final step = commands.takeStep();
    if (step != 0) _stepHit(step);
  }

  /// Opens the hit at [index] in the shell (#712) and makes it the
  /// current one: the list keeps it highlighted, and the steps continue
  /// from it. A hit under the page's cut is listed first.
  void _openHit(int index) {
    _markHit(index);
    _open(_hits[index].path);
  }

  /// Opens the note at [path] — at the words the hits matched, where the
  /// shell can show them (#1045).
  void _open(String path) {
    final open = widget.onOpenHit;
    if (open != null && _hitTerms.isNotEmpty) {
      open(path, _hitTerms);
    } else {
      widget.onOpenNote(path);
    }
  }

  /// Makes the hit at [index] the current one, highlighted and in view,
  /// without opening it.
  void _markHit(int index) {
    setState(() {
      _currentHit = _hits[index].path;
      _pages.showThrough(index);
    });
    unawaited(_revealHit(index));
  }

  /// Opens the next ([direction] 1) or previous (-1) hit, wrapping at
  /// either end; with no current hit the first (`F4`) or the last
  /// (`Shift+F4`) is the one. With [open] false the hit is only marked:
  /// the arrows in the field move, `Enter` opens.
  void _stepHit(int direction, {bool open = true}) {
    if (_hits.isEmpty) return;
    final current = _hits.indexWhere((hit) => hit.path == _currentHit);
    final next = current < 0
        ? (direction > 0 ? 0 : _hits.length - 1)
        : (current + direction) % _hits.length;
    open ? _openHit(next) : _markHit(next);
  }

  /// `↓`/`↑` in the query field move through the hits and `Enter` opens
  /// the one marked (#712); the field keeps the cursor.
  KeyEventResult _queryKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || _replace.active || (_hits.isEmpty && !_stale)) {
      return KeyEventResult.ignored;
    }
    final keys = HardwareKeyboard.instance;
    if (keys.isControlPressed || keys.isAltPressed || keys.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    switch (event.logicalKey) {
      // The arrows do not walk the rows of a list about to be replaced.
      case LogicalKeyboardKey.arrowDown || LogicalKeyboardKey.arrowUp
          when _stale:
        break;
      case LogicalKeyboardKey.arrowDown:
        _stepHit(1, open: false);
      case LogicalKeyboardKey.arrowUp:
        _stepHit(-1, open: false);
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter
          when event is KeyDownEvent:
        _openMarkedOrFirst();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  /// Opens the hit marked, or the first when none is (#1044): Enter after
  /// typing opens the top result, as the palette's does.
  void _openMarkedOrFirst() {
    if (_replace.active) return;
    // The results on screen are the last query's: the open waits for the
    // ones being searched (#1038).
    if (_stale) {
      _openWhenFresh = true;
      return;
    }
    if (_hits.isEmpty) return;
    final at = _hits.indexWhere((hit) => hit.path == _currentHit);
    _openHit(at < 0 ? 0 : at);
  }

  /// Brings the hit at [index] into view (#768), by [revealSearchRow].
  Future<void> _revealHit(int index) => revealSearchRow(
    rowKey: _currentHitKey,
    scroll: _resultsScroll,
    duration: _stepScroll,
    target: () {
      // Another step or a new search since: that one reveals its own.
      if (!mounted ||
          index >= _hits.length ||
          _currentHit != _hits[index].path) {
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
              session: widget.controller,
              filters: _parsed.filters,
              onAddFilter: _box.add,
              onRemoveFilter: _box.remove,
              canReplace: _replaceTerm != null && _hits.isNotEmpty,
              onSubmitted: _openMarkedOrFirst,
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
            if (_scan case final scan? when !_replace.active)
              SearchScanBar(scan: scan, onStop: _stopScan),
            if (_stale && !_replace.active)
              const LinearProgressIndicator(
                key: Key('search-busy'),
                minHeight: 2,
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
    setState(() => _scan = null);
  }

  Widget _results() {
    if (!_searched) {
      return SearchHint(query: _query.text.trim(), searchable: _canSearch());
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
    final current = hit.path == _currentHit;
    return KeyedSubtree(
      key: current ? _currentHitKey : null,
      child: SearchHitRow(
        hit: hit,
        current: current,
        excerpt: hit.snippet.isEmpty ? _excerptOf(hit) : null,
        onTap: () => _tapHit(at),
        onLongPress: () => _showNoteActions(at),
        onMenu: (anchor) => _showNoteActions(at, anchor: anchor),
        onNewTab: () => _newTabHit(at),
      ),
    );
  }

  /// The excerpt of a word hit without a snippet, read from its note once
  /// for [_hits]; null for results that carry their own.
  Future<String>? _excerptOf(SearchHit hit) {
    if ((_excerptWords, _source) case (final words?, final source?)) {
      return _excerpts.putIfAbsent(hit.path, () => source.excerpt(hit, words));
    }
    return null;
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
