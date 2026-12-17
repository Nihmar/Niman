/// The state of the book's pane ([EpubPane]): the book read, set where it
/// was left or where a link points, followed as it is read, and marked
/// where it was annotated.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/epub/epub_marks.dart';
import 'package:niman/src/epub/epub_progress.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/markdown/render/read_selection.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/preview/math_cache.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_tracker.dart';
import 'package:niman/src/ui/annotation_mark_chooser.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/attachment_unreadable.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/epub_bar.dart';
import 'package:niman/src/ui/epub_chrome.dart';
import 'package:niman/src/ui/epub_contents.dart';
import 'package:niman/src/ui/epub_controls.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_host.dart';
import 'package:niman/src/ui/epub_find.dart';
import 'package:niman/src/ui/epub_find_results.dart';
import 'package:niman/src/ui/epub_gather.dart';
import 'package:niman/src/ui/epub_line_keeper.dart';
import 'package:niman/src/ui/epub_links.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/epub_pane_look.dart';
import 'package:niman/src/ui/epub_places.dart';
import 'package:niman/src/ui/epub_progress_line.dart';
import 'package:niman/src/ui/epub_read_aloud_engine.dart';
import 'package:niman/src/ui/epub_read_aloud_host.dart';
import 'package:niman/src/ui/epub_selection_actions.dart';
import 'package:niman/src/ui/epub_status_line.dart';
import 'package:niman/src/ui/epub_text_zoom.dart';
import 'package:niman/src/ui/epub_theme.dart';
import 'package:niman/src/ui/file_marks.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_pane.dart';
import 'package:niman/src/ui/reader_find_bar.dart';

/// The pane's state, so a test can ask what it shows.
final class EpubPaneState extends State<EpubPane> {
  static const AppLogger _log = AppLogger(name: 'epub');

  final GlobalKey<MarkdownReadViewState> _readKey =
      GlobalKey<MarkdownReadViewState>();
  final ScrollController _scroll = ScrollController();
  final ReadParser _parser = ReadParser();
  final MathCache _mathCache = MathCache();

  /// The book, once read.
  EpubDocument? get document => _document;
  EpubDocument? _document;
  SourceBuffer? _buffer;

  /// How far it has been read (#1275): the book's measure, counted once,
  /// and where the reader is in it, followed as it scrolls.
  EpubProgress? _progress;
  ValueNotifier<EpubProgressHere>? _here;

  /// The book's contents, and where they show.
  late final ReaderContents _contents = ReaderContents(
    onPick: (index) => _goTo(_document!.contents[index].line),
    onLeave: () => _readKey.currentState?.focus(),
    onMoves: _keeper.keep,
  );

  /// The book read aloud (#1276), where the platform reads aloud.
  EpubReadAloudHost? _aloud;

  /// The find in the book (#1498), and whether its bar is open.
  EpubFind? _find;
  bool _finding = false;

  /// The words of the last hit of the library search the bar was opened on.
  List<String>? _findTaken;

  /// The engine books are read aloud with here; null where there is none.
  ReadAloudEngine? get _engine => widget.readAloud ?? ReadAloudEngine.platform;

  /// Whether the book could not be read.
  bool get failed => _failed;
  bool _failed = false;

  /// Counts the opens, so a book replaced while it was read is dropped.
  int _opens = 0;

  late ReadingTracker _reading;

  /// Whether the book is read again, to keep its place.
  bool _kept = false;

  /// The book's marks, while it is in a library that has them.
  FileMarks? _marks;

  /// The book's marks as lines of its text, placed once per change of the
  /// marks rather than in every build (#1306).
  late final EpubBlockMarksCache _blockMarks = EpubBlockMarksCache(
    onPlaced: () {
      if (mounted) setState(() {});
    },
  );

  /// The link's fragment last gone to: handed again as a tab comes back,
  /// it does not move the reader.
  String? _anchorTaken;

  late final StreamSubscription<ReadingArrival> _restarts;

  /// Whether the place read while the file opens was taken away since.
  bool _fromStart = false;

  /// The book over the whole window (#621), drawn in the root overlay. The
  /// pane moves there under [_paneKey], so it keeps its place and state.
  final OverlayPortalController _portal = OverlayPortalController();
  final GlobalKey _paneKey = GlobalKey();
  final FocusNode _fullScreenFocus = FocusNode(debugLabel: 'epub full screen');

  /// The controls and the screen, which the pane only wires in.
  late final EpubControls _controls = EpubControls(this);

  /// Keeps the line being read still as the pane moves.
  late final EpubLineKeeper _keeper = EpubLineKeeper(
    view: () => _readKey.currentState,
    scroll: _scroll,
  );
  bool _held = false;

  /// Whether the clock's line is over the book (#1414): it takes room at
  /// the book's top, so coming or going it moves the text.
  bool _status = false;

  /// The editing of the book's text (#1535).
  late final EpubEditHost _edit = EpubEditHost(
    pane: () => widget,
    controls: _controls,
    phone: () => isPhone(context),
    showPlace: _showChapterLine,
    reread: () {
      _kept = true;
      return _open();
    },
    topLine: () => _readKey.currentState?.topAnchor?.line ?? 0,
    holdReading: () => _reading.flush(),
  );

  /// What the pane does with the controls and the screen, so a test can ask.
  EpubControls get controls => _controls;

  /// The editing of the book's text, so a test can ask (#1535).
  EpubEditHost get edit => _edit;

  /// Whether the book is read in full screen, the system's bars gone.
  bool get fullScreen => _controls.immersive;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _controls
      ..follow(widget.fullScreen)
      ..addListener(_onControls);
    EpubLooks.revision.addListener(_onLook);
    _edit
      ..addListener(_onEdit)
      ..follow(widget.fileChanges);
    _status = _withStatus;
    _keeper.attach();
    _restarts = ReadingPositions.restarts.listen(_onRestart);
    unawaited(_open());
  }

  void _onEdit() {
    if (mounted) setState(() {});
  }

  /// The reader goes to [line] of the chapter [file]: where the editing left
  /// off.
  void _showChapterLine(String file, int line) {
    final document = _document;
    if (document != null) {
      _show(document, EpubLocation(chapter: file, line: line));
    }
  }

  /// Follows the controls and the shell's word on the screen: this pane's
  /// own taps and button, or the shell's Back.
  void _onControls() {
    final held = _controls.holdsScreen;
    final moves = held != _held;
    final status = _withStatus;
    if (moves || status != _status) {
      _held = held;
      _status = status;
      _keeper.moved(held: held);
    }
    setState(() {
      if (moves) held ? _portal.show() : _portal.hide();
    });
    if (moves && held) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _held) _fullScreenFocus.requestFocus();
      });
    }
  }

  /// Whether full screen shows the clock's line, as the look asks.
  bool get _withStatus {
    final look = EpubLooks.look;
    return _controls.immersive && (look.showClock || look.showBattery);
  }

  /// The look changed: a clock switched on or off in full screen moves the
  /// book, and the line read stays where it is.
  void _onLook() {
    final status = _withStatus;
    if (status == _status) return;
    _status = status;
    _keeper.moved(held: _held);
  }

  @override
  void didUpdateWidget(EpubPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fullScreen != widget.fullScreen) {
      _controls.follow(widget.fullScreen);
      _onControls();
    }
    if (oldWidget.fileChanges != widget.fileChanges) {
      _edit.follow(widget.fileChanges);
    }
    if (oldWidget.path == widget.path) {
      final anchor = widget.anchor;
      final document = _document;
      final again =
          anchor != _anchorTaken ||
          widget.reloadToken != oldWidget.reloadToken ||
          _findAsked;
      if (anchor == null || !again || document == null) return;
      // Still being read, the book takes the link when it opens.
      _anchorTaken = anchor;
      final place = _linked();
      if (place == null) return;
      _reading.flush();
      if (_show(document, place)) _reading.placed(place);
      _findFromSearch();
      return;
    }
    _reading.flush();
    // The build that follows shows the spinner until the new book is read.
    _document = null;
    _buffer = null;
    _edit.reset();
    _contents.load(const []);
    _dropProgress();
    _dropAloud();
    _dropFind();
    _failed = false;
    unawaited(_open());
  }

  /// The file is read again from its start (`ReadingPositions.startOver`):
  /// the place it was left at, held here or still being read, is no more.
  void _onRestart(ReadingArrival file) {
    if (!(widget.positions?.isFile(file, widget.path) ?? false)) return;
    _fromStart = true;
    final document = _document;
    final start = document?.locationAt(0, 0);
    _reading.startedOver(start);
    if (start != null) _show(document!, start);
  }

  @override
  void dispose() {
    unawaited(_restarts.cancel());
    _keeper.detach();
    EpubLooks.revision.removeListener(_onLook);
    _controls.removeListener(_onControls);
    _edit
      ..removeListener(_onEdit)
      ..dispose();
    // A book closed in full screen takes the window out with it.
    _controls
      ..release()
      ..dispose();
    _fullScreenFocus.dispose();
    _contents.dispose();
    _dropProgress();
    _dropAloud();
    _dropFind();
    _marks?.dispose();
    _blockMarks.dispose();
    _reading.flush();
    _scroll.dispose();
    _mathCache.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    final open = ++_opens;
    _followMarks();
    _fromStart = false;
    final reading = _reading = widget.readingTracker();
    try {
      final left = reading.read();
      final document = await openEpub(widget.path, await widget.cacheDir());
      final saved = switch (await left) {
        final EpubLocation location => location,
        _ => null,
      };
      if (!mounted || open != _opens) return;
      setState(() {
        _document = document;
        _edit.attach(document);
        _buffer = SourceBuffer.fromText(document.markdown);
        _dropProgress();
        final progress = _progress = document.progress();
        _here = ValueNotifier(epubProgressHere(document, progress, null));
        _contents.load(epubContents(document, progress));
        _dropAloud();
        if (_engine case final engine?) {
          _aloud = EpubReadAloudHost(
            engine: engine,
            document: document,
            view: () => _readKey.currentState,
            onSpoken: _spokenAt,
          )..addListener(_onAloud);
        }
        _dropFind();
        _find = EpubFind(
          document: document,
          topLine: () => _readKey.currentState?.topAnchor?.line,
          show: (place) => _readKey.currentState?.showAnchor(place),
        )..addListener(_onFind);
      });
      // Once the view is there to be scrolled: the link's place, else
      // where the book was left, else its start.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || open != _opens) return;
        _anchorTaken = widget.anchor;
        // A book read again keeps its place, not the link it was opened by.
        final place = [if (!_kept) _linked(), if (!_fromStart) saved]
            .firstWhere(
              (place) => place != null && _show(document, place),
              orElse: () => null,
            );
        reading.placed(place);
        _kept = false;
        _followProgress();
        _findFromSearch();
      });
    } on Object catch (error) {
      _log.warning('could not read ${widget.path}: $error');
      if (!mounted || open != _opens) return;
      setState(() => _failed = true);
    }
  }

  /// The place the link's fragment names, when it names one in a book.
  EpubLocation? _linked() =>
      switch (BookLocation.fromFragment(widget.anchor ?? '')) {
        final EpubLocation place => place,
        _ => null,
      };

  /// Scrolls to [place], if [document] has it.
  bool _show(EpubDocument document, EpubLocation place) {
    // Where its words are, when the link's own characters are not them.
    final line = document.lineOfLocation(
      _blockMarks.followed(place, _marks?.marks ?? const []),
    );
    if (line == null) return false;
    _readKey.currentState?.showAnchor((line: line, fraction: place.fraction));
    return true;
  }

  /// Goes to [line], which is then the line being read: at the top of the
  /// text, where a jump leaves the end of what comes before it.
  void _goTo(int line) =>
      _readKey.currentState?.showAnchor((line: line, fraction: 0));

  void _dropAloud() {
    _aloud
      ?..removeListener(_onAloud)
      ..dispose();
    _aloud = null;
  }

  void _onFind() {
    if (mounted) setState(() {});
  }

  /// Lets go of the search, and shuts its bar.
  void _dropFind() {
    _find
      ?..removeListener(_onFind)
      ..dispose();
    _find = null;
    _finding = false;
  }

  void _openFind() {
    if (_find != null) setState(() => _finding = true);
  }

  /// Whether a hit of the library search is asked for that was not yet.
  bool get _findAsked =>
      widget.find != null && !identical(widget.find, _findTaken);

  /// Opens the find bar on the word a hit of the library search found, once
  /// the book is at its place: the first hit at or below it is the current
  /// one (#1510). Once for each hit asked for: a book read again, as after a
  /// rename, does not open a bar that was closed.
  void _findFromSearch() {
    final find = _find;
    if (!_findAsked || find == null || !mounted) return;
    _findTaken = widget.find;
    final word = widget.find!.firstOrNull ?? '';
    if (word.isEmpty) return;
    setState(() => _finding = true);
    find.find(word);
  }

  /// Shuts the bar, with its hits, and gives the keyboard back to the book.
  void _closeFind() {
    _find?.clear();
    setState(() => _finding = false);
    _readKey.currentState?.focus();
  }

  Future<void> _showFindResults() async {
    final find = _find;
    if (find == null) return;
    final hit = await showEpubFindResults(context, find);
    if (hit != null) find.goTo(hit);
  }

  void _onAloud() {
    if (mounted) setState(() {});
  }

  /// The voice has reached [line]: the place kept is the one spoken.
  void _spokenAt(int line) {
    final here = _document?.locationAt(line, 0);
    if (here != null) _reading.moved(here);
  }

  /// Reads the book aloud from the paragraph at [line].
  void _readAloudFrom(int line) {
    final aloud = _aloud;
    if (aloud != null) unawaited(aloud.start(context, line));
  }

  void _dropProgress() {
    _here?.dispose();
    _here = null;
    _progress = null;
  }

  /// Moves the progress line to where the view is: the top line, or the
  /// book's end once the view can go no further.
  void _followProgress() {
    final document = _document;
    final progress = _progress;
    final here = _here;
    if (document == null || progress == null || here == null) return;
    final end =
        _scroll.hasClients &&
        _scroll.position.maxScrollExtent > 0 &&
        _scroll.position.extentAfter == 0;
    here.value = epubProgressHere(
      document,
      progress,
      _readKey.currentState?.topAnchor,
      atEnd: end,
    );
    _contents.current.value = here.value.entry;
  }

  /// A tap on the progress line: the next view, shown on every book at
  /// once and kept.
  void _onProgressView(EpubProgressView view) {
    showEpubProgressView(view);
    widget.onProgressView?.call(view);
  }

  /// The book's progress line, once the book is read and has text.
  EpubProgressBuilder? get _progressLine {
    final progress = _progress;
    final here = _here;
    if (progress == null || here == null || progress.isEmpty) return null;
    return ({required shape, heading}) => EpubProgressLine(
      progress: progress,
      here: here,
      view: EpubLooks.look.progress,
      onView: widget.onProgressView == null ? null : _onProgressView,
      onControls: _controls.tap,
      onSeek: (place) => _readKey.currentState?.showAnchor(place),
      onScrub: (active) => _controls.scrub(active: active),
      shape: shape,
      heading: heading,
    );
  }

  /// A tap on the text: the controls and the screen answer it, and the view
  /// has the keyboard, as a click on it gives it.
  void _tapText() {
    _readKey.currentState?.focus();
    _controls.tap();
  }

  void _onScroll() {
    _followProgress();
    final anchor = _readKey.currentState?.topAnchor;
    final here = anchor == null
        ? null
        : _document?.locationAt(anchor.line, anchor.fraction);
    if (here != null) {
      _reading.moved(here, progress: _here?.value.at.inBook);
    }
  }

  /// Follows the marks of the book now shown.
  void _followMarks() {
    _marks?.dispose();
    _marks = null;
    final source = widget.marks;
    final key = widget.positions?.keyOf(widget.path);
    if (source == null || key == null) return;
    _marks = FileMarks(source, key)..addListener(() => setState(() {}));
  }

  /// Opens the annotations of the paragraph over [start]..[end], tapped at
  /// [anchor].
  void _openMarks(EpubDocument document, int start, int end, Rect anchor) {
    final source = widget.marks;
    final marks = _marks?.marks;
    final key = widget.positions?.keyOf(widget.path);
    if (source == null || marks == null || key == null) return;
    final here = _blockMarks.between(document, marks, start, end);
    final following = _marks;
    unawaited(
      openAnnotationMarks(
        context,
        here,
        source,
        path: key,
        linkType: widget.linkType,
        anchor: anchor,
      ).then((_) => following?.refresh()),
    );
  }

  /// The book's places, as links and annotations name them.
  EpubPlaces get _places => EpubPlaces(
    path: widget.path,
    positions: widget.positions,
    document: _document,
    view: _readKey.currentState,
  );

  void _annotate(Annotation? annotation) {
    if (annotation != null) widget.onAnnotate?.call(annotation);
  }

  /// What a selection of the book offers ([epubSelectionActions]).
  List<ReadSelectionAction> _selectionActions() => epubSelectionActions(
    context: context,
    pane: widget,
    document: _document,
    places: _places,
    marks: _marks,
    readAloud: _aloud == null ? null : _readAloudFrom,
    edit: _edit.selectionAction(),
    annotate: _annotate,
  );

  /// The zoom of the books' text, while the pane has a size to keep.
  EpubTextZoom? get _zoom => switch (widget.onTextScale) {
    final keep? => EpubTextZoom(keep),
    null => null,
  };

  /// [child] with the zoom keys bound over it: the pane in its place, and
  /// the focus the full screen takes, which the pane sits under.
  Widget _zoomKeys(Widget child) => CallbackShortcuts(
    bindings: {
      ...?_zoom?.bindings,
      if (_find != null) findInNoteKey(): _openFind,
    },
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final pane = KeyedSubtree(
      key: _paneKey,
      child: EpubPaneLook(contents: _contents, pane: _pane),
    );
    return OverlayPortal(
      controller: _portal,
      overlayLocation: OverlayChildLocation.rootOverlay,
      overlayChildBuilder: (context) => Positioned.fill(
        // Esc leaves, as it leaves Zen.
        child: _zoomKeys(
          Actions(
            actions: <Type, Action<Intent>>{
              DismissIntent: CallbackAction<DismissIntent>(
                onInvoke: (_) => _controls.leave(),
              ),
            },
            child: Focus(focusNode: _fullScreenFocus, child: pane),
          ),
        ),
      ),
      child: _held ? const SizedBox.expand() : _zoomKeys(pane),
    );
  }

  Widget _pane(BuildContext context) {
    final document = _document;
    final buffer = _buffer;
    final look = EpubLooks.look;
    final status = _withStatus
        ? EpubStatusLine(clock: look.showClock, battery: look.showBattery)
        : null;
    return _edit.wrap(
      ColoredBox(
        color: Theme.of(context).colorScheme.surface,
        child: EpubChrome(
          book: _failed
              ? const AttachmentUnreadable()
              : document == null || buffer == null
              ? const Center(child: CircularProgressIndicator())
              : ReaderContentsHost(
                  foot: _controls.floating ? EpubBar.footOf(context) : 0,
                  child: _book(context, document, buffer),
                ),
          row: EpubBar(
            path: widget.path,
            launcher: widget.launcher,
            linkType: widget.linkType,
            title: document?.title,
            onEditLook: widget.onEditLook,
            onFind: _find == null ? null : _openFind,
            onContents: document == null || document.contents.isEmpty
                ? null
                : () => unawaited(_contents.press(this.context)),
            onConvert: document == null ? null : widget.onConvert,
            edit: _edit.command,
            onGather:
                document == null ||
                    widget.positions == null ||
                    widget.marks == null
                ? null
                : () => unawaited(gatherEpubMarks(context, widget, document)),
            here: document == null || widget.positions == null
                ? null
                : () => _places.here(),
            onAnnotate:
                document == null ||
                    widget.positions == null ||
                    widget.onAnnotate == null
                ? null
                : () => _annotate(_places.annotationHere()),
            fullScreen: _controls.immersive,
            onFullScreen: _controls.canTakeScreen
                ? _controls.toggleFullScreen
                : null,
            progress: _progressLine,
            readsAloud: _engine != null,
            onReadAloud: _aloud == null
                ? null
                : () => _readAloudFrom(_places.topLine() ?? 0),
          ),
          find: _finding && _find != null
              ? ReaderFindBar(
                  source: _find!,
                  onClose: _closeFind,
                  onList: () => unawaited(_showFindResults()),
                )
              : null,
          hairline: _progressLine?.call(shape: EpubProgressShape.hairline),
          player: switch (_aloud) {
            final aloud? when aloud.active => aloud.bar(context),
            _ => null,
          },
          shown: _controls.shown,
          floating: _controls.floating,
          status: status,
          inOverlay: _controls.holdsScreen,
          onScroll: _controls.scrolled,
          onPointer: _controls.pointer,
          strip: _edit.strip(),
        ),
      ),
      _contents.entries,
    );
  }

  /// The book, at the books' text size rather than the interface one, as
  /// a note's read view is at the note's, zoomed by a pinch as a note is.
  Widget _book(
    BuildContext context,
    EpubDocument document,
    SourceBuffer buffer,
  ) {
    final book = _read(context, document, buffer);
    final zoomed = _zoom?.pinch(book) ?? book;
    return _aloud?.around(zoomed) ?? zoomed;
  }

  Widget _read(
    BuildContext context,
    EpubDocument document,
    SourceBuffer buffer,
  ) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: epubTextScalerOf(context)),
    child: MarkdownReadView(
      key: _readKey,
      buffer: buffer,
      parser: _parser,
      mathCache: _mathCache,
      controller: _scroll,
      column: widget.column,
      onTapLink: (text, href) =>
          followEpubLink(context, _document, href, jumpToLine: _goTo),
      embedResolver: (target) async => document.pictures[target],
      // A paragraph links, and annotates, only in a library.
      selectionActions: _selectionActions(),
      marks: [
        ..._blockMarks.of(document, _marks?.marks ?? const []),
        ...?_aloud?.marks,
        ...?_find?.marks,
      ]..sort((a, b) => a.line.compareTo(b.line)),
      onTapMark: (start, end, anchor) =>
          _openMarks(document, start, end, anchor),
      onTapText: _tapText,
    ),
  );
}
