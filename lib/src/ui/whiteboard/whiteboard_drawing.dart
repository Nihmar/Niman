/// A whiteboard as it is drawn (#1609), on its surface and in a version of the
/// history alike, from the ground up: the dots, the groups, the arrows, the
/// cards.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_arrows_painter.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_labels.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_node_layer.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_painters.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_preview.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_viewport.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// Draws a scene where a viewport looks at it.
final class WhiteboardDrawing extends StatelessWidget {
  /// Draws [scene], its cards by [builder]; the ones [preview] has in hand are
  /// where it has them.
  const new({
    required this.scene,
    required this.viewport,
    required this.preview,
    required this.labels,
    required this.look,
    required this.builder,
    this.always = const {},
    this.selectedArrow,
    this.atOnce = false,
    super.key,
  });

  /// The cards.
  final WhiteboardScene scene;

  /// Where they are looked at.
  final WhiteboardViewport viewport;

  /// What a gesture has in hand.
  final WhiteboardPreview preview;

  /// The words the painters draw.
  final WhiteboardLabels labels;

  /// What a card's drawing depends on ([WhiteboardNodeLayer.look]).
  final Object? Function(WhiteboardNode node) look;

  /// Draws a card.
  final WhiteboardNodeBuilder builder;

  /// The cards built whatever the zoom.
  final Set<String> always;

  /// The arrow drawn as selected.
  final String? selectedArrow;

  /// Whether it is drawn whole in one frame ([WhiteboardNodeLayer.atOnce]).
  final bool atOnce;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final direction = Directionality.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(
            key: const Key('whiteboard-background'),
            painter: WhiteboardBackgroundPainter(
              viewport: viewport,
              dots: scheme.outlineVariant.withValues(alpha: 0.6),
              surface: scheme.surface,
            ),
          ),
        ),
        IgnorePointer(child: _cards(theme, direction, groups: true)),
        IgnorePointer(
          child: CustomPaint(
            key: const Key('whiteboard-arrows'),
            painter: WhiteboardArrowsPainter(
              scene: scene,
              viewport: viewport,
              preview: preview,
              labels: labels,
              scheme: scheme,
              labelStyle: (theme.textTheme.bodySmall ?? const TextStyle())
                  .copyWith(color: scheme.onSurface),
              direction: direction,
              selected: selectedArrow,
            ),
          ),
        ),
        _cards(theme, direction, groups: false),
      ],
    );
  }

  Widget _cards(
    ThemeData theme,
    TextDirection direction, {
    required bool groups,
  }) => CustomPaint(
    painter: WhiteboardPatchesPainter(
      scene: scene,
      viewport: viewport,
      preview: preview,
      groups: groups,
      scheme: theme.colorScheme,
      labels: labels,
      nameStyle: (theme.textTheme.labelMedium ?? const TextStyle()).copyWith(
        color: theme.colorScheme.onSurface,
      ),
      direction: direction,
    ),
    child: WhiteboardNodeLayer(
      scene: scene,
      viewport: viewport,
      preview: preview,
      groups: groups,
      always: always,
      atOnce: atOnce,
      look: look,
      builder: builder,
    ),
  );
}
