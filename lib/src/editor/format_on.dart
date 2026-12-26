/// How a format that is on at the caret is drawn (#1413), the same on the
/// toolbar, the format panel and the desktop's popover: a tint of the accent
/// and an accent line around it.
///
/// The line is what makes it readable whatever the palette: a fill alone, a
/// shade off the ground, told on from off at 1.16 : 1.
library;

import 'package:flutter/material.dart';

/// The width of the line around a format that is on.
const double formatOnWidth = 2;

/// The ground of a format that is on: the page's, tinted with the accent.
Color formatOnFill(ColorScheme scheme) => Color.alphaBlend(
  scheme.primary.withValues(
    alpha: scheme.brightness == Brightness.dark ? 0.34 : 0.2,
  ),
  scheme.surface,
);

/// The line around a format that is on.
BorderSide formatOnSide(ColorScheme scheme) =>
    BorderSide(color: scheme.primary, width: formatOnWidth);
