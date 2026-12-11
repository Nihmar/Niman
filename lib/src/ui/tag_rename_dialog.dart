import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/library/note_rewrites.dart';
import 'package:niman/src/search/tag_rename.dart';
import 'package:niman/src/ui/strings.dart';

/// Runs the rename to [to], telling `progress` how many of the notes have
/// been gone through.
typedef TagRenameRun = Future<RewriteReport> Function(
  String to,
  void Function(int done, int total) progress,
);

/// What the dialog did: the tag it renamed to, and the rewrite's report.
typedef TagRenamed = ({String to, RewriteReport report});

/// The dialog that renames or merges a tag (#1459): the new name, how many
/// notes the rewrite will touch, and — when the new name is a tag already —
/// that the two are merged. Once confirmed it stays up as a progress bar
/// until the rewrite is done, and resolves to what it did; null when
/// cancelled.
Future<TagRenamed?> showTagRenameDialog(
  BuildContext context, {
  required String tag,
  required int notes,
  required Set<String> existing,
  required TagRenameRun run,
}) => showDialog<TagRenamed>(
  context: context,
  barrierDismissible: false,
  builder: (context) =>
      _TagRenameDialog(tag: tag, notes: notes, existing: existing, run: run),
);

final class _TagRenameDialog extends StatefulWidget {
  const new({
    required this.tag,
    required this.notes,
    required this.existing,
    required this.run,
  });

  final String tag;
  final int notes;
  final Set<String> existing;
  final TagRenameRun run;

  @override
  State<_TagRenameDialog> createState() => _TagRenameDialogState();
}

final class _TagRenameDialogState extends State<_TagRenameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.tag,
  );

  /// How far the rewrite has come, or null while the name is being asked.
  double? _progress;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// The tag the field names, or null when it names none.
  String? get _target => validTagName(_controller.text);

  /// Whether the field can be confirmed: a tag, other than this one.
  bool get _ready => _target != null && _target != widget.tag;

  /// Whether the new name is a tag in use, so the rename is a merge.
  bool get _merges => _ready && widget.existing.contains(_target);

  Future<void> _submit() async {
    final to = _target;
    if (to == null || !_ready || _progress != null) return;
    setState(() => _progress = 0);
    final RewriteReport report;
    try {
      report = await widget.run(to, (done, total) {
        if (mounted) setState(() => _progress = total == 0 ? 1 : done / total);
      });
    } on Object {
      // The dialog does not stay up over a rewrite that is not running.
      if (mounted) Navigator.pop(context);
      rethrow;
    }
    if (mounted) Navigator.pop(context, (to: to, report: report));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final busy = _progress != null;
    final invalid = _controller.text.trim().isNotEmpty && _target == null;
    return AlertDialog(
      title: Text(AppStrings.tagRenameTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            key: const Key('tag-rename-field'),
            controller: _controller,
            autofocus: true,
            enabled: !busy,
            decoration: InputDecoration(
              labelText: AppStrings.tagRenameField,
              prefixText: '#',
              errorText: invalid ? AppStrings.tagRenameInvalid : null,
              errorMaxLines: 3,
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => unawaited(_submit()),
          ),
          const SizedBox(height: 12),
          if (busy)
            LinearProgressIndicator(
              key: const Key('tag-rename-progress'),
              value: _progress,
            )
          else ...[
            Text(
              AppStrings.tagRenameCount(widget.notes),
              key: const Key('tag-rename-count'),
              style: theme.textTheme.bodyMedium,
            ),
            if (_merges)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  AppStrings.tagRenameMerge(_target!),
                  key: const Key('tag-rename-merge'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: busy ? null : () => Navigator.pop(context),
          child: Text(AppStrings.actionCancel),
        ),
        FilledButton(
          key: const Key('tag-rename-confirm'),
          onPressed: _ready && !busy ? () => unawaited(_submit()) : null,
          child: Text(
            _merges ? AppStrings.tagRenameMergeAction : AppStrings.actionRename,
          ),
        ),
      ],
    );
  }
}
