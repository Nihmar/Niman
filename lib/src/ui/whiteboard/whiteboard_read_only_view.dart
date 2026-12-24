/// A whiteboard drawn and never written (#1608): a version of the history, on
/// the same ground, with the same cards and arrows as the surface.
library;

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_fit.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_painters.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_index.dart';

/// Draws [document], whole at first, to pan and to zoom. Only the cards on
/// screen are built, and nothing on them can be touched.
final class WhiteboardReadOnlyView extends StatefulWidget {
  /// Draws [document]; [root] is the absolute path of the library, whose
  /// pictures its cards show, or null outside one.
  const new({required this.document, this.root, super.key});

  /// The whiteboard drawn.
  final WhiteboardDocument document;

  /// The library's absolute root.
  final String? root;

  @override
  State<WhiteboardReadOnlyView> createState() => _WhiteboardReadOnlyViewState();
}

final class _WhiteboardReadOnlyViewState extends State<WhiteboardReadOnlyView> {
  static const double _least = 0.05;
  static const double _most = 4;

  late WhiteboardIndex _index;
  late Map<String, WhiteboardNode> _nodes;
  late Map<WhiteboardNode, int> _order;
  bool _fitted = false;
  Offset _view = Offset.zero;
  double _zoom = 1;

  Offset _heldPoint = Offset.zero;
  double _heldZoom = 1;

  @override
  void initState() {
    super.initState();
    _read();
  }

  @override
  void didUpdateWidget(WhiteboardReadOnlyView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(widget.document, oldWidget.document)) return;
    _fitted = false;
    _read();
  }

  void _read() {
    final nodes = widget.document.nodes;
    _index = WhiteboardIndex(nodes);
    _nodes = {for (final node in nodes) node.id: node};
    _order = Map.identity();
    for (final (at, node) in nodes.indexed) {
      _order[node] = at;
    }
  }

  void _zoomTo(double zoom, Offset at) {
    final next = zoom.clamp(_least, _most);
    setState(() {
      _view += at / _zoom - at / next;
      _zoom = next;
    });
  }

  void _onScaleStart(ScaleStartDetails details) {
    _heldPoint = _view + details.localFocalPoint / _zoom;
    _heldZoom = _zoom;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    final next = (_heldZoom * details.scale).clamp(_least, _most);
    setState(() {
      _zoom = next;
      _view = _heldPoint - details.localFocalPoint / next;
    });
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isControlPressed || keyboard.isMetaPressed) {
      _zoomTo(
        _zoom * math.exp(-event.scrollDelta.dy * 0.0015),
        event.localPosition,
      );
    } else {
      setState(() => _view += event.scrollDelta / _zoom);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (widget.document.nodes.isEmpty) {
      return Center(
        key: const Key('whiteboard-version-empty'),
        child: Text(AppStrings.whiteboardEmpty),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        if (!_fitted && !size.isEmpty) {
          _fitted = true;
          final fit = whiteboardFit(widget.document.nodes, size, least: _least);
          _view = fit.view;
          _zoom = fit.zoom;
        }
        final shown = _index.visible(
          (_view & (size / _zoom)).inflate(64 / _zoom),
        );
        final groups = [
          for (final node in shown)
            if (node.isGroup) node,
        ]..sort((a, b) => (b.width * b.height).compareTo(a.width * a.height));
        final cards = [
          for (final node in shown)
            if (!node.isGroup) node,
        ]..sort((a, b) => _order[a]!.compareTo(_order[b]!));
        return Listener(
          onPointerSignal: _onPointerSignal,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onScaleStart: _onScaleStart,
            onScaleUpdate: _onScaleUpdate,
            child: ClipRect(
              child: IgnorePointer(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CustomPaint(
                      painter: WhiteboardBackgroundPainter(
                        view: _view,
                        zoom: _zoom,
                        grid: scheme.outlineVariant.withValues(alpha: 0.45),
                        surface: scheme.surface,
                      ),
                    ),
                    for (final group in groups) _placed(group),
                    CustomPaint(
                      painter: WhiteboardArrowsPainter(
                        edges: widget.document.edges,
                        nodes: _nodes,
                        view: _view,
                        zoom: _zoom,
                        defaultColor: scheme.onSurfaceVariant,
                        labelColor: scheme.onSurface,
                      ),
                    ),
                    for (final card in cards) _placed(card),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// [node] laid out at its own size and scaled to where it stands.
  Widget _placed(WhiteboardNode node) {
    final width = math.max<double>(1, node.width);
    final height = math.max<double>(1, node.height);
    return Positioned(
      key: ValueKey('version-${_order[node]}'),
      left: (node.x - _view.dx) * _zoom,
      top: (node.y - _view.dy) * _zoom,
      width: width * _zoom,
      height: height * _zoom,
      child: FittedBox(
        fit: BoxFit.fill,
        child: SizedBox(
          width: width,
          height: height,
          child: WhiteboardCardView(
            node: node,
            detail: _zoom < 0.35
                ? WhiteboardCardDetail.patch
                : _zoom < 0.75
                ? WhiteboardCardDetail.title
                : WhiteboardCardDetail.full,
            onOpen: _nothing,
            root: widget.root,
          ),
        ),
      ),
    );
  }

  static void _nothing() {}
}
