/// The whiteboards a note embeds, as pictures an export carries (#1615).
///
/// An export finds its pictures as files, whatever it makes of them, and may
/// ask from an isolate that draws nothing. A whiteboard is drawn on the UI
/// isolate into a PNG of the run's own folder, and from there on it is a
/// picture like the others.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:niman/src/core/logging.dart';
import 'package:path/path.dart' as p;

const AppLogger _log = AppLogger(name: 'export');

/// The pictures of one export's whiteboards.
final class WhiteboardPictures {
  /// Drawn by [draw]: the PNG of the `.canvas` file at an absolute path, or
  /// null when there is nothing to draw.
  new(this.draw);

  /// Draws a whiteboard.
  final Future<Uint8List?> Function(String path) draw;

  final Map<String, Future<String?>> _drawn = {};
  Future<Directory>? _folder;

  /// The picture of the whiteboard at the absolute [path], drawn once however
  /// many notes embed it; null when it cannot be drawn.
  Future<String?> of(String path) => _drawn[path] ??= _write(path);

  Future<String?> _write(String path) async {
    final at = _drawn.length;
    try {
      final png = await draw(path);
      if (png == null) return null;
      final folder = await (_folder ??= Directory.systemTemp.createTemp(
        'niman-whiteboards-',
      ));
      final file = File(p.join(folder.path, '$at.png'));
      await file.writeAsBytes(png);
      return file.path;
    } on Object catch (error) {
      // The note is exported with the words of its embed.
      _log.warning('whiteboard not drawn ($path): $error');
      return null;
    }
  }

  /// Removes the pictures: the export is over.
  Future<void> dispose() async {
    _drawn.clear();
    try {
      await (await _folder)?.delete(recursive: true);
    } on FileSystemException {
      // A temp folder left behind is not the export's failure.
    }
    _folder = null;
  }
}
