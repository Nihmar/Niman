import 'package:flutter/material.dart';

/// A tab's label with, while [lit], a dot at its shoulder: a format of that
/// section is on at the caret (#1413). The dot is laid over the label's edge
/// and takes no room, so nothing moves as it comes and goes.
final class FormatPanelDot extends StatelessWidget {
  /// The dot over [child], drawn when [lit].
  const new({required this.lit, required this.child, super.key});

  /// Whether the dot shows.
  final bool lit;

  /// The label.
  final Widget child;

  static const double _size = 6;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      child,
      if (lit)
        Positioned(
          top: 0,
          right: -_size - 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              shape: BoxShape.circle,
            ),
            child: const SizedBox.square(dimension: _size),
          ),
        ),
    ],
  );
}
