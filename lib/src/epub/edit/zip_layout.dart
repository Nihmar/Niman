/// Where everything in a zip is, read from its directory alone.
///
/// A classic zip, as books are: one disk, no Zip64, the first record at the
/// start of the file. The directory is read whole (it is a few kilobytes to
/// a few megabytes, bounded), the records are not read at all; what does not
/// fit that shape is a [ZipUnsupported] with the reason, never a guess.
library;

import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:niman/src/epub/edit/zip_entry.dart';
import 'package:niman/src/epub/edit/zip_entry_name.dart';
import 'package:niman/src/epub/edit/zip_unsupported.dart';

/// The signature that opens a record's local header.
const int zipLocalSignature = 0x04034b50;

/// The signature that opens a row of the central directory.
const int zipRowSignature = 0x02014b50;

/// The signature of the end-of-directory record.
const int zipEndSignature = 0x06054b50;

const int _zip64LocatorSignature = 0x07064b50;

/// The fixed part of a local header, before its name.
const int zipLocalFixed = 30;

/// The fixed part of a directory row, before its name.
const int zipRowFixed = 46;

/// The most a directory may weigh: a hundred thousand files' rows is about
/// ten megabytes.
const int zipMaxDirectoryBytes = 64 << 20;

const int _endFixed = 22;
const int _maxComment = 0xFFFF;
const int _classicMax = 0xFFFFFFFF;

/// Reads [length] bytes of [file] from [at], all of them or a
/// [ZipUnsupported].
Uint8List readExactly(RandomAccessFile file, int at, int length) {
  file.setPositionSync(at);
  final bytes = Uint8List(length);
  var got = 0;
  while (got < length) {
    final read = file.readIntoSync(bytes, got, length);
    if (read <= 0) {
      throw ZipUnsupported(
        ZipProblem.damaged,
        'the file ends at ${at + got}, $length bytes wanted at $at',
      );
    }
    got += read;
  }
  return bytes;
}

/// A zip's directory and what it says about the records.
final class ZipLayout {
  new _({
    required this.length,
    required this.directoryAt,
    required this.directory,
    required this.endAt,
    required this.entries,
    required this.byPlace,
  });

  /// Reads the directory of [file].
  ///
  /// Throws [ZipUnsupported].
  factory read(RandomAccessFile file) {
    final length = file.lengthSync();
    final found = _findEnd(file, length);
    if (found.prefixed) {
      throw const ZipUnsupported(
        ZipProblem.prefixed,
        'the zip starts after other bytes',
      );
    }
    final end = found.record;
    final view = ByteData.sublistView(end);
    final count = view.getUint16(10, Endian.little);
    final directoryLength = view.getUint32(12, Endian.little);
    final directoryAt = view.getUint32(16, Endian.little);
    if (found.zip64Locator ||
        count == 0xFFFF ||
        directoryLength == _classicMax ||
        directoryAt == _classicMax) {
      throw const ZipUnsupported(ZipProblem.zip64, 'a Zip64 directory');
    }
    if (view.getUint16(4, Endian.little) != 0 ||
        view.getUint16(6, Endian.little) != 0 ||
        view.getUint16(8, Endian.little) != count) {
      throw const ZipUnsupported(ZipProblem.multiDisk, 'a zip in pieces');
    }
    if (directoryLength > zipMaxDirectoryBytes) {
      throw ZipUnsupported(
        ZipProblem.tooLarge,
        'a directory of $directoryLength bytes',
      );
    }
    final directory = readExactly(file, directoryAt, directoryLength);
    final entries = _rows(directory, count);
    return ZipLayout._(
      length: length,
      directoryAt: directoryAt,
      directory: directory,
      endAt: found.at,
      entries: entries,
      byPlace: _placed(entries, directoryAt),
    );
  }

  /// The file's length.
  final int length;

  /// Where the directory starts.
  final int directoryAt;

  /// The directory's bytes: rows, one after the other.
  final Uint8List directory;

  /// Where the end-of-directory record starts.
  final int endAt;

  /// The rows, in the directory's order.
  final List<ZipEntry> entries;

  /// The rows, in the order their records are in the file.
  final List<ZipEntry> byPlace;

  /// Where the directory ends.
  int get directoryEnd => directoryAt + directory.length;

  /// Where the record of [byPlace]`[index]` ends: where the next one starts,
  /// or the directory. Anything between two records belongs to the first.
  int recordEnd(int index) =>
      index + 1 < byPlace.length ? byPlace[index + 1].localOffset : directoryAt;

  late final Map<ZipEntry, int> _placeOf = {
    for (final (i, entry) in byPlace.indexed) entry: i,
  };

  /// Where the record of [entry] ends ([recordEnd]).
  int recordEndOf(ZipEntry entry) => recordEnd(_placeOf[entry]!);

  late final Map<String, ZipEntry> _byName = {
    for (final entry in entries) entry.name: entry,
  };

  /// The row named [name], or null.
  ZipEntry? named(String name) => _byName[name];
}

typedef _End = ({Uint8List record, int at, bool zip64Locator, bool prefixed});

_End _findEnd(RandomAccessFile file, int length) {
  final tailLength = min(length, _maxComment + _endFixed + 20);
  final tailAt = length - tailLength;
  final tail = readExactly(file, tailAt, tailLength);
  final view = ByteData.sublistView(tail);
  final found = <_End>[];
  for (var at = tailLength - _endFixed; at >= 0; at--) {
    if (view.getUint32(at, Endian.little) != zipEndSignature) continue;
    final comment = view.getUint16(at + 20, Endian.little);
    // The one that is last in the file: a comment may hold the signature
    // too, but only the real record's comment reaches the end of the file.
    if (at + _endFixed + comment != tailLength) continue;
    final record = Uint8List.sublistView(tail, at, tailLength);
    final fit = _directoryFits(file, record, tailAt + at);
    if (fit == _Fit.no) continue;
    found.add((
      record: record,
      at: tailAt + at,
      prefixed: fit == _Fit.prefixed,
      zip64Locator:
          at >= 20 &&
          view.getUint32(at - 20, Endian.little) == _zip64LocatorSignature,
    ));
  }
  if (found.isEmpty) {
    throw const ZipUnsupported(ZipProblem.notAZip, 'no end of directory');
  }
  if (found.length > 1) {
    throw const ZipUnsupported(
      ZipProblem.damaged,
      'more than one end of directory fits the file',
    );
  }
  return found.single;
}

enum _Fit { yes, prefixed, no }

/// Whether [record], found at [at], points at a directory that is there; or
/// that is just before it, where a zip that something was put before would
/// have it.
_Fit _directoryFits(RandomAccessFile file, Uint8List record, int at) {
  final view = ByteData.sublistView(record);
  final size = view.getUint32(12, Endian.little);
  final start = view.getUint32(16, Endian.little);
  // A saturated field is Zip64's, and refused later with its name.
  if (size == _classicMax || start == _classicMax) return _Fit.yes;
  if (size == 0) return start <= at ? _Fit.yes : _Fit.no;
  if (size < 4) return _Fit.no;
  bool rowAt(int where) =>
      where >= 0 &&
      where + 4 <= at &&
      ByteData.sublistView(readExactly(file, where, 4))
              .getUint32(0, Endian.little) ==
          zipRowSignature;
  if (start + size <= at && rowAt(start)) return _Fit.yes;
  return at - size > start && rowAt(at - size) ? _Fit.prefixed : _Fit.no;
}

List<ZipEntry> _rows(Uint8List directory, int count) {
  final view = ByteData.sublistView(directory);
  final entries = <ZipEntry>[];
  final names = <String>{};
  var at = 0;
  for (var i = 0; i < count; i++) {
    if (at + zipRowFixed > directory.length ||
        view.getUint32(at, Endian.little) != zipRowSignature) {
      throw ZipUnsupported(
        ZipProblem.damaged,
        'row $i is not in the directory',
      );
    }
    final nameLength = view.getUint16(at + 28, Endian.little);
    final extraLength = view.getUint16(at + 30, Endian.little);
    final commentLength = view.getUint16(at + 32, Endian.little);
    final length = zipRowFixed + nameLength + extraLength + commentLength;
    if (at + length > directory.length) {
      throw ZipUnsupported(ZipProblem.damaged, 'row $i runs past the end');
    }
    final nameBytes = Uint8List.sublistView(
      directory,
      at + zipRowFixed,
      at + zipRowFixed + nameLength,
    );
    final extra = Uint8List.sublistView(
      directory,
      at + zipRowFixed + nameLength,
      at + zipRowFixed + nameLength + extraLength,
    );
    final flags = view.getUint16(at + 8, Endian.little);
    final compressed = view.getUint32(at + 20, Endian.little);
    final uncompressed = view.getUint32(at + 24, Endian.little);
    final offset = view.getUint32(at + 42, Endian.little);
    final disk = view.getUint16(at + 34, Endian.little);
    final name = zipEntryName(nameBytes, extra);
    // Bit 0 encrypts; bit 6 is strong encryption; bit 13 masks the headers.
    if (flags & 0x2041 != 0) {
      throw ZipUnsupported(ZipProblem.encrypted, '"$name" is encrypted');
    }
    if (compressed == _classicMax ||
        uncompressed == _classicMax ||
        offset == _classicMax ||
        disk == 0xFFFF ||
        _hasZip64Field(extra)) {
      throw ZipUnsupported(ZipProblem.zip64, '"$name" is a Zip64 entry');
    }
    if (disk != 0) {
      throw ZipUnsupported(ZipProblem.multiDisk, '"$name" is on disk $disk');
    }
    if (!names.add(name)) {
      throw ZipUnsupported(
        ZipProblem.duplicateName,
        'two entries are named "$name"',
      );
    }
    entries.add(
      ZipEntry(
        at: at,
        length: length,
        name: name,
        nameLength: nameLength,
        extraLength: extraLength,
        flags: flags,
        method: view.getUint16(at + 10, Endian.little),
        crc: view.getUint32(at + 16, Endian.little),
        compressedSize: compressed,
        uncompressedSize: uncompressed,
        localOffset: offset,
      ),
    );
    at += length;
  }
  if (at != directory.length) {
    throw ZipUnsupported(
      ZipProblem.damaged,
      '${directory.length - at} bytes in the directory belong to no row',
    );
  }
  return entries;
}

bool _hasZip64Field(Uint8List extra) {
  final view = ByteData.sublistView(extra);
  var at = 0;
  while (extra.length - at >= 4) {
    if (view.getUint16(at, Endian.little) == 1) return true;
    at += 4 + view.getUint16(at + 2, Endian.little);
  }
  return false;
}

List<ZipEntry> _placed(List<ZipEntry> entries, int directoryAt) {
  final placed = [...entries]
    ..sort((a, b) => a.localOffset.compareTo(b.localOffset));
  if (placed.isEmpty) return placed;
  if (placed.first.localOffset != 0) {
    throw ZipUnsupported(
      ZipProblem.prefixed,
      '${placed.first.localOffset} bytes before the first record',
    );
  }
  for (var i = 0; i < placed.length; i++) {
    final entry = placed[i];
    final end = i + 1 < placed.length ? placed[i + 1].localOffset : directoryAt;
    if (i + 1 < placed.length && end == entry.localOffset) {
      throw ZipUnsupported(
        ZipProblem.damaged,
        '"${entry.name}" and "${placed[i + 1].name}" share a record',
      );
    }
    final least =
        entry.localOffset +
        zipLocalFixed +
        entry.nameLength +
        entry.compressedSize;
    if (least > end) {
      throw ZipUnsupported(
        ZipProblem.damaged,
        '"${entry.name}" runs past its place in the file',
      );
    }
  }
  return placed;
}
