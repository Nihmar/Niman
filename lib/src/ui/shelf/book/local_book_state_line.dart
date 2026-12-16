import 'package:flutter/material.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/ui/strings.dart';

/// Whether a library book is read, being read or not begun (#1524): **Read on
/// 2 Dec 2026**, **Reading · 42%** or **Unread**, with an outline icon.
///
/// With no [state] — the book was not read yet — it keeps the line's place and
/// says nothing.
final class LocalBookStateLine extends StatelessWidget {
  /// The line of a book in [state]; [finished] is the day it was read and
  /// [progress] how far it is, 0 to 1.
  const new({required this.state, this.finished, this.progress, super.key});

  /// What the book is; null while not known.
  final ShelfReadState? state;

  /// The day it was read.
  final DateTime? finished;

  /// How far through it the reader is.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium;
    final current = state;
    if (current == null) return Text(' ', style: style);
    final (icon, text) = switch (current) {
      ShelfReadState.read => (
        Icons.check,
        finished == null
            ? AppStrings.shelfRead
            : AppStrings.shelfReadOn(
                MaterialLocalizations.of(context).formatShortDate(finished!),
              ),
      ),
      ShelfReadState.reading => (
        Icons.auto_stories_outlined,
        progress == null
            ? AppStrings.shelfReading
            : '${AppStrings.shelfReading} \u00b7 '
                  '${(progress! * 100).floor()}%',
      ),
      ShelfReadState.unread => (
        Icons.radio_button_unchecked,
        AppStrings.shelfUnread,
      ),
    };
    final color = current == ShelfReadState.read
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    return Row(
      key: const Key('local-book-state'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Flexible(
          child: Text(text, style: style?.copyWith(color: color)),
        ),
      ],
    );
  }
}
