import 'package:flutter/material.dart';

/// Two fields side by side, or one over the other where a name would not be
/// read in half the room: a narrow phone, a row inside a block, large text.
final class PairedFields extends StatelessWidget {
  /// [first] and [second], with [between] where they are side by side.
  const new({
    required this.first,
    required this.second,
    this.between = const SizedBox(width: 8),
    super.key,
  });

  /// The field on the left, or above.
  final Widget first;

  /// The field on the right, or below.
  final Widget second;

  /// What parts them side by side.
  final Widget between;

  /// The least room for a field: its padding, its arrow, and a short name.
  static const double _padding = 52;
  static const double _name = 56;

  @override
  Widget build(BuildContext context) {
    final least = _padding + MediaQuery.textScalerOf(context).scale(_name);
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth < least * 2 + 16
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [first, const SizedBox(height: 6), second],
            )
          : Row(
              children: [
                Expanded(child: first),
                between,
                Expanded(child: second),
              ],
            ),
    );
  }
}
