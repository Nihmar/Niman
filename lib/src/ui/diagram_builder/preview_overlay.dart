import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/draft_targets.dart';
import 'package:niman/src/ui/diagram_builder/beside_layout.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/connect_line_painter.dart';
import 'package:niman/src/ui/diagram_builder/drawing_text_field.dart';
import 'package:niman/src/ui/diagram_builder/handle_centers.dart';
import 'package:niman/src/ui/diagram_builder/plus_handle.dart';
import 'package:niman/src/ui/diagram_builder/preview_handles.dart';
import 'package:niman/src/ui/diagram_builder/selection_actions.dart';
import 'package:niman/src/ui/diagram_builder/selection_bar.dart';
import 'package:niman/src/ui/strings.dart';

/// What the preview lays over the drawing for the selected part (#1583):
/// its **+** handles and the arrow dragged from one, its bar, and the field
/// over its text. At the size of the screen, whatever the drawing's zoom.
final class PreviewOverlay extends StatefulWidget {
  /// The overlay for [target], seen through [view].
  const new({
    required this.controller,
    required this.targets,
    required this.target,
    required this.view,
    required this.viewport,
    required this.onTextClosed,
    this.handles,
    this.tappedAt,
    this.bar = true,
    super.key,
  });

  /// What is being built.
  final DiagramBuilderController controller;

  /// Every part of the drawing.
  final List<DraftTarget> targets;

  /// The selected one.
  final DraftTarget target;

  /// From the drawing's coordinates to the preview's.
  final Matrix4 view;

  /// The preview's size.
  final Size viewport;

  /// Called when the person closed the field over the text.
  final VoidCallback onTextClosed;

  /// The handles its kind has, or null.
  final PreviewHandles? handles;

  /// Where on the drawing a line was tapped to select it, or null: its bar
  /// goes there.
  final Offset? tappedAt;

  /// Whether the bar is here; a phone has it at the bottom of the page.
  final bool bar;

  @override
  State<PreviewOverlay> createState() => _PreviewOverlayState();
}

final class _PreviewOverlayState extends State<PreviewOverlay> {
  /// Where the arrow being drawn has got to, or null.
  Offset? _pointer;

  /// How near a handle's centre letting go is a change of mind.
  static const double _handleRadius = 24;

  DiagramBuilderController get _controller => widget.controller;

  Rect get _rect => MatrixUtils.transformRect(widget.view, widget.target.rect);

  /// Where its text is.
  Rect get _face => MatrixUtils.transformRect(widget.view, widget.target.face);

  /// The one the arrow would reach if let go now, or null.
  String? get _reached {
    final pointer = _pointer;
    final from = _controller.selected;
    final handles = widget.handles;
    if (pointer == null || from == null || handles == null) return null;
    return draftBoxAt(
      widget.targets,
      MatrixUtils.transformPoint(Matrix4.inverted(widget.view), pointer),
      offers: (id) => handles.canConnect(from, id),
    );
  }

  void _drag(Offset global) {
    final box = context.findRenderObject()! as RenderBox;
    setState(() => _pointer = box.globalToLocal(global));
  }

  void _cancel() {
    if (_pointer != null) setState(() => _pointer = null);
  }

  /// Joins the selected one to the one under the pointer, or adds one where
  /// there is none. Back on itself, or out of the preview, is a change of
  /// mind.
  void _drop(String from, PreviewHandles handles, Offset handle) {
    final pointer = _pointer;
    if (pointer == null) return;
    final to = _reached;
    setState(() => _pointer = null);
    if (to == from ||
        (pointer - handle).distance < _handleRadius ||
        !(Offset.zero & widget.viewport).contains(pointer)) {
      return;
    }
    if (to == null) {
      handles.onAfter(from);
    } else {
      handles.onConnect(from, to);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_controller.isEditingText) return _text();
    final id = _controller.selected;
    final handles = _handlesOf(id);
    return Stack(
      children: [
        if (handles != null) ..._handles(id!, handles),
        if (widget.bar && _pointer == null) ?_bar(),
      ],
    );
  }

  /// The handles the one with [id] carries, or null.
  PreviewHandles? _handlesOf(String? id) {
    final handles = widget.handles;
    return id != null && (handles?.carries(id) ?? false) ? handles : null;
  }

  Widget _text() {
    final part = widget.target.part;
    final face = _face;
    final width = math.max(face.width + 32, 200).toDouble();
    return CustomSingleChildLayout(
      delegate: BesideLayout.over(face),
      child: SizedBox(
        width: width,
        child: DrawingTextField(
          key: ValueKey(part),
          controller: _controller,
          part: _controller.part ?? part,
          onClosed: widget.onTextClosed,
        ),
      ),
    );
  }

  Widget? _bar() {
    final actions = selectionActions(context, _controller);
    if (actions.isEmpty) return null;
    final tapped = widget.tappedAt;
    final anchor = tapped == null
        ? _rect
        : Rect.fromCenter(
            center: MatrixUtils.transformPoint(widget.view, tapped),
            width: 0,
            height: 0,
          );
    // Beyond a handle where one stands, clear of the outline elsewhere.
    const near = 16.0;
    const beyond = handleGap + 32;
    final id = _controller.selected;
    final handles = _handlesOf(id);
    final centers = handles == null
        ? null
        : handleCenters(_rect, handles.direction, widget.viewport);
    final heights = [
      if (centers != null) centers.after.dy,
      if (centers != null && (handles?.canBeside?.call(id!) ?? false))
        centers.beside.dy,
    ];
    return Positioned.fill(
      child: CustomSingleChildLayout(
        delegate: BesideLayout(
          anchor: anchor,
          above: heights.any((y) => y < anchor.top) ? beyond : near,
          below: heights.any((y) => y > anchor.bottom) ? beyond : near,
        ),
        child: SelectionBar(actions: actions),
      ),
    );
  }

  List<Widget> _handles(String id, PreviewHandles handles) {
    final centers = handleCenters(_rect, handles.direction, widget.viewport);
    final after = centers.after;
    final pointer = _pointer;
    final reached = _reached;
    final over = reached == null || reached == id
        ? null
        : draftTargetOf(widget.targets, DraftBox(reached));
    return [
      if (pointer != null)
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              key: const Key('builder-connecting'),
              painter: ConnectLinePainter(
                from: after,
                to: pointer,
                target: over == null
                    ? null
                    : MatrixUtils.transformRect(widget.view, over.rect),
                color: Theme.of(context).colorScheme.tertiary,
              ),
            ),
          ),
        ),
      PlusHandle(
        key: const Key('builder-add-after'),
        center: after,
        label: handles.afterLabel,
        hint: AppStrings.diagramBuilderDragToConnect,
        onPressed: () => handles.onAfter(id),
        onDrag: _drag,
        onDrop: () => _drop(id, handles, after),
        onDragCancel: _cancel,
      ),
      if (handles.canBeside?.call(id) ?? false)
        PlusHandle(
          key: const Key('builder-add-beside'),
          center: centers.beside,
          label: handles.besideLabel ?? AppStrings.diagramBuilderAddBeside,
          onPressed: () => handles.onBeside?.call(id),
        ),
    ];
  }
}
