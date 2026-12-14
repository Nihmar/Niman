/// Where a downloaded book goes in the library (#1521).
library;

import 'package:meta/meta.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/opds/opds_acquisition.dart';
import 'package:niman/src/opds/opds_entry.dart';

/// The folder and the file name of a book taken from a catalog: the
/// download folder, one folder per author inside it, and the title as the
/// file's name — `Libri/Italo Svevo/Senilità.epub`.
///
/// Names follow the library's one rule for a name on disk ([sanitizeName]:
/// no character a file system refuses, no trailing dot or space, no device
/// name such as `AUX`, a length a file name can have). The extension is the
/// acquisition's format's, so a PDF is a `.pdf` and a comic a `.cbz`.
@immutable
final class BookDestination {
  /// A book called [fileName] in [folder] (library-relative, slash-separated).
  const new({required this.folder, required this.fileName});

  /// The destination of [acquisition] of [entry], under [downloadFolder]
  /// (library-relative), in the folder of the entry's first author or, when
  /// the entry names none, [unknownAuthor] (the caller's own word for it, in
  /// the app's language).
  factory of({
    required String downloadFolder,
    required OpdsEntry entry,
    required OpdsAcquisition acquisition,
    required String unknownAuthor,
  }) {
    final author = authorFolderName(entry.authors, unknownAuthor);
    return BookDestination(
      folder: downloadFolder.isEmpty ? author : '$downloadFolder/$author',
      fileName: bookTitleFileName(entry.title, acquisition),
    );
  }

  /// The library-relative folder, slash-separated.
  final String folder;

  /// The file's name, extension included; the first one tried: a name that is
  /// taken is made free when the book is placed.
  final String fileName;

  /// The name of the folder for a book by [authors]: the first one named,
  /// else [unknown]. Never empty, never a path.
  static String authorFolderName(List<String> authors, String unknown) {
    final fallback = sanitizeName(unknown, fallback: _unknownAuthor);
    for (final author in authors) {
      final name = sanitizeName(author, fallback: '');
      if (name.isNotEmpty) return name;
    }
    return fallback;
  }

  /// The file name of the book titled [title] in the format [acquisition]
  /// delivers.
  static String bookTitleFileName(String title, OpdsAcquisition acquisition) =>
      '${sanitizeName(title, fallback: _untitled)}'
      '${acquisition.format.extension}';

  static const String _unknownAuthor = 'Unknown author';
  static const String _untitled = 'Book';

  @override
  bool operator ==(Object other) =>
      other is BookDestination &&
      other.folder == folder &&
      other.fileName == fileName;

  @override
  int get hashCode => Object.hash(folder, fileName);

  @override
  String toString() => 'BookDestination($folder/$fileName)';
}
