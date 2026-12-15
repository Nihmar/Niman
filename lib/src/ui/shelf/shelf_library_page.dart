import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_progress.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/home/tiles/continue_reading_tile.dart';
import 'package:niman/src/ui/shelf/shelf_grid_pending.dart';
import 'package:niman/src/ui/shelf/shelf_reading_row.dart';

/// The files of the library at a root being read, the latest first: what
/// the **Reading** row lists.
typedef ShelfReadingLoader = Future<List<ReadingEntry>> Function(String root);

/// The books of the index at library-relative [paths], by path: what the
/// **Reading** row shows of a file besides its name. A file the index does
/// not know is not in it.
typedef ShelfBookLoader = Future<Map<String, ShelfBook>> Function(
  Iterable<String> paths,
);

/// The files begun and not read through, and still there: the Home's
/// *Continue reading* rule, read off `.niman/reading.json`.
Future<List<ReadingEntry>> readShelfReading(String root) async {
  final entries = await ReadingPositions(root).entries();
  return await ContinueReadingTile.toContinue(root, entries);
}

/// The **In the library** page of the Shelf (#1523): the **Reading** row,
/// and below it the place of the grid of the library's books.
///
/// The grid, its filters and its sort come with the index's `books` table
/// (#1522); until then [ShelfGridPending] holds its place and says so.
final class ShelfLibraryPage extends StatefulWidget {
  /// The page of the library at [root], opening files through [onOpen];
  /// [header] sits above everything (the phone's **Catalogs** button).
  const new({
    required this.root,
    required this.onOpen,
    this.header,
    this.loader = readShelfReading,
    this.bookLoader,
    this.booksChanged,
    this.covers,
    super.key,
  });

  /// The library's absolute path, or null while none is open.
  final String? root;

  /// Opens a file at its library-relative path in its reader.
  final ValueChanged<String> onOpen;

  /// What heads the page, if anything.
  final Widget? header;

  /// Reads the files being read.
  final ShelfReadingLoader loader;

  /// Reads the books of the files being read, for their titles and covers;
  /// without it the row shows the files' names and their kinds' icons.
  final ShelfBookLoader? bookLoader;

  /// Notifies when the books of the index changed (a file read, a title
  /// found): the books of the row are read again.
  final Listenable? booksChanged;

  /// Where the covers are asked for.
  final BookCoverSource? covers;

  @override
  State<ShelfLibraryPage> createState() => _ShelfLibraryPageState();
}

final class _ShelfLibraryPageState extends State<ShelfLibraryPage> {
  List<ReadingEntry> _reading = const [];
  Map<String, ShelfBook> _books = const {};
  int _reads = 0;
  int _bookReads = 0;

  @override
  void initState() {
    super.initState();
    ReadingProgress.written.addListener(_load);
    widget.booksChanged?.addListener(_loadBooks);
    _load();
  }

  @override
  void didUpdateWidget(ShelfLibraryPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.booksChanged != widget.booksChanged) {
      oldWidget.booksChanged?.removeListener(_loadBooks);
      widget.booksChanged?.addListener(_loadBooks);
    }
    if (oldWidget.root != widget.root) {
      _reading = const [];
      _books = const {};
      _load();
    } else if (oldWidget.bookLoader != widget.bookLoader) {
      _loadBooks();
    }
  }

  @override
  void dispose() {
    ReadingProgress.written.removeListener(_load);
    widget.booksChanged?.removeListener(_loadBooks);
    super.dispose();
  }

  /// Reads the files being read, again after each position a reader writes.
  void _load() => unawaited(_refresh());

  Future<void> _refresh() async {
    final root = widget.root;
    if (root == null) return;
    final read = ++_reads;
    final entries = await widget.loader(root);
    if (!mounted || read != _reads) return;
    setState(() => _reading = entries);
    await _refreshBooks();
  }

  void _loadBooks() => unawaited(_refreshBooks());

  Future<void> _refreshBooks() async {
    final loader = widget.bookLoader;
    if (loader == null || _reading.isEmpty) return;
    final read = ++_bookReads;
    final Map<String, ShelfBook> books;
    try {
      books = await loader([for (final entry in _reading) entry.path]);
    } on Object {
      // The row keeps the files' names: titles are not worth an error.
      return;
    }
    if (!mounted || read != _bookReads) return;
    setState(() => _books = books);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const Key('shelf-library-page'),
      children: [
        ?widget.header,
        ShelfReadingRow(
          entries: _reading,
          onOpen: widget.onOpen,
          books: widget.bookLoader == null ? null : _books,
          covers: widget.covers,
        ),
        const SizedBox(height: 24),
        const Center(child: ShelfGridPending()),
      ],
    );
  }
}
