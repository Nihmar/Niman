/// The local header and the data descriptor of one record, read and checked
/// against the directory's row for it.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:niman/src/epub/edit/zip_entry.dart';
import 'package:niman/src/epub/edit/zip_layout.dart';
import 'package:niman/src/epub/edit/zip_unsupported.dart';

const int _descriptorSignature = 0x08074b50;

/// The local header of a record: its fixed part, its name and its extra
/// field.
final class ZipLocal {
  new _(this.bytes, this.flags, this.extraLength);

  /// Reads the local header of [entry], which has [nameBytes] in the
  /// directory, and checks it (`parse`).
  ///
  /// Throws [ZipUnsupported].
  factory read(
    RandomAccessFile file,
    ZipEntry entry,
    Uint8List nameBytes,
    int recordEnd,
  ) {
    const most = zipLocalFixed + 2 * 0xFFFF;
    final room = recordEnd - entry.localOffset;
    return ZipLocal.parse(
      readExactly(file, entry.localOffset, room < most ? room : most),
      entry,
      nameBytes,
      recordEnd,
    );
  }

  /// The local header of [entry] at the start of [head], which holds at
  /// least the header; checks that it is the one the directory describes:
  /// the same name, method and, where the header holds them, sizes and CRC;
  /// and that the data fits the record, which ends at [recordEnd].
  ///
  /// Throws [ZipUnsupported].
  factory parse(
    Uint8List head,
    ZipEntry entry,
    Uint8List nameBytes,
    int recordEnd,
  ) {
    final name = entry.name;
    if (head.length < zipLocalFixed) {
      throw ZipUnsupported(
        ZipProblem.damaged,
        'the record of "$name" is shorter than its header',
      );
    }
    final view = ByteData.sublistView(head);
    if (view.getUint32(0, Endian.little) != zipLocalSignature) {
      throw ZipUnsupported(
        ZipProblem.damaged,
        'the record of "$name" does not start where the directory says',
      );
    }
    final flags = view.getUint16(6, Endian.little);
    final nameLength = view.getUint16(26, Endian.little);
    final extraLength = view.getUint16(28, Endian.little);
    if (flags & 0x2041 != 0) {
      throw ZipUnsupported(ZipProblem.encrypted, '"$name" is encrypted');
    }
    if (view.getUint16(8, Endian.little) != entry.method ||
        nameLength != nameBytes.length) {
      throw ZipUnsupported(
        ZipProblem.damaged,
        'the record of "$name" disagrees with the directory',
      );
    }
    final length = zipLocalFixed + nameLength + extraLength;
    if (head.length < length) {
      throw ZipUnsupported(
        ZipProblem.damaged,
        'the header of "$name" runs past its record',
      );
    }
    for (var i = 0; i < nameLength; i++) {
      if (head[zipLocalFixed + i] != nameBytes[i]) {
        throw ZipUnsupported(
          ZipProblem.damaged,
          'the record of "$name" has another name than the directory',
        );
      }
    }
    // With a data descriptor the header's own sizes are zero, and it is the
    // descriptor that carries them.
    if (flags & 8 == 0 &&
        (view.getUint32(14, Endian.little) != entry.crc ||
            view.getUint32(18, Endian.little) != entry.compressedSize ||
            view.getUint32(22, Endian.little) != entry.uncompressedSize)) {
      throw ZipUnsupported(
        ZipProblem.damaged,
        'the record of "$name" has other sizes than the directory',
      );
    }
    final local = ZipLocal._(
      Uint8List.sublistView(head, 0, length),
      flags,
      extraLength,
    );
    if (local.dataEnd(entry) > recordEnd) {
      throw ZipUnsupported(
        ZipProblem.damaged,
        'the data of "$name" runs past its record',
      );
    }
    return local;
  }

  /// The header: fixed part, name, extra field.
  final Uint8List bytes;

  /// The header's flags.
  final int flags;

  /// The length of the header's extra field.
  final int extraLength;

  /// Whether sizes and CRC follow the data, in a descriptor.
  bool get hasDescriptor => flags & 8 != 0;

  /// Where the data of [entry] starts in the file.
  int dataStart(ZipEntry entry) => entry.localOffset + bytes.length;

  /// Where the data of [entry] ends in the file.
  int dataEnd(ZipEntry entry) => dataStart(entry) + entry.compressedSize;

  /// The length of the data descriptor after the data of [entry], or zero
  /// when it has none. The descriptor is in the record, which ends at
  /// [recordEnd]; its signature is optional, and what it holds must be what
  /// the directory says.
  int descriptorLength(RandomAccessFile file, ZipEntry entry, int recordEnd) {
    if (!hasDescriptor) return 0;
    final at = dataEnd(entry);
    final room = recordEnd - at;
    final wrong = ZipUnsupported(
      ZipProblem.damaged,
      'the data descriptor of "${entry.name}" disagrees with the directory',
    );
    if (room < 12) throw wrong;
    final view = ByteData.sublistView(
      readExactly(file, at, room < 16 ? room : 16),
    );
    bool holds(int from) =>
        view.getUint32(from, Endian.little) == entry.crc &&
        view.getUint32(from + 4, Endian.little) == entry.compressedSize &&
        view.getUint32(from + 8, Endian.little) == entry.uncompressedSize;
    if (room >= 16 &&
        view.getUint32(0, Endian.little) == _descriptorSignature &&
        holds(4)) {
      return 16;
    }
    if (holds(0)) return 12;
    throw wrong;
  }
}
