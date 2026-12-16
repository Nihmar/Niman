/// The progress of a folder's import (#1295), with the way to stop it: it
/// closes itself when the work ends, however it ends.
library;

import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// How far an import has got: `done` of `total` steps, and the name of the
/// one being written (`what`).
typedef ImportProgress = ({int done, int total, String what});

/// An import's progress, with the way to stop it; it closes itself when it
/// ends, however it ends.
final class ImportProgressDialog extends StatefulWidget {
  /// Follows a conversion: [progress] says how far it is, [done] ends when
  /// it does (with a value or an error), [cancel] asks it to stop.
  /// [reading] is what is said before the first step is known.
  const new({
    required this.progress,
    required this.done,
    required this.cancel,
    required this.reading,
    required this.title,
    super.key,
    this.cancelKey,
  });

  /// Puts the dialog over [context]'s screen, for the conversion whose
  /// [progress], [done] and [cancel] are given: it cannot be dismissed but
  /// by stopping the conversion, and closes itself when that ends.
  static void show(
    BuildContext context, {
    required ValueListenable<ImportProgress?> progress,
    required Future<void> done,
    required Future<void> Function() cancel,
    required String reading,
    required String title,
    Key? key,
    Key? cancelKey,
  }) => unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ImportProgressDialog(
        key: key,
        progress: progress,
        done: done,
        cancel: cancel,
        reading: reading,
        cancelKey: cancelKey,
        title: title,
      ),
    ),
  );

  /// How far the conversion is; null before its first step.
  final ValueListenable<ImportProgress?> progress;

  /// Ends when the conversion does.
  final Future<void> done;

  /// Asks the conversion to stop.
  final Future<void> Function() cancel;

  /// What is said before the first step is known: "Reading the book…".
  final String reading;

  /// The key of the Cancel button.
  final Key? cancelKey;

  /// What the dialog is titled.
  final String title;

  @override
  State<ImportProgressDialog> createState() => _ImportProgressDialogState();
}

final class _ImportProgressDialogState extends State<ImportProgressDialog> {
  @override
  void initState() {
    super.initState();
    unawaited(
      widget.done.then<void>((_) => _close(), onError: (Object _) => _close()),
    );
  }

  /// Closes this dialog's own route. A dialog the caller opened since the
  /// conversion ended — a quick page ends before the first frame draws this
  /// one — is on top of it, and a plain pop would close that one instead.
  void _close() {
    if (!mounted) return;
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
      PopScope(canPop: false, child: _dialog());

  Widget _dialog() => AlertDialog(
    title: Text(widget.title),
    content: ValueListenableBuilder<ImportProgress?>(
      valueListenable: widget.progress,
      builder: (context, progress, _) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LinearProgressIndicator(
            value: progress == null || progress.total == 0
                ? null
                : progress.done / progress.total,
          ),
          const SizedBox(height: 12),
          Text(
            progress == null
                ? widget.reading
                : AppStrings.convertProgress(progress.done, progress.total),
          ),
          if (progress != null)
            Text(
              p.posix.basename(progress.what),
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        key: widget.cancelKey,
        onPressed: () => unawaited(widget.cancel()),
        child: Text(AppStrings.actionCancel),
      ),
    ],
  );
}
