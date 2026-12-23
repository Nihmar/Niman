/// The pictures of a note that is on no disk: a web page made an EPUB or a
/// PDF (#1548) is a note only while the file is built, and its pictures are
/// these bytes rather than files of a library.
library;

import 'dart:isolate';
import 'dart:typed_data';

import 'package:niman/src/core/percent.dart';
import 'package:path/path.dart' as p;

/// A note's pictures in memory, by the path the note's text names them with
/// (`assets/<sha256>.png`): the counterpart of `resolveEmbedPath`, which
/// finds a picture on the disk.
///
/// It is passed from isolate to isolate without copying a picture, and that
/// spends it: the isolate that sent it has it no more, and [take] answers
/// once.
final class HeldPictures {
  /// Pictures by their `/`-separated paths.
  const new(this._bytes);

  final Map<String, TransferableTypedData> _bytes;

  /// The path of the picture the note calls [target], or null: as written,
  /// else percent-decoded, as the app writes a Markdown link's path (#1282).
  String? pathOf(String target) => _at(target) ?? _at(percentDecoded(target));

  String? _at(String target) {
    if (target.isEmpty) return null;
    final path = p.posix.normalize(target);
    return _bytes.containsKey(path) ? path : null;
  }

  /// The pictures' bytes, by path. Only the isolate that builds the file asks
  /// for them, and once.
  Map<String, Uint8List> take() => {
    for (final entry in _bytes.entries)
      entry.key: entry.value.materialize().asUint8List(),
  };
}
