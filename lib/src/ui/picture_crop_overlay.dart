/// The frame a picture is cropped by (#1480): drawn over the picture, its
/// corners and its body dragged.
library;

import 'package:flutter/material.dart';

/// What a drag started on the frame holds.
enum CropGrip {
  /// The top left corner.
  topLeft,

  /// The top right corner.
  topRight,

  /// The bottom left corner.
  bottomLeft,

  /// The bottom right corner.
  bottomRight,

  /// The inside of the frame: it moves whole.
  body,
}

/// The smallest side of the frame, as a fraction of the picture's.
const double minCropSide = 0.05;

/// How near a corner, in logical pixels, a touch is to take it.
const double _gripReach = 28;

/// The grip a touch at [at] takes of a frame [crop] over a picture shown at
/// [size]; null when it falls on none.
CropGrip? cropGripAt(Rect crop, Size size, Offset at) {
  final frame = Rect.fromLTRB(
    crop.left * size.width,
    crop.top * size.height,
    crop.right * size.width,
    crop.bottom * size.height,
  );
  CropGrip? nearest;
  var best = _gripReach;
  for (final (grip, corner) in [
    (CropGrip.topLeft, frame.topLeft),
    (CropGrip.topRight, frame.topRight),
    (CropGrip.bottomLeft, frame.bottomLeft),
    (CropGrip.bottomRight, frame.bottomRight),
  ]) {
    final distance = (corner - at).distance;
    if (distance < best) {
      best = distance;
      nearest = grip;
    }
  }
  if (nearest != null) return nearest;
  return frame.contains(at) ? CropGrip.body : null;
}

/// [crop] with [grip] moved by [delta], fractions of the picture's sides:
/// a corner moves its two edges, the body the whole frame, and nothing
/// leaves the picture or gets thinner than [minCropSide].
Rect dragCrop(Rect crop, CropGrip grip, Offset delta) {
  var left = crop.left;
  var top = crop.top;
  var right = crop.right;
  var bottom = crop.bottom;
  switch (grip) {
    case CropGrip.body:
      final dx = delta.dx.clamp(-left, 1 - right);
      final dy = delta.dy.clamp(-top, 1 - bottom);
      return crop.shift(Offset(dx, dy));
    case CropGrip.topLeft:
      left += delta.dx;
      top += delta.dy;
    case CropGrip.topRight:
      right += delta.dx;
      top += delta.dy;
    case CropGrip.bottomLeft:
      left += delta.dx;
      bottom += delta.dy;
    case CropGrip.bottomRight:
      right += delta.dx;
      bottom += delta.dy;
  }
  left = left.clamp(0.0, crop.right - minCropSide);
  right = right.clamp(crop.left + minCropSide, 1.0);
  top = top.clamp(0.0, crop.bottom - minCropSide);
  bottom = bottom.clamp(crop.top + minCropSide, 1.0);
  return Rect.fromLTRB(left, top, right, bottom);
}

/// The frame over the picture, which fills its parent: [crop] says where it
/// is, and [onChanged] hears it dragged.
final class PictureCropOverlay extends StatefulWidget {
  /// The frame [crop], fractions of the picture the overlay lies over.
  const new({required this.crop, required this.onChanged, super.key});

  /// Where the frame is.
  final Rect crop;

  /// The frame was dragged to this.
  final ValueChanged<Rect> onChanged;

  @override
  State<PictureCropOverlay> createState() => _PictureCropOverlayState();
}

final class _PictureCropOverlayState extends State<PictureCropOverlay> {
  CropGrip? _grip;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = box.biggest;
      return GestureDetector(
        key: const Key('picture-crop'),
        behavior: HitTestBehavior.opaque,
        onPanStart: (details) =>
            _grip = cropGripAt(widget.crop, size, details.localPosition),
        onPanUpdate: (details) {
          final grip = _grip;
          if (grip == null) return;
          widget.onChanged(
            dragCrop(
              widget.crop,
              grip,
              Offset(
                details.delta.dx / size.width,
                details.delta.dy / size.height,
              ),
            ),
          );
        },
        onPanEnd: (_) => _grip = null,
        child: CustomPaint(
          size: size,
          painter: _FramePainter(
            crop: widget.crop,
            colour: Theme.of(context).colorScheme.primary,
          ),
        ),
      );
    },
  );
}

final class _FramePainter extends CustomPainter {
  const new({required this.crop, required this.colour});

  final Rect crop;
  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = Rect.fromLTRB(
      crop.left * size.width,
      crop.top * size.height,
      crop.right * size.width,
      crop.bottom * size.height,
    );
    // What is cut away is dimmed.
    final outside = Path()
      ..addRect(Offset.zero & size)
      ..addRect(frame)
      ..fillType = PathFillType.evenOdd;
    canvas
      ..drawPath(outside, Paint()..color = Colors.black54)
      ..drawRect(
        frame,
        Paint()
          ..color = colour
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    final handle = Paint()..color = colour;
    for (final corner in [
      frame.topLeft,
      frame.topRight,
      frame.bottomLeft,
      frame.bottomRight,
    ]) {
      canvas.drawCircle(corner, 7, handle);
    }
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.crop != crop || old.colour != colour;
}
