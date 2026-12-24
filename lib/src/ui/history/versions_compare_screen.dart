import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/history/history_manifest.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/diff/diff_view.dart';
import 'package:niman/src/ui/history/history_labels.dart';
import 'package:niman/src/ui/history/whiteboard_compare_view.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/title_bar.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:niman/src/whiteboard/whiteboard_compare.dart';
import 'package:niman/src/whiteboard/whiteboard_path.dart';
import 'package:niman/src/whiteboard/whiteboard_versions.dart';
import 'package:path/path.dart' as p;

/// Two versions of a note against each other (#1467): what changed from the
/// older to the newer, as the diff the comparison with the current note
/// shows. Nothing is written from here: restoring is the version page's.
final class VersionsCompareScreen extends StatefulWidget {
  /// Compares [older] with [newer], versions of the note at library-relative
  /// [path].
  const new({
    required this.ops,
    required this.path,
    required this.older,
    required this.newer,
    this.window,
    this.now = DateTime.now,
    this.compute = computeDiff,
    super.key,
  });

  /// The open library's operations.
  final NoteOperations ops;

  /// The note, library-relative.
  final String path;

  /// The earlier of the two versions: what the diff starts from.
  final HistoryVersion older;

  /// The later: what the diff ends at.
  final HistoryVersion newer;

  /// The window this page runs in, when it has one: its custom title bar is
  /// drawn over the page.
  final WindowController? window;

  /// The clock the day labels are read against (a test seam).
  final DateTime Function() now;

  /// Diff computation (a test seam).
  final DiffComputer compute;

  @override
  State<VersionsCompareScreen> createState() => _VersionsCompareScreenState();
}

final class _VersionsCompareScreenState extends State<VersionsCompareScreen> {
  String? _oldText;
  String? _newText;

  /// How two versions of a whiteboard differ (#1608); null for a note, and
  /// for two that are not both JSON Canvas, which are compared as text.
  WhiteboardComparison? _whiteboard;
  Object? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final older = await widget.ops.readNoteVersion(
        widget.path,
        widget.older.number,
      );
      final newer = await widget.ops.readNoteVersion(
        widget.path,
        widget.newer.number,
      );
      final whiteboard = isWhiteboardPath(widget.path)
          ? await WhiteboardVersions.read(older, newer)
          : null;
      if (!mounted) return;
      setState(() {
        _whiteboard = whiteboard?.comparison;
        _oldText = older;
        _newText = newer;
      });
    } on Object catch (error) {
      const AppLogger(name: 'history').error(
        'compare "${widget.path}" '
        'v${widget.older.number} v${widget.newer.number}: $error',
      );
      if (mounted) setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = widget.now();
    final title =
        '${historyWhen(widget.older.savedAt, now)} → '
        '${historyWhen(widget.newer.savedAt, now)}';
    final window = widget.window;
    final custom = window != null && window.customTitleBar;
    final oldText = _oldText;
    final newText = _newText;
    return Scaffold(
      appBar: custom
          ? PreferredSize(
              preferredSize: const Size.fromHeight(38),
              child: SlimTitleBar(
                title: '$title · ${p.basename(widget.path)}',
                window: window,
                leading: BackButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
            )
          : AppBar(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title),
                  Text(
                    AppStrings.historyCompareVersionsSubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
      body: _error != null
          ? Center(child: Text(AppStrings.historyLoadFailed))
          : oldText == null || newText == null
          ? const Center(child: CircularProgressIndicator())
          : _whiteboard != null
          ? WhiteboardCompareView(
              key: const Key('history-whiteboard-compare'),
              comparison: _whiteboard!,
            )
          : DiffView(
              key: const Key('history-versions-diff'),
              oldText: oldText,
              newText: newText,
              compute: widget.compute,
              padding: const EdgeInsets.only(bottom: 16),
            ),
    );
  }
}
