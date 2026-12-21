import 'package:flutter/material.dart';

/// The passages of one result — a note's, a book's — set off from the
/// results around them: a rule down their left side, under the title and
/// the count they belong to, the primary colour's while the others are
/// open. Without it the passages of an opened result ran into the next
/// result's title, and which ones its count spoke of did not show.
final class SearchPassageGroup extends StatelessWidget {
  /// The [children] of one result; [open] while all its passages show.
  const new({required this.children, this.open = false, super.key});

  /// The passages, the best first.
  final List<Widget> children;

  /// Whether the result's other passages show.
  final bool open;

  /// The rule's width.
  static const double rule = 2;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: open
                  ? scheme.primary.withValues(alpha: 0.6)
                  : scheme.outlineVariant,
              width: rule,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ),
    );
  }
}
