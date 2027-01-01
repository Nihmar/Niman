/// Where the choices made for one book are kept: on this device, whose screen
/// they were made for, and not in the library, which the sync carries to the
/// others.
library;

import 'package:niman/src/core/library_state_file.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/epub/epub_book_choice.dart';
import 'package:path_provider/path_provider.dart';

Future<String> _supportDirectory() async =>
    (await getApplicationSupportDirectory()).path;

/// The books' own choices, by book.
final class EpubBookLooks {
  /// Kept in the folder [rootDir] gives: a test's own.
  const new(this.rootDir);

  /// Kept in the application's support folder.
  const new device() : this(_supportDirectory);

  /// The folder the file is in.
  final Future<String> Function() rootDir;

  /// The file's name.
  static const String fileName = 'book-looks.json';

  static const AppLogger _log = AppLogger(name: 'book-looks');

  /// The key of the book at [path] in the library at [root], relative to it.
  /// A book outside any library has the one its place is kept under.
  static String keyOf(String root, String path) {
    final library = root.replaceAll(r'\', '/');
    return path.isEmpty ? library : '$library/$path';
  }

  /// What was chosen for the book [key].
  Future<EpubBookChoice> read(String key) async {
    final file = await _file();
    if (file == null) return const EpubBookChoice();
    return EpubBookChoice.fromJson((await file.read([key]))[key]);
  }

  /// Keeps [choice] for the book [key]; an empty one is taken away.
  Future<void> write(String key, EpubBookChoice choice) async {
    final json = choice.isEmpty ? null : choice.toJson();
    await (await _file())?.update((entries) {
      if (json == null) return entries.remove(key) != null;
      entries[key] = json;
      return true;
    });
  }

  /// Carries the choices of what moved [from] a path [to] another of the
  /// library at [root]: a book, or a folder that may hold some.
  Future<void> moved(String root, String from, String to) async =>
      await (await _file())?.moved(keyOf(root, from), keyOf(root, to));

  /// Drops the choices of the [paths] that left the library at [root].
  Future<void> removed(String root, Iterable<String> paths) async =>
      await (await _file())?.removed([
        for (final path in paths) keyOf(root, path),
      ]);

  Future<LibraryStateFile?> _file() async {
    try {
      return LibraryStateFile(await rootDir(), fileName);
    } on Object catch (error) {
      _log.warning("no folder to keep the books' looks in: $error");
      return null;
    }
  }
}
