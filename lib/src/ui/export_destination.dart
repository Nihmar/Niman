/// Where an export goes (#24): outside the app, through the system's own
/// dialogs, or into a folder of the open library.
///
/// The answer ([ExportDestination]), the two choices and the folder they
/// share ([ExportDestinationChoice]), and the dialog that asks them
/// ([showExportDestinationDialog]) — the choice is a widget of its own so
/// another dialog can carry it.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/library_folder_tile.dart';
import 'package:niman/src/ui/strings.dart';

/// Asks for another folder of the library, from the library-relative
/// `current`; null when the picker is dismissed.
typedef PickLibraryFolder = Future<String?> Function(String current);

/// Where an export is written.
sealed class ExportDestination {
  const new();

  /// The destination a choice made: the library's [folder] when
  /// [intoLibrary], outside the app when not.
  static ExportDestination choose({
    required bool intoLibrary,
    required String folder,
  }) => intoLibrary ? ExportIntoLibrary(folder) : const ExportOutside();
}

/// Where the user picks, with the system's dialog (the save dialog for a
/// note, the folder picker for a folder; SAF on Android).
final class ExportOutside extends ExportDestination {
  /// The destination outside the app.
  const new();
}

/// A folder of the open library.
final class ExportIntoLibrary extends ExportDestination {
  /// The destination [folder], library-relative; '' is the top.
  const new(this.folder);

  /// The folder the file is written into.
  final String folder;
}

/// The two places an export can go, and — for the library — the folder:
/// controlled, it holds no state of its own.
final class ExportDestinationChoice extends StatelessWidget {
  /// Shows the choice [intoLibrary] and the library-relative [folder];
  /// [pickFolder] asks for another one.
  const new({
    required this.intoLibrary,
    required this.folder,
    required this.onIntoLibrary,
    required this.onFolder,
    required this.pickFolder,
    super.key,
  });

  /// Whether the file goes into the library rather than outside the app.
  final bool intoLibrary;

  /// The folder it goes into, library-relative; '' is the top.
  final String folder;

  /// The user chose outside the app (false) or the library (true).
  final ValueChanged<bool> onIntoLibrary;

  /// The user picked another folder.
  final ValueChanged<String> onFolder;

  /// Asks for another folder of the library.
  final PickLibraryFolder pickFolder;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RadioGroup<bool>(
          groupValue: intoLibrary,
          onChanged: (value) {
            if (value != null) onIntoLibrary(value);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<bool>(
                key: const Key('export-destination-outside'),
                value: false,
                contentPadding: EdgeInsets.zero,
                title: Text(AppStrings.exportDestinationOutside),
                subtitle: Text(AppStrings.exportDestinationOutsideDetail),
              ),
              RadioListTile<bool>(
                key: const Key('export-destination-library'),
                value: true,
                contentPadding: EdgeInsets.zero,
                title: Text(AppStrings.exportDestinationLibrary),
                subtitle: Text(AppStrings.exportDestinationLibraryDetail),
              ),
            ],
          ),
        ),
        LibraryFolderTile(
          key: const Key('export-destination-folder'),
          title: AppStrings.convertInto,
          folder: folder,
          enabled: intoLibrary,
          onPick: () async {
            final picked = await pickFolder(folder);
            if (picked != null) onFolder(picked);
          },
        ),
      ],
    );
  }
}

/// Asks where [what] — a line naming the export, its format and what is
/// exported — goes, starting from the library-relative [folder] for the
/// library; null when the dialog is dismissed. Outside the app is the
/// choice to start with.
Future<ExportDestination?> showExportDestinationDialog(
  BuildContext context, {
  required String what,
  required String folder,
  required PickLibraryFolder pickFolder,
}) => showDialog<ExportDestination>(
  context: context,
  builder: (context) => _ExportDestinationDialog(
    what: what,
    folder: folder,
    pickFolder: pickFolder,
  ),
);

final class _ExportDestinationDialog extends StatefulWidget {
  const new({
    required this.what,
    required this.folder,
    required this.pickFolder,
  });

  final String what;
  final String folder;
  final PickLibraryFolder pickFolder;

  @override
  State<_ExportDestinationDialog> createState() =>
      _ExportDestinationDialogState();
}

final class _ExportDestinationDialogState
    extends State<_ExportDestinationDialog> {
  bool _intoLibrary = false;
  late String _folder = widget.folder;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      key: const Key('export-destination-dialog'),
      title: Text(AppStrings.exportTitle),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.what,
            key: const Key('export-destination-what'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          ExportDestinationChoice(
            intoLibrary: _intoLibrary,
            folder: _folder,
            onIntoLibrary: (value) => setState(() => _intoLibrary = value),
            onFolder: (value) {
              if (mounted) setState(() => _folder = value);
            },
            pickFolder: widget.pickFolder,
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const Key('export-destination-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppStrings.actionCancel),
        ),
        FilledButton(
          key: const Key('export-destination-start'),
          onPressed: () => Navigator.of(context).pop(
            ExportDestination.choose(
              intoLibrary: _intoLibrary,
              folder: _folder,
            ),
          ),
          child: Text(AppStrings.exportTitle),
        ),
      ],
    );
  }
}
