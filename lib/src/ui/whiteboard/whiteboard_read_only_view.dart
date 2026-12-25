/// A whiteboard drawn and never written (#1608): a version of the history, on
/// the same ground, with the same cards and arrows as the surface.
library;

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_sources.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_drawing.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_labels.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_preview.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_viewport.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// Draws [document], whole at first, to pan and to zoom. Only the cards on
/// screen are built, and nothing on them can be touched.
final class WhiteboardReadOnlyView extends StatefulWidget {
  /// Draws [document], a version of the whiteboard at library-relative [path],
  /// whose cards find their files through [services].
  const new({
    required this.document,
    this.path = '',
    this.services = const NoteServices(),
    this.still = false,
    super.key,
  });

  /// The whiteboard drawn.
  final WhiteboardDocument document;

  /// The library-relative path of its file.
  final String path;

  /// What the library lends its cards.
  final NoteServices services;

  /// Whether it is always seen whole, whatever room it is given: it is then
  /// neither panned nor zoomed.
  final bool still;

  @override
  State<WhiteboardReadOnlyView> createState() => _WhiteboardReadOnlyViewState();
}

final class _WhiteboardReadOnlyViewState extends State<WhiteboardReadOnlyView> {
  final WhiteboardViewport _viewport = WhiteboardViewport();
  final WhiteboardPreview _still = WhiteboardPreview();
  final WhiteboardLabels _labels = WhiteboardLabels();
  late final WhiteboardCardSources _sources = WhiteboardCardSources(
    whiteboard: widget.path,
    services: widget.services,
  );
  late WhiteboardScene _scene = WhiteboardScene(widget.document);
  bool _fitted = false;

  Offset _heldPoint = Offset.zero;
  double _heldZoom = 1;

  @override
  void didUpdateWidget(WhiteboardReadOnlyView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(widget.document, oldWidget.document)) return;
    _fitted = false;
    _scene = WhiteboardScene(widget.document);
  }

  @override
  void dispose() {
    _viewport.dispose();
    _still.dispose();
    _labels.dispose();
    _sources.dispose();
    super.dispose();
  }

  void _onScaleStart(ScaleStartDetails details) {
    _heldPoint = _viewport.toWorld(details.localFocalPoint);
    _heldZoom = _viewport.zoom;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) => _viewport.hold(
    _heldPoint,
    details.localFocalPoint,
    _heldZoom * details.scale,
  );

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final keys = HardwareKeyboard.instance;
    if (keys.isControlPressed || keys.isMetaPressed) {
      _viewport.zoomTo(
        _viewport.zoom * math.exp(-event.scrollDelta.dy * 0.0015),
        at: event.localPosition,
      );
    } else {
      _viewport.panBy(-event.scrollDelta);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.document.nodes.isEmpty) {
      return Center(
        key: const Key('whiteboard-version-empty'),
        child: Text(AppStrings.whiteboardEmpty),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        if (size.isEmpty) return const SizedBox.shrink();
        final resized = widget.still && _viewport.size != size;
        _viewport.layOut(size);
        if (!_fitted || resized) {
          _fitted = true;
          // Its layers may listen already: they hear of it after this build.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _viewport.fit(
              _scene.bounds,
              margin: EdgeInsets.all(widget.still ? 12 : 48),
            );
          });
        }
        return Listener(
          onPointerSignal: _onPointerSignal,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onScaleStart: _onScaleStart,
            onScaleUpdate: _onScaleUpdate,
            child: ClipRect(
              child: IgnorePointer(
                child: WhiteboardDrawing(
                  scene: _scene,
                  viewport: _viewport,
                  preview: _still,
                  labels: _labels,
                  look: (_) => _viewport.pictureZoom,
                  builder: (node, detail) => ExcludeFocus(
                    child: WhiteboardCardView(
                      node: node,
                      detail: detail,
                      onOpen: _nothing,
                      root: widget.services.libraryRoot,
                      services: widget.services,
                      sources: _sources,
                      zoom: _viewport.pictureZoom,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static void _nothing() {}
}
