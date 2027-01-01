import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/update_actions.dart';

/// What the last check for an update said.
enum UpdateCheckOutcome {
  /// Not asked yet.
  none,

  /// There is nothing newer.
  upToDate,

  /// There is a newer version.
  available,

  /// It could not be told.
  failed,
}

/// The update, in one card: which version this is or which one is out, how
/// far its download got, and the two things to do about it.
///
/// Nothing in it moves as it goes from one state to the next: the bar has its
/// place while nothing is running, and the two buttons keep theirs. Cancel
/// takes the place of the check, which cannot run during a download, and not
/// that of Download: a second press on Download stops nothing.
final class UpdateCard extends StatelessWidget {
  /// The card of this [version], with [available] as the one that is out.
  const new({
    required this.version,
    required this.available,
    required this.outcome,
    required this.checking,
    required this.onCheck,
    required this.onDownload,
    super.key,
  });

  /// The version running, or null while the platform has not said.
  final String? version;

  /// The version that can be downloaded, or null.
  final String? available;

  /// What the last check said.
  final UpdateCheckOutcome outcome;

  /// Whether a check is running.
  final bool checking;

  /// Asks for an update.
  final VoidCallback onCheck;

  /// Downloads the one there is.
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: updateDownload,
    builder: (context, _) => _card(context),
  );

  Widget _card(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final available = this.available;
    final running = updateDownload.running;
    final current = '${AppStrings.versionTitle} ${version ?? ''}';
    final failed = outcome == UpdateCheckOutcome.failed;
    return Card.filled(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      color: scheme.surfaceContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  switch (outcome) {
                    UpdateCheckOutcome.failed => Icons.error_outline,
                    UpdateCheckOutcome.upToDate => Icons.check_circle_outline,
                    _ => Icons.system_update,
                  },
                  color: failed
                      ? scheme.error
                      : available == null
                      ? scheme.onSurfaceVariant
                      : scheme.primary,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          available == null
                              ? current
                              : AppStrings.updateAvailableMessage(available),
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          running ? _progressLine() : _idleLine(current),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: failed && !running
                                ? scheme.error
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 4,
              child: running || checking
                  ? LinearProgressIndicator(
                      key: const Key('update-card-progress'),
                      value: running ? updateDownload.progress : null,
                      borderRadius: BorderRadius.circular(2),
                    )
                  : null,
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 4,
              children: [
                if (running)
                  TextButton(
                    key: const Key('settings-update-cancel'),
                    onPressed: updateDownload.cancelled
                        ? null
                        : updateDownload.cancel,
                    child: Text(AppStrings.actionCancel),
                  )
                else
                  TextButton(
                    key: const Key('settings-update-check'),
                    onPressed: checking ? null : onCheck,
                    child: Text(AppStrings.checkForUpdatesTitle),
                  ),
                FilledButton.icon(
                  key: const Key('settings-update-download'),
                  onPressed: available == null || checking || running
                      ? null
                      : onDownload,
                  icon: const Icon(Icons.download_outlined),
                  label: Text(AppStrings.actionDownload),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Under the title while nothing is downloading.
  String _idleLine(String current) => switch (outcome) {
    UpdateCheckOutcome.none => AppStrings.updateNoneFound,
    UpdateCheckOutcome.upToDate => AppStrings.updateUpToDate,
    UpdateCheckOutcome.available => current,
    UpdateCheckOutcome.failed => AppStrings.updateCheckFailed,
  };

  /// How far the download got.
  static String _progressLine() => AppStrings.updateDownloading(
    ((updateDownload.progress ?? 0) * 100).floor(),
  );
}
