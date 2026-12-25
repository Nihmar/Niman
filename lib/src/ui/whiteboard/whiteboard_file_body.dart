import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/projects/project_icons.dart';
import 'package:niman/src/ui/shelf/book_cover.dart';
import 'package:niman/src/ui/shelf/book_cover_frame.dart';
import 'package:niman/src/ui/shelf/book_cover_tile.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_file.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_header.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_sources.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_markdown.dart';
import 'package:niman/src/whiteboard/whiteboard_note_content.dart';
import 'package:niman/src/whiteboard/whiteboard_outline.dart';

/// The inside of a near card of a file (#1609): a note's title, fields and
/// first lines, a book's cover and title, any other file's icon and name.
final class WhiteboardFileBody extends StatelessWidget {
  /// The inside of the card of the file [written], found as [file].
  const new({
    required this.written,
    required this.file,
    this.sources,
    this.tint,
    super.key,
  });

  /// The path the whiteboard has for the file.
  final String written;

  /// What the library has there.
  final WhiteboardCardFile file;

  /// Where the card's files come from.
  final WhiteboardCardSources? sources;

  /// The card's colour, for its icon.
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final path = file.path ?? written;
    final note = file.note;
    if (note != null) {
      final project = sources?.project;
      if (project == null) return _note(context, path, note);
      return ListenableBuilder(
        listenable: project,
        builder: (context, _) => _note(context, path, note),
      );
    }
    final kind = BookKind.of(path);
    if (kind != null && file.path != null) {
      return _book(
        context,
        file.book ?? ShelfBook(id: 0, path: path, kind: kind),
      );
    }
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: _header(path, whiteboardFileName(path), maxLines: 3),
    );
  }

  Widget _header(String path, String title, {int maxLines = 1}) =>
      WhiteboardCardHeader(
        icon: projectNoteIcon(sources?.project?.noteAt(path)?.type, path),
        iconColor: tint,
        title: title,
        maxLines: maxLines,
      );

  Widget _note(BuildContext context, String path, WhiteboardNoteContent note) {
    // What its project says of it, or what the note does.
    final fields = sources?.project?.fieldsOf(path) ?? note.fields;
    return _Clipped(
      header: _header(path, note.title),
      rest: note.body.isEmpty
          ? null
          : WhiteboardMarkdown(
              text: note.body,
              mathCache: sources?.mathCache,
              held: sources?.held,
            ),
      children: [
        for (final field in fields) _field(context, field),
        if (fields.isNotEmpty && note.body.isNotEmpty)
          const SizedBox(height: 6),
      ],
    );
  }

  Widget _field(BuildContext context, WhiteboardNoteField field) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            flex: 2,
            child: Text(
              field.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            flex: 3,
            child: Text(
              field.value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _book(BuildContext context, ShelfBook book) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        // The cover is as tall as the card, and leaves the title most of it.
        final height = math.min(
          constraints.maxHeight,
          constraints.maxWidth * 0.4 / BookCoverTile.aspect,
        );
        if (height < 24) {
          return Align(
            alignment: AlignmentDirectional.topStart,
            child: _header(book.path, book.name),
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (sources?.held?.covers[book.path] case final cover?)
              BookCoverFrame(
                height: height,
                child: RawImage(image: cover, fit: BoxFit.cover),
              )
            else
              BookCover(
                book: book,
                height: height,
                source: sources?.held == null ? sources?.covers : null,
              ),
            const SizedBox(width: 10),
            Expanded(
              child: _Clipped(
                header: _header(book.path, book.name, maxLines: 3),
                children: [
                  if (book.authors.isNotEmpty)
                    Text(
                      book.authors.join(', '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A header, what is under it, and the rest in the room that is left: cut at
/// the end of the card, whatever its size and that of the text.
final class _Clipped extends StatelessWidget {
  const new({required this.header, required this.children, this.rest});

  final Widget header;
  final List<Widget> children;
  final Widget? rest;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: CustomMultiChildLayout(
      delegate: _ClippedLayout(),
      children: [
        LayoutId(
          id: _Part.head,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [header, const SizedBox(height: 6), ...children],
          ),
        ),
        if (rest case final rest?) LayoutId(id: _Part.rest, child: rest),
      ],
    ),
  );
}

enum _Part { head, rest }

final class _ClippedLayout extends MultiChildLayoutDelegate {
  @override
  void performLayout(Size size) {
    final head = layoutChild(
      _Part.head,
      BoxConstraints.tightFor(width: size.width),
    );
    positionChild(_Part.head, Offset.zero);
    if (!hasChild(_Part.rest)) return;
    layoutChild(
      _Part.rest,
      BoxConstraints.tight(
        Size(size.width, math.max(0, size.height - head.height)),
      ),
    );
    positionChild(_Part.rest, Offset(0, head.height));
  }

  @override
  bool shouldRelayout(_ClippedLayout oldDelegate) => false;
}
