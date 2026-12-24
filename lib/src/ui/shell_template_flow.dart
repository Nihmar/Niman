/// Note creation from a template (#51, T-M4-07): picker, questions,
/// directives, render, file, open. The shell owns the selection state;
/// this flow reads what it needs through callbacks and reports the filed
/// note back, so no setState lives here.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/activity/activity_feed.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/library/new_item_folder.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/templates/counters.dart';
import 'package:niman/src/templates/directives.dart';
import 'package:niman/src/templates/engine.dart';
import 'package:niman/src/templates/includes.dart';
import 'package:niman/src/templates/prompts.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/name_dialog.dart';
import 'package:niman/src/ui/note_picker.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/template_form.dart';
import 'package:niman/src/ui/template_picker.dart';

/// The selection the creation starts from: the selected path, whether it
/// is a folder, and whether the tree (not a note) is on screen.
typedef TemplateOrigin = ({String? selected, bool isDir, bool treeVisible});

/// Creates notes from the library's templates.
final class ShellTemplateFlow {
  /// Creates the flow; the session outlives the shell, the callbacks
  /// read the shell's live state.
  new({
    required this.controller,
    required this.origin,
    required this.newItemRule,
    required this.guard,
    required this.opensPreviewOnly,
    required this.onNoteFiled,
    this.nameInPlace,
  });

  /// Asks for the new note's name in a row of the tree (#712), as
  /// `ShellCreateFlow.nameInPlace` does; null, or a null answer, leaves it
  /// to the dialog.
  final Future<String?>? Function({
    required String folder,
    required bool isDir,
    required String initial,
  })?
  nameInPlace;

  /// The open library's session.
  final LibrarySession controller;

  /// Where the creation starts from (tree or note on screen).
  final TemplateOrigin Function() origin;

  /// Where a note goes when neither the caller nor the template names a
  /// folder: the library's one rule (issue #850).
  final NewItemRule newItemRule;

  /// Serializes mutating flows, reporting errors.
  final Future<void> Function(Future<void> Function() action) guard;

  /// Whether a note opens in preview-only mode.
  final bool Function() opensPreviewOnly;

  /// Reports the filed note: its path, whether the preview shows, and a
  /// template `{{cursor}}` offset for the caret (null when appending).
  final void Function({
    required String path,
    required bool preview,
    required int? caret,
  })
  onNoteFiled;

  /// Creates a note from a template in [parent] (default: where the
  /// library's rule puts new notes), T-M4-07.
  ///
  /// Template first, then name: which template you want is the decision,
  /// and the name often follows from it. The template's text — frontmatter
  /// included — becomes the note's, with its placeholders substituted
  /// against the name just chosen.
  ///
  /// A template that names its own notes (`niman: filename:`, T-TPL-02)
  /// is not asked about: it already answered. The rest of its directives
  /// decide the folder, whether a second use adds to the file instead of
  /// making a new one, and what happens once the note exists.
  Future<void> createFromTemplate(
    BuildContext context, {
    String? parent,
  }) async {
    final source = await controller.templateSource;
    if (source == null || !context.mounted) return;
    final templates = await source.templates();
    final folder = await source.folder;
    if (!context.mounted) return;
    final chosen = await showTemplatePicker(
      context,
      templates: templates,
      folder: folder,
    );
    if (chosen == null || !context.mounted) return;
    await createFrom(
      context,
      path: chosen.path,
      templateName: chosen.name,
      parent: parent,
    );
  }

  /// Creates a note from the template at [path], as [createFromTemplate] does
  /// once one is picked, and answers its path; null when it was given up.
  ///
  /// [title] is its name when it is known already: nothing asks for one. With
  /// [open] false it is filed and the user stays where they are.
  Future<String?> createFrom(
    BuildContext context, {
    required String path,
    required String templateName,
    String? parent,
    String? title,
    bool open = true,
  }) async {
    final source = await controller.templateSource;
    if (source == null) return null;
    final folder = await source.folder;
    if (!context.mounted) return null;
    // The backlink's hint is read now, while the picker still holds the
    // screen: the selection cannot move until it closes, so this is what
    // the form below would read.
    final parentName = parentNoteName(context, templateFolder: folder);
    final template = await readTemplate(context, path, folder);
    if (template == null || !context.mounted) return null;
    // The template's own questions first (T-TPL-03): an answer can name
    // the file and pick the folder, so it has to exist before either is
    // decided.
    final fields = questionsOf(template, parentName: parentName);
    var answers = <String, String>{};
    if (fields.isNotEmpty) {
      if (!context.mounted) return null;
      final given = await showTemplateForm(
        context,
        fields: fields,
        pickNote: () => pickBacklinkNote(context),
      );
      if (given == null) return null;
      answers = given;
    }
    final surroundings = await surroundingsOf(template, answers, from: parent);
    // Read once with no title, only to find out whether the template
    // names the note itself; the real read happens below, once the name
    // is known, so a folder may be built from it. No counter is reserved
    // for this read: a `filename:` holding one is still a filename, so
    // the answer is the same with or without a number.
    final namesItself = readTemplateDirectives(
      template,
      answers: answers,
      context: surroundings,
    ).namesItself;
    var name = title;
    final into = awayFromTemplates(parent ?? newItemRule.folder, folder);
    if (!namesItself && name == null) {
      if (!context.mounted) return null;
      final initial = templateName.split('/').last;
      name =
          await (nameInPlace?.call(
                folder: into,
                isDir: false,
                initial: initial,
              ) ??
              showNameDialog(
                context,
                title: AppStrings.newFromTemplateTitle,
                initial: initial,
              ));
      if (name == null) return null;
    }
    if (!context.mounted) return null;
    return await file(
      context,
      template: template,
      answers: answers,
      surroundings: surroundings,
      name: name,
      folder: into,
      templateName: templateName,
      open: open,
    );
  }

  /// The text of the template at [path], its includes pasted in
  /// (T-TPL-06); null, said in a snackbar, when it cannot be read.
  Future<String?> readTemplate(
    BuildContext context,
    String path,
    String templateFolder,
  ) async {
    final ops = controller.ops!;
    try {
      // Includes first: the pasted text is then read like the rest of the
      // file, so its placeholders are substituted and its own questions
      // join the same form.
      return await expandTemplateIncludes(
        await ops.readNote(path),
        sourcePath: path,
        resolve: (written) => resolveInclude(ops, templateFolder, written),
      );
    } on Object catch (error) {
      const AppLogger(name: 'template')
          .error('reading template "$path" failed: $error');
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(AppStrings.templateOpenFailed)));
      }
      return null;
    }
  }

  /// The questions [template] asks before its note exists (T-TPL-03).
  ///
  /// The backlink joins them as a field of its own when the template
  /// wants one (user, 2026-09-10): the note it points at is a choice, and
  /// the app guessing it from wherever the user happened to be is what
  /// got it wrong. The note on screen, [parentName], is only the
  /// suggestion.
  List<TemplateField> questionsOf(String template, {String parentName = ''}) =>
      [
        if (templateUses(template, 'parent'))
          TemplateField(
            label: parentFieldLabel,
            title: AppStrings.templateFormBacklink,
            kind: TemplateFieldKind.note,
            hint: parentName,
          ),
        ...templateFields(template),
      ];

  /// Where the note is being made from (T-TPL-04), the backlink taken
  /// out of [answers]. The clipboard is read once, here, rather than per
  /// occurrence — two `{{clipboard}}` in one template must not be able to
  /// disagree — and only for a template that asks for it, so using any
  /// other template never reaches into what the user copied. The project is
  /// the one [from] is in — the open note, when it is not given.
  Future<TemplateContext> surroundingsOf(
    String template,
    Map<String, String> answers, {
    String? from,
  }) async => TemplateContext(
    parent: answers.remove(parentFieldLabel) ?? '',
    clipboard: templateUses(template, 'clipboard') ? await clipboardText() : '',
    project: templateUses(template, 'project')
        ? (await libraryProjects(controller))
              .of(from ?? newItemRule.activeNote() ?? '')
              ?.folder
        : null,
  );

  /// Makes the note [template] describes, answered by [answers], and opens
  /// it as the template says.
  ///
  /// [name] null is a template that names its own notes. [folder] is
  /// where the note goes when the template does not say; with
  /// [folderWins] it goes there whatever the template says — a Home
  /// action's own folder (#535). [frontmatter] is set on the note once
  /// rendered, each value a YAML scalar already; [open] false files it
  /// without opening it. [templateName] is what a fault reports. Answers the
  /// note's path, or null when it could not be made.
  Future<String?> file(
    BuildContext context, {
    required String template,
    required Map<String, String> answers,
    required TemplateContext surroundings,
    required String? name,
    required String folder,
    required String templateName,
    bool folderWins = false,
    Map<String, String> frontmatter = const {},
    bool open = true,
  }) async {
    // Per-creation counters (#52, #359, #497): one number per name,
    // reserved on disk once the name is known — never before the name
    // dialog, which the user may still cancel and which used to burn a
    // number. The reservation is persisted before the note exists (a second
    // window has to see it), so a creation that then fails gives it back
    // below. The file is read and written under [guard], where a failure is
    // reported instead of escaping the flow.
    ({CounterStore store, int Function(String name) counter})? reserved;
    var reservedOk = false;
    await guard(() async {
      reserved = await CounterStore.reserve(
        controller.root,
        counterNames(template),
      );
      reservedOk = true;
    });
    if (!reservedOk) return null;
    // The template's own name may hold a counter, so it is read with the
    // numbers reserved.
    final title =
        name ??
        readTemplateDirectives(
          template,
          answers: answers,
          context: surroundings,
          counter: reserved?.counter,
        ).filename!;
    final counters = reserved?.store;
    final counter = reserved?.counter;
    final ops = controller.ops!;
    String? made;
    await guard(() async {
      final directives = readTemplateDirectives(
        template,
        title: title,
        answers: answers,
        context: surroundings,
        counter: counter,
      );
      final target = folderWins ? folder : directives.folder ?? folder;
      // The body is rendered after the folder is settled, which is the
      // only reason `{{folder}}` can answer at all.
      final rendered = renderTemplateWithCaret(
        template,
        title: title,
        answers: answers,
        context: surroundings.withFolder(target),
        counter: counter,
      );
      var content = rendered.text;
      for (final MapEntry(:key, :value) in frontmatter.entries) {
        content = setFrontmatterKey(content, key, value);
      }
      // The frontmatter set above moved the text the caret was counted in.
      final caret = rendered.caret == null
          ? null
          : rendered.caret! + content.length - rendered.text.length;
      // The numbers are on disk before the note exists: one that could not
      // be made gives them back, so the next one does not skip them.
      final row = await CounterStore.whileCreating(counters, () async {
        // The folder as the library spells it (#904).
        final parent = target.isEmpty
            ? target
            : (await ops.ensureFolder(target)).path;
        return directives.append
            ? await ops.appendToNote(resolvePath(parent, '$title.md'), content)
            : await ops.createNote(
                parentPath: parent,
                name: title,
                content: content,
              );
      });
      made = row.path;
      if (!directives.append) ActivityFeed.noteMade(controller.root);
      await counters?.save();
      if (!context.mounted) return;
      // A template whose frontmatter does not parse declares nothing, and
      // used to do it in silence: its questions still appeared, so it
      // looked like it was working while the folder and the name it asked
      // for did nothing (user, 2026-09-10).
      if (directives.error case final reason?) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppStrings.templateFrontmatterInvalid(templateName, reason),
            ),
          ),
        );
      }
      if (!open || directives.open == TemplateOpen.none) {
        // The template filed something away; the user was in the middle
        // of something else and stays there.
        controller.notify();
        return;
      }
      if (opensPreviewOnly()) {
        FocusManager.instance.primaryFocus?.unfocus();
      }
      onNoteFiled(
        path: row.path,
        preview: directives.open == TemplateOpen.preview,
        caret: directives.append ? null : caret,
      );
    });
    return made;
  }

  /// Asks which note a template's `[[{{parent}}]]` should point at, and
  /// answers with the name the link is written under.
  ///
  /// The name, not the path: a wikilink resolves by name, so that is what
  /// goes in the note.
  Future<String?> pickBacklinkNote(BuildContext context) async {
    final path = await showNotePicker(
      context,
      controller: controller,
      title: AppStrings.templateFormPickNote,
    );
    if (path == null) return null;
    final name = path.split('/').last;
    return isMarkdownNote(name) ? name.substring(0, name.length - 3) : name;
  }

  /// Where a template-made note goes when the template did not say, kept
  /// out of [templateFolder].
  ///
  /// Writing a template is exactly when someone tries one out, so the FAB
  /// is often pressed with the template itself open — and the note it
  /// makes must not land among the templates, where it would then be
  /// offered as one. The library root is the honest fallback: the
  /// template said nothing about where to file this, and neither did the
  /// place the user happened to be standing (user, 2026-09-10).
  String awayFromTemplates(String target, String templateFolder) {
    if (templateFolder.isEmpty) return target;
    if (target == templateFolder || isUnder(templateFolder, target)) return '';
    return target;
  }

  /// Finds the template an `{{include:…}}` names (T-TPL-06).
  ///
  /// Tried inside the template folder first, then from the library root,
  /// with the `.md` added when it was left off — a partial lives beside
  /// the templates that use it, and `{{include:_header}}` is what a
  /// person writes.
  Future<({String path, String text})?> resolveInclude(
    NoteOperations ops,
    String templateFolder,
    String written,
  ) async {
    final name = isMarkdownNote(written) ? written : '$written.md';
    final cleaned = name.split('/').where((s) => s.isNotEmpty && s != '..');
    if (cleaned.isEmpty) return null;
    final relative = cleaned.join('/');
    for (final candidate in <String>{
      resolvePath(templateFolder, relative),
      relative,
    }) {
      final row = await ops.find(candidate);
      if (row == null || row.isDir) continue;
      return (path: candidate, text: await ops.readNote(candidate));
    }
    return null;
  }

  /// The name of the note the creation is starting from, without the
  /// `.md`, or empty when it is starting from the tree (T-TPL-04).
  ///
  /// What `{{parent}}` answers, and what makes `[[{{parent}}]]` in a
  /// template a link back to the page the new note was spun out of.
  ///
  /// A selection is not a place. Closing a note leaves it selected so the
  /// tree can highlight it, and on a phone the tree and the note take
  /// turns — so pressing the FAB on the file list is not "coming from"
  /// whatever was open before it. Only a note actually on screen counts
  /// (user, 2026-09-10).
  ///
  /// Never a template either: writing one is done with it open, and
  /// pressing the FAB from there produced `[[Personaggio]]`, a link to the
  /// template itself.
  String parentNoteName(BuildContext context, {String templateFolder = ''}) {
    final from = origin();
    final selected = from.selected;
    if (selected == null || from.isDir) return '';
    final narrow = !isWideShell(context);
    if (narrow && from.treeVisible) return '';
    if (templateFolder.isNotEmpty && isUnder(templateFolder, selected)) {
      return '';
    }
    final name = selected.split('/').last;
    return isMarkdownNote(name) ? name.substring(0, name.length - 3) : name;
  }

  /// The clipboard's text, or empty — including when the platform
  /// refuses it, which some Linux sessions do with no clipboard owner,
  /// and when it simply never answers: a note being created must not be
  /// held up by a clipboard that is somebody else's problem.
  Future<String> clipboardText() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain)
          .timeout(const Duration(seconds: 2), onTimeout: () => null);
      return data?.text ?? '';
    } on Object catch (error) {
      const AppLogger(name: 'shell')
          .debug('clipboard unreadable for a template: $error');
      return '';
    }
  }
}
