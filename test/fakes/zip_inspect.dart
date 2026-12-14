// Reads a written zip back, record by record, for the tests that hold a
// patched zip to the one it came from.
import 'dart:io';
import 'dart:typed_data';

import 'package:niman/src/epub/edit/zip_entry_read.dart';
import 'package:niman/src/epub/edit/zip_layout.dart';

/// What a zip file holds, record by record.
final class ZipInspection {
  /// Reads the zip at [path].
  factory read(String path) {
    final file = File(path).openSync();
    try {
      final layout = ZipLayout.read(file);
      final bytes = File(path).readAsBytesSync();
      final records = <String, Uint8List>{};
      final rows = <String, Uint8List>{};
      final order = <String>[];
      for (final (i, entry) in layout.byPlace.indexed) {
        order.add(entry.name);
        records[entry.name] = Uint8List.sublistView(
          bytes,
          entry.localOffset,
          layout.recordEnd(i),
        );
      }
      for (final entry in layout.entries) {
        // The row as it is, but for where its record is.
        final row = Uint8List.fromList(
          layout.directory.sublist(entry.at, entry.at + entry.length),
        );
        ByteData.sublistView(row).setUint32(42, 0, Endian.little);
        rows[entry.name] = row;
      }
      final contents = <String, Uint8List>{
        for (final entry in layout.entries)
          if (!entry.isFolder)
            entry.name: readZipEntry(file, layout, entry, limit: 1 << 30),
      };
      return ZipInspection._(
        bytes,
        records,
        rows,
        order,
        contents,
        layout.entries.map((e) => e.name).toList(),
        Uint8List.sublistView(bytes, layout.directoryEnd),
      );
    } finally {
      file.closeSync();
    }
  }

  new _(
    this.bytes,
    this.records,
    this.rows,
    this.fileOrder,
    this.contents,
    this.directoryOrder,
    this.tail,
  );

  /// The whole file.
  final Uint8List bytes;

  /// Each entry's record, by name.
  final Map<String, Uint8List> records;

  /// Each entry's directory row with its offset zeroed, by name.
  final Map<String, Uint8List> rows;

  /// The names in the order of the file.
  final List<String> fileOrder;

  /// What each entry holds, by name.
  final Map<String, Uint8List> contents;

  /// The names in the order of the directory.
  final List<String> directoryOrder;

  /// Everything after the directory: the end record and the comment.
  final Uint8List tail;
}
