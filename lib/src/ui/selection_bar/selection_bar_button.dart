import 'package:flutter/material.dart';

/// A command in the bar's second row: its icon over its name.
final class SelectionBarButton extends StatelessWidget {
  /// The command called [label].
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  /// Its icon.
  final IconData icon;

  /// Its name.
  final String label;

  /// Does it.
  final VoidCallback onPressed;

  /// What a name leaves free on each side.
  static const double sides = 3;

  /// The least a command is high.
  static const double _height = 60;

  /// What a name is written in.
  static TextStyle? styleOf(BuildContext context) =>
      Theme.of(context).textTheme.labelMedium
          ?.copyWith(fontWeight: FontWeight.w400);

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onPressed,
    child: Semantics(
      button: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _height),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(sides, 9, sides, 9),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: styleOf(context),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
