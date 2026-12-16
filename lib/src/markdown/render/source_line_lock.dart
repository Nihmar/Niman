/// How a line that cannot be edited is drawn (#1535): tinted, and where its
/// block opens a lock that says why, on a hover or a tap.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/markdown/render/source_line.dart';

/// The lock's size.
const double _lockSize = 16;

/// The line's lock.
extension SourceLineLock on SourceLine {
  /// [row] tinted as a locked line is, with the lock on the block's first.
  Widget lockedRow(BuildContext context, String reason, Widget row) {
    final scheme = Theme.of(context).colorScheme;
    final tinted = ColoredBox(
      color: scheme.onSurface.withValues(alpha: 0.05),
      child: row,
    );
    if (!lockFirst) return tinted;
    return Stack(
      children: <Widget>[
        tinted,
        PositionedDirectional(
          end: 4,
          top: 2,
          child: Tooltip(
            key: ValueKey<String>('lock-$index'),
            message: reason,
            triggerMode: TooltipTriggerMode.tap,
            showDuration: const Duration(seconds: 4),
            child: Semantics(
              label: reason,
              child: Icon(
                Icons.lock_outline,
                size: _lockSize,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
