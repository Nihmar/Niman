/// A PDF's outline as the flat list its contents show (#1472).
library;

import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:pdfrx/pdfrx.dart';

/// One entry of a PDF's contents: its [title], how deep it sits, and the
/// [page] it goes to (from 1), null for an entry that goes nowhere.
final class PdfContentsEntry {
  /// An entry.
  const new({required this.title, required this.depth, required this.page});

  /// The entry's title as the PDF names it.
  final String title;

  /// How many entries it sits under; 0 for the top ones.
  final int depth;

  /// The page it goes to, from 1; null when its destination is not a page.
  final int? page;
}

/// The entries of [outline] in reading order, each followed by its own.
List<PdfContentsEntry> pdfContents(List<PdfOutlineNode> outline) {
  final entries = <PdfContentsEntry>[];
  void walk(List<PdfOutlineNode> nodes, int depth) {
    for (final node in nodes) {
      final title = node.title.trim();
      if (title.isNotEmpty) {
        entries.add(
          PdfContentsEntry(
            title: title,
            depth: depth,
            page: _pageOf(node.dest),
          ),
        );
      }
      walk(node.children, depth + 1);
    }
  }

  walk(outline, 0);
  return entries;
}

int? _pageOf(PdfDest? dest) {
  final page = dest?.pageNumber;
  return page != null && page > 0 ? page : null;
}

/// [entries] as the reader lists them, each with its page.
List<ReaderContentsEntry> pdfContentsRows(List<PdfContentsEntry> entries) => [
  for (final PdfContentsEntry(:title, :depth, :page) in entries)
    ReaderContentsEntry(
      title: title,
      depth: depth,
      at: page == null ? '' : '$page',
      enabled: page != null,
    ),
];

/// The index in [entries] of the one [page] (from 1) is under: the last
/// that starts at or before it; null before the first.
int? pdfContentsEntryAt(List<PdfContentsEntry> entries, int page) {
  int? found;
  for (final (index, entry) in entries.indexed) {
    final at = entry.page;
    if (at != null && at <= page) found = index;
  }
  return found;
}
