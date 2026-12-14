import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart' show getCrc32;
import 'package:niman/src/epub/edit/zip_entry.dart';
import 'package:niman/src/epub/edit/zip_layout.dart';
import 'package:niman/src/epub/edit/zip_local.dart';
import 'package:niman/src/epub/edit/zip_unsupported.dart';

/// The content of [entry], read from [file] within [limit] bytes and checked
/// against its CRC.
///
/// Throws [ZipUnsupported]: a method that is neither stored nor deflated, a
/// content over [limit], a record that disagrees with the directory, a CRC
/// that does not match.
Uint8List readZipEntry(
  RandomAccessFile file,
  ZipLayout layout,
  ZipEntry entry, {
  required int limit,
}) {
  final nameBytes = Uint8List.sublistView(
    layout.directory,
    entry.at + zipRowFixed,
    entry.at + zipRowFixed + entry.nameLength,
  );
  final end = layout.recordEnd(layout.byPlace.indexOf(entry));
  final local = ZipLocal.read(file, entry, nameBytes, end);
  // A deflated stream can be a little longer than what it holds.
  if (entry.uncompressedSize > limit ||
      entry.compressedSize > limit + (limit >> 2) + 64) {
    throw ZipUnsupported(
      ZipProblem.tooLarge,
      '"${entry.name}" is over $limit bytes',
    );
  }
  final data = readExactly(file, local.dataStart(entry), entry.compressedSize);
  final Uint8List content;
  switch (entry.method) {
    case 0:
      content = data;
    case 8:
      content = _inflate(data, limit, entry.name);
    default:
      throw ZipUnsupported(
        ZipProblem.method,
        '"${entry.name}" is stored with method ${entry.method}',
      );
  }
  if (content.length != entry.uncompressedSize ||
      getCrc32(content) != entry.crc) {
    throw ZipUnsupported(
      ZipProblem.damaged,
      '"${entry.name}" does not read as its directory says',
    );
  }
  return content;
}

Uint8List _inflate(Uint8List data, int limit, String name) {
  final out = BytesBuilder(copy: false);
  final sink = _LimitedSink(out, limit, name);
  final inflater = ZLibDecoder(raw: true).startChunkedConversion(sink);
  try {
    for (var at = 0; at < data.length; at += 1 << 16) {
      final to = at + (1 << 16) < data.length ? at + (1 << 16) : data.length;
      inflater.addSlice(data, at, to, false);
    }
    inflater.close();
  } on FormatException {
    throw ZipUnsupported(ZipProblem.damaged, '"$name" does not inflate');
  } on FileSystemException {
    throw ZipUnsupported(ZipProblem.damaged, '"$name" does not inflate');
  }
  return out.takeBytes();
}

final class _LimitedSink implements Sink<List<int>> {
  new(this._out, this._limit, this._name);

  final BytesBuilder _out;
  final int _limit;
  final String _name;

  @override
  void add(List<int> chunk) {
    if (_out.length + chunk.length > _limit) {
      throw ZipUnsupported(
        ZipProblem.tooLarge,
        '"$_name" inflates past $_limit bytes',
      );
    }
    _out.add(chunk);
  }

  @override
  void close() {}
}
