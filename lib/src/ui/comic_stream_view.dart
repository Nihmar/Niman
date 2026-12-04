/// A comic read as one long column (#1420): its pages one under the other at
/// the note column's width, scrolled as a note is.
///
/// Each page is as high as its shape makes it, from the sizes the session has
/// measured; a page not measured yet is laid out like the last one that was,
/// and when a size arrives that changes the extents above the view, the page
/// at the top stays at the top (the idea of `epub_line_keeper.dart`). The
/// place is that page, and how far down it the top of the view is. A pinch,
/// or Control and the wheel, widens the whole column past the screen, which
/// then scrolls across.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/comic/comic_session.dart';
import 'package:niman/src/comic/picture_size.dart';
import 'package:niman/src/editor/note_column.dart';
import 'package:niman/src/ui/comic_areas.dart';
import 'package:niman/src/ui/comic_picture.dart';
import 'package:niman/src/ui/comic_stream_geometry.dart';

/// The most the column widens to, as a multiple of its own width.
const double comicStreamMaxZoom = 4;

/// How far an arrow key scrolls.
const double comicStreamLine = 80;

/// The pages of [session] in a column.
final class ComicStreamView extends StatefulWidget {
  /// Shows the pages of [session] one under the other, opening at [initial].
  const new({
    required this.session,
    required this.column,
    required this.initial,
    required this.onPlace,
    required this.onTap,
    required this.areas,
    required this.layer,
    super.key,
  });

  /// The comic.
  final ComicSession session;

  /// The note column the pages are set in.
  final NoteColumn column;

  /// Where the view opens.
  final ComicStreamPlace initial;

  /// The reader moved: the page at the top of the view and how far down it
  /// the top is.
  final ValueChanged<ComicStreamPlace> onPlace;

  /// The view was tapped.
  final VoidCallback onTap;

  /// The area drawn on a page (#1420), which a tap elsewhere puts away.
  final ComicAreas areas;

  /// What is drawn over each page: its marks and the area.
  final ComicLayerBuilder layer;

  @override
  State<ComicStreamView> createState() => ComicStreamViewState();
}

/// The state of the stream: what the pane asks of it, and a test.
final class ComicStreamViewState extends State<ComicStreamView> {
  final ScrollController _across = ScrollController();
  ScrollController? _scroll;
  ComicStreamGeometry? _geometry;
  late ComicStreamPlace _place = widget.initial;
  double _zoom = 1;
  double _zoomAtStart = 1;
  int _pointers = 0;
  double _viewport = 0;

  /// How far the column is widened: 1 is the column's own width.
  double get zoom => _zoom;

  /// The page at the top of the view and how far down it the top is.
  ComicStreamPlace get place => _place;

  @override
  void dispose() {
    _scroll?.dispose();
    _across.dispose();
    super.dispose();
  }

  /// Shows [place] at the top of the view.
  void showPlace(ComicStreamPlace place) {
    _place = place;
    final scroll = _scroll;
    final geometry = _geometry;
    if (scroll == null || geometry == null || !scroll.hasClients) return;
    final position = scroll.position;
    position.jumpTo(
      geometry
          .offsetOf(place)
          .clamp(position.minScrollExtent, position.maxScrollExtent),
    );
  }

  /// Scrolls a screen forward, or back when [direction] is negative.
  void scrollPage(int direction) {
    final position = _scroll?.position;
    if (position == null) return;
    _animateBy(direction * position.viewportDimension * 0.9);
  }

  /// Scrolls a few lines forward, or back when [direction] is negative.
  void scrollLine(int direction) => _animateBy(direction * comicStreamLine);

  /// Scrolls to the first page, or, when [end], the last.
  void scrollToEdge({required bool end}) {
    final position = _scroll?.position;
    if (position == null) return;
    position.jumpTo(end ? position.maxScrollExtent : position.minScrollExtent);
  }

  void _animateBy(double delta) {
    final position = _scroll?.position;
    if (position == null) return;
    unawaited(
      position.animateTo(
        (position.pixels + delta).clamp(
          position.minScrollExtent,
          position.maxScrollExtent,
        ),
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
      ),
    );
  }

  void _onScroll() {
    final geometry = _geometry;
    final scroll = _scroll;
    if (geometry == null || scroll == null || !scroll.hasClients) return;
    final position = scroll.position;
    final here = geometry.placeAt(position.pixels);
    final last = geometry.pageCount - 1;
    // At the very end the last page is the one being read, even when it is
    // shorter than the screen and the top of the view is on the page before.
    _place =
        position.maxScrollExtent > 0 && position.extentAfter < 1 && last >= 0
        ? (page: last, fraction: here.page == last ? here.fraction : 0)
        : here;
    widget.onPlace(_place);
  }

  /// Keeps the page at the top where it is as the extents move: pages
  /// measured, a window resized, the column widened.
  void _keep(ComicStreamGeometry geometry) {
    final scroll = _scroll;
    if (scroll == null) {
      _scroll = ScrollController(initialScrollOffset: geometry.offsetOf(_place))
        ..addListener(_onScroll);
    } else if (geometry != _geometry && scroll.hasClients) {
      scroll.position.correctBy(
        geometry.offsetOf(_place) - scroll.position.pixels,
      );
    }
    _geometry = geometry;
  }

  void _setZoom(double zoom) {
    final next = zoom.clamp(1, comicStreamMaxZoom).toDouble();
    final before = _zoom;
    if (next == before || _viewport <= 0) return;
    final column = _columnWidth(_viewport);
    final widthBefore = math.max(_viewport, column * before);
    final widthAfter = math.max(_viewport, column * next);
    final centre = _across.hasClients
        ? _across.offset + _viewport / 2
        : widthBefore / 2;
    setState(() => _zoom = next);
    // The part of the column at the middle of the screen stays there.
    final target = centre * widthAfter / widthBefore - _viewport / 2;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_across.hasClients) return;
      final position = _across.position;
      position.jumpTo(
        target.clamp(position.minScrollExtent, position.maxScrollExtent),
      );
    });
  }

  double _columnWidth(double viewport) => widget.column.enabled
      ? math.min(viewport, widget.column.width)
      : viewport;

  void _signal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    if (!HardwareKeyboard.instance.isControlPressed) return;
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (_) => _setZoom(_zoom * math.exp(-event.scrollDelta.dy / 300)),
    );
  }

  void _pointer({required bool down}) {
    final before = _pointers;
    _pointers = math.max(0, _pointers + (down ? 1 : -1));
    // Two fingers are a pinch: the list does not scroll under them.
    if ((before >= 2) != (_pointers >= 2)) setState(() {});
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: widget.session.sizes,
    builder: (context, sizes, _) =>
        LayoutBuilder(builder: (context, box) => _column(context, box, sizes)),
  );

  Widget _column(
    BuildContext context,
    BoxConstraints box,
    List<PictureSize?> sizes,
  ) {
    _viewport = box.maxWidth;
    final width = _columnWidth(box.maxWidth) * _zoom;
    final geometry = ComicStreamGeometry.of(
      widget.session.pageCount,
      sizes,
      width,
    );
    _keep(geometry);
    final wide = width > box.maxWidth;
    return Listener(
      onPointerDown: (_) => _pointer(down: true),
      onPointerUp: (_) => _pointer(down: false),
      onPointerCancel: (_) => _pointer(down: false),
      child: GestureDetector(
        onTap: () {
          // A tap away from the area drawn only drops it.
          if (!widget.areas.clear()) widget.onTap();
        },
        onScaleStart: (_) => _zoomAtStart = _zoom,
        onScaleUpdate: (details) {
          if (details.pointerCount >= 2) {
            _setZoom(_zoomAtStart * details.scale);
          }
        },
        child: SingleChildScrollView(
          controller: _across,
          scrollDirection: Axis.horizontal,
          physics: wide && _pointers < 2
              ? const ClampingScrollPhysics()
              : const NeverScrollableScrollPhysics(),
          child: SizedBox(
            width: math.max(box.maxWidth, width),
            height: box.maxHeight,
            child: ListView.builder(
              controller: _scroll,
              physics: _pointers >= 2
                  ? const NeverScrollableScrollPhysics()
                  : null,
              itemCount: geometry.pageCount,
              itemExtentBuilder: (page, _) => geometry.extentOf(page),
              scrollCacheExtent: ScrollCacheExtent.pixels(box.maxHeight * 1.5),
              addAutomaticKeepAlives: false,
              itemBuilder: (context, page) => Listener(
                behavior: HitTestBehavior.opaque,
                onPointerSignal: _signal,
                child: Center(
                  child: SizedBox(
                    width: width,
                    height: geometry.extentOf(page),
                    child: ComicPicture(
                      session: widget.session,
                      page: page,
                      // Bounded by the width alone: the strip's own height
                      // is what is being found out.
                      box: Size(width, double.infinity),
                      layer: widget.layer,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
