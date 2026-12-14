// Writes zips by hand, byte by byte, in the shapes real writers leave: data
// descriptors, extra fields, a comment, names in code page 437, gaps between
// the records. `package:archive`'s encoder writes none of them, and what a
// zip patcher must keep is exactly what a plain encoder never produces.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart' show getCrc32;

/// One entry of a hand-written zip.
final class ZipPart {
  /// An entry named [name] holding [content].
  new(
    this.name,
    this.content, {
    this.deflate = true,
    this.descriptor = false,
    this.descriptorSignature = true,
    List<int> localExtra = const [],
    List<int> centralExtra = const [],
    this.comment = '',
    this.flags = 0,
    this.nameBytes,
    this.externalAttributes = 0,
    this.date = 0x5A21,
    this.time = 0x7B8C,
    this.gapAfter = const [],
    this.versionMadeBy = 20,
  }) : localExtra = Uint8List.fromList(localExtra),
       centralExtra = Uint8List.fromList(centralExtra);

  /// The name, as the reader should resolve it.
  final String name;

  /// The content, before compression.
  final List<int> content;

  /// Deflated when true, stored otherwise.
  final bool deflate;

  /// Sizes and CRC follow the data, as a streaming writer leaves them.
  final bool descriptor;

  /// The descriptor opens with its signature.
  final bool descriptorSignature;

  /// The extra field of the local header.
  final Uint8List localExtra;

  /// The extra field of the row in the directory.
  final Uint8List centralExtra;

  /// The row's comment.
  final String comment;

  /// Bits to add to the general purpose flag (bit 11 for UTF-8 names).
  final int flags;

  /// The name as bytes when it is not [name] in UTF-8 (code page 437).
  final List<int>? nameBytes;

  /// The row's external attributes.
  final int externalAttributes;

  /// The DOS date.
  final int date;

  /// The DOS time.
  final int time;

  /// Bytes the record is followed by, before the next record.
  final List<int> gapAfter;

  /// The row's "version made by".
  final int versionMadeBy;
}

/// A zip, and where each record starts and ends.
final class BuiltZip {
  /// The bytes of the zip and the places of its records.
  const new(this.bytes, this.records);

  /// The whole file.
  final Uint8List bytes;

  /// Each entry's record (header to descriptor, and the gap after it), as
  /// start and end offsets, by name.
  final Map<String, (int, int)> records;

  /// The bytes of [name]'s record.
  Uint8List record(String name) {
    final (start, end) = records[name]!;
    return Uint8List.sublistView(bytes, start, end);
  }

  /// Writes the zip to [path].
  File writeTo(String path) => File(path)..writeAsBytesSync(bytes);
}

/// The raw deflate of [content].
Uint8List rawDeflate(List<int> content) =>
    Uint8List.fromList(ZLibEncoder(raw: true).convert(content));

/// A zip of [parts], in that order, with [comment] after the directory.
///
/// [betweenDirectoryAndEnd] sits between the directory and the end record,
/// where a digital signature would; [commentBytes] is the comment as bytes
/// and wins over [comment].
BuiltZip buildZip(
  List<ZipPart> parts, {
  String comment = '',
  List<int>? commentBytes,
  List<int> betweenDirectoryAndEnd = const [],
  int prefixBytes = 0,
  bool reverseDirectory = false,
}) {
  final out = BytesBuilder()..add(List.filled(prefixBytes, 0x41));
  final rows = <BytesBuilder>[];
  final records = <String, (int, int)>{};
  for (final part in parts) {
    final start = out.length;
    final name = part.nameBytes ?? utf8.encode(part.name);
    final data = part.deflate ? rawDeflate(part.content) : part.content;
    final crc = getCrc32(part.content);
    final method = part.deflate ? 8 : 0;
    final flags = part.flags | (part.descriptor ? 8 : 0);
    out
      ..add(_u32(0x04034b50))
      ..add(_u16(20))
      ..add(_u16(flags))
      ..add(_u16(method))
      ..add(_u16(part.time))
      ..add(_u16(part.date))
      ..add(_u32(part.descriptor ? 0 : crc))
      ..add(_u32(part.descriptor ? 0 : data.length))
      ..add(_u32(part.descriptor ? 0 : part.content.length))
      ..add(_u16(name.length))
      ..add(_u16(part.localExtra.length))
      ..add(name)
      ..add(part.localExtra)
      ..add(data);
    if (part.descriptor) {
      if (part.descriptorSignature) out.add(_u32(0x08074b50));
      out
        ..add(_u32(crc))
        ..add(_u32(data.length))
        ..add(_u32(part.content.length));
    }
    out.add(part.gapAfter);
    records[part.name] = (start, out.length);
    final comment = utf8.encode(part.comment);
    final row = BytesBuilder();
    rows.add(row);
    row
      ..add(_u32(0x02014b50))
      ..add(_u16(part.versionMadeBy))
      ..add(_u16(20))
      ..add(_u16(flags))
      ..add(_u16(method))
      ..add(_u16(part.time))
      ..add(_u16(part.date))
      ..add(_u32(crc))
      ..add(_u32(data.length))
      ..add(_u32(part.content.length))
      ..add(_u16(name.length))
      ..add(_u16(part.centralExtra.length))
      ..add(_u16(comment.length))
      ..add(_u16(0))
      ..add(_u16(0))
      ..add(_u32(part.externalAttributes))
      ..add(_u32(start - prefixBytes))
      ..add(name)
      ..add(part.centralExtra)
      ..add(comment);
  }
  final directoryAt = out.length - prefixBytes;
  final tail = commentBytes ?? utf8.encode(comment);
  final directory = BytesBuilder();
  for (final row in reverseDirectory ? rows.reversed : rows) {
    directory.add(row.toBytes());
  }
  out
    ..add(directory.toBytes())
    ..add(betweenDirectoryAndEnd)
    ..add(_u32(0x06054b50))
    ..add(_u16(0))
    ..add(_u16(0))
    ..add(_u16(parts.length))
    ..add(_u16(parts.length))
    ..add(_u32(directory.length))
    ..add(_u32(directoryAt))
    ..add(_u16(tail.length))
    ..add(tail);
  return BuiltZip(out.toBytes(), records);
}

Uint8List _u16(int v) =>
    Uint8List(2)..buffer.asByteData().setUint16(0, v, Endian.little);

Uint8List _u32(int v) =>
    Uint8List(4)..buffer.asByteData().setUint32(0, v, Endian.little);

/// An Info-ZIP "extended timestamp" extra field, as writers leave in both
/// headers: opaque to the patcher, which has to keep it.
List<int> timestampExtra(int seconds) => [
  0x55,
  0x54,
  5,
  0,
  1,
  ..._u32(seconds),
];
