/// A whiteboard inside a note (#1615): `![[Name.canvas]]` drawn whole and
/// still, a tap opening it.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_read_only_view.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_outline.dart';

/// Draws the whiteboard at an absolute path, and draws it again when the
/// library says its files changed.
final class WhiteboardEmbed extends StatefulWidget {
  /// The whiteboard at [path], whose cards find their files through
  /// [services]; [placeholder] stands in for a file that cannot be read.
  const new({
    required this.path,
    required this.services,
    required this.placeholder,
    this.read = readWhiteboard,
    super.key,
  });

  /// The `.canvas` file's absolute path.
  final String path;

  /// What the library lends.
  final NoteServices services;

  /// The note's own words for the embed.
  final Widget placeholder;

  /// Reads the file; a test gives its own.
  final Future<WhiteboardRead> Function(String path) read;

  /// The shape of the place it takes, the same before and after the file is
  /// read: the text under it does not move.
  static const double aspect = 16 / 10;

  @override
  State<WhiteboardEmbed> createState() => _WhiteboardEmbedState();
}

final class _WhiteboardEmbedState extends State<WhiteboardEmbed> {
  StreamSubscription<void>? _changes;
  WhiteboardDocument? _document;
  bool _unreadable = false;

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(WhiteboardEmbed oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path == widget.path &&
        oldWidget.services.linkSource == widget.services.linkSource) {
      return;
    }
    _follow();
  }

  @override
  void dispose() {
    unawaited(_changes?.cancel());
    super.dispose();
  }

  void _follow() {
    unawaited(_changes?.cancel());
    _changes = widget.services.linkSource?.changes.listen(
      (_) => unawaited(_load()),
    );
    unawaited(_load());
  }

  Future<void> _load() async {
    final path = widget.path;
    final found = await widget.read(path);
    if (!mounted || path != widget.path) return;
    final document = switch (found) {
      WhiteboardLoaded(:final document) => document,
      _ => null,
    };
    if (document != null && document.text == _document?.text) return;
    setState(() {
      _document = document;
      _unreadable = document == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_unreadable) return widget.placeholder;
    final document = _document;
    final relative = pathInLibrary(widget.services.libraryRoot, widget.path);
    final open = widget.services.onOpenNote;
    final name = whiteboardFileName(widget.path);
    final onTap = relative == null || open == null
        ? null
        : () => open(relative, null);
    return Semantics(
      button: onTap != null,
      label: name,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        key: Key('whiteboard-embed-$name'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AspectRatio(
          aspectRatio: WhiteboardEmbed.aspect,
          child: Container(
            foregroundDecoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
            child: document == null
                ? null
                // A finger or a wheel over it scrolls the note.
                : IgnorePointer(
                    child: WhiteboardReadOnlyView(
                      document: document,
                      path: relative ?? '',
                      services: widget.services,
                      still: true,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
