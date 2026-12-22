import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart' show getCrc32;
import 'package:niman/src/epub/edit/zip_entry.dart';

/// The new content of an entry, as it goes in the zip, and what the entry's
/// two headers say of it.
final class ZipNewData {
  new _({
    required this.stored,
    required this.method,
    required this.crc,
    required this.uncompressedSize,
  });

  /// Stores [content] as the entry [entry] was stored: stored stays stored,
  /// anything else is deflated (the zip's usual method, which every reader
  /// has). An empty content is stored: there is nothing to deflate.
  factory of(ZipEntry entry, Uint8List content) {
    final store = entry.method == 0 || content.isEmpty;
    return ZipNewData._(
      stored: store
          ? content
          : Uint8List.fromList(ZLibEncoder(raw: true).convert(content)),
      method: store ? 0 : 8,
      crc: getCrc32(content),
      uncompressedSize: content.length,
    );
  }

  /// [content] stored as it is: a new entry that is a picture, which a
  /// deflate would not make smaller.
  factory asIs(Uint8List content) => ZipNewData._(
    stored: content,
    method: 0,
    crc: getCrc32(content),
    uncompressedSize: content.length,
  );

  /// The bytes of the data, as written.
  final Uint8List stored;

  /// The compression method: 0 stored, 8 deflated.
  final int method;

  /// The CRC-32 of the content.
  final int crc;

  /// The size of the content.
  final int uncompressedSize;

  /// The size of the data as written.
  int get compressedSize => stored.length;

  /// The flags of an entry that had [flags]: the sizes are in the header
  /// now, so no data descriptor follows, and the deflate was made at the
  /// default level.
  int flagsFrom(int flags) => flags & ~0x000E;

  /// The version needed to read an entry that said [version]: what the
  /// method asks for, and nothing more when it was said already.
  int versionFrom(int version, int oldMethod) => method == oldMethod
      ? version
      : (version & 0xFF00) | (method == 8 ? 20 : 10);

  /// Writes what the local header says of this data into [header], the
  /// first thirty bytes of the header.
  void intoLocal(Uint8List header, int oldMethod) {
    final view = ByteData.sublistView(header);
    view
      ..setUint16(
        4,
        versionFrom(view.getUint16(4, Endian.little), oldMethod),
        Endian.little,
      )
      ..setUint16(6, flagsFrom(view.getUint16(6, Endian.little)), Endian.little)
      ..setUint16(8, method, Endian.little)
      ..setUint32(14, crc, Endian.little)
      ..setUint32(18, compressedSize, Endian.little)
      ..setUint32(22, uncompressedSize, Endian.little);
  }

  /// Writes what the directory says of this data into the row of [row].
  void intoRow(Uint8List row, int oldMethod) {
    final view = ByteData.sublistView(row);
    view
      ..setUint16(
        6,
        versionFrom(view.getUint16(6, Endian.little), oldMethod),
        Endian.little,
      )
      ..setUint16(8, flagsFrom(view.getUint16(8, Endian.little)), Endian.little)
      ..setUint16(10, method, Endian.little)
      ..setUint32(16, crc, Endian.little)
      ..setUint32(20, compressedSize, Endian.little)
      ..setUint32(24, uncompressedSize, Endian.little);
  }
}
