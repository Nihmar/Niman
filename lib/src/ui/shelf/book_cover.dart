import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/shelf/book_cover_frame.dart';
import 'package:niman/src/ui/shelf/book_cover_tile.dart';

/// A book's cover, [height] tall (#1522): asked for when it is first drawn
/// and given up when it leaves the screen, so a tile scrolled past makes
/// nothing.
///
/// The place is the same size before, while and after the picture comes:
/// nothing moves when it does. Until then, and for a book that has none or
/// whose cover cannot be read, a [BookCoverTile] stands in. The picture is
/// decoded at the size it is drawn.
///
/// The cover is decorative beside a title that is shown; [standalone] says it
/// is not, and labels it with the book's name.
final class BookCover extends StatefulWidget {
  /// The cover of [book], [height] tall, asked of [source]: none asks for
  /// none, and the tile stays.
  const new({
    required this.book,
    required this.height,
    this.source,
    this.standalone = false,
    super.key,
  });

  /// The book.
  final ShelfBook book;

  /// The height drawn.
  final double height;

  /// Where the cover is asked for.
  final BookCoverSource? source;

  /// Whether nothing beside the cover names the book.
  final bool standalone;

  @override
  State<BookCover> createState() => _BookCoverState();
}

final class _BookCoverState extends State<BookCover> {
  CoverRequest? _request;
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _ask();
  }

  @override
  void didUpdateWidget(BookCover oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = oldWidget.book;
    final now = widget.book;
    if (oldWidget.source != widget.source ||
        before.path != now.path ||
        before.fingerprint != now.fingerprint) {
      _request?.cancel();
      // The same file with another fingerprint (it was read, or it changed)
      // keeps its picture until the new answer: the cover does not blink.
      if (oldWidget.source != widget.source || before.path != now.path) {
        _bytes = null;
      }
      _ask();
    }
  }

  @override
  void dispose() {
    _request?.cancel();
    super.dispose();
  }

  void _ask() {
    final source = widget.source;
    if (source == null) {
      _request = null;
      return;
    }
    final request = source(widget.book);
    _request = request;
    unawaited(
      request.bytes.then((bytes) {
        if (!mounted || !identical(_request, request)) return;
        // No cover now: whatever was drawn for the book before goes.
        if (bytes == null && _bytes == null) return;
        setState(() => _bytes = bytes);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final bytes = _bytes;
    final tile = BookCoverTile(
      kind: book.kind,
      height: widget.height,
      title: book.name,
      author: book.authors.isEmpty ? null : book.authors.first,
    );
    final frame = BookCoverFrame(
      height: widget.height,
      child: bytes == null
          ? tile
          : Image.memory(
              bytes,
              key: const Key('book-cover-image'),
              fit: BoxFit.cover,
              // Decoded at the size it is drawn, not the picture's own.
              cacheHeight:
                  (widget.height * MediaQuery.devicePixelRatioOf(context))
                      .round(),
              gaplessPlayback: true,
              // A picture that does not decode keeps the tile.
              errorBuilder: (_, _, _) => tile,
            ),
    );
    return widget.standalone
        ? Semantics(
            label: book.name,
            image: true,
            child: ExcludeSemantics(child: frame),
          )
        : ExcludeSemantics(child: frame);
  }
}
