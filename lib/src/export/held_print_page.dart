/// The page a print engine is given for a note whose pictures are in memory
/// (a web page made a PDF, #1548).
///
/// An engine reads its page from a file and, for a note of the library, its
/// pictures from the library's files. A note that is on no disk has none, so
/// its pictures go into the page itself, as `data:` addresses: the page is
/// the only file written for the engine to read.
///
/// The page is built with a short mark where each picture goes, and the
/// pictures are encoded into the file a piece at a time, so the page's text
/// never holds them: a page of 15 MB of photos would else be several strings
/// of 20 or 40 MB each.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:niman/src/export/picture_mime.dart';
import 'package:path/path.dart' as p;

/// The marks a page's pictures are written by, one per picture path.
final class HeldPictureMarks {
  /// Marks for the pictures at [paths].
  factory(Iterable<String> paths) {
    final random = Random.secure();
    final nonce = [
      for (var i = 0; i < 4; i++) random.nextInt(1 << 32).toRadixString(16),
    ].join('-');
    return HeldPictureMarks._('niman-picture-$nonce-', paths.toSet().toList());
  }

  const new _(this._prefix, this._paths);

  /// What a mark starts with: made up for the page, so that none of its own
  /// text can read as one.
  final String _prefix;
  final List<String> _paths;

  /// What stands in the page for the picture at [path].
  String of(String path) => '$_prefix${_paths.indexOf(path)}-';

  /// Writes [page] to [file], each mark the picture of [pictures] it stands
  /// for. Run off the UI isolate.
  void writePage(String page, String file, Map<String, Uint8List> pictures) {
    final out = File(file).openSync(mode: FileMode.write);
    try {
      var at = 0;
      for (final mark in RegExp('$_prefix(\\d+)-').allMatches(page)) {
        out.writeFromSync(utf8.encode(page.substring(at, mark.start)));
        final path = _paths[int.parse(mark[1]!)];
        out.writeFromSync(ascii.encode('data:${_type(path)};base64,'));
        _encode(pictures[path]!, out);
        at = mark.end;
      }
      out.writeFromSync(utf8.encode(page.substring(at)));
    } finally {
      out.closeSync();
    }
  }

  /// The media type of the picture at [path]. An engine shows more types than
  /// an exported page is made to carry (an AVIF), as it does from a file.
  static String _type(String path) {
    final extension = p.extension(path).toLowerCase();
    return pictureMime(extension) ??
        'image/${extension.isEmpty ? '*' : extension.substring(1)}';
  }

  /// A piece is a multiple of three bytes, which base64 pads none of.
  static const int _piece = 3 << 16;

  static void _encode(Uint8List bytes, RandomAccessFile out) {
    for (var at = 0; at < bytes.length; at += _piece) {
      final end = min(at + _piece, bytes.length);
      out.writeFromSync(
        ascii.encode(base64.encode(Uint8List.sublistView(bytes, at, end))),
      );
    }
  }
}
