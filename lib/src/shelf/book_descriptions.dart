/// What a book's file says it is about, read off it when its page asks.
///
/// It is not in the index: a description is a page of text, a hundred times
/// what the rest of a book's row is, which every page of the grid would read
/// past and no list shows. The file gives it for the two small documents an
/// EPUB is opened by.
library;

import 'dart:async';

import 'package:niman/src/comic/comic_archive.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/plain_text.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/details/epub_details_read.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:path/path.dart' as p;

/// The descriptions of the books of one library.
final class BookDescriptions {
  /// Those of the library at [root] (absolute). [holds] is where the file
  /// being read is told to who renames or deletes files.
  new({required this.root, FileHolds? holds})
    : _holds = holds ?? FileHolds.instance;

  /// The library's folder.
  final String root;

  final FileHolds _holds;

  static const AppLogger _log = AppLogger(name: 'shelf');

  /// What [book] is about, as text; null when it does not say, or could not
  /// be read.
  ///
  /// A comic is asked only where its archive says without being unpacked, a
  /// zip; a PDF has no place for one that is worth showing.
  Future<String?> of(ShelfBook book) async {
    final path = p.joinAll([root, ...p.url.split(book.path)]);
    final Future<String?> Function(String path) read;
    if (book.kind == BookKind.epub) {
      read = _ofEpub;
    } else if (p.extension(book.path).toLowerCase() == '.cbz') {
      read = _ofComic;
    } else {
      return null;
    }
    final closed = Completer<void>();
    // Windows refuses to move a file another handle holds.
    final hold = _holds.hold(path, release: () => closed.future);
    try {
      return await read(path);
    } on Object catch (error) {
      _log.info('a book did not say what it is about: $error');
      return null;
    } finally {
      closed.complete();
      hold.drop();
    }
  }
}

Future<String?> _ofEpub(String path) => runApart(() {
  final text = readEpubDetailsNow(path).description;
  return text.isEmpty ? null : text;
});

Future<String?> _ofComic(String path) => runApart(() async {
  final archive = await ComicArchive.open(path);
  try {
    final summary = archive.info?.summary;
    return summary == null ? null : plainTextOf(summary);
  } finally {
    await archive.close();
  }
});
