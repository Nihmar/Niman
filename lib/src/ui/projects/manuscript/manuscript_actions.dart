/// What the Manuscript does to its note (#1592): each action one edit of the
/// text the note has when it is done, so one action is one undo step.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/frontmatter/note_kind.dart';
import 'package:niman/src/kanban/card_edits.dart' as cards;
import 'package:niman/src/kanban/column_edits.dart' as columns;
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/projects/chapter_edits.dart' as chapters;
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/manuscript.dart';
import 'package:niman/src/projects/project_sections.dart';
import 'package:niman/src/ui/projects/manuscript/manuscript_scenes.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/strings.dart';

/// The actions over the manuscript [host] holds.
final class ManuscriptActions {
  /// The actions; [sheets] and [project] are null for a manuscript in no
  /// project, whose scenes can be moved and not made.
  const new({
    required this.manuscript,
    required this.host,
    required this.sheets,
    required this.project,
  });

  /// The manuscript on screen.
  final Manuscript manuscript;

  /// The note's window.
  final NoteKindHost host;

  /// The projects of the library.
  final ProjectSheets? sheets;

  /// The project it is in.
  final Project? project;

  /// Applies [edit] unless the note moved on since it was drawn: its places
  /// would name other lines.
  bool _apply(String Function(String text) edit) {
    final text = manuscript.board.render();
    if (host.text != text) return false;
    final next = edit(text);
    if (next == text) return false;
    host.applyEdit(next);
    return true;
  }

  /// Opens [scene]: its note, or the offer to make the one that is gone.
  void open(BuildContext context, SceneEntry scene) {
    switch (scene.line?.link) {
      case WikiLink():
        final text = scene.line!.text;
        host.openWikiLink(
          context,
          text.substring(text.indexOf('[[') + 2, text.length - 2),
        );
      case MarkdownLink(:final href):
        host.openLink(context, href);
      case null:
        if (scene.note case final note?) sheets?.openNote(note.path);
    }
  }

  /// Moves an item to be item [index] of [chapter].
  bool move(ManuscriptLine line, int chapter, int index) => _apply(
    (text) => cards.moveCard(
      text,
      fromColumn: line.chapter,
      fromCard: line.index,
      toColumn: chapter,
      toIndex: index,
    ),
  );

  /// Takes an item out of the book; the note of a scene stays.
  bool takeOut(ManuscriptLine line) =>
      _apply((text) => cards.deleteCard(text, line.chapter, line.index));

  /// Makes a scene called [title] from its template, and its line at the end
  /// of [chapter].
  Future<void> addScene(BuildContext context, int chapter, String title) async {
    final sheets = this.sheets;
    final project = this.project;
    if (sheets == null || project == null) return;
    final name = manuscript.chapters[chapter].name;
    final template = (await sheets.state.templatesOf(project))
        .where((template) => template.type == sceneNoteType)
        .firstOrNull;
    if (!context.mounted) return;
    if (template == null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(AppStrings.sheetNoTemplate(sceneNoteType))),
      );
      return;
    }
    final path = await sheets.make(context, project, template, title);
    if (path == null) return;
    await _write(await sheets.linkTo(path), chapter, name: name);
  }

  /// Puts the scene [entry], in no chapter, in [chapter]: at [index], or at
  /// its end.
  Future<void> place(SceneEntry entry, int chapter, {int? index}) async {
    final note = entry.note;
    if (note == null || sheets == null) return;
    await _write(
      await sheets!.linkTo(note.path),
      chapter,
      name: manuscript.chapters[chapter].name,
      index: index,
    );
  }

  /// Writes the line of a scene. The note may have changed while the scene was
  /// made: the chapter is then the one of that [name], and the place its end.
  Future<void> _write(
    String link,
    int chapter, {
    required String name,
    int? index,
  }) async {
    final text = host.text;
    final now = Manuscript.of(text).chapters;
    final at = _placeOf(now, chapter, name);
    if (at < 0) return;
    var to = at == chapter ? index : null;
    if (to != null && to > now[at].lines.length) to = null;
    host.applyEdit(cards.addCard(text, at, link, index: to, box: false));
  }

  /// Where the chapter called [name], once the one at [at], is among [now]; -1
  /// when it is gone.
  static int _placeOf(List<ManuscriptChapter> now, int at, String name) =>
      at < now.length && now[at].name == name
      ? at
      : now.indexWhere((chapter) => chapter.name == name);

  /// Adds a chapter at the end, of the note as it is once the name is typed.
  void addChapter(String name) =>
      host.applyEdit(columns.addColumn(host.text, name));

  /// Renames [chapter], wherever it is once the name is typed.
  void renameChapter(int chapter, String name) {
    final text = host.text;
    final at = _placeOf(
      Manuscript.of(text).chapters,
      chapter,
      manuscript.chapters[chapter].name,
    );
    if (at >= 0) host.applyEdit(columns.renameColumn(text, at, name));
  }

  /// Deletes [chapter] and its lines; its scenes are then in no chapter.
  bool deleteChapter(int chapter) =>
      _apply((text) => columns.deleteColumn(text, chapter));

  /// Moves [chapter] next to [to].
  bool moveChapter(int chapter, int to, {required bool after}) =>
      _apply((text) => chapters.moveChapter(text, chapter, to, after: after));

  /// Whether [chapter] has a place a step [later] or earlier.
  bool canStep(int chapter, {required bool later}) =>
      later ? chapter < manuscript.chapters.length - 1 : chapter > 0;

  /// Moves [chapter] a step in the book. Across the start of a part it stays
  /// where it is in the order and changes part.
  bool stepChapter(int chapter, {required bool later}) {
    if (!canStep(chapter, later: later)) return false;
    final to = later ? chapter + 1 : chapter - 1;
    final all = manuscript.chapters;
    final samePart = all[chapter].part == all[to].part;
    return moveChapter(chapter, to, after: later == samePart);
  }
}
