import 'package:niman/src/core/files.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:path/path.dart' as p;

/// Whether [view] holds a template: a note of the library's template folder,
/// whose `{{…}}` commands the source colours.
bool isTemplateNote(NoteView view) {
  final root = view.services.libraryRoot;
  final folder = view.options.templateFolder;
  if (root == null || folder == null || folder.isEmpty) return false;
  if (!p.isWithin(root, view.path)) return false;
  return isUnder(folder, relPath(view.path, root));
}
