/// The UI side's answers to a conversion's questions (#1547).
///
/// The link index and the tasks live on the UI isolate, so the conversion's
/// isolate asks, a note at a time, what only they know. The questions are the
/// ones a single note's export answers for itself: where a picture is — in the
/// attachments folder, marked or not — and what a `todo` fence lists now.
library;

import 'package:niman/src/core/logging.dart';
import 'package:niman/src/export/export_sources.dart';
import 'package:niman/src/export/files/convert_messages.dart';
import 'package:niman/src/export/printed_todo_block.dart';
import 'package:niman/src/export/whiteboard_pictures.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:path/path.dart' as p;

const AppLogger _log = AppLogger(name: 'convert');

/// The lists the `todo` fences with the given sources are, for the note at
/// library-relative path `note`.
typedef ConvertTodoBlocks = Future<PrintedTodoBlocks> Function(
  List<String> sources,
  String note,
);

/// Answers the isolate's questions for the library at [root].
///
/// Pictures and cover resolve against [linkSource], as the single note's
/// export resolves them, not against the notes converted. [todoBlocks] asks
/// the tasks (`ExportTodoBlocks.ofSources`); without it a fence is printed as
/// the code it is; without [whiteboards] an embedded one is its words.
ConvertResolver convertResolver({
  required String root,
  LinkSource? linkSource,
  WhiteboardPictures? whiteboards,
  ConvertTodoBlocks? todoBlocks,
}) => (ask) async {
  final notePath = p.joinAll([root, ...ask.note.split('/')]);
  Future<String?> find(String target) async {
    final path = await ExportSources.picturePath(
      target: target,
      notePath: notePath,
      root: root,
      linkSource: linkSource,
      whiteboards: whiteboards,
    );
    if (path == null) {
      _log.warning('picture not found: "$target" in ${ask.note}');
    }
    return path;
  }

  final pictures = <String, String>{};
  for (final target in ask.pictures) {
    final path = await find(target);
    if (path != null) pictures[target] = path;
  }
  final cover = ask.cover;
  return ConvertAnswer(
    pictures: pictures,
    cover: cover == null ? null : await find(cover),
    todo: ask.todo.isEmpty || todoBlocks == null
        ? const <String, PrintedTodoBlock>{}
        : await todoBlocks(ask.todo, ask.note),
  );
};
