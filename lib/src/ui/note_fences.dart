import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/markdown/render/fence_scope.dart';
import 'package:niman/src/ui/note_tasks_host.dart';
import 'package:niman/src/ui/note_todo_blocks.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/views/note_view_blocks.dart';

/// What draws the fences of the note at library-relative [path]: the `todo`
/// ones as lists of tasks (#1152), the `view` ones as the notes they ask for
/// (#1599). One with nothing to be drawn from — the note is outside a library,
/// the Todo feature is off — is the code it is on disk.
Map<String, FenceBuilder> noteFences(
  String? path, {
  required NoteTasksHost? tasks,
  required ProjectSheets? sheets,
  required Features features,
}) => {
  'todo': ?NoteTodoBlocks.forNote(tasks, path, features),
  if (path != null && sheets != null)
    'view': NoteViewBlocks(sheets: sheets, notePath: path),
};
