import 'package:flutter/material.dart';
import 'package:niman/src/journal/journal_pattern.dart';
import 'package:niman/src/journal/journal_settings.dart';
import 'package:niman/src/ui/strings.dart';

/// The entry name, typed, with today's entry shown as it is typed and a
/// name that cannot be one refused before it is saved.
final class JournalEntryNameDialog extends StatefulWidget {
  /// Asks for the name, starting from [initial], of the entries in [folder];
  /// [day] is the one the example is spelled for.
  const new({
    required this.initial,
    required this.folder,
    required this.day,
    super.key,
  });

  /// The name as it is set.
  final String initial;

  /// The entries' folder.
  final String folder;

  /// Today, in the journal's reckoning.
  final DateTime day;

  @override
  State<JournalEntryNameDialog> createState() => _JournalEntryNameDialogState();
}

final class _JournalEntryNameDialogState extends State<JournalEntryNameDialog> {
  late final TextEditingController _field = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  JournalPattern? get _pattern => JournalPattern.tryParse(_field.text.trim());

  void _save() {
    if (_pattern == null) return;
    Navigator.pop(context, _field.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final pattern = _pattern;
    final preview = pattern == null
        ? null
        : JournalSettings(
            folder: widget.folder,
            entryName: pattern.source,
          ).entryPath(widget.day);
    return AlertDialog(
      title: Text(AppStrings.journalEntryNameTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            key: const Key('journal-entry-name-field'),
            controller: _field,
            autofocus: true,
            style: const TextStyle(fontFamily: 'monospace'),
            decoration: InputDecoration(
              helperText: AppStrings.journalEntryNameSubtitle,
              helperMaxLines: 3,
              errorText: pattern == null
                  ? AppStrings.journalEntryNameInvalid
                  : null,
              errorMaxLines: 3,
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _save(),
          ),
          if (preview != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                AppStrings.journalEntryNamePreview(preview),
                key: const Key('journal-entry-name-preview'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.actionCancel),
        ),
        FilledButton(
          key: const Key('journal-entry-name-save'),
          onPressed: pattern == null ? null : _save,
          child: Text(MaterialLocalizations.of(context).saveButtonLabel),
        ),
      ],
    );
  }
}
