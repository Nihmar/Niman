/// The desktop toast's width, kept inside the window (#1499).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Caps the theme's snackbar width at the window less [margin] on each
/// side.
///
/// The theme gives a desktop toast a fixed width (#712), and the theme
/// cannot know the window: a toast wider than a narrow window — macOS sets
/// no minimum width — would be squeezed to its edges. A theme without a
/// width (a phone's Material bar) is left as it is.
final class ToastWidthScope extends StatelessWidget {
  /// Caps the snackbars of [child].
  const new({required this.child, super.key});

  /// What the cap applies to.
  final Widget child;

  /// The room kept free on each side of a capped toast.
  static const double margin = 16;

  /// The width a toast of [width] takes in a window [windowWidth] wide.
  static double capped(double width, double windowWidth) =>
      math.max(0, math.min(width, windowWidth - 2 * margin));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = theme.snackBarTheme.width;
    if (width == null) return child;
    final fit = capped(width, MediaQuery.widthOf(context));
    if (fit == width) return child;
    return Theme(
      data: theme.copyWith(
        snackBarTheme: theme.snackBarTheme.copyWith(width: fit),
      ),
      child: child,
    );
  }
}
