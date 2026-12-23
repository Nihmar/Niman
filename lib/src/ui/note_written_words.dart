import 'package:niman/src/activity/activity_feed.dart';
import 'package:niman/src/markdown/source_edit.dart';
import 'package:niman/src/markdown/surface_controller.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/note_view_parts.dart';
import 'package:path/path.dart' as p;

/// Follows [edit] in the word count of the note on [surface], and tells the
/// activity record the words written with it (#1576) when [view] shows a note
/// of the library: not the lines of a `todo.txt`.
///
/// Before the revision moves: the count follows the edit's own lines, which
/// is the whole point of keeping it per line.
void followWords(
  NoteView view,
  MarkdownSurfaceController? surface,
  SourceEdit edit,
) {
  if (surface == null) return;
  final words = surface.countEdit(edit);
  final root = view.services.libraryRoot;
  if (words == 0 || root == null || NoteViewParts.plainTextIn(view)) return;
  if (!p.isWithin(root, view.path)) return;
  ActivityFeed.tell(WordsWritten(root, words));
}
