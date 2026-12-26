/// The fields of a note, changed from its card on a whiteboard (#1618): the
/// form of the note's sheet, over a note that is not open.
///
/// A field is written in the note at once, the way a rename rewrites a link:
/// what an open tab of it has not saved is saved first, and the text it
/// replaces is in the note's history.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/links/embed_path.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/property_links.dart' show wholeLinkOf;
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/ui/note_frontmatter_head.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/projects/note_sheet_form.dart';
import 'package:niman/src/ui/projects/sheet_actions.dart';
import 'package:niman/src/ui/projects/sheet_file.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_open.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_workings.dart';
import 'package:path/path.dart' as p;

/// Shows the fields of [note], the project's note [typed], over the
/// whiteboard [open]: a dialog, and a sheet on a phone.
Future<void> showWhiteboardCardFields(
  BuildContext context, {
  required WhiteboardWorkings open,
  required TypedNote typed,
  required ProjectNote note,
}) {
  final fields = WhiteboardCardFields(open: open, typed: typed, note: note);
  if (thumbDense(Theme.of(context))) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.8,
          ),
          child: fields,
        ),
      ),
    );
  }
  return showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400, maxHeight: 640),
        child: fields,
      ),
    ),
  );
}

/// The form over the note's text as the library has it.
final class WhiteboardCardFields extends StatefulWidget {
  /// The fields of [typed].
  const new({
    required this.open,
    required this.typed,
    required this.note,
    super.key,
  });

  /// The whiteboard.
  final WhiteboardWorkings open;

  /// The note.
  final TypedNote typed;

  /// What it is in its project.
  final ProjectNote note;

  @override
  State<WhiteboardCardFields> createState() => _WhiteboardCardFieldsState();
}

final class _WhiteboardCardFieldsState extends State<WhiteboardCardFields> {
  String? _head;
  List<NamingNotes> _naming = const [];
  bool _gone = false;

  /// The edits, one after another: each is made on the text the one before
  /// left.
  Future<void> _last = Future.value();

  String get _path => widget.typed.path;

  @override
  void initState() {
    super.initState();
    unawaited(_read());
  }

  Future<void> _read() async {
    final sheets = widget.open.adding.ask.services().projects;
    if (sheets == null) return;
    String? head;
    try {
      head = _headOf(await sheets.state.session.ops!.readNote(_path));
    } on Object {
      head = null;
    }
    final naming = await sheets.state.namingOf(widget.note.project, _path);
    if (!mounted) return;
    setState(() {
      _head = head;
      _gone = head == null;
      _naming = naming;
    });
  }

  String _absolute(String root) => p.join(root, p.joinAll(_path.split('/')));

  static String? _headOf(String text) =>
      frontmatterHeadOf(SourceBuffer.fromText(text));

  void _edit(String key, String? value) {
    _last = _last.then((_) async {
      final services = widget.open.adding.ask.services();
      final sheets = services.projects;
      if (sheets == null) return;
      String? head;
      final written = await sheets.edit(_path, (path, text) {
        final next = value == null
            ? removeFrontmatterKey(text, key)
            : setFrontmatterKey(text, key, value);
        head = _headOf(next);
        return next == text ? null : next;
      }, flushOpen: services.unsavedTracker?.saveAll);
      if (written && services.libraryRoot != null) {
        // A tab with the note open looks at its file again.
        services.unsavedTracker?.notifyDiskChanged({
          _absolute(services.libraryRoot!),
        });
      }
      if (!mounted) return;
      if (!written) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            key: const Key('whiteboard-fields-failed'),
            content: Text(AppStrings.audioTranscriptNoteFailed),
          ),
        );
        return;
      }
      setState(() => _head = head ?? _head);
    });
  }

  Future<String?> _pickPicture() async {
    final files = widget.open.adding.files;
    return (await files.bring(await files.chosen())).firstOrNull;
  }

  Future<String?> _findPicture(String value) async {
    final services = widget.open.adding.ask.services();
    final root = services.libraryRoot;
    if (root == null) return null;
    final target = switch (wholeLinkOf(value)) {
      WikiLink(:final ref) => ref.target,
      MarkdownLink(:final href) => href,
      null => value,
    };
    return await resolveEmbedPath(
      target,
      _absolute(root),
      root,
      services.linkSource,
    );
  }

  void _follow(BuildContext context, String link) {
    final open = widget.open;
    final sources = open.sources;
    final services = open.adding.ask.services();
    Navigator.pop(context);
    final at = open.adding.ask.context();
    if (at == null) return;
    switch (wholeLinkOf(link)) {
      case WikiLink():
        final inner = link.trim();
        unawaited(
          openWhiteboardWikiLink(
            at,
            inner.substring(inner.indexOf('[[') + 2, inner.length - 2),
            sources: sources,
            services: services,
          ),
        );
      case MarkdownLink(:final href):
        unawaited(
          openWhiteboardHref(at, href, sources: sources, services: services),
        );
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final head = _head;
    final sheets = widget.open.adding.ask.services().projects;
    return SingleChildScrollView(
      key: const Key('whiteboard-card-fields'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.typed.name,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (_gone)
            Text(AppStrings.whiteboardFileMissing)
          else if (head != null && sheets != null)
            FutureBuilder<ProjectCalendars>(
              future: sheets.state.calendarsOf(widget.note.project),
              builder: (context, calendars) => NoteSheetForm(
                head: head,
                fields: widget.note.declaration.fields,
                naming: _naming,
                bookOf: (path) =>
                    sheets.state.bookOf(widget.note.project, path),
                onOpenNote: (path) {
                  Navigator.pop(context);
                  sheets.openNote(path);
                },
                actions: SheetActions(
                  onSet: _edit,
                  onRemove: (key) => _edit(key, null),
                  onOpenLink: _follow,
                  pickLink: (context, field) =>
                      sheets.pickLink(context, widget.note.project, field),
                  pickPicture: _pickPicture,
                  pickFile: (context, field) => pickSheetFile(
                    context,
                    title: field.label,
                    note: _path,
                    services: widget.open.adding.ask.services(),
                    files: widget.open.adding.files,
                  ),
                  findPicture: _findPicture,
                  calendars: calendars.data,
                  onNewCalendar: () {
                    // The whiteboard's context: this one goes with the dialog.
                    final ask = widget.open.adding.ask;
                    Navigator.pop(context);
                    if (ask.context() case final at?) {
                      unawaited(sheets.newCalendar(at, widget.note.project));
                    }
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
