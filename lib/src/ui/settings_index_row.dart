import 'package:flutter/material.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/convert/convert_ui.dart';
import 'package:niman/src/ui/settings_index_work.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';

/// A row that reads the notes into the index again: *Re-index now* and
/// *Rebuild the index* (#493).
///
/// The row cannot be tapped while its work runs ([SettingsIndexWork]), so a
/// second tap cannot tear down and delete the fresh index the first is
/// building, nor start a second reading over the first. How it ended is said
/// wherever the user is by then.
final class SettingsIndexRow extends StatelessWidget {
  /// The row [title], which runs [run].
  const new({
    required this.controller,
    required this.row,
    required this.icon,
    required this.title,
    required this.description,
    required this.failure,
    required this.run,
    super.key,
  });

  /// The library whose index it is.
  final LibrarySession controller;

  /// Which of the rows it is.
  final Key row;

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

  Future<void> _run(BuildContext context) async {
    final ui = ConvertUi(context);
    try {
      await SettingsIndexWork.shared.run(controller, row, run);
      ui.say(AppStrings.reindexDone);
    } on Object catch (error) {
      const AppLogger(name: 'settings').error('$failure: $error');
      ui.say(AppStrings.reindexFailed);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: SettingsIndexWork.shared,
    builder: (context, _) {
      final busy = SettingsIndexWork.shared.runs(controller, row);
      return SettingsRowFrame(
        title: title,
        description: description,
        onTap: busy ? null : () => _run(context),
        // As large running as not: the row under it stays where it is.
        trailing: SizedBox.square(
          dimension: 24,
          child: busy
              ? const Padding(
                  padding: EdgeInsets.all(2),
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  icon,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
        ),
      );
    },
  );
}
