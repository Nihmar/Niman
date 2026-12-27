/// The state of the comic's pane ([ComicPane]): the comic opened, set where it
/// was left or where a link points, laid out as it asks to be read, and
/// followed as it is read.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/comic/comic_choice.dart';
import 'package:niman/src/comic/comic_detect.dart';
import 'package:niman/src/comic/comic_looks.dart';
import 'package:niman/src/comic/comic_recognised.dart';
import 'package:niman/src/comic/comic_session.dart';
import 'package:niman/src/comic/comic_source.dart';
import 'package:niman/src/comic/comic_width.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_tracker.dart';
import 'package:niman/src/ui/attachment_unreadable.dart';
import 'package:niman/src/ui/comic_annotating.dart';
import 'package:niman/src/ui/comic_bar.dart';
import 'package:niman/src/ui/comic_body.dart';
import 'package:niman/src/ui/comic_bookmarks.dart';
import 'package:niman/src/ui/comic_choice_home.dart';
import 'package:niman/src/ui/comic_choice_keeper.dart';
import 'package:niman/src/ui/comic_look_target.dart';
import 'package:niman/src/ui/comic_on_black.dart';
import 'package:niman/src/ui/comic_pages.dart';
import 'package:niman/src/ui/comic_pane.dart';
import 'package:niman/src/ui/comic_places.dart';
import 'package:niman/src/ui/comic_progress_line.dart';
import 'package:niman/src/ui/comic_reading.dart';
import 'package:niman/src/ui/comic_theme.dart';
import 'package:niman/src/ui/epub_bar.dart';
import 'package:niman/src/ui/epub_chrome.dart';
import 'package:niman/src/ui/epub_controls.dart';
import 'package:niman/src/ui/epub_progress_line.dart' show EpubProgressShape;
import 'package:niman/src/ui/epub_status_line.dart';
import 'package:niman/src/ui/overlay_messenger.dart';
import 'package:niman/src/ui/page_bookmarks.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_pane.dart';
import 'package:niman/src/ui/reader_incognito.dart';
import 'package:path/path.dart' as p;

/// The pane's state, so a test can ask what it shows.
final class ComicPaneState extends State<ComicPane> {
  static const AppLogger _log = AppLogger(name: 'comic');

  /// The comic, once opened.
  ComicSource? get session => _session;
  ComicSource? _session;

  /// Whether the comic could not be read.
  bool get failed => _failed;
  bool _failed = false;

  /// Counts the opens, so a comic replaced while it was opened is dropped.
  int _opens = 0;

  late ReadingTracker _tracker;

  /// The comic read in incognito.
  late final ReaderIncognito _incognito;

  /// What annotates the comic: the area drawn, the marks.
  late final ComicAnnotating _annotating = ComicAnnotating(this);

  /// The comic's bookmarks (#1574).
  late final PageBookmarks _bookmarks = PageBookmarks(
    pages: ComicBookmarkPages(
      pane: () => widget,
      count: () => _session?.pageCount ?? 0,
      here: () => _readerKey.currentState?.shown ?? _here.value,
      show: _jump,
    ),
    marks: () => _annotating.marks,
    context: () => _readerKey.currentContext,
  );
  ComicChoice _choice = const ComicChoice();

  /// What keeps [_choice], for the comic open.
  late ComicChoiceKeeper _keeper;

  /// The page at the top of the view, counted from 0, and how far down it
  /// the top is: the place, as it is followed.
  int _page = 0;
  double _fraction = 0;
  final ValueNotifier<ComicHere> _here = ValueNotifier((first: 0, last: 0));

  /// The link's fragment last gone to: handed again as a tab comes back, it
  /// does not move the reader.
  String? _anchorTaken;

  late final StreamSubscription<ReadingArrival> _restarts;

  /// Whether the place read while the file opens was taken away since.
  bool _fromStart = false;

  /// The comic over the whole window (#621), drawn in the root overlay. The
  /// pane moves there under [_paneKey], so it keeps its place and state.
  final OverlayPortalController _portal = OverlayPortalController();
  final GlobalKey _paneKey = GlobalKey();
  final GlobalKey<ComicReadingState> _readerKey =
      GlobalKey<ComicReadingState>();
  final FocusNode _focus = FocusNode(debugLabel: 'comic');
  bool _held = false;

  /// The comic's pages, in the panel beside the page or over it.
  late final ReaderContents _panel = ReaderContents(
    onPick: (_) {},
    onLeave: _focus.requestFocus,
  );

  /// The controls and the screen, which the pane only wires in.
  late final EpubControls _controls = EpubControls(this);

  /// What the pane does with the controls and the screen, so a test can ask.
  EpubControls get controls => _controls;

  /// Whether the comic is read in full screen, the system's bars gone.
  bool get fullScreen => _controls.immersive;

  /// What the reader chose for this comic.
  ComicChoice get choice => _choice;

  /// The page being read, counted from 1: the one at the top of the view.
  int get page => _page + 1;

  @override
  void initState() {
    super.initState();
    _controls
      ..follow(widget.fullScreen)
      ..addListener(_onControls);
    _restarts = ReadingPositions.restarts.listen(_onRestart);
    _annotating.onMarks = _bookmarks.follow;
    unawaited(_open());
    _incognito = ReaderIncognito(
      tracker: () => _tracker,
      show: (place) {
        final session = _session;
        if (session == null) return null;
        final to = place is PdfLocation ? place : const PdfLocation(page: 1);
        _go(session, to);
        return to;
      },
    )..addListener(() => setState(() {}));
  }

  /// Follows the controls and the shell's word on the screen: this pane's
  /// own taps and button, or the shell's Back.
  void _onControls() {
    final held = _controls.holdsScreen;
    final moves = held != _held;
    if (moves) _held = held;
    setState(() {
      if (moves) held ? _portal.show() : _portal.hide();
    });
    if (moves) {
      // The pane moved: the keyboard goes where it is now.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  @override
  void didUpdateWidget(ComicPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fullScreen != widget.fullScreen) {
      _controls.follow(widget.fullScreen);
      _onControls();
    }
    if (oldWidget.path == widget.path && oldWidget.name == widget.name) {
      final anchor = widget.anchor;
      final session = _session;
      final again =
          anchor != _anchorTaken || widget.reloadToken != oldWidget.reloadToken;
      if (anchor == null || !again || session == null) return;
      // Still being opened, the comic takes the link when it is.
      _anchorTaken = anchor;
      if (_linked() case final place?) {
        _tracker.flush();
        _go(session, place, afterBuild: true);
        _tracker.placed(place);
      }
      return;
    }
    _tracker.flush();
    _keeper.flush();
    // The build that follows shows the spinner until the new comic is open.
    _dropSession();
    _failed = false;
    _choice = const ComicChoice();
    unawaited(_open());
  }

  /// The file is read again from its start (`ReadingPositions.startOver`):
  /// the place it was left at, held here or still being read, is no more.
  void _onRestart(ReadingArrival file) {
    final path = widget.path;
    if (path == null || !(widget.positions?.isFile(file, path) ?? false)) {
      return;
    }
    _fromStart = true;
    const start = PdfLocation(page: 1);
    _tracker.startedOver(start);
    if (_session case final session?) _go(session, start);
  }

  @override
  void dispose() {
    unawaited(_restarts.cancel());
    _controls.removeListener(_onControls);
    // A comic closed in full screen takes the window out with it.
    _controls
      ..release()
      ..dispose();
    _focus.dispose();
    _tracker.flush();
    _incognito.dispose();
    _keeper.flush();
    _dropSession();
    _bookmarks.dispose();
    _here.dispose();
    _panel.dispose();
    _annotating.dispose();
    super.dispose();
  }

  void _dropSession() {
    final session = _session;
    _session = null;
    if (session != null) unawaited(session.close());
  }

  Future<void> _open() async {
    final open = ++_opens;
    _annotating.follow();
    _fromStart = false;
    final tracker = _tracker = widget.readingTracker();
    _keeper = ComicChoiceKeeper(
      ComicChoiceHome.of(
        path: widget.path,
        positions: widget.positions,
        outside: widget.outside,
      ),
    );
    ComicSource? session;
    try {
      final left = tracker.read();
      final chosen = _chosen();
      session = await _openSource();
      final saved = await left;
      final choice = await chosen;
      if (!mounted || open != _opens) {
        unawaited(session.close());
        return;
      }
      final place = comicStartOf(
        session.pageCount,
        _linked(),
        _fromStart ? null : saved,
      );
      final pages = comicReaderPages(session, onPick: _jump);
      setState(() {
        _session = session;
        _choice = choice;
        _page = place.page - 1;
        _fraction = place.fraction;
        _here.value = (first: _page, last: _page);
        _panel
          ..loadPages(pages)
          ..page.value = _page;
      });
      _followBookmarks();
      session.focus(_page, _page);
      _anchorTaken = widget.anchor;
      _annotating.areas.flash(place);
      tracker.placed(place);
    } on Object catch (error) {
      _log.warning('could not read ${widget.title}: $error');
      if (session != null) unawaited(session.close());
      if (!mounted || open != _opens) return;
      setState(() => _failed = true);
    }
  }

  /// Follows the bookmarks once what is shown is laid out.
  void _followBookmarks() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) _bookmarks.follow();
  });

  Future<ComicSource> _openSource() async {
    final opener = widget.opener;
    if (opener != null) return await opener();
    return await ComicSession.open(widget.path!, await widget.cacheDir());
  }

  /// The place the link's fragment names, when it names a page.
  PdfLocation? _linked() =>
      switch (BookLocation.fromFragment(widget.anchor ?? '')) {
        final PdfLocation place => place,
        _ => null,
      };

  /// Shows [place], which is a page of [session]; once the build in progress
  /// is done when [afterBuild], as a widget that is updated asks.
  void _go(ComicSource session, PdfLocation place, {bool afterBuild = false}) {
    _page = place.page.clamp(1, session.pageCount) - 1;
    _fraction = comicFractionOf(place);
    _here.value = (first: _page, last: _page);
    _panel.page.value = _page;
    _followBookmarks();
    session.focus(_page, _page);
    _annotating.areas.flash(place);
    void show() => _readerKey.currentState?.jumpTo(_page, fraction: _fraction);
    if (afterBuild) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) show();
      });
    } else {
      show();
    }
  }

  Future<ComicChoice> _chosen() async {
    try {
      return await _keeper.home?.read() ?? const ComicChoice();
    } on Object catch (error) {
      _log.warning('could not read the choice for ${widget.title}: $error');
      return const ComicChoice();
    }
  }

  /// Keeps [choice] as what the reader chose for this comic, and lays it out
  /// by it at once: the sheet that sets how a comic reads calls it.
  Future<void> setChoice(ComicChoice choice) async {
    if (mounted && choice != _choice) setState(() => _choice = choice);
    await _keeper.keep(choice);
  }

  /// Lays the comic out by [choice], and keeps it once it rests: a slider or
  /// the wheel is making it.
  void adjustChoice(ComicChoice choice) {
    // The comic may go while its sheet is open.
    if (!mounted || choice == _choice) return;
    setState(() => _choice = choice);
    _keeper.adjusted(choice);
  }

  /// Control and the wheel set the width of the pages, for this comic.
  void _onWidth(ComicWidth width) =>
      adjustChoice(_choice.copyWith(width: width));

  /// The sheet that sets how the comics look is asked for: it is handed this
  /// comic, with what it says of itself as far as its pages are measured.
  void _editLook(Rect? anchor) {
    final session = _session;
    final open = widget.onEditLook;
    if (session == null || open == null) return;
    final sizes = session.sizes.value;
    open(
      anchor,
      ComicLookTarget(
        name: widget.path == null ? widget.title : p.basename(widget.path!),
        choice: _choice,
        hints: comicHintsOf(session.info, sizes),
        recognised: comicRecognisedOf(session.info, sizes),
        onChoice: setChoice,
        onAdjust: adjustChoice,
      ),
    );
  }

  /// The reader moved: [place] is what is in view now.
  void _onPlace(ComicReadingPlace place) {
    _page = place.first;
    _fraction = place.fraction;
    _here.value = (first: place.first, last: place.last);
    _panel.page.value = _page;
    _bookmarks.follow();
    _session?.focus(place.first, place.last);
    _tracker.moved(
      PdfLocation(page: _page + 1, fraction: _fraction),
      progress: _progress(_page),
    );
  }

  /// How far through the comic [page] (from 0) is: the last page is the
  /// whole of it.
  double? _progress(int page) {
    final count = _session?.pageCount ?? 0;
    return count == 0 ? null : (page + 1) / count;
  }

  /// A tap on the track: the page it stands for.
  void _jump(int target) {
    final session = _session;
    if (session == null) return;
    _go(session, PdfLocation(page: target + 1));
    _tracker.moved(PdfLocation(page: target + 1), progress: _progress(target));
  }

  /// A tap on the page where nothing turns it: the controls and the screen
  /// answer it, and the comic has the keyboard.
  void _tap() {
    _focus.requestFocus();
    _controls.tap();
  }

  @override
  Widget build(BuildContext context) {
    final pane = KeyedSubtree(
      key: _paneKey,
      child: ListenableBuilder(
        listenable: ComicLooks.revision,
        // The whole pane wears the comics' look, its row included.
        builder: (context, _) => Theme(
          data: comicThemeOf(context),
          child: Builder(builder: _pane),
        ),
      ),
    );
    return OverlayPortal(
      controller: _portal,
      overlayLocation: OverlayChildLocation.rootOverlay,
      overlayChildBuilder: (context) => Positioned.fill(
        // What the comic says shows over it, and Esc leaves, as it leaves Zen.
        child: OverlayMessenger(
          child: Actions(
            actions: <Type, Action<Intent>>{
              DismissIntent: CallbackAction<DismissIntent>(
                onInvoke: (_) => _controls.leave(),
              ),
            },
            child: pane,
          ),
        ),
      ),
      child: _held ? const SizedBox.expand() : pane,
    );
  }

  Widget _pane(BuildContext context) {
    final session = _session;
    final look = ComicLooks.look;
    final immersive = _controls.immersive;
    final layout = session == null
        ? null
        : comicLayoutOf(session, session.sizes.value, _choice);
    Widget? line({required EpubProgressShape shape, String? heading}) =>
        session == null
        ? null
        : ComicProgressLine(
            pageCount: session.pageCount,
            here: _here,
            rightToLeft: layout?.rightToLeft ?? false,
            onJump: _jump,
            onScrub: (active) => _controls.scrub(active: active),
            onControls: _controls.tap,
            bookmarks: _bookmarks,
            shape: shape,
            heading: heading,
          );
    final hairline = line(shape: EpubProgressShape.hairline);
    final status = immersive && (look.showClock || look.showBattery)
        ? EpubStatusLine(clock: look.showClock, battery: look.showBattery)
        : null;
    _panel.bookmarks = _bookmarks.ready ? _bookmarks : null;
    return ReaderContentsScope(
      contents: _panel,
      child: CallbackShortcuts(
        bindings: _bookmarks.keys,
        child: ColoredBox(
          color: immersive ? comicBlack : Theme.of(context).colorScheme.surface,
          child: EpubChrome(
            book: _failed
                ? const AttachmentUnreadable()
                : session == null
                ? const Center(child: CircularProgressIndicator())
                : ReaderContentsHost(
                    foot: _controls.floating ? EpubBar.footOf(context) : 0,
                    child: ComicBody(
                      session: session,
                      choice: _choice,
                      column: widget.column,
                      immersive: immersive,
                      page: _page,
                      fraction: _fraction,
                      onPlace: _onPlace,
                      onWidth: _onWidth,
                      onTap: _tap,
                      focusNode: _focus,
                      readerKey: _readerKey,
                      annotating: _annotating,
                    ),
                  ),
            row: ComicBar(
              path: widget.path,
              name: widget.name,
              launcher: widget.launcher,
              linkType: widget.linkType,
              onEditLook: widget.onEditLook == null ? null : _editLook,
              onPages: session == null
                  ? null
                  : (_) => unawaited(_panel.pressPages(context)),
              bookmarks: _bookmarks.offered ? _bookmarks : null,
              onBookmarks: _bookmarks.ready
                  ? () => unawaited(
                      _panel.press(context, part: ReaderPanelPart.bookmarks),
                    )
                  : null,
              onAnnotate: session == null || !_annotating.enabled
                  ? null
                  : (anchor) => unawaited(
                      _annotating.annotatePage(session, _here.value, anchor),
                    ),
              onRecognize: session == null || !_annotating.recognizes
                  ? null
                  : (anchor) => unawaited(
                      _annotating.recognizePage(session, _here.value, anchor),
                    ),
              here: session == null || widget.positions == null
                  ? null
                  : () => comicPlaceLink(
                      widget.path,
                      widget.positions,
                      _page + 1,
                    ),
              fullScreen: immersive,
              onFullScreen: _controls.canTakeScreen
                  ? _controls.toggleFullScreen
                  : null,
              incognito: _incognito,
              progress: session == null
                  ? null
                  : ({required shape, heading}) =>
                        line(shape: shape, heading: heading)!,
            ),
            hairline: hairline == null || !immersive
                ? hairline
                : ComicOnBlack(child: hairline),
            player: null,
            shown: _controls.shown,
            floating: _controls.floating,
            sign: _incognito.sign(context, small: _controls.floating),
            status: status == null ? null : ComicOnBlack(child: status),
            inOverlay: _controls.holdsScreen,
            onScroll: _controls.scrolled,
            onPointer: _controls.pointer,
          ),
        ),
      ),
    );
  }
}
