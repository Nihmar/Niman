/// Picking the file a field of a sheet names (#1604): one the library has, or
/// one of the device, copied into its attachments as one dropped on a note is.
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/core/files.dart' show pathInLibrary;
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/ui/dropped_link.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_files.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_note_picker.dart';
import 'package:path/path.dart' as p;

/// Asks for a file under [title] and answers the link the note at [note],
/// library-relative, writes to it; null when it was given up.
///
/// A file brought in by [files] keeps in the link the name it had: the
/// attachments call it by what is in it.
Future<String?> pickSheetFile(
  BuildContext context, {
  required String title,
  required String note,
  required NoteServices services,
  required WhiteboardFiles files,
}) async {
  String? name;
  Future<String?> fromDevice() async {
    final root = files.root();
    final chosen = (await files.chosen()).firstOrNull;
    if (root == null || chosen == null) return null;
    final path = (await files.bring([chosen])).firstOrNull;
    if (path == null) return null;
    if (pathInLibrary(root, chosen) == null) name = p.basename(chosen);
    // Copied in behind the index's back: a press on the link looks there.
    await services.projects?.state.session.wrote(
      root: root,
      files: [p.join(root, p.joinAll(path.split('/')))],
    );
    return path;
  }

  final path = await showWhiteboardNotePicker(
    context,
    findNotes: services.findNotes,
    recent: services.recentFiles,
    exclude: note,
    title: title,
    fromDevice: fromDevice,
  );
  if (path == null) return null;
  final link = await droppedLink(
    path: path,
    note: note,
    linkType: LinkType.wikilink,
    wikiTarget: (path) async =>
        await services.wikilinkSuggester?.targetOf(path) ??
        (path.toLowerCase().endsWith('.md')
            ? p.posix.basenameWithoutExtension(path)
            : p.posix.basename(path)),
    label: name,
  );
  // A picture is named here, not drawn.
  return link.startsWith('!') ? link.substring(1) : link;
}
