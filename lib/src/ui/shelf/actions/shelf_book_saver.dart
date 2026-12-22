import 'package:niman/src/core/files.dart' show pathInLibrary;
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/export/export_files.dart';
import 'package:niman/src/export/export_folder.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/shelf/book/book_copies.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// What came of saving copies: the paths that were not saved, and where the
/// others are, null when there are none.
typedef ShelfSaved = ({List<String> failed, String? place});

/// Puts copies of the library's books where the user says: one through the
/// system's save dialog, several into a folder.
final class ShelfBookSaver {
  /// Saves the books of [session]'s library through [saveFile] and
  /// [pickFolder]. A book larger than [largest] bytes goes into a folder too:
  /// the save dialog takes its bytes, all in memory.
  const new({
    required this.session,
    required this.saveFile,
    required this.pickFolder,
    this.largest,
  });

  /// The open library.
  final LibrarySession session;

  /// The system's save dialog.
  final SaveExportFile saveFile;

  /// The system's folder dialog.
  final PickExportFolder pickFolder;

  /// The largest book the save dialog takes; [largestThroughDialog] when null.
  final int? largest;

  static const AppLogger _log = AppLogger(name: 'shelf');

  /// Saves a copy of each book at [paths]; null when the dialog was closed.
  Future<ShelfSaved?> save(List<String> paths) async {
    final root = session.root;
    if (root == null || paths.isEmpty) return null;
    final start = exportStartFolder(
      await session.librarySettings.exportFolder,
      root,
    );
    if (paths.length > 1) return await _intoFolder(root, paths, start);
    final path = paths.single;
    try {
      final bytes = await bytesToSave(
        p.join(root, path),
        atMost: largest ?? largestThroughDialog,
      );
      if (bytes == null) return await _intoFolder(root, paths, start);
      final place = await saveFile(
        name: p.basename(path),
        bytes: bytes,
        mimeType: _mimeType(path),
        dialogTitle: AppStrings.shelfSaveCopy,
        initialDirectory: start,
      );
      if (place == null) return null;
      await _tell(root, [place]);
      return (failed: const <String>[], place: place);
    } on Object catch (error) {
      _log.warning('no copy of "$path" could be saved: $error');
      return (failed: paths, place: null);
    }
  }

  Future<ShelfSaved?> _intoFolder(
    String root,
    List<String> paths,
    String? start,
  ) async {
    final folder = await pickFolder(
      dialogTitle: AppStrings.shelfSaveCopy,
      initialDirectory: start,
    );
    if (folder == null) return null;
    final copies = await copyBooksInto([
      for (final path in paths) p.join(root, path),
    ], folder);
    await _tell(root, [...copies.nonNulls]);
    return (
      failed: [
        for (final (i, copy) in copies.indexed)
          if (copy == null) paths[i],
      ],
      place: copies.nonNulls.isEmpty ? null : folder,
    );
  }

  /// Tells the library of the copies that landed in it.
  Future<void> _tell(String root, List<String> places) async {
    final inside = [for (final place in places) ?pathInLibrary(root, place)];
    if (inside.isNotEmpty) await session.wrote(root: root, files: inside);
  }

  static String _mimeType(String path) =>
      switch (p.extension(path).toLowerCase()) {
        '.epub' => 'application/epub+zip',
        '.pdf' => 'application/pdf',
        '.cbz' => 'application/vnd.comicbook+zip',
        '.cbr' => 'application/vnd.comicbook-rar',
        _ => 'application/octet-stream',
      };
}
