/// The sheet of the open note (#1591), in place of its properties panel when
/// it is of a kind its project's type declares fields for: beside the text
/// where there is room, above it where there is not.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/property_links.dart' show wholeLinkOf;
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/ui/note_frontmatter_head.dart';
import 'package:niman/src/ui/note_links.dart';
import 'package:niman/src/ui/note_view_parts.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/projects/note_sheet_form.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/projects/sheet_actions.dart';
import 'package:niman/src/ui/projects/sheet_file.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_files.dart';
import 'package:path/path.dart' as p;

/// The sheet of the note [NoteViewParts] hold.
final class NoteSheet {
  /// The sheet of the note [parts] hold.
  new(this.parts);

  /// The note view's collaborators.
  final NoteViewParts parts;

  /// How wide the sheet is beside a note.
  static const double width = 296;

  /// How wide a pane is for the sheet to be beside the text: the text keeps
  /// a line one can read.
  static const double besideFrom = width + 480;

  /// The shell's side, or null where there are no projects.
  ProjectSheets? get sheets => parts.view.services.projects;

  /// The note's frontmatter, or null when it has none that can be read.
  String? get _head => frontmatterHeadOf(parts.session.surface?.buffer);

  /// What the open note is in its project, when its type says something of its
  /// kind; null for any other note.
  ProjectNote? get note {
    final path = parts.libraryPath;
    final head = _head;
    if (sheets == null || path == null || head == null) return null;
    return sheets!.state.noteAt(path, frontmatterTypeOf(head));
  }

  /// The note, when it has a sheet: fields declared, and nothing at fault.
  ProjectNote? get _withSheet => switch (note) {
    final note? when note.fault == null => note,
    _ => null,
  };

  /// Whether the pane on stage shows properties at all, by the library's own
  /// settings.
  bool get _wanted {
    final view = parts.view;
    return view.options.frontmatterPanel &&
        !view.zen &&
        (NoteViewParts.previewIn(view) ||
            NoteViewParts.wysiwygIn(view) ||
            view.options.frontmatterPanelInSource);
  }

  /// Whether the sheet stands beside the text in a pane [paneWidth] wide.
  bool besideIn(double paneWidth) =>
      paneWidth >= besideFrom &&
      _wanted &&
      (sheets?.open.value ?? false) &&
      _withSheet != null;

  /// The sheet above the text, or null when the note has none: its panel is
  /// the plain one.
  Widget? above() => _withSheet == null
      ? null
      : Builder(
          builder: (context) => NoteSheetPlace.besideOf(context)
              ? const SizedBox.shrink()
              : _boxed(context),
        );

  Widget _boxed(BuildContext context) {
    final theme = Theme.of(context);
    final open = sheets!.open.value;
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 20),
      child: Container(
        key: const Key('note-sheet-above'),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(
            alpha: 0.22,
          ),
          border: Border.all(color: theme.colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(9),
        ),
        padding: EdgeInsets.fromLTRB(12, 4, 12, open ? 8 : 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [_header(context), if (open) _form(pictureHeight: 140)],
        ),
      ),
    );
  }

  /// The sheet beside the text.
  Widget beside(BuildContext context) => Container(
    key: const Key('note-sheet-beside'),
    width: width,
    decoration: BoxDecoration(
      border: BorderDirectional(
        end: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
    ),
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [_header(context), _form(pictureHeight: 220)],
      ),
    ),
  );

  Widget _header(BuildContext context) {
    final theme = Theme.of(context);
    final open = sheets!.open.value;
    final template = _withSheet?.templatePath;
    return InkWell(
      key: const Key('note-sheet-toggle'),
      borderRadius: BorderRadius.circular(7),
      onTap: () => sheets!.open.value = !open,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: thumbDense(theme) ? 9 : 5),
        child: Row(
          children: [
            Icon(
              open ? Icons.expand_more : Icons.chevron_right,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                (template == null
                        ? ''
                        : p.posix.basenameWithoutExtension(template))
                    .toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _form({required double pictureHeight}) => ValueListenableBuilder(
    valueListenable: parts.deadLinks,
    builder: (context, dead, _) {
      final note = _withSheet;
      final head = _head;
      if (note == null || head == null) return const SizedBox.shrink();
      return FutureBuilder<List<NamingNotes>>(
        future: sheets!.state.namingOf(note.project, parts.libraryPath!),
        builder: (context, naming) => FutureBuilder<ProjectCalendars>(
          future: sheets!.state.calendarsOf(note.project),
          builder: (context, calendars) => NoteSheetForm(
            head: head,
            fields: note.declaration.fields,
            pictureHeight: pictureHeight,
            naming: naming.data ?? const [],
            bookOf: (path) => sheets!.state.bookOf(note.project, path),
            onOpenNote: (path) =>
                parts.view.services.onOpenNote?.call(path, null),
            actions: SheetActions(
              onSet: parts.frontmatter.applyFieldEdit,
              onRemove: (key) => parts.frontmatter.applyFieldEdit(key, null),
              onOpenLink: _openLink,
              pickLink: (context, field) =>
                  sheets!.pickLink(context, note.project, field),
              pickPicture: _pickPicture,
              pickFile: _pickFile,
              findPicture: _findPicture,
              deadLinks: dead,
              calendars: calendars.data,
              onNewCalendar: () =>
                  unawaited(sheets!.newCalendar(context, note.project)),
            ),
          ),
        ),
      );
    },
  );

  void _openLink(BuildContext context, String text) {
    final targets = parts.links.targets();
    unawaited(switch (wholeLinkOf(text)) {
      WikiLink(:final ref) => openWiki(context, ref, targets),
      MarkdownLink(:final href) => openHref(context, href, targets),
      null => Future<void>.value(),
    });
  }

  /// Picks a picture of the device and copies it into the library, as the
  /// Image command does.
  Future<String?> _pickPicture() async {
    final root = parts.commands.libraryRoot();
    if (root == null) return null;
    final source = await parts.commands.pickImage();
    if (source == null) return null;
    return await parts.commands.importImage(root, source);
  }

  Future<String?> _pickFile(BuildContext context, ProjectField field) =>
      pickSheetFile(
        context,
        title: field.label,
        note: parts.libraryPath!,
        services: parts.view.services,
        files: WhiteboardFiles(
          root: parts.commands.libraryRoot,
          services: () => parts.view.services,
          attachmentsFolder: () => parts.view.options.attachmentsFolder,
          messenger: () =>
              context.mounted ? ScaffoldMessenger.maybeOf(context) : null,
        ),
      );

  Future<String?> _findPicture(String value) =>
      parts.links.resolveEmbed(switch (wholeLinkOf(value)) {
        WikiLink(:final ref) => ref.target,
        MarkdownLink(:final href) => href,
        null => value,
      });

  /// What is wrong with the note's kind, over its plain properties; null when
  /// nothing is.
  Widget? fault() {
    final note = this.note;
    final fault = note?.fault;
    if (note == null || fault == null) return null;
    return Builder(
      builder: (context) {
        final theme = Theme.of(context);
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Row(
            key: const Key('note-sheet-fault'),
            children: [
              Icon(
                Icons.info_outline,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  switch (fault) {
                    ProjectFieldsFault.missing => AppStrings.sheetNoTemplate(
                      note.kind,
                    ),
                    ProjectFieldsFault.broken => AppStrings.sheetBrokenTemplate,
                  },
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (note.templatePath case final template?)
                TextButton(
                  key: const Key('note-sheet-template'),
                  onPressed: () =>
                      parts.view.services.onOpenNote?.call(template, null),
                  child: Text(AppStrings.sheetOpenTemplate),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Whether the sheet of the note under it stands beside its text.
final class NoteSheetPlace extends InheritedWidget {
  /// Says so to [child].
  const new({required this.beside, required super.child, super.key});

  /// Whether it is beside the text.
  final bool beside;

  /// Whether the sheet is beside the text of the note [context] is in.
  static bool besideOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NoteSheetPlace>()?.beside ??
      false;

  @override
  bool updateShouldNotify(NoteSheetPlace old) => old.beside != beside;
}

/// The panes of a note with its sheet beside them, where there is one and
/// there is room for it.
final class NoteSheetFrame extends StatefulWidget {
  /// The frame round [child], the panes of the note [parts] hold.
  const new({required this.parts, required this.child, super.key});

  /// The note view's collaborators.
  final NoteViewParts parts;

  /// The panes.
  final Widget child;

  @override
  State<NoteSheetFrame> createState() => _NoteSheetFrameState();
}

final class _NoteSheetFrameState extends State<NoteSheetFrame> {
  Listenable? _changes;

  @override
  void initState() {
    super.initState();
    if (widget.parts.sheet.sheets case final sheets?) {
      _changes = Listenable.merge([sheets.state, sheets.open])
        ..addListener(_changed);
    }
  }

  @override
  void dispose() {
    _changes?.removeListener(_changed);
    super.dispose();
  }

  /// The projects changed, or the sheets were folded: the head over the text
  /// is the view's to draw again.
  void _changed() => widget.parts.update(() {});

  @override
  Widget build(BuildContext context) {
    if (_changes == null) return widget.child;
    final sheet = widget.parts.sheet;
    return LayoutBuilder(
      builder: (context, constraints) {
        final beside = sheet.besideIn(constraints.maxWidth);
        // The same row with the sheet and without it: the note under it is
        // not built again when it comes and goes.
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (beside) sheet.beside(context),
            Expanded(
              key: const ValueKey('note-panes'),
              child: NoteSheetPlace(beside: beside, child: widget.child),
            ),
          ],
        );
      },
    );
  }
}
