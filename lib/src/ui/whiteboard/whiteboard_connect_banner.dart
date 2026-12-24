/// The question of an arrow half drawn (#1611): which card it leads to.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// Asks for the card an arrow leads to, until it is given or given up.
final class WhiteboardConnectBanner extends StatelessWidget {
  /// Asks on behalf of the card called [from].
  const new({required this.from, required this.onCancel, super.key});

  /// The name of the card the arrow leaves.
  final String from;

  /// Gives the arrow up.
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Material(
        key: const Key('whiteboard-connect-prompt'),
        elevation: 4,
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 6, 6),
          // Beside the question, or under it where the two do not fit.
          child: OverflowBar(
            spacing: 8,
            overflowAlignment: OverflowBarAlignment.end,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.whiteboardConnectPrompt,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  if (from.isNotEmpty)
                    Text(
                      AppStrings.whiteboardConnectFrom(from),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                ],
              ),
              TextButton(
                key: const Key('whiteboard-connect-cancel'),
                style: TextButton.styleFrom(
                  foregroundColor: scheme.onPrimaryContainer,
                ),
                onPressed: onCancel,
                child: Text(AppStrings.actionCancel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
