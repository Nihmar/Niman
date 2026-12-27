/// A comic being read (#1420): its pages in the layout it is read in, and the
/// keys that move through it.
///
/// A comic read in pages turns them (`comic_paged_view.dart`), one read as a
/// stream scrolls them (`comic_stream_view.dart`); this is what the pane
/// deals with, whichever it is. The keys are the same in both, and follow the
/// direction the comic is read in: the arrow that points forward is the right
/// one for a comic read left to right, the left one for one read right to
/// left.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/comic/comic_layout.dart';
import 'package:niman/src/comic/comic_options.dart';
import 'package:niman/src/comic/comic_source.dart';
import 'package:niman/src/comic/comic_view.dart';
import 'package:niman/src/comic/comic_width.dart';
import 'package:niman/src/editor/note_column.dart';
import 'package:niman/src/ui/comic_annotating.dart';
import 'package:niman/src/ui/comic_area_menu.dart';
import 'package:niman/src/ui/comic_paged_view.dart';
import 'package:niman/src/ui/comic_stream_view.dart';

/// Where the reader is: the pages in view (from 0) and, in a stream, how far
/// down the first the top of the view is.
typedef ComicReadingPlace = ({int first, int last, double fraction});

/// The comic [session] read in [layout].
final class ComicReading extends StatefulWidget {
  /// Shows [session] in [layout], on the page [initialPage] (from 0) and
  /// [initialFraction] of the way down it.
  const new({
    required this.session,
    required this.layout,
    required this.views,
    required this.column,
    required this.initialPage,
    required this.initialFraction,
    required this.onPlace,
    required this.onWidth,
    required this.onTap,
    required this.focusNode,
    required this.annotating,
    super.key,
  });

  /// The comic.
  final ComicSource session;

  /// How it is read.
  final ComicLayout layout;

  /// The views of the comic in [layout]; they only matter in pages.
  final List<ComicView> views;

  /// The note column a stream is set in.
  final NoteColumn column;

  /// The page the reading begins on, counted from 0. Only the first is
  /// used: from then on the reading keeps its own place, so a rebuild that
  /// hands a place the reader has left does not take them back to it.
  final int initialPage;

  /// How far down [initialPage] the reading begins, in a stream.
  final double initialFraction;

  /// The reader moved.
  final ValueChanged<ComicReadingPlace> onPlace;

  /// The reader set the width of the pages, in a stream.
  final ValueChanged<ComicWidth> onWidth;

  /// The reader tapped where nothing turns the page: the controls' tap.
  final VoidCallback onTap;

  /// What holds the keyboard while the comic is read.
  final FocusNode focusNode;

  /// What annotates the comic: the area drawn on its pages, the marks.
  final ComicAnnotating annotating;

  @override
  State<ComicReading> createState() => ComicReadingState();
}

/// The state of a comic being read: what the pane asks of it.
final class ComicReadingState extends State<ComicReading> {
  final GlobalKey<ComicPagedViewState> _paged =
      GlobalKey<ComicPagedViewState>();
  final GlobalKey<ComicStreamViewState> _stream =
      GlobalKey<ComicStreamViewState>();

  /// Where the reading is: the widget's place to begin with, then what the
  /// views report and what [jumpTo] shows. The widget's own is the pane's
  /// as of its last build, and the reader has moved since; a view made when
  /// the layout's mode changes opens here.
  late int _page = widget.initialPage;
  late double _fraction = widget.initialFraction;

  bool get _isStream => widget.layout.mode == ComicMode.stream;

  /// The paged view, while the comic is read in pages.
  ComicPagedViewState? get paged => _paged.currentState;

  /// The pages on screen (from 0) of a comic read in pages: both of a spread,
  /// whichever of the two it was opened at. Null in a stream.
  ({int first, int last})? get shown {
    final view = paged?.view;
    return view == null
        ? null
        : (first: view.first, last: view.second ?? view.first);
  }

  /// The stream, while the comic is read as one.
  ComicStreamViewState? get stream => _stream.currentState;

  /// Shows the page [page] (from 0), [fraction] of the way down it in a
  /// stream.
  void jumpTo(int page, {double fraction = 0}) {
    _page = page;
    _fraction = fraction;
    if (_isStream) {
      stream?.showPlace((page: page, fraction: fraction));
    } else {
      paged?.showPage(page);
    }
  }

  /// Moves a view or a screen forward, or back when [direction] is negative;
  /// [whole] a screen of a stream where false is a few lines of it.
  void step(int direction, {bool whole = true}) {
    if (!_isStream) {
      paged?.turn(direction);
    } else if (whole) {
      stream?.scrollPage(direction);
    } else {
      stream?.scrollLine(direction);
    }
  }

  void _edge({required bool end}) {
    if (_isStream) {
      stream?.scrollToEdge(end: end);
    } else if (end) {
      paged?.showPage(widget.session.pageCount - 1);
    } else {
      paged?.showPage(0);
    }
  }

  void _placed(ComicReadingPlace place) {
    _page = place.first;
    _fraction = place.fraction;
    widget.onPlace(place);
  }

  Map<ShortcutActivator, VoidCallback> _bindings() {
    final rightToLeft = widget.layout.rightToLeft;
    return {
      if (!_isStream) ...{
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            step(rightToLeft ? -1 : 1),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            step(rightToLeft ? 1 : -1),
      },
      const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
          step(1, whole: false),
      const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
          step(-1, whole: false),
      const SingleActivator(LogicalKeyboardKey.pageDown): () => step(1),
      const SingleActivator(LogicalKeyboardKey.pageUp): () => step(-1),
      const SingleActivator(LogicalKeyboardKey.space): () => step(1),
      const SingleActivator(LogicalKeyboardKey.space, shift: true): () =>
          step(-1),
      const SingleActivator(LogicalKeyboardKey.home): () => _edge(end: false),
      const SingleActivator(LogicalKeyboardKey.end): () => _edge(end: true),
    };
  }

  @override
  Widget build(BuildContext context) {
    final layout = widget.layout;
    final annotating = widget.annotating;
    return CallbackShortcuts(
      bindings: _bindings(),
      child: Focus(
        focusNode: widget.focusNode,
        autofocus: true,
        // Esc drops the area drawn; with none, it is the pane's own.
        onKeyEvent: (node, event) =>
            event is KeyDownEvent &&
                event.logicalKey == LogicalKeyboardKey.escape &&
                annotating.areas.clear()
            ? KeyEventResult.handled
            : KeyEventResult.ignored,
        // A tap anywhere in the comic gives it the keyboard, as a click on
        // a note's text does.
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => widget.focusNode.requestFocus(),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(child: _view(layout)),
              ComicAreaMenu(
                areas: annotating.areas,
                onAnnotate: () =>
                    unawaited(annotating.annotateArea(widget.session)),
                onCopyLink: () => unawaited(annotating.copyAreaLink()),
                onRecognize: annotating.recognizes
                    ? () => unawaited(annotating.recognizeArea(widget.session))
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _view(ComicLayout layout) {
    final annotating = widget.annotating;
    final layer = annotating.layerFor(widget.session);
    if (_isStream) {
      return ComicStreamView(
        key: _stream,
        session: widget.session,
        width: layout.width,
        column: widget.column,
        onWidth: widget.onWidth,
        initial: (page: _page, fraction: _fraction),
        onPlace: (place) => _placed((
          first: place.page,
          last: place.page,
          fraction: place.fraction,
        )),
        onTap: widget.onTap,
        areas: annotating.areas,
        layer: layer,
      );
    }
    return ComicPagedView(
      key: _paged,
      session: widget.session,
      views: widget.views,
      initialPage: _page,
      // A stream scrolls up and down whatever the axis says.
      horizontal: layout.axis == ComicAxis.horizontal,
      rightToLeft: layout.rightToLeft,
      onView: (view) => _placed((
        first: view.first,
        last: view.second ?? view.first,
        fraction: 0,
      )),
      onCenterTap: widget.onTap,
      areas: annotating.areas,
      layer: layer,
    );
  }
}
