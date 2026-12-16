/// A comic read as one long column (#1420): its pages one under the other at
/// the width the comic is read at (`ComicWidth`), scrolled as a note is.
///
/// Each page is as high as its shape makes it, from the sizes the session has
/// measured; a page not measured yet is laid out like the last one that was,
/// and when a size arrives that changes the extents above the view, the page
/// at the top stays at the top (the idea of `epub_line_keeper.dart`). The
/// place is that page, and how far down it the top of the view is. Control and
/// the wheel change the column's width, up to the screen's, and past it widen
/// the column as a pinch does: the screen then scrolls across.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/comic/comic_source.dart';
import 'package:niman/src/comic/comic_width.dart';
import 'package:niman/src/comic/picture_size.dart';
import 'package:niman/src/editor/note_column.dart';
import 'package:niman/src/ui/comic_areas.dart';
import 'package:niman/src/ui/comic_picture.dart';
import 'package:niman/src/ui/comic_stream_geometry.dart';
import 'package:niman/src/ui/comic_stream_list.dart';
import 'package:niman/src/ui/comic_stream_width.dart';

/// How far an arrow key scrolls.
const double comicStreamLine = 80;

/// The pages of [session] in a column.
final class ComicStreamView extends StatefulWidget {
  /// Shows the pages of [session] one under the other, opening at [initial].
  const new({
    required this.session,
    required this.width,
    required this.column,
    required this.onWidth,
    required this.initial,
    required this.onPlace,
    required this.onTap,
    required this.areas,
    required this.layer,
    super.key,
  });

  /// The comic.
  final ComicSource session;

  /// How wide the pages are.
  final ComicWidth width;

  /// The comics' own column, which an automatic [width] is.
  final NoteColumn column;

  /// Control and the wheel set another width.
  final ValueChanged<ComicWidth> onWidth;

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

  /// What is at the top of the view: [_place], but at the very end, where the
  /// place is the last page though the top may be on one before.
  late ComicStreamPlace _top = widget.initial;
  double _zoom = 1;
  double _zoomAtStart = 1;
  int _pointers = 0;
  double _viewport = 0;

  /// How wide the column is drawn after the last turn of the wheel: the width
  /// kept is in whole pixels, and a slow wheel would never leave one.
  double? _wheeled;
  late final ComicDecodeWidth _decode = ComicDecodeWidth(() {
    if (mounted) setState(() {});
  });

  /// The width the wheel asked for, until it comes back as the widget's: a
  /// second turn before the next frame goes on from it.
  ComicWidth? _asked;

  /// How far the column is widened: 1 is the column's own width.
  double get zoom => _zoom;

  /// The page at the top of the view and how far down it the top is.
  ComicStreamPlace get place => _place;

  @override
  void didUpdateWidget(ComicStreamView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Any other width is the reader's pick, shown as it is and not zoomed.
    if (oldWidget.width != widget.width && widget.width != _asked) _zoom = 1;
    _asked = null;
  }

  @override
  void dispose() {
    _decode.dispose();
    _scroll?.dispose();
    _across.dispose();
    super.dispose();
  }

  /// Shows [place] at the top of the view.
  void showPlace(ComicStreamPlace place) {
    _place = _top = place;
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
    final here = _top = geometry.placeAt(position.pixels);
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
  /// measured, a window resized, the column made wider or narrower. Near the
  /// end of a column that got shorter, as near as it goes.
  void _keep(ComicStreamGeometry geometry, double height) {
    final scroll = _scroll;
    if (scroll == null) {
      _scroll = ScrollController(initialScrollOffset: geometry.offsetOf(_top))
        ..addListener(_onScroll);
    } else if (geometry != _geometry && scroll.hasClients) {
      final end = math.max<double>(0, geometry.total - height);
      scroll.position.correctBy(
        math.min(geometry.offsetOf(_top), end) - scroll.position.pixels,
      );
    }
    _geometry = geometry;
  }

  void _setZoom(double zoom) {
    final next = zoom.clamp(1, comicStreamMaxZoom).toDouble();
    if (next == _zoom || _viewport <= 0) return;
    _drawn(_columnWidth(_viewport) * next, zoom: next);
  }

  /// The wheel turned with Control held: [factor] times as wide.
  void _wheel(double factor) {
    if (_viewport <= 0) return;
    final column = _columnWidth(_viewport);
    final exact = _wheeled;
    final drawn = column * _zoom;
    final next = comicWheeled(
      column: column,
      drawn: exact != null && (exact - drawn).abs() < 1 ? exact : drawn,
      viewport: _viewport,
      factor: factor,
    );
    _wheeled = next.drawn;
    _drawn(next.drawn, zoom: next.zoom);
    final width = next.width;
    if (width != null) widget.onWidth(_asked = width);
  }

  /// Draws the column [width] wide, zoomed to [zoom].
  void _drawn(double width, {required double zoom}) {
    final widthBefore = math.max(_viewport, _columnWidth(_viewport) * _zoom);
    final widthAfter = math.max(_viewport, width);
    final centre = _across.hasClients
        ? _across.offset + _viewport / 2
        : widthBefore / 2;
    setState(() => _zoom = zoom);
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

  double _columnWidth(double viewport) => (_asked ?? widget.width).within(
    viewport,
    automatic: widget.column.enabled ? widget.column.width : null,
  );

  void _signal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    if (!HardwareKeyboard.instance.isControlPressed) return;
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (_) => _wheel(math.exp(-event.scrollDelta.dy / 300)),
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
    _keep(geometry, box.maxHeight);
    final decoded = _decode.of(width, MediaQuery.devicePixelRatioOf(context));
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
            child: ComicStreamList(
              controller: _scroll,
              physics: _pointers >= 2
                  ? const NeverScrollableScrollPhysics()
                  : null,
              stream: geometry,
              scrollCacheExtent: ScrollCacheExtent.pixels(box.maxHeight * 1.5),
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
                      box: Size(decoded, double.infinity),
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
