/// What is laid over a comic read in full screen (#1420): the ground is black
/// there, and the pane's own line and clock, which are colored for a light or
/// a dark page, would not read on it.
library;

import 'package:flutter/material.dart';

/// The ground a comic is read on in full screen.
const Color comicBlack = Color(0xFF000000);

const Color _pale = Color(0xFFB8BCC2);
const Color _track = Color(0xFF333333);
const Color _fill = Color(0xFF7FA7DF);

/// [child] in the colors of something drawn over [comicBlack].
final class ComicOnBlack extends StatelessWidget {
  /// Draws [child] over the black of full screen.
  const new({required this.child, super.key});

  /// What is drawn.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        colorScheme: theme.colorScheme.copyWith(
          onSurface: _pale,
          onSurfaceVariant: _pale,
          surfaceContainerHighest: _track,
          primary: _fill,
        ),
      ),
      child: child,
    );
  }
}
