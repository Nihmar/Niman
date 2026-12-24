/// The painters of a whiteboard surface (#1609): its ground, the cards as
/// patches from afar, and what is drawn around the cards.
///
/// They are told of the view and of the gesture under way, and paint again
/// without a widget being built.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_colors.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_grid.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_labels.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_preview.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_viewport.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// The whiteboard's ground and its grid of dots.
final class WhiteboardBackgroundPainter extends CustomPainter {
  /// The ground of [surface] with dots in [dots], where [viewport] looks.
  new({required this.viewport, required this.dots, required this.surface})
    : super(repaint: viewport);

  /// Where the surface is looked at.
  final WhiteboardViewport viewport;

  /// The colour of the dots.
  final Color dots;

  /// The colour behind everything.
  final Color surface;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = surface);
    if (viewport.distance == WhiteboardDistance.far) return;
    final zoom = viewport.zoom;
    // From farther away every other dot, so that they stay dots.
    final spacing = whiteboardGrid * zoom * (zoom < 0.6 ? 2 : 1);
    final origin = viewport.toScreen(Offset.zero);
    final points = <double>[];
    for (var x = origin.dx % spacing; x < size.width; x += spacing) {
      for (var y = origin.dy % spacing; y < size.height; y += spacing) {
        points
          ..add(x)
          ..add(y);
      }
    }
    canvas.drawRawPoints(
      ui.PointMode.points,
      Float32List.fromList(points),
      Paint()
        ..color = dots
        ..strokeCap = StrokeCap.round
        ..strokeWidth = math.max(1.4, 2 * math.min(zoom, 1.5)),
    );
  }

  @override
  bool shouldRepaint(WhiteboardBackgroundPainter old) =>
      old.viewport != viewport || old.dots != dots || old.surface != surface;
}

/// The groups or the cards of a whiteboard seen from afar: patches of colour,
/// and the names of the groups.
final class WhiteboardPatchesPainter extends CustomPainter {
  /// The patches of [scene]'s groups, or of its cards.
  new({
    required this.scene,
    required this.viewport,
    required this.preview,
    required this.groups,
    required this.scheme,
    required this.labels,
    required this.nameStyle,
    required this.direction,
  }) : super(repaint: Listenable.merge([viewport, preview]));

  /// What is drawn.
  final WhiteboardScene scene;

  /// Where the surface is looked at.
  final WhiteboardViewport viewport;

  /// Where a gesture has the cards.
  final WhiteboardPreview preview;

  /// Whether to draw the groups, which the arrows go over, or the cards.
  final bool groups;

  /// The theme's colours.
  final ColorScheme scheme;

  /// The names already laid out.
  final WhiteboardLabels labels;

  /// How a group's name is written.
  final TextStyle nameStyle;

  /// Which way it runs.
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (viewport.distance != WhiteboardDistance.far) return;
    final shown = viewport.world;
    for (final node in groups ? scene.groups : scene.cards) {
      final box = preview.rectOf(node);
      if (!box.overlaps(shown)) continue;
      final screen = viewport.rectToScreen(box);
      final shape = RRect.fromRectAndRadius(
        screen,
        Radius.circular(math.min(4, screen.shortestSide / 4)),
      );
      canvas.drawRRect(
        shape,
        Paint()
          ..color = whiteboardFill(node.color, scheme, group: node.isGroup),
      );
      if (!node.isGroup) continue;
      canvas.drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = whiteboardColor(node.color) ?? scheme.outlineVariant,
      );
      _name(canvas, node, screen);
    }
  }

  void _name(Canvas canvas, WhiteboardNode group, Rect screen) {
    final name = group.label ?? '';
    if (name.isEmpty || screen.width < 32 || screen.height < 14) return;
    final text = labels.of(name, nameStyle, direction: direction);
    canvas
      ..save()
      ..clipRect(screen.deflate(3));
    text.paint(canvas, screen.topLeft + const Offset(5, 3));
    canvas.restore();
  }

  @override
  bool shouldRepaint(WhiteboardPatchesPainter old) =>
      old.scene != scene ||
      old.scheme != scheme ||
      old.nameStyle != nameStyle ||
      old.direction != direction;
}

/// The outlines drawn over the cards: the selected ones where a patch cannot
/// show it, and the ones an arrow being drawn can lead to.
final class WhiteboardRingsPainter extends CustomPainter {
  /// Outlines [rings] of [scene].
  new({
    required this.scene,
    required this.viewport,
    required this.preview,
    required this.rings,
  }) : super(repaint: Listenable.merge([viewport, preview]));

  /// Whose cards are outlined.
  final WhiteboardScene scene;

  /// Where the surface is looked at.
  final WhiteboardViewport viewport;

  /// Where a gesture has the cards.
  final WhiteboardPreview preview;

  /// The colour and the width of each card's outline, by its id.
  final ({Color color, double width})? Function(WhiteboardNode node) rings;

  @override
  void paint(Canvas canvas, Size size) {
    final shown = viewport.world;
    for (final node in scene.cardsIn(shown).followedBy(scene.groupsIn(shown))) {
      final ring = rings(node);
      if (ring == null) continue;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          viewport.rectToScreen(preview.rectOf(node)).inflate(ring.width / 2),
          Radius.circular(math.max(3, 11 * viewport.zoom)),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = ring.width
          ..color = ring.color,
      );
    }
  }

  @override
  bool shouldRepaint(WhiteboardRingsPainter old) => true;
}
