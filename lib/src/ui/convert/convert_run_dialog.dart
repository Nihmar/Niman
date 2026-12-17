/// What a conversion shows while it runs (#1548): the bar, "12 of 40", the
/// file in hand, and a Stop that keeps what is finished. On a desktop it is
/// the card in the corner that holds nothing (#712), on a phone a dialog.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/convert/convert_runner.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The progress of one run.
final class ConvertRunDialog extends StatefulWidget {
  /// Follows [runner], until [done]; a modal dialog [closeOnDone] pops itself,
  /// a card is taken down by its host.
  const new({
    required this.runner,
    required this.done,
    this.closeOnDone = true,
    super.key,
  });

  /// The run.
  final ConvertRunner runner;

  /// Completes when the run is over.
  final Future<void> done;

  /// Whether the dialog closes itself when the run ends.
  final bool closeOnDone;

  @override
  State<ConvertRunDialog> createState() => _ConvertRunDialogState();
}

final class _ConvertRunDialogState extends State<ConvertRunDialog> {
  @override
  void initState() {
    super.initState();
    unawaited(_watch());
  }

  Future<void> _watch() async {
    try {
      await widget.done;
    } on Object {
      // The flow says what went wrong.
    }
    if (mounted && widget.closeOnDone) _close();
  }

  /// Closes this dialog's own route. The report is put up the moment the run
  /// ends, which can be before this hears of it: it is then on top, and a plain
  /// pop would close it instead.
  void _close() {
    final route = ModalRoute.of(context);
    if (route == null || route.isCurrent) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).removeRoute(route);
    }
  }

  // Back does not close it: a run that goes on with no dialog on screen has no
  // Stop. The dialog closes itself when the work ends.
  @override
  Widget build(BuildContext context) =>
      PopScope(canPop: !widget.closeOnDone, child: _dialog());

  Widget _dialog() => AlertDialog(
    key: const Key('convert-progress'),
    title: Text(AppStrings.convertStart),
    content: ValueListenableBuilder<ConvertProgress>(
      valueListenable: widget.runner.progress,
      builder: (context, progress, _) => _Content(progress),
    ),
    actions: [
      ValueListenableBuilder<ConvertProgress>(
        valueListenable: widget.runner.progress,
        builder: (context, progress, _) => TextButton(
          key: const Key('convert-stop'),
          onPressed: progress.stopping
              ? null
              : () => unawaited(widget.runner.stop()),
          child: Text(
            progress.stopping
                ? AppStrings.convertStopping
                : AppStrings.convertStop,
          ),
        ),
      ),
    ],
  );
}

final class _Content extends StatelessWidget {
  const new(this.progress);

  final ConvertProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // "n of m" says something only past one file; for one, the name of the
    // file in hand is under the bar.
    final text = progress.paused
        ? AppStrings.convertPaused
        : !progress.several
        ? (progress.current.isEmpty ? AppStrings.convertPreparing : null)
        : progress.done == 0 && progress.current.isEmpty
        ? AppStrings.convertPreparing
        : AppStrings.convertProgress(progress.done, progress.total);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LinearProgressIndicator(
          key: const Key('convert-bar'),
          value: progress.fraction,
        ),
        const SizedBox(height: 12),
        if (text != null)
          Semantics(
            liveRegion: true,
            child: Text(text, key: const Key('convert-count')),
          ),
        if (progress.current.isNotEmpty)
          Text(
            p.posix.basename(progress.current.replaceAll(r'\', '/')),
            key: const Key('convert-current'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
