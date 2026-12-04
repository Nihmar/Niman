/// The surface over a comic's page (#1420): the rectangle that catches the
/// gestures drawing an area, and draws the area, its marks and its flash.
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/comic/comic_area.dart';
import 'package:niman/src/ui/comic_area_pan.dart';
import 'package:niman/src/ui/comic_area_selection.dart';
import 'package:niman/src/ui/comic_areas.dart';
import 'package:niman/src/ui/comic_outline_painter.dart';
import 'package:niman/src/ui/comic_page_marks.dart';
import 'package:niman/src/ui/comic_zoom.dart';

/// The page's rectangle, which catches the gestures that draw an area.
final class ComicPageSurface extends StatefulWidget {
  /// The surface of page [page], [size] big, drawing into [areas] when
  /// [draws]; a tap on its marks goes to [onMarks].
  const new({
    required this.page,
    required this.size,
    required this.areas,
    required this.onMarks,
    required this.draws,
    super.key,
  });

  /// The page, counted from 0.
  final int page;

  /// The rectangle the page fills.
  final Size size;

  /// The area being drawn, and the marks.
  final ComicAreas areas;

  /// What a tap on a mark asks.
  final ComicOpenMarks onMarks;

  /// Whether a drag or a long press draws an area.
  final bool draws;

  @override
  State<ComicPageSurface> createState() => ComicPageSurfaceState();
}

/// The state of the page's surface.
final class ComicPageSurfaceState extends State<ComicPageSurface> {
  double _zoom = 1;
  Offset _grabbed = Offset.zero;

  ComicAreas get _areas => widget.areas;

  /// A point of the screen as a fraction of the page.
  Offset _unit(Offset global) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return Offset.zero;
    final local = box.globalToLocal(global);
    return Offset(local.dx / box.size.width, local.dy / box.size.height);
  }

  /// A mouse draws an area by a drag: not on a page that is zoomed, where a
  /// drag moves it, unless Shift is held.
  bool _mouseDraws() =>
      widget.draws &&
      (_zoom <= 1.01 || HardwareKeyboard.instance.isShiftPressed);

  void _begin(Offset global) {
    if (widget.draws) _areas.begin(widget.page, _unit(global));
  }

  void _extend(Offset global) => _areas.extend(_unit(global));

  void _hold(ComicCorner corner, Offset global) {
    final area = _areas.area;
    if (area == null) return;
    // The corner follows the finger from where it took hold, not from the
    // finger's centre.
    _grabbed = corner.of(area) - _unit(global);
    _areas.hold(corner);
  }

  void _drag(Offset global) => _areas.extend(_unit(global) + _grabbed);

  Map<Type, GestureRecognizerFactory> get _gestures => {
    ComicAreaPan: GestureRecognizerFactoryWithHandlers<ComicAreaPan>(
      () => ComicAreaPan(_mouseDraws),
      (pan) => pan
        ..dragStartBehavior = DragStartBehavior.down
        ..onStart = ((details) => _begin(details.globalPosition))
        ..onUpdate = ((details) => _extend(details.globalPosition))
        ..onEnd = ((_) => _areas.release())
        ..onCancel = _areas.release,
    ),
    LongPressGestureRecognizer:
        GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
          () => LongPressGestureRecognizer(
            supportedDevices: const {
              PointerDeviceKind.touch,
              PointerDeviceKind.stylus,
              PointerDeviceKind.invertedStylus,
            },
          ),
          (press) => press
            ..onLongPressStart = ((details) => _begin(details.globalPosition))
            ..onLongPressMoveUpdate = ((details) =>
                _extend(details.globalPosition))
            ..onLongPressEnd = ((_) => _areas.release())
            ..onLongPressCancel = _areas.release,
        ),
  };

  @override
  Widget build(BuildContext context) {
    _zoom = ComicZoomLevel.of(context);
    return ListenableBuilder(
      listenable: _areas,
      builder: (context, _) {
        final page = widget.page;
        final size = widget.size;
        final area = _areas.page == page ? _areas.area : null;
        final flash = _areas.flashPage == page ? _areas.flashArea : null;
        return SizedBox.fromSize(
          key: Key('comic-page-surface-$page'),
          size: size,
          child: RawGestureDetector(
            behavior: HitTestBehavior.translucent,
            gestures: _gestures,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: ComicPageMarks(
                    marks: _areas.marksOf(page),
                    size: size,
                    zoom: _zoom,
                    onOpen: widget.onMarks,
                  ),
                ),
                if (flash != null)
                  Positioned.fromRect(
                    rect: Rect.fromLTRB(
                      flash.left * size.width,
                      flash.top * size.height,
                      flash.right * size.width,
                      flash.bottom * size.height,
                    ),
                    child: IgnorePointer(
                      child: CustomPaint(
                        key: const Key('comic-area-flash'),
                        painter: ComicOutlinePainter(
                          color: Theme.of(context).colorScheme.primary,
                          zoom: _zoom,
                          stroke: 3,
                          dashed: false,
                        ),
                      ),
                    ),
                  ),
                if (area != null)
                  Positioned.fill(
                    child: ComicAreaSelection(
                      area: area,
                      size: size,
                      zoom: _zoom,
                      link: _areas.link,
                      drawing: _areas.drawing,
                      onHold: _hold,
                      onDrag: _drag,
                      onRelease: _areas.release,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
