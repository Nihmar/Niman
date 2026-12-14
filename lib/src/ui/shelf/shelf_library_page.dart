import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_progress.dart';
import 'package:niman/src/ui/home/tiles/continue_reading_tile.dart';
import 'package:niman/src/ui/shelf/shelf_grid_pending.dart';
import 'package:niman/src/ui/shelf/shelf_reading_row.dart';

/// The files of the library at a root being read, the latest first: what
/// the **Reading** row lists.
typedef ShelfReadingLoader = Future<List<ReadingEntry>> Function(String root);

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

  @override
  State<ShelfLibraryPage> createState() => _ShelfLibraryPageState();
}

final class _ShelfLibraryPageState extends State<ShelfLibraryPage> {
  List<ReadingEntry> _reading = const [];
  int _reads = 0;

  @override
  void initState() {
    super.initState();
    ReadingProgress.written.addListener(_load);
    _load();
  }

  @override
  void didUpdateWidget(ShelfLibraryPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.root != widget.root) {
      _reading = const [];
      _load();
    }
  }

  @override
  void dispose() {
    ReadingProgress.written.removeListener(_load);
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
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const Key('shelf-library-page'),
      children: [
        ?widget.header,
        ShelfReadingRow(entries: _reading, onOpen: widget.onOpen),
        const SizedBox(height: 24),
        const Center(child: ShelfGridPending()),
      ],
    );
  }
}
