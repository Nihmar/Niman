/// A comic's view that zooms (#1420): a pinch, a double tap, and Control and
/// the wheel; panned by a drag while it is zoomed.
///
/// The zoomed thing is the room the view is given, the page fitted in it, so
/// the pan stops at the room's edges. A drag that goes on past an edge turns
/// the page instead (`onOverscroll`): the page view does not turn while the
/// page is zoomed, and a new drag from the edge is how it does.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/ui/attachment_picture.dart' show zoomDecodeScale;

/// The most a view zooms in.
const double comicMaxZoom = 8;

/// The zoom a double tap zooms to.
const double comicDoubleTapZoom = 2;

/// How far a drag has to go past a zoomed view's edge to turn the page.
const double comicTurnDistance = 56;

/// A zoom above this is a zoom: a hair above 1 is a pinch that came back.
const double _zoomedAbove = 1.01;

/// How long after a wheel turn the next one is waited for: a trackpad's one
/// swipe is a run of events, and is one turn.
const Duration _wheelRest = Duration(milliseconds: 220);

/// How much of the wheel makes a turn.
const double _wheelTurn = 40;

/// The transform that shows a room of [size] at [scale] with [translation],
/// moved back inside the room where it would show beyond its edges.
Matrix4 comicZoomMatrix(double scale, Offset translation, Size size) {
  final s = scale.clamp(1, comicMaxZoom).toDouble();
  final x = translation.dx.clamp(size.width * (1 - s), 0).toDouble();
  final y = translation.dy.clamp(size.height * (1 - s), 0).toDouble();
  return Matrix4(s, 0, 0, 0, 0, s, 0, 0, 0, 0, 1, 0, x, y, 0, 1);
}

/// [current] zoomed to [scale], the point of the room at [focal] staying
/// where it is on screen.
Matrix4 comicZoomedAt(Matrix4 current, Offset focal, double scale, Size size) {
  final s = current.getMaxScaleOnAxis();
  final t = Offset(current.storage[12], current.storage[13]);
  final target = scale.clamp(1, comicMaxZoom).toDouble();
  final point = (focal - t) / s;
  return comicZoomMatrix(target, focal - point * target, size);
}

/// How far the zoomable view around a context is zoomed, for what is drawn on
/// a page and has to keep its size on screen: 1 where no view zooms.
final class ComicZoomLevel extends InheritedNotifier<ValueNotifier<double>> {
  /// Gives [child] the zoom [level] holds.
  const new({
    required ValueNotifier<double> level,
    required super.child,
    super.key,
  }) : super(notifier: level);

  /// The zoom of the view [context] is in, and what rebuilds it as it moves.
  static double of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<ComicZoomLevel>()
          ?.notifier
          ?.value ??
      1;
}

/// Builds what is zoomed, given how many times deeper than the room it asks
/// to be decoded (`zoomDecodeScale`).
typedef ComicZoomBuilder = Widget Function(BuildContext context, int scale);

/// [builder]'s view, zoomable.
final class ComicZoom extends StatefulWidget {
  /// A zoomable view. Only the [active] one reports and reads the keyboard's
  /// Control; one that stops being it goes back to its whole.
  const new({
    required this.builder,
    required this.active,
    this.onZoomed,
    this.onTap,
    this.onTurn,
    this.onOverscroll,
    super.key,
  });

  /// Builds the view.
  final ComicZoomBuilder builder;

  /// Whether this is the view on screen.
  final bool active;

  /// Whether the view is zoomed now.
  final ValueChanged<bool>? onZoomed;

  /// A tap, where in the room it landed and how big the room is.
  final void Function(Offset position, Size size)? onTap;

  /// The wheel, without Control, asks to turn the page: +1 forward in the
  /// wheel's own direction, -1 back. Zoomed, it pans instead.
  final ValueChanged<int>? onTurn;

  /// A drag went on past the edge of the zoomed view by this much.
  final ValueChanged<Offset>? onOverscroll;

  @override
  State<ComicZoom> createState() => ComicZoomState();
}

/// The state of a zoomable view, so a test can ask how far it is zoomed.
final class ComicZoomState extends State<ComicZoom> {
  final TransformationController _transform = TransformationController();
  final ValueNotifier<double> _level = ValueNotifier(1);
  Size _size = Size.zero;
  bool _zoomed = false;
  int _decode = 1;
  Offset _doubleTapAt = Offset.zero;
  Offset _lastTranslation = Offset.zero;
  Offset _overscroll = Offset.zero;
  double _wheel = 0;
  Timer? _resting;

  /// How far the view is zoomed: 1 is whole.
  double get scale => _transform.value.getMaxScaleOnAxis();

  @override
  void initState() {
    super.initState();
    _transform.addListener(_onTransformed);
  }

  @override
  void didUpdateWidget(ComicZoom oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active && !widget.active) {
      _transform.value = Matrix4.identity();
      _decode = 1;
    }
  }

  @override
  void dispose() {
    _resting?.cancel();
    _transform
      ..removeListener(_onTransformed)
      ..dispose();
    _level.dispose();
    super.dispose();
  }

  Offset get _translation =>
      Offset(_transform.value.storage[12], _transform.value.storage[13]);

  void _onTransformed() {
    final scale = this.scale;
    _level.value = scale;
    final zoomed = scale > _zoomedAbove;
    final decode = zoomDecodeScale(scale);
    final changed = zoomed != _zoomed;
    if (changed || decode > _decode) {
      setState(() {
        _zoomed = zoomed;
        if (decode > _decode) _decode = decode;
      });
    }
    if (changed && widget.active) widget.onZoomed?.call(zoomed);
  }

  void _doubleTap() {
    _transform.value = _zoomed
        ? Matrix4.identity()
        : comicZoomedAt(
            _transform.value,
            _doubleTapAt,
            comicDoubleTapZoom,
            _size,
          );
  }

  void _interactionStart(ScaleStartDetails details) {
    _overscroll = Offset.zero;
    _lastTranslation = _translation;
  }

  void _interactionUpdate(ScaleUpdateDetails details) {
    final here = _translation;
    // What the pan was asked to move and the room let it: the rest is the
    // drag that went past the edge.
    if (details.pointerCount == 1 && _zoomed) {
      _overscroll += details.focalPointDelta - (here - _lastTranslation);
    }
    _lastTranslation = here;
  }

  void _interactionEnd(ScaleEndDetails details) {
    final over = _overscroll;
    _overscroll = Offset.zero;
    if (over.dx.abs() >= comicTurnDistance ||
        over.dy.abs() >= comicTurnDistance) {
      widget.onOverscroll?.call(over);
    }
  }

  void _signal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final resolver = GestureBinding.instance.pointerSignalResolver;
    if (HardwareKeyboard.instance.isControlPressed) {
      resolver.register(event, (_) => _zoomWheel(event));
    } else if (_zoomed) {
      resolver.register(event, (_) => _panWheel(event));
    } else if (widget.onTurn != null) {
      resolver.register(event, (_) => _turnWheel(event));
    }
  }

  void _zoomWheel(PointerScrollEvent event) {
    final box = context.findRenderObject();
    if (box is! RenderBox) return;
    final focal = box.globalToLocal(event.position);
    _transform.value = comicZoomedAt(
      _transform.value,
      focal,
      scale * math.exp(-event.scrollDelta.dy / 300),
      _size,
    );
  }

  void _panWheel(PointerScrollEvent event) {
    final scale = this.scale;
    _transform.value = comicZoomMatrix(
      scale,
      _translation - event.scrollDelta,
      _size,
    );
  }

  void _turnWheel(PointerScrollEvent event) {
    if (_resting != null) return;
    _wheel += event.scrollDelta.dy;
    if (_wheel.abs() < _wheelTurn) return;
    final direction = _wheel.sign.toInt();
    _wheel = 0;
    _resting = Timer(_wheelRest, () => _resting = null);
    widget.onTurn?.call(direction);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      _size = constraints.biggest;
      return GestureDetector(
        onTapUp: widget.onTap == null
            ? null
            : (details) => widget.onTap?.call(details.localPosition, _size),
        onDoubleTapDown: (details) => _doubleTapAt = details.localPosition,
        onDoubleTap: _doubleTap,
        child: InteractiveViewer(
          key: const Key('comic-zoom'),
          transformationController: _transform,
          minScale: 1,
          maxScale: comicMaxZoom,
          // A drag of the unzoomed view is the page view's, to turn.
          panEnabled: _zoomed,
          onInteractionStart: _interactionStart,
          onInteractionUpdate: _interactionUpdate,
          onInteractionEnd: _interactionEnd,
          // Inside the viewer, so that the wheel is this view's before it is
          // the viewer's own, which would zoom with it.
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerSignal: _signal,
            child: ComicZoomLevel(
              level: _level,
              child: widget.builder(context, _decode),
            ),
          ),
        ),
      );
    },
  );
}
