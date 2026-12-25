/// Insert template (#1466): a template of the library written at the caret of
/// the open note, its questions asked and its placeholders filled in as when
/// it makes a note.
///
/// What is left out is what only means something for a new note: its
/// frontmatter (`insertableText`), and with it the file directives — name,
/// folder, append, open. `{{title}}` is the open note's name, `{{folder}}` its
/// folder and `{{selection}}` the text the insert replaces, and `{{cursor}}` is
/// where the caret lands.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/templates/counters.dart';
import 'package:niman/src/templates/directives.dart';
import 'package:niman/src/templates/engine.dart';
import 'package:niman/src/templates/insertion.dart';
import 'package:niman/src/ui/note_view_handle.dart';
import 'package:niman/src/ui/shell_template_flow.dart';
import 'package:niman/src/ui/template_form.dart';
import 'package:niman/src/ui/template_picker.dart';
import 'package:path/path.dart' as p;

/// Writes a template into the note on screen.
final class InsertTemplateFlow {
  /// The flow over the shell's template flow, whose picking and reading of
  /// templates it shares.
  const new(this.templates);

  /// The flow that creates notes from templates.
  final ShellTemplateFlow templates;

  /// Asks which template, then what it asks, and writes it at [note]'s caret
  /// in place of its selection; one undo step. Nothing is written when any
  /// of the questions is given up.
  Future<void> run(BuildContext context, NoteViewHandle note) async {
    if (!note.canInsert) return;
    final controller = templates.controller;
    final source = await controller.templateSource;
    if (source == null || !context.mounted) return;
    final entries = await source.templates();
    final folder = await source.folder;
    if (!context.mounted) return;
    // Read before the dialogs: they take the focus, and a selection with it.
    final selected = note.selectedText;
    final chosen = await showTemplatePicker(
      context,
      templates: entries,
      folder: folder,
    );
    if (chosen == null || !context.mounted) return;
    final template = await templates.readTemplate(context, chosen.path, folder);
    if (template == null || !context.mounted) return;
    var answers = <String, String>{};
    final fields = templates.questionsOf(template);
    if (fields.isNotEmpty) {
      final given = await showTemplateForm(
        context,
        fields: fields,
        pickNote: () => templates.pickBacklinkNote(context),
      );
      if (given == null) return;
      answers = given;
    }
    final path = note.notePathInLibrary ?? '';
    final around = await templates.surroundingsOf(
      template,
      answers,
      from: path,
    );
    final inFolder = p.posix.dirname(path) == '.' ? '' : p.posix.dirname(path);
    ({String text, int? caret})? text;
    // The counters are reserved as a creation reserves them, and kept: the
    // number a template hands out is used up by the text it wrote.
    await templates.guard(() async {
      final reserved = await CounterStore.reserve(
        controller.root,
        counterNames(template),
      );
      final rendered = renderTemplateWithCaret(
        template,
        title: p.posix.basenameWithoutExtension(path),
        answers: answers,
        context: TemplateContext(
          parent: around.parent,
          clipboard: around.clipboard,
          selection: selected,
          folder: inFolder,
          project: around.project,
        ),
        counter: reserved?.counter,
      );
      await reserved?.store.save();
      text = insertable(rendered.text, caret: rendered.caret);
    });
    final written = text;
    if (written == null || written.text.isEmpty || !context.mounted) return;
    note.insertAtCaret(written.text);
    // `{{cursor}}`: the caret goes where the template put it, not after it.
    final caret = written.caret;
    final end = note.caretPlace;
    if (caret == null || caret == written.text.length || end == null) return;
    final target = caretAfterInsert(
      written.text,
      caret,
      endLine: end.line,
      endColumn: end.column,
    );
    note.goToLine((line: target.line, column: target.column));
  }
}
