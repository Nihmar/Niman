import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/files.dart' show pathInLibrary;
import 'package:niman/src/library/session.dart' show NoteOperations;
import 'package:niman/src/links/mention_reader.dart';
import 'package:niman/src/links/unlinked_mention_reader.dart';
import 'package:niman/src/ui/links_to_note_controller.dart';
import 'package:niman/src/ui/links_to_note_list.dart';
import 'package:niman/src/ui/note_view_handle.dart';
import 'package:niman/src/ui/unlinked_mentions_section.dart';

/// The dock's "Links to this note" (#842), and the phone's sheet of the same:
/// the notes that link to the note shown beside, each with the line it says
/// the link on. A tap opens the note that holds the link.
final class LinksDockPane extends StatefulWidget {
  /// The notes that link to [note], looked up in [links] for the library
  /// rooted at [libraryRoot].
  const new({
    required this.note,
    required this.links,
    required this.libraryRoot,
    required this.onOpenNote,
    this.onOpenNoteAt,
    this.ops,
    this.saveOpen,
    this.onRewritten,
    super.key,
  });

  /// The note shown beside; null when none is open.
  final NoteViewHandle? note;

  /// Where the links are looked up: the open library's.
  final Future<MentionSource?> links;

  /// The library's root, which the note's path is read against.
  final String? libraryRoot;

  /// Opens one of the notes that link here, by its library-relative path.
  final ValueChanged<String> onOpenNote;

  /// Opens a whiteboard that links here on the card that names the note.
  final void Function(String path, String anchor)? onOpenNoteAt;

  /// Writes a link where a note only names this one (#1461); null offers
  /// none.
  final NoteOperations? ops;

  /// Saves the open notes' unsaved edits to disk before one is rewritten.
  final Future<void> Function()? saveOpen;

  /// The notes were rewritten on disk: the open ones re-read their file.
  final VoidCallback? onRewritten;

  @override
  State<LinksDockPane> createState() => _LinksDockPaneState();
}

final class _LinksDockPaneState extends State<LinksDockPane> {
  final LinksToNoteController _controller = LinksToNoteController();
  MentionSource? _source;

  @override
  void initState() {
    super.initState();
    unawaited(_resolve());
    _aim();
  }

  Future<void> _resolve() async {
    final source = await widget.links;
    if (!mounted) return;
    _source = source;
    _aim();
  }

  @override
  void didUpdateWidget(LinksDockPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    _aim();
  }

  /// Points the list at the note beside, in the library's own terms.
  void _aim() {
    final note = widget.note;
    _controller.target(
      _source,
      note == null ? null : pathInLibrary(widget.libraryRoot, note.notePath),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final note = widget.note;
    if (note == null) return const SizedBox.shrink();
    final path = pathInLibrary(widget.libraryRoot, note.notePath);
    // The library's links read both: a source of the notes that link here
    // that cannot find the ones that only name it offers none.
    final unlinked = switch (_source) {
      final UnlinkedMentionSource source => source,
      _ => null,
    };
    return LinksToNoteList(
      controller: _controller,
      onOpenNote: widget.onOpenNote,
      onOpenAt: widget.onOpenNoteAt,
      footer: path == null || unlinked == null
          ? null
          : UnlinkedMentionsSection(
              source: unlinked,
              path: path,
              onOpenNote: widget.onOpenNote,
              ops: widget.ops,
              saveOpen: widget.saveOpen,
              onRewritten: widget.onRewritten,
            ),
    );
  }
}
