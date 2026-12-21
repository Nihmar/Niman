import 'package:flutter/material.dart';
import 'package:niman/src/sync/sync_service.dart';
import 'package:niman/src/ui/sync/spinning_sync_icon.dart';
import 'package:niman/src/ui/sync/sync_labels.dart';

/// What the library's rail item says about the sync, on its icon's corner: a
/// dot in the status' color when the last run left something to look at, a
/// small turning glyph while one runs, nothing otherwise.
///
/// It listens to the sync itself, so a tick of the sync rebuilds this corner
/// and nothing else of the rail.
final class RailSyncBadge extends StatelessWidget {
  /// The badge for [sync]'s status.
  const new({required this.sync, super.key});

  /// The library's sync.
  final SyncService sync;

  /// The dot's diameter.
  static const double dotSize = 9;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: sync,
      builder: (context, _) {
        final status = sync.status;
        if (!status.configured) return const SizedBox.shrink();
        final scheme = Theme.of(context).colorScheme;
        if (status.running) {
          return RepaintBoundary(
            key: const Key('rail-sync-running'),
            child: SpinningSyncIcon(size: 10, color: scheme.primary),
          );
        }
        if (!status.needsAttention) return const SizedBox.shrink();
        return DecoratedBox(
          key: const Key('rail-sync-attention'),
          decoration: BoxDecoration(
            color: syncStatusColor(status, scheme),
            shape: BoxShape.circle,
            border: Border.all(color: scheme.surfaceContainer, width: 1.5),
          ),
          child: const SizedBox.square(dimension: dotSize),
        );
      },
    );
  }
}
