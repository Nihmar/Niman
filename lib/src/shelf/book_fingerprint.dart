/// What tells a book file's content apart, cheaply (#1522).
library;

import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// How much of each end of a file the fingerprint reads.
const int bookFingerprintEdge = 64 << 10;

/// The fingerprint of the file at [path]: the SHA-256, in hex, of its size,
/// its first [bookFingerprintEdge] bytes and its last.
///
/// Two reads and a stat on a file of any size: a 500 MB PDF costs what a
/// small one does. A rename or a move leaves it as it was; a change of the
/// content changes it, as every format a book comes in keeps something at
/// one end that follows its content: a PDF's cross-reference table and
/// trailer, a zip's directory with the checksums of its entries. Throws a
/// [FileSystemException] for a file that cannot be read.
Future<String> bookFingerprint(String path) async {
  final file = await File(path).open();
  try {
    final size = await file.length();
    // The head, and from where it ends the last edge: all of a file that is
    // no longer than the two together.
    const edge = bookFingerprintEdge;
    final tailFrom = size <= edge ? size : max(edge, size - edge);
    final content = BytesBuilder(copy: false)
      ..add((ByteData(8)..setUint64(0, size)).buffer.asUint8List())
      ..add(await _read(file, 0, size))
      ..add(await _read(file, tailFrom, size));
    return sha256.convert(content.takeBytes()).toString();
  } finally {
    await file.close();
  }
}

/// Up to [bookFingerprintEdge] bytes of [file] from [from], none past
/// [size].
Future<Uint8List> _read(RandomAccessFile file, int from, int size) async {
  final length = size - from < bookFingerprintEdge
      ? size - from
      : bookFingerprintEdge;
  if (length <= 0) return Uint8List(0);
  await file.setPosition(from);
  final bytes = await file.read(length);
  if (bytes.length != length) {
    throw FileSystemException('the file changed while it was read', file.path);
  }
  return bytes;
}
