import 'package:flutter/material.dart';
import 'package:niman/src/sync/sync_service.dart';
import 'package:niman/src/ui/more/more_host.dart';
import 'package:niman/src/ui/rail/rail_sync_badge.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/sync/sync_labels.dart';

/// More's Sync row: its state at the right, the warning in its color, and the
/// same badge on its icon as the rail's library item has. A tick of the sync
/// rebuilds this row alone; the room at the right is the row's, so nothing
/// moves when the state arrives.
final class MoreSyncRow extends StatelessWidget {
  /// The row of [sync], opening the sync panel through [host].
  const new({required this.host, required this.sync, super.key});

  /// The shell's side of the page.
  final MoreHost host;

  /// The library's sync.
  final SyncService sync;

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
        return ListTile(
          key: const Key('more-sync'),
          leading: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(Icons.sync, color: attention ? null : color),
              Positioned(top: -2, right: -3, child: RailSyncBadge(sync: sync)),
            ],
          ),
          title: Text(AppStrings.settingsSectionSync),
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
          onTap: () => host.openSyncPanel(context),
        );
      },
    );
  }
}
