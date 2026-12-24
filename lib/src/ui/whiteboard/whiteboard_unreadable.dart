/// A file that is not JSON Canvas (#1609): its text, and why it is not a
/// whiteboard. Nothing writes over it.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// A file that cannot be shown as a whiteboard, as its text with the reason.
final class WhiteboardUnreadableView extends StatelessWidget {
  /// The broken file as [unread] says; [onHistory] opens its earlier versions,
  /// the way back from here.
  const new({required this.unread, this.onHistory, super.key});

  /// What is wrong, and the file's text when it was read.
  final WhiteboardUnreadable unread;

  /// Opens the file's history, or null where it has none.
  final VoidCallback? onHistory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      key: const Key('whiteboard-unreadable'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.warning_amber_outlined,
                color: theme.colorScheme.error,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  AppStrings.whiteboardUnreadable,
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            unread.reason,
            key: const Key('whiteboard-unreadable-reason'),
            style: theme.textTheme.bodySmall,
          ),
          if (onHistory != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const Key('whiteboard-unreadable-history'),
                onPressed: onHistory,
                icon: const Icon(Icons.history),
                label: Text(AppStrings.noteHistoryTitle),
              ),
            ),
          const SizedBox(height: 12),
          Expanded(
            child: SingleChildScrollView(
              key: const Key('whiteboard-unreadable-text'),
              child: SelectableText(
                unread.text ?? '',
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
