/// More's Sync row: its state at the right, the warning in its color, and the
/// same badge on its icon as the rail's library item has. A tick of the sync
/// rebuilds this row alone; the room at the right is the row's, so nothing
/// moves when the state arrives.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/sync/sync_service.dart';
import 'package:niman/src/ui/rail/rail_sync_badge.dart';
import 'package:niman/src/ui/sheet_row.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/sync/sync_labels.dart';

/// More's Sync row: the same small row as the library's actions, with its
/// state at the right.
final class MoreSyncRow extends StatelessWidget {
  /// The row of [sync], tapped to run [onTap].
  const new({required this.sync, required this.onTap, super.key});

  /// The library's sync.
  final SyncService sync;

  /// Opens the sync panel.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: sync,
      builder: (context, _) {
        final status = sync.status;
        if (!status.configured) return const SizedBox.shrink();
        final scheme = Theme.of(context).colorScheme;
        final color = syncStatusColor(status, scheme);
        final attention = status.needsAttention && !status.running;
        final text = status.running
            ? AppStrings.syncRunning
            : status.conflicts.isNotEmpty
            ? AppStrings.moreSyncConflicts(status.conflicts.length)
            : attention
            ? syncStatusLine(status, DateTime.now())
            : null;
        return SheetRow(
          actionKey: const Key('more-sync'),
          leading: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(Icons.sync, size: 20, color: attention ? null : color),
              Positioned(top: -2, right: -3, child: RailSyncBadge(sync: sync)),
            ],
          ),
          label: AppStrings.settingsSectionSync,
          trailing: text == null
              ? null
              : ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 160),
                  child: Text(
                    text,
                    key: const Key('more-sync-state'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: attention ? color : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
          onTap: onTap,
        );
      },
    );
  }
}
