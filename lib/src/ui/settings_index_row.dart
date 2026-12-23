import 'package:flutter/material.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';

/// A row that reads the notes into the index again: *Re-index now* and
/// *Rebuild the index* (#493).
///
/// It carries its own busy state: the row cannot be tapped while its work
/// runs, so a second tap cannot tear down and delete the fresh index the first
/// is building, nor start a second reading over the first.
final class SettingsIndexRow extends StatefulWidget {
  /// The row [title], which runs [run].
  const new({
    required this.icon,
    required this.title,
    required this.description,
    required this.failure,
    required this.run,
    super.key,
  });

  /// What the work is, at the row's end.
  final IconData icon;

  /// The row's name.
  final String title;

  /// What the work does to the notes, and when to choose it.
  final String description;

  /// What the log says before the error, when [run] fails.
  final String failure;

  /// The work.
  final Future<void> Function() run;

  @override
  State<SettingsIndexRow> createState() => _SettingsIndexRowState();
}

final class _SettingsIndexRowState extends State<SettingsIndexRow> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    try {
      await widget.run();
      _say(AppStrings.reindexDone);
    } on Object catch (error) {
      const AppLogger(name: 'settings').error('${widget.failure}: $error');
      _say(AppStrings.reindexFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _say(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => SettingsRowFrame(
    title: widget.title,
    description: widget.description,
    onTap: _busy ? null : _run,
    // As large running as not: the row under it stays where it is.
    trailing: SizedBox.square(
      dimension: 24,
      child: _busy
          ? const Padding(
              padding: EdgeInsets.all(2),
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(widget.icon),
    ),
  );
}
