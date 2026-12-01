/// The row that names a folder of the library and opens the app's own
/// folder picker on it — the one place a flow asks "into which folder?"
/// (the conversions of a web page, #1293, and the exports, #24).
library;

import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/folder_picker.dart';
import 'package:niman/src/ui/strings.dart';

/// Asks which folder of [session]'s library, starting from the
/// library-relative [current] ('' for the top): the library's own picker,
/// titled [title], which can offer the root and make a folder that does not
/// exist yet. Null when it is dismissed, or when no library is open.
Future<String?> pickLibraryFolder(
  BuildContext context,
  LibrarySession session, {
  required String current,
  required String title,
}) async {
  final ops = session.ops;
  if (ops == null) return null;
  final folders = await session.tree.folders();
  if (!context.mounted) return null;
  return await showFolderPicker(
    context,
    title: title,
    folders: folders,
    ops: ops,
    current: current,
    allowRoot: true,
  );
}

/// A row showing the library-relative [folder] ('' reads as the library's
/// root) under a [title], and asking [onPick] for another when tapped.
final class LibraryFolderTile extends StatelessWidget {
  /// Shows [folder] under [title]; [onPick] null offers no other folder,
  /// and [enabled] false greys the row out.
  const new({
    required this.title,
    required this.folder,
    this.onPick,
    this.enabled = true,
    super.key,
  });

  /// What the row says the folder is for.
  final String title;

  /// The folder, library-relative; '' is the top.
  final String folder;

  /// Asks for another folder; null offers none.
  final VoidCallback? onPick;

  /// Whether the row answers a tap.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      enabled: enabled,
      leading: const Icon(Icons.folder_outlined),
      title: Text(title),
      subtitle: Text(folder.isEmpty ? AppStrings.libraryRoot : folder),
      trailing: onPick == null ? null : const Icon(Icons.chevron_right),
      onTap: enabled ? onPick : null,
    );
  }
}
