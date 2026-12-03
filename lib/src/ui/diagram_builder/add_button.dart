import 'package:flutter/material.dart';

/// One of the add buttons: an outline plus and a short noun.
final class AddButton extends StatelessWidget {
  /// A button that says [label] and calls [onPressed], or is off without.
  const new({
    required this.label,
    required this.onPressed,
    this.icon = Icons.add,
    super.key,
  });

  /// The noun it adds.
  final String label;

  /// What it does; null turns it off.
  final VoidCallback? onPressed;

  /// Its icon.
  final IconData icon;

  @override
  Widget build(BuildContext context) => FilledButton.tonalIcon(
    onPressed: onPressed,
    icon: Icon(icon),
    label: Text(label),
    style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
  );
}
