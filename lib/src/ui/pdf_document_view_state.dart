/// The state of a PDF in the note pane ([PdfDocumentView]).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_tracker.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/attachment_bar.dart';
import 'package:niman/src/ui/attachment_unreadable.dart';
import 'package:niman/src/ui/bookmark_button.dart';
import 'package:niman/src/ui/file_marks.dart';
import 'package:niman/src/ui/gather_groups.dart';
import 'package:niman/src/ui/gather_highlights.dart';
import 'package:niman/src/ui/highlight_menu.dart';
import 'package:niman/src/ui/ocr/ocr_area_flows.dart';
import 'package:niman/src/ui/ocr/ocr_file_controls.dart';
import 'package:niman/src/ui/ocr/ocr_line_layer.dart';
import 'package:niman/src/ui/page_bookmarks.dart';
import 'package:niman/src/ui/pdf_bookmarks.dart';
import 'package:niman/src/ui/pdf_contents.dart';
import 'package:niman/src/ui/pdf_document_view.dart';
import 'package:niman/src/ui/pdf_find.dart';
import 'package:niman/src/ui/pdf_held_document.dart';
import 'package:niman/src/ui/pdf_line_menu.dart';
import 'package:niman/src/ui/pdf_look_up.dart';
import 'package:niman/src/ui/pdf_mark_layer.dart';
import 'package:niman/src/ui/pdf_pages.dart';
import 'package:niman/src/ui/pdf_reader_buttons.dart';
import 'package:niman/src/ui/pdf_selection_bar.dart';
import 'package:niman/src/ui/pdf_selection_menu.dart';
import 'package:niman/src/ui/place_link_button.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_pane.dart';
import 'package:niman/src/ui/reader_find_bar.dart';
import 'package:niman/src/ui/reader_incognito.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

/// The view's state: the PDF set where it was left or where a link
/// points, followed as it is read, annotated, and marked where it was.
final class PdfDocumentViewState extends State<PdfDocumentView> {
  final PdfViewerController _controller = PdfViewerController();

  /// The PDF, open while no operation has its file let go of (#833).
  late PdfHeldDocument _document;
  late ReadingTracker _reading;
  late Future<BookLocation?> _left;

  /// The PDF read in incognito.
  late final ReaderIncognito _incognito;

  /// The link's fragment last gone to: handed again as a tab comes back,
  /// it does not move the reader.
  String? _anchorTaken;

  late final StreamSubscription<ReadingArrival> _restarts;

  /// Whether the place read while the file opens was taken away since.
  bool _fromStart = false;

  /// Whether the PDF is laid out, and has pages to link to.
  bool _ready = false;

  /// Finding text in the PDF (#1472), and whether its bar is open.
  late final PdfFind _find = PdfFind(_controller);
  bool _finding = false;
  final ReaderFindFocus _findFocus = ReaderFindFocus();

  /// The words of the last hit of the library search the bar was opened on.
  List<String>? _findTaken;

  /// The PDF's contents, once read; empty for a PDF without an outline.
  List<PdfContentsEntry> _contents = const [];

  /// Whether they were read: a PDF without any has its bookmarks to list.
  bool _outlined = false;

  /// Where the contents show, and the page they say is read.
  late final ReaderContents _panel = ReaderContents(
    onPick: (index) {
      final page = _contents[index].page;
      if (page != null) _goToPage(page);
    },
    onLeave: () {
      if (_controller.isReady) _controller.requestFocus();
    },
  );
  int? _panelPage;

  /// The text selected, when some is.
  PdfTextSelection? _selection;

  /// What looks the selection up (#1383), and keeps the language chosen for
  /// the file.
  late PdfLookUp _lookUp;

  /// The menu of a recognized line picked on the scan (#596).
  late PdfLineMenu _lineMenu;

  /// The PDF's marks, while it is in a library that has them, and where
  /// they are drawn.
  FileMarks? _marks;
  final PdfMarkLayer _layer = PdfMarkLayer();
  int _layerLoads = 0;

  /// The PDF's bookmarks (#1574).
  late final PageBookmarks _bookmarks = PageBookmarks(
    pages: PdfBookmarkPages(
      pane: () => widget,
      controller: _controller,
      layer: _layer,
      contents: () => _contents,
      show: _goTo,
      isReady: () => _ready,
    ),
    marks: () => _marks,
    context: () => mounted ? context : null,
  );

  @override
  void initState() {
    super.initState();
    _follow();
    _document = _hold();
    _controller.addListener(_onMove);
    _restarts = ReadingPositions.restarts.listen(_onRestart);
    _incognito = ReaderIncognito(
      tracker: () => _reading,
      show: (place) async {
        final to = place is PdfLocation ? place : const PdfLocation(page: 1);
        if (_ready && _controller.isReady) await _show(_controller, to);
        return to;
      },
    )..addListener(() => setState(() {}));
  }

  /// The file is read again from its start (`ReadingPositions.startOver`):
  /// the place it was left at, held here or still being read, is no more.
  void _onRestart(ReadingArrival file) {
    if (!(widget.positions?.isFile(file, widget.path) ?? false)) return;
    _fromStart = true;
    const start = PdfLocation(page: 1);
    _reading.startedOver(start);
    if (_ready && _controller.isReady) unawaited(_show(_controller, start));
  }

  PdfHeldDocument _hold() => PdfHeldDocument(widget.path)..addListener(_onHeld);

  /// The file let go of for an operation, or taken back after it: the
  /// reader's place is kept, and found again in the PDF opened anew.
  void _onHeld() {
    setState(() {
      if (_document.ref == null) {
        _reading.flush();
        _ready = false;
        _selection = null;
        _closeFind();
        _listContents(const []);
        _panel.loadPages(null);
      } else {
        _fromStart = false;
        _reading = ReadingTracker(widget.positions, widget.path);
        _left = _reading.read();
      }
    });
  }

  @override
  void didUpdateWidget(PdfDocumentView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path == widget.path) {
      final anchor = widget.anchor;
      final again =
          anchor != _anchorTaken ||
          widget.reloadToken != oldWidget.reloadToken ||
          _findAsked;
      // Not laid out yet, the PDF takes the link when it is.
      if (anchor == null || !again || !_controller.isReady) return;
      _anchorTaken = anchor;
      final place = _linked();
      if (place == null) return;
      _reading.flush();
      unawaited(
        _show(_controller, place).then((shown) {
          if (!shown) return;
          _reading.placed(place);
          _findFromSearch(place);
        }),
      );
      return;
    }
    _reading.flush();
    _ready = false;
    _closeFind();
    _listContents(const []);
    _panel.loadPages(null);
    _follow();
    _document.dispose();
    _document = _hold();
  }

  @override
  void dispose() {
    unawaited(_restarts.cancel());
    _document.dispose();
    _marks?.dispose();
    _controller.removeListener(_onMove);
    _find.dispose();
    _findFocus.dispose();
    _panel.dispose();
    _bookmarks.dispose();
    _reading.flush();
    _incognito.dispose();
    super.dispose();
  }

  void _follow() {
    _lookUp = PdfLookUp(
      owner: this,
      path: widget.path,
      positions: widget.positions,
      passage: (selection) async =>
          _annotates ? await _selected(selection) : null,
      annotate: (annotation) => widget.onAnnotate?.call(annotation),
    );
    unawaited(_lookUp.load());
    _lineMenu = PdfLineMenu(
      path: widget.positions?.keyOf(widget.path),
      label: _label,
      linkType: widget.linkType,
      lookUp: _lookUp,
      onAnnotate: widget.onAnnotate,
    );
    _fromStart = false;
    _reading = ReadingTracker(widget.positions, widget.path);
    _left = _reading.read();
    _marks?.dispose();
    _marks = null;
    final source = widget.marks;
    final key = widget.positions?.keyOf(widget.path);
    if (source == null || key == null) return;
    _marks = FileMarks(source, key)..addListener(() => unawaited(_drawMarks()));
  }

  /// Finds where the marks' passages are, once the PDF is laid out.
  Future<void> _drawMarks() async {
    final marks = _marks?.marks;
    if (marks == null || !_controller.isReady) return;
    final load = ++_layerLoads;
    void drawn() {
      if (!mounted || load != _layerLoads) return;
      setState(() {});
      _bookmarks.follow();
    }

    await _layer.load(_controller.document, marks, found: drawn);
    drawn();
  }

  /// Opens the annotations [marks] stand for, tapped at [anchor].
  void _openMarks(List<AnnotationMark> marks, Rect? anchor) => unawaited(
    _marks?.open(context, marks, linkType: widget.linkType, anchor: anchor),
  );

  /// Sets the PDF, once it is laid out, at the link's page, else where it
  /// was left, else at its first page.
  Future<void> _place(PdfViewerController controller) async {
    final reading = _reading;
    final left = await _left;
    if (!mounted || !identical(reading, _reading)) return;
    setState(() {
      _ready = true;
      _panel.loadPages(
        pdfReaderPages(
          controller.document,
          onPick: (page) => _goToPage(page + 1),
        ),
      );
    });
    unawaited(_drawMarks());
    unawaited(_loadContents());
    _anchorTaken = widget.anchor;
    final saved = left is PdfLocation && !_fromStart ? left : null;
    for (final place in [_linked(), saved]) {
      if (place != null && await _show(controller, place)) {
        reading.placed(place);
        _findFromSearch(place);
        return;
      }
    }
    reading.placed(null);
  }

  /// The page the link's fragment names, when it names one.
  PdfLocation? _linked() =>
      switch (BookLocation.fromFragment(widget.anchor ?? '')) {
        final PdfLocation place => place,
        _ => null,
      };

  /// Goes to [place], if the PDF has its page.
  Future<bool> _show(PdfViewerController controller, PdfLocation place) async {
    final pages = controller.layout.pageLayouts;
    if (place.page > pages.length) return false;
    final page = pages[place.page - 1];
    await controller.goToPosition(
      documentOffset: Offset(
        controller.visibleRect.left,
        page.top + place.fraction * page.height,
      ),
    );
    return true;
  }

  void _onMove() {
    if (!_controller.isReady) return;
    final here = pdfLocationAt(
      _controller.layout.pageLayouts,
      _controller.visibleRect.top,
    );
    if (here != null) {
      _followContents(here.page);
      // The page reached over the pages: the last page is the whole of it.
      _reading.moved(here, progress: here.page / _controller.pageCount);
    }
    _bookmarks.follow();
  }

  /// The page being read, for a link to it.
  PlaceToLink? _here() {
    final path = widget.positions?.keyOf(widget.path);
    if (path == null || !_controller.isReady) return null;
    final place = pdfLocationAt(
      _controller.layout.pageLayouts,
      _controller.visibleRect.top,
    );
    if (place == null) return null;
    return (path: path, place: place, label: _label(place.page));
  }

  /// Reads the PDF's outline, for its contents.
  Future<void> _loadContents() async {
    final reading = _reading;
    final outline = await _controller.document.loadOutline();
    if (!mounted || !identical(reading, _reading)) return;
    setState(() {
      _listContents(pdfContents(outline));
      _outlined = true;
    });
    _followContents(_pages()?.page ?? 1);
  }

  void _listContents(List<PdfContentsEntry> entries) {
    _contents = entries;
    _outlined = false;
    _panel.load(pdfContentsRows(entries));
    _panelPage = null;
    _bookmarks.retitled();
  }

  /// Marks the entry [page] is under, looked for once a page.
  void _followContents(int page) {
    if (page == _panelPage) return;
    _panelPage = page;
    _panel.page.value = page - 1;
    _panel.current.value = pdfContentsEntryAt(_contents, page) ?? -1;
  }

  void _openFind() {
    _findFocus.raise();
    setState(() => _finding = true);
  }

  /// Whether a hit of the library search is asked for that was not yet.
  bool get _findAsked =>
      widget.find != null && !identical(widget.find, _findTaken);

  /// Opens the find bar on the word a hit of the library search found, and
  /// looks for it from [place]'s page on (#1510). Once for each hit asked for:
  /// a PDF let go of for a rename and opened again does not open a bar that
  /// was closed.
  void _findFromSearch(PdfLocation place) {
    if (!_findAsked || !mounted) return;
    _findTaken = widget.find;
    final word = widget.find!.firstOrNull ?? '';
    if (word.isEmpty) return;
    setState(() => _finding = true);
    _find.findFrom(word, page: place.page);
  }

  /// Puts the find bar away, with its hits.
  void _closeFind() {
    _finding = false;
    _find.clear();
  }

  void _toggleFind() => _finding ? setState(_closeFind) : _openFind();

  /// Goes to [page] (from 1) at its top.
  void _goToPage(int page) => _goTo(PdfLocation(page: page));

  void _goTo(PdfLocation place) {
    _reading.flush();
    unawaited(
      _show(_controller, place).then((shown) {
        if (shown) _reading.placed(place);
      }),
    );
  }

  /// Gathers the PDF's highlights and annotations (#1474).
  Future<void> _gather() async {
    final source = widget.marks;
    final key = widget.positions?.keyOf(widget.path);
    if (source == null || key == null) return;
    await showGatheredMarks(
      context,
      source: source,
      path: key,
      linkType: widget.linkType,
      groupOf: (place) => pdfGatherGroup(_contents, place),
    );
  }

  /// The page on screen and the page count, once laid out.
  ({int page, int count})? _pages() {
    if (!_controller.isReady) return null;
    final place = pdfLocationAt(
      _controller.layout.pageLayouts,
      _controller.visibleRect.top,
    );
    return (page: place?.page ?? 1, count: _controller.pageCount);
  }

  /// Whether a passage or a page can be annotated: the PDF is in a
  /// library, and someone writes annotations.
  bool get _annotates => widget.onAnnotate != null && widget.positions != null;

  /// The passage [selection] holds: its first page's characters, quoting
  /// all of it; null outside a library.
  Future<Annotation?> _selected(PdfTextSelection selection) async {
    final key = widget.positions?.keyOf(widget.path);
    final ranges = await selection.getSelectedTextRanges();
    if (key == null || ranges.isEmpty) return null;
    final text = await selection.getSelectedText();
    final first = ranges.first;
    return Annotation(
      path: key,
      place: PdfLocation(
        page: first.pageNumber,
        chars: (start: first.start, end: first.end),
      ),
      label: _label(first.pageNumber),
      quote: text,
    );
  }

  /// Annotates the passage [selection] holds.
  Future<void> _annotateSelection(PdfTextSelection selection) async {
    final annotation = await _selected(selection);
    if (annotation != null) widget.onAnnotate?.call(annotation);
  }

  /// Highlights the passage [selection] holds, in the colour last chosen
  /// (#626); a highlight that cannot be written says so.
  Future<void> _highlightSelection(PdfTextSelection selection) async {
    final annotation = await _selected(selection);
    if (annotation != null) await _highlight(annotation);
  }

  /// Highlights [passage] in [colour], or in the one last chosen.
  Future<void> _highlight(Annotation passage, [HighlightColour? colour]) async {
    final source = widget.marks;
    if (source == null || !mounted) return;
    final following = _marks;
    await highlightPassage(context, source, passage, colour: colour);
    await following?.refresh();
  }

  /// What a thumb's bar does with a passage ([pdfSelectionBar]).
  PdfPassageActions get _passageActions {
    final source = _annotates ? widget.marks : null;
    return (
      passage: _selected,
      annotate: _annotates ? widget.onAnnotate : null,
      copyLink: widget.positions == null
          ? null
          : (passage) {
              if (!mounted) return;
              final place = (
                path: passage.path,
                place: passage.place,
                label: passage.label,
              );
              unawaited(copyPlaceLink(context, place, widget.linkType));
            },
      highlight: source == null
          ? null
          : (passage, colour) => unawaited(_highlight(passage, colour)),
      lastColour: source == null ? null : () => source.colour,
    );
  }

  /// Annotates the passage selected, else the page being read.
  void _annotateHere() {
    final selection = _selection;
    if (selection != null && selection.hasSelectedText) {
      unawaited(_annotateSelection(selection));
      return;
    }
    final here = _here();
    if (here == null) return;
    final page = (here.place as PdfLocation).page;
    widget.onAnnotate?.call(
      Annotation(
        path: here.path,
        place: PdfLocation(page: page),
        label: here.label,
      ),
    );
  }

  /// A pointer's menu of a selection, with the passage's highlight and
  /// annotation, and looking it up.
  @visibleForTesting
  void selectionMenu(
    PdfViewerContextMenuBuilderParams params,
    List<ContextMenuButtonItem> items,
  ) {
    final selection = params.textSelectionDelegate;
    if (!selection.hasSelectedText) return;
    if (_annotates) {
      if (widget.marks != null) {
        items.add(
          ContextMenuButtonItem(
            label: AppStrings.highlightAction,
            onPressed: () {
              params.dismissContextMenu();
              unawaited(_highlightSelection(selection));
            },
          ),
        );
      }
      items.add(
        ContextMenuButtonItem(
          label: AppStrings.annotateAction,
          onPressed: () {
            params.dismissContextMenu();
            unawaited(_annotateSelection(selection));
          },
        ),
      );
    }
    // A PDF outside a library is looked up too: only the annotating of the
    // passage with the definition is not there.
    items.add(_lookUp.menuItem(params));
  }

  String _label(int page) =>
      AppStrings.pdfPageLabel(p.basenameWithoutExtension(widget.path), page);

  /// The PDF's pages, from the document [ref] opens.
  Widget _viewer(PdfDocumentRef ref) => CallbackShortcuts(
    bindings: {
      ..._lookUp.bindings(() => _selection),
      if (_ready) findInNoteKey(): _openFind,
      ..._bookmarks.keys,
    },
    child: Listener(
      behavior: HitTestBehavior.translucent,
      onPointerHover: (event) => _lookUp.pointer = event.position,
      onPointerUp: (event) => _lookUp.pointer = event.position,
      child: _pdfViewer(ref),
    ),
  );

  Widget _pdfViewer(PdfDocumentRef ref) => PdfViewer(
    ref,
    key: const Key('attachment-pdf'),
    controller: _controller,
    params: PdfViewerParams(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
      onViewerReady: (document, controller) => unawaited(_place(controller)),
      pagePaintCallbacks: [_find.paint],
      pageOverlaysBuilder: (context, pageRect, page) => [
        ..._layer.overlays(
          context,
          pageRect,
          page,
          _marks?.marks ?? const [],
          onTap: _openMarks,
        ),
        ...ocrLineOverlays(
          context,
          pageRect,
          page.pageNumber,
          onPick: (line, tap) => unawaited(_lineMenu.show(context, line, tap)),
        ),
      ],
      errorBannerBuilder: (context, error, stack, documentRef) =>
          const AttachmentUnreadable(),
      textSelectionParams: PdfTextSelectionParams(
        onTextSelectionChange: (selection) => _selection = selection,
      ),
      // A pointer's menu is the app's compact one (`pointer_menu.dart`), a
      // thumb's the bar a book has.
      buildContextMenu: pointerDense(Theme.of(context))
          ? (context, params) => pdfSelectionMenu(
              context,
              params,
              customize: selectionMenu,
              shortcuts: _lookUp.shortcuts,
            )
          : (context, params) => pdfSelectionBar(
              context,
              params,
              actions: _passageActions,
              lookUp: _lookUp,
            ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    _panel.bookmarks = _bookmarks.ready ? _bookmarks : null;
    return ReaderContentsScope(contents: _panel, child: _column(context));
  }

  Widget _column(BuildContext context) => Column(
    children: [
      ?_incognito.sign(context),
      if (_finding)
        ReaderFindBar(
          source: _find,
          onClose: () => setState(_closeFind),
          focus: _findFocus,
        ),
      Expanded(
        child: ReaderContentsHost(
          child: switch (_document.ref) {
            // Let go of while its file is renamed, moved or deleted.
            null => const SizedBox.expand(),
            final ref => _viewer(ref),
          },
        ),
      ),
      AttachmentBar(
        path: widget.path,
        launcher: widget.launcher,
        actions: [
          _incognito.button(context),
          PdfReaderButtons(
            finding: _finding,
            onFind: _ready ? _toggleFind : null,
            onContents: !_outlined || !_panel.canShow(ReaderPanelPart.contents)
                ? null
                : () => unawaited(_panel.press(context)),
            onPages: _ready
                ? () => unawaited(_panel.pressPages(context))
                : null,
            onGather: _ready && _annotates && widget.marks != null
                ? () => unawaited(_gather())
                : null,
          ),
          if (_bookmarks.offered)
            BookmarkButton(
              bookmarks: _bookmarks,
              density: VisualDensity.compact,
            ),
          PlaceLinkButton(
            here: _ready && widget.positions != null ? _here : null,
            linkType: widget.linkType,
          ),
          IconButton(
            key: const Key('annotate-button'),
            tooltip: AppStrings.annotateAction,
            icon: const Icon(Icons.edit_note),
            visualDensity: VisualDensity.compact,
            onPressed: _ready && _annotates ? _annotateHere : null,
          ),
          if (widget.ocr case final ocr?)
            OcrFileControls(
              actions: ocr,
              path: widget.path,
              pages: _pages,
              onArea: _ready
                  ? () => unawaited(
                      recognizePdfArea(
                        context,
                        widget.path,
                        _pages()?.page ?? 1,
                      ),
                    )
                  : null,
            ),
        ],
      ),
    ],
  );
}
