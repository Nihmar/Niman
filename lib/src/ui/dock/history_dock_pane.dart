import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/history/history_manifest.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/diff/diff_view.dart';
import 'package:niman/src/ui/history/history_labels.dart';
import 'package:niman/src/ui/history/version_picker.dart';
import 'package:niman/src/ui/strings.dart';

/// The dock's history (#175): the note's kept versions, newest first,
/// when and why each was kept. A version opens beside the note, compared
/// with it, as a tab of the pane (#712); All versions opens the history
/// screen. The versions a person kept carry their names (#1467), and two can
/// be picked to compare with each other, as the history page does.
final class HistoryDockPane extends StatefulWidget {
  /// The history of the note at library-relative [path].
  const new({
    required this.ops,
    required this.path,
    required this.onOpenHistory,
    this.onOpenVersion,
    this.now = DateTime.now,
    this.compute = computeDiff,
    super.key,
  });

  /// The open library's operations; null while none is ready.
  final NoteOperations? ops;

  /// The note shown beside; null when none is open.
  final String? path;

  /// Opens the history screen for the note.
  final VoidCallback onOpenHistory;

  /// Opens one version compared with the note (#712); null opens the
  /// history screen instead.
  final ValueChanged<HistoryVersion>? onOpenVersion;

  /// The clock the labels are read against (a test seam).
  final DateTime Function() now;

  /// Diff computation (a test seam).
  final DiffComputer compute;

  @override
  State<HistoryDockPane> createState() => _HistoryDockPaneState();
}

final class _HistoryDockPaneState extends State<HistoryDockPane> {
  HistoryManifest? _manifest;

  /// The two versions being picked to compare (#1467).
  final VersionPicker _picker = VersionPicker();

  @override
  void initState() {
    super.initState();
    _picker.addListener(_picked);
    unawaited(_load());
  }

  void _picked() => setState(() {});

  @override
  void dispose() {
    _picker.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(HistoryDockPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) unawaited(_load());
  }

  Future<void> _load() async {
    final ops = widget.ops;
    final path = widget.path;
    if (ops == null || path == null) return;
    setState(() => _manifest = null);
    final manifest = await ops.noteHistory(path);
    if (!mounted || widget.path != path) return;
    setState(() => _manifest = manifest);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final manifest = _manifest;
    if (widget.path == null) return const SizedBox.shrink();
    if (manifest == null) return const LinearProgressIndicator(minHeight: 2);
    final versions = manifest.versions.reversed.toList();
    final names = manifest.keptNames;
    final ops = widget.ops;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final now = widget.now();
    return ListView(
      key: const Key('dock-history'),
      padding: const EdgeInsets.symmetric(vertical: 4),
      children: [
        if (versions.length > 1 && ops != null)
          VersionCompareBar(
            picker: _picker,
            onRun: () => _picker.compare(
              context,
              ops: ops,
              path: widget.path!,
              manifest: manifest,
              now: widget.now,
              compute: widget.compute,
            ),
          ),
        if (versions.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(AppStrings.historyEmpty, style: muted),
          ),
        for (final version in versions)
          ListTile(
            key: Key('dock-history-${version.number}'),
            dense: true,
            leading: _picker.comparing
                ? Icon(
                    _picker.isPicked(version.number)
                        ? Icons.check_box
                        : Icons.check_box_outline_blank,
                    key: Key('dock-history-pick-${version.number}'),
                    size: 18,
                  )
                : Icon(
                    names.containsKey(version.number)
                        ? Icons.bookmark_border
                        : Icons.history,
                    size: 18,
                  ),
            title: Text(historyWhen(version.savedAt, now)),
            subtitle: Text(
              [
                historyReasonLabel(version.reason),
                ...?names[version.number],
              ].join(' · '),
            ),
            onTap: _picker.comparing
                ? () => _picker.pick(version.number)
                : switch (widget.onOpenVersion) {
                    final open? => () => open(version),
                    null => widget.onOpenHistory,
                  },
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
            child: TextButton(
              key: const Key('dock-history-all'),
              onPressed: widget.onOpenHistory,
              child: Text(AppStrings.historyAllVersions),
            ),
          ),
        ),
      ],
    );
  }
}
