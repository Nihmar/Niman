/// What lies over a comic's page (#1420): where it was annotated, the area a
/// link pointed at, and the area the reader draws.
///
/// The layer takes the rectangle the page really fills inside the box it is
/// given, from the page's size, and works in fractions of it, so what is
/// drawn stays on the page as the page is zoomed. A touch draws an area from a
/// long press, a mouse by a drag — Shift and a drag when the page is zoomed,
/// since a plain drag then moves it.
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/comic/comic_area.dart';
import 'package:niman/src/comic/comic_session.dart';
import 'package:niman/src/ui/comic_area_selection.dart';
import 'package:niman/src/ui/comic_areas.dart';
import 'package:niman/src/ui/comic_outline_painter.dart';
import 'package:niman/src/ui/comic_page_marks.dart';
import 'package:niman/src/ui/comic_zoom.dart';

/// The layer over page [page] (from 0) of [session], whose picture sits in its
/// box as [alignment] says.
final class ComicPageLayer extends StatelessWidget {
  /// Draws what [areas] holds for [page]; [onMarks] opens what a mark stands
  /// for; [draws] says whether the reader may draw an area here at all.
  const new({
    required this.session,
    required this.page,
    required this.alignment,
    required this.areas,
    required this.onMarks,
    required this.draws,
    super.key,
  });

  /// The comic, whose pages' sizes place the layer.
  final ComicSession session;

  /// The page, counted from 0.
  final int page;

  /// Where the page sits in its box.
  final Alignment alignment;

  /// The areas and marks of the comic.
  final ComicAreas areas;

  /// What a tap on a mark does.
  final ComicOpenMarks onMarks;

  /// Whether an area can be drawn: where the comic is in a library that
  /// annotates.
  final bool draws;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: session.sizes,
    builder: (context, sizes, _) {
      final size = page < sizes.length ? sizes[page] : null;
      // Until the page's size is known there is no page to lay over.
      if (size == null) return const SizedBox.shrink();
      return LayoutBuilder(
        builder: (context, box) {
          final fitted = applyBoxFit(
            BoxFit.contain,
            Size(size.width.toDouble(), size.height.toDouble()),
            box.biggest,
          );
          final rect = alignment.inscribe(
            fitted.destination,
            Offset.zero & box.biggest,
          );
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fromRect(
                rect: rect,
                child: _PageSurface(
                  key: ValueKey(page),
                  page: page,
                  size: rect.size,
                  areas: areas,
                  onMarks: onMarks,
                  draws: draws,
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

/// The page's rectangle, which catches the gestures that draw an area.
final class _PageSurface extends StatefulWidget {
  const new({
    required this.page,
    required this.size,
    required this.areas,
    required this.onMarks,
    required this.draws,
    super.key,
  });

  final int page;
  final Size size;
  final ComicAreas areas;
  final ComicOpenMarks onMarks;
  final bool draws;

  @override
  State<_PageSurface> createState() => _PageSurfaceState();
}

final class _PageSurfaceState extends State<_PageSurface> {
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
    _AreaPan: GestureRecognizerFactoryWithHandlers<_AreaPan>(
      () => _AreaPan(_mouseDraws),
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

/// A drag of the mouse that draws an area, when the layer lets it.
final class _AreaPan extends PanGestureRecognizer {
  new(this._allowed) : super(supportedDevices: const {PointerDeviceKind.mouse});

  final bool Function() _allowed;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      _allowed() && super.isPointerAllowed(event);
}
