import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/shelf/book/local_book_source.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/shelf/shelf_timer.dart';
import 'package:niman/src/ui/shelf/book/local_book_controller.dart';
import 'package:niman/src/ui/shelf/book/local_book_head.dart';
import 'package:niman/src/ui/shelf/book/local_book_marks.dart';
import 'package:niman/src/ui/shelf/book/local_book_menu.dart';
import 'package:niman/src/ui/shelf/catalog_breadcrumb.dart';
import 'package:niman/src/ui/shelf/rewrite/book_rewrite_words.dart';
import 'package:niman/src/ui/shelf/shelf_back.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/unsaved_notes.dart';

/// A library book's page (#1524, mockups D5 and P3): the cover, what the file
/// is, whether it is read, the reader's stars and review, the bookmarks, and
/// the highlights and annotations, in one scroll.
///
/// The shape follows the width the page is given: from [wideMinWidth] the cover
/// stands at the start with everything beside it, below it the cover is small
/// and the stars and buttons take the width. It knows no library: everything
/// it reads and does comes through its arguments.
final class LocalBookPage extends StatefulWidget {
  /// The page of [book], read through [source] and again whenever [changed]
  /// notifies.
  ///
  /// [onOpen] opens the book in the reader, [onReadIncognito] in incognito
  /// when it is given, and [onReadAgain] at its start;
  /// [onOpenNote] opens the companion note, given its path, and [onOpenPlace]
  /// the book at a mark. A name that taps through is an author's when
  /// [onAuthor] is given; what the book says of itself can be changed when
  /// [onEditDetails] is, and its cover when [onSetCover] is; the book can be
  /// deleted when [onDelete] is. [onClose] is Back, and is called once when
  /// the book is gone from the library.
  ///
  /// A [pushed] page is a route of its own, with an app bar and its Back; one
  /// that is not stands in the Shelf's column, with a breadcrumb of its own,
  /// and takes the system's Back through [back] while its tab is the shown
  /// one.
  const new({
    required this.source,
    required this.book,
    required this.changed,
    required this.catalogName,
    required this.onOpen,
    required this.onReadAgain,
    required this.onOpenNote,
    required this.onOpenPlace,
    required this.onClose,
    required this.pushed,
    this.onReadIncognito,
    this.covers,
    this.onAuthor,
    this.onEditDetails,
    this.onSetCover,
    this.onDelete,
    this.back,
    this.reviewTimer = Timer.new,
    this.unsaved,
    this.bookPath,
    super.key,
  });

  /// The narrowest page that is wide.
  static const double wideMinWidth = 720;

  /// What is read of the books, and written to them.
  final LocalBookSource source;

  /// The book, as the Shelf knows it.
  final ShelfBook book;

  /// Notifies when the library's books or notes may have changed.
  final Listenable changed;

  /// Where the covers are asked for.
  final BookCoverSource? covers;

  /// The name of a catalog; null when it is not known.
  final String? Function(String catalogId) catalogName;

  /// Opens the book in its reader.
  final VoidCallback onOpen;

  /// Opens the book at its start.
  final VoidCallback onReadAgain;

  /// Opens the book in incognito.
  final VoidCallback? onReadIncognito;

  /// Opens the companion note at the path it is given.
  final ValueChanged<String> onOpenNote;

  /// Opens the book at a place.
  final ValueChanged<BookLocation> onOpenPlace;

  /// Shows the books of an author.
  final ValueChanged<String>? onAuthor;

  /// Asks what the book as it is now is to say of itself.
  final void Function(BuildContext context, ShelfBook book)? onEditDetails;

  /// Asks for a cover for the book as it is now.
  final void Function(BuildContext context, ShelfBook book)? onSetCover;

  /// Deletes the book, asking what there is to ask; whether it went.
  final Future<bool> Function()? onDelete;

  /// Goes back; also asked once when the book is gone.
  final VoidCallback onClose;

  /// Whether the page is a route of its own.
  final bool pushed;

  /// Where the page offers to take the system's Back, when it is not pushed.
  final ShelfBack? back;

  /// Waits for the review's write.
  final ShelfTimer reviewTimer;

  /// What owes the disk text that is not written: the review being typed is
  /// registered with it under [bookPath], and one left unwritten when the
  /// page goes is handed over to it. Without it the page writes it itself.
  final UnsavedTracker? unsaved;

  /// The book's absolute path, the review's identity for [unsaved].
  final String? bookPath;

  @override
  State<LocalBookPage> createState() => _LocalBookPageState();
}

final class _LocalBookPageState extends State<LocalBookPage> {
  late LocalBookController _controller = _controllerOf(widget);
  final GlobalKey _reviewKey = GlobalKey();
  bool _closed = false;

  LocalBookController _controllerOf(LocalBookPage page) => LocalBookController(
    source: page.source,
    path: page.book.path,
    book: page.book,
    changed: page.changed,
    onVerdictFailed: _tellFailure,
  )..addListener(_watch);

  @override
  void initState() {
    super.initState();
    widget.back?.taker = _take;
  }

  @override
  void didUpdateWidget(LocalBookPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.back != widget.back) {
      _release(oldWidget.back);
      widget.back?.taker = _take;
    }
    if (oldWidget.source != widget.source ||
        oldWidget.changed != widget.changed ||
        oldWidget.book.path != widget.book.path) {
      _controller
        ..removeListener(_watch)
        ..dispose();
      _closed = false;
      _controller = _controllerOf(widget);
    }
  }

  @override
  void dispose() {
    _release(widget.back);
    _controller
      ..removeListener(_watch)
      ..dispose();
    super.dispose();
  }

  void _release(ShelfBack? back) {
    if (back != null && back.taker == _take) back.taker = null;
  }

  // A tab that is not the one shown stays mounted under a disabled
  // [TickerMode]: its page must not hold the Back of the one that is.
  bool get _shown => TickerMode.valuesOf(context).enabled;

  bool _take() {
    if (widget.pushed || !_shown) return false;
    widget.onClose();
    return true;
  }

  void _watch() {
    if (!_controller.isGone || _closed) return;
    _closed = true;
    widget.onClose();
  }

  Future<void> _delete(Future<bool> Function() delete) async {
    final controller = _controller;
    final went = await controller.deleteWith(delete);
    // The library's change may have closed the page already.
    if (!went || !mounted || _closed || controller != _controller) return;
    _closed = true;
    widget.onClose();
  }

  void _tellFailure() {
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(AppStrings.shelfVerdictFailed)));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) => LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= LocalBookPage.wideMinWidth;
        final menu = wide ? null : _menu();
        if (widget.pushed) {
          return Scaffold(
            appBar: AppBar(
              title: Text(AppStrings.shelfInLibrary),
              actions: [?menu],
            ),
            body: SafeArea(top: false, child: _scroll(wide)),
          );
        }
        return PopScope(
          canPop: !_shown,
          onPopInvokedWithResult: (didPop, _) {
            // The shell asks through [LocalBookPage.back] first; this is for
            // a route with nobody else to ask.
            if (!didPop && widget.back == null) widget.onClose();
          },
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: CatalogBreadcrumb(
                      titles: [
                        AppStrings.shelfInLibrary,
                        _controller.book.name,
                      ],
                      onBack: widget.onClose,
                      onGoTo: (_) => widget.onClose(),
                    ),
                  ),
                  ?menu,
                ],
              ),
              Expanded(child: _scroll(wide)),
            ],
          ),
        );
      },
    ),
  );

  VoidCallback? get _editDetails {
    final edit = widget.onEditDetails;
    return edit == null ? null : () => edit(context, _controller.book);
  }

  VoidCallback? get _setCover {
    final set = widget.onSetCover;
    return set == null ? null : () => set(context, _controller.book);
  }

  VoidCallback? get _onDelete {
    final delete = widget.onDelete;
    return delete == null ? null : () => unawaited(_delete(delete));
  }

  Widget _menu() {
    final c = _controller;
    final companion = c.annotates ? c.companion : null;
    return LocalBookMenu(
      onReadIncognito: c.loaded == null ? null : widget.onReadIncognito,
      onReadAgain: c.hasPlace ? widget.onReadAgain : null,
      onOpenNote: companion == null ? null : () => widget.onOpenNote(companion),
      onEditDetails: _editDetails,
      onSetCover: _setCover,
      rewriteBar: switch (c.rewriteBar) {
        final bar? => bookRewriteFailureWords(bar),
        null => null,
      },
      onDelete: _onDelete,
    );
  }

  Widget _scroll(bool wide) {
    final c = _controller;
    final indent = wide ? LocalBookHead.coverWidth + LocalBookHead.gap : 0.0;
    return CustomScrollView(
      key: const Key('local-book-page'),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          sliver: SliverToBoxAdapter(
            child: LocalBookHead(
              controller: c,
              wide: wide,
              reviewKey: _reviewKey,
              covers: widget.covers,
              catalogName: widget.catalogName,
              onOpen: widget.onOpen,
              onReadAgain: widget.onReadAgain,
              onReadIncognito: widget.onReadIncognito,
              onOpenNote: widget.onOpenNote,
              onAuthor: widget.onAuthor,
              onEditDetails: _editDetails,
              onSetCover: _setCover,
              onDelete: _onDelete,
              timer: widget.reviewTimer,
              unsaved: widget.unsaved,
              bookPath: widget.bookPath,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: LocalBookMarks(
            marks: c.annotates ? c.bookmarks : const [],
            heading: AppStrings.bookmarks,
            name: 'local-book-bookmark',
            indent: indent,
            onOpenPlace: widget.onOpenPlace,
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: LocalBookMarks(
            marks: c.annotates ? c.marks : const [],
            heading: AppStrings.gatherHighlightsHeading,
            name: 'local-book-mark',
            indent: indent,
            onOpenPlace: widget.onOpenPlace,
          ),
        ),
      ],
    );
  }
}
