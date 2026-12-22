/// A zip written again with some of its entries replaced, taken out or added.
///
/// Every other entry is copied as the bytes it is: its local header, its
/// extra fields, its data, its data descriptor, in the file's own order, and
/// its row of the directory, which changes in one field only (where the
/// record is now). The archive's comment, and whatever the format lets a
/// zip hold between the records and the end, are kept. A replaced entry
/// keeps its name, its date, its attributes and its extra fields, and takes
/// the new content, its CRC and its sizes, written in the header. An entry
/// taken out goes with its record and its row; an added one is written after
/// the others, before the directory, and is the directory's last.
///
/// Whole-file I/O is synchronous and bounded in memory: this runs inside
/// `Isolate.run`, and a book is never held whole.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:niman/src/epub/edit/partial_file_blocking.dart';
import 'package:niman/src/epub/edit/zip_entry.dart';
import 'package:niman/src/epub/edit/zip_layout.dart';
import 'package:niman/src/epub/edit/zip_local.dart';
import 'package:niman/src/epub/edit/zip_new_data.dart';
import 'package:niman/src/epub/edit/zip_new_entry.dart';
import 'package:niman/src/epub/edit/zip_unsupported.dart';

const int _chunk = 1 << 20;

/// The most a classic zip's offsets hold; one less than the field, whose
/// all-ones value is Zip64's marker.
const int _classicLimit = 0xFFFFFFFE;

/// The most entries a classic zip counts, for the same reason.
const int _maxEntries = 0xFFFE;

/// Writes the zip at [source] to [output] with each entry of [replacements]
/// (by its name, as `package:archive` reads it) holding the bytes it maps
/// to.
///
/// The entries of [removed] are left out, and those of [added] are new, each
/// stored as it is.
///
/// A name to replace or remove that the zip does not hold, or `mimetype`, or
/// a folder, is a [ZipEntryNotReplaceable], as is one to add that it does
/// hold; a zip that is not a plain classic one, or that disagrees with
/// itself, is a [ZipUnsupported]. Either way nothing is left at [output].
void patchZip(
  String source,
  Map<String, Uint8List> replacements,
  String output, {
  Map<String, Uint8List> added = const {},
  Set<String> removed = const {},
}) {
  final input = File(source).openSync();
  RandomAccessFile? out;
  try {
    final layout = ZipLayout.read(input);
    final targets = _targets(layout, replacements);
    final gone = {for (final name in removed) _entryOf(layout, name)};
    final fresh = _fresh(layout, added, removed);
    if (layout.entries.length - gone.length + fresh.length > _maxEntries) {
      throw const ZipUnsupported(
        ZipProblem.zip64,
        'the written zip would hold 65535 entries, which needs Zip64',
      );
    }
    out = File(output).openSync(mode: FileMode.write);
    _ZipWriter(input, out, layout, targets, gone, fresh).write();
    out
      ..flushSync()
      ..closeSync();
    out = null;
  } on Object {
    // Only what this made: a failure before it is a file left alone.
    if (out != null) {
      out.closeSync();
      dropPartialFileBlocking(output);
    }
    rethrow;
  } finally {
    input.closeSync();
  }
}

Map<ZipEntry, ZipNewData> _targets(
  ZipLayout layout,
  Map<String, Uint8List> replacements,
) {
  final targets = <ZipEntry, ZipNewData>{};
  for (final MapEntry(key: name, value: content) in replacements.entries) {
    final entry = _entryOf(layout, name);
    targets[entry] = ZipNewData.of(entry, content);
  }
  return targets;
}

/// The entry [name], which may be written again or taken out.
ZipEntry _entryOf(ZipLayout layout, String name) {
  final entry = layout.named(name);
  if (entry == null) {
    throw ZipEntryNotReplaceable(name, 'the book does not hold it');
  }
  if (name == 'mimetype') {
    throw ZipEntryNotReplaceable(name, 'the first entry is never rewritten');
  }
  if (entry.isFolder) {
    throw ZipEntryNotReplaceable(name, 'it is a folder');
  }
  return entry;
}

List<ZipNewEntry> _fresh(
  ZipLayout layout,
  Map<String, Uint8List> added,
  Set<String> removed,
) {
  final now = DateTime.now();
  return [
    for (final MapEntry(key: name, value: content) in added.entries)
      if (layout.named(name) != null && !removed.contains(name))
        throw ZipEntryNotReplaceable(name, 'the book holds it already')
      else
        ZipNewEntry(name, ZipNewData.asIs(content), now),
  ];
}

final class _ZipWriter {
  new(
    this._input,
    this._out,
    this._layout,
    this._targets,
    this._gone,
    this._fresh,
  );

  final RandomAccessFile _input;
  final RandomAccessFile _out;
  final ZipLayout _layout;
  final Map<ZipEntry, ZipNewData> _targets;
  final Set<ZipEntry> _gone;
  final List<ZipNewEntry> _fresh;
  final Uint8List _buffer = Uint8List(_chunk);
  final Map<ZipEntry, int> _placed = {};
  int _position = 0;

  void write() {
    final records = _layout.byPlace;
    for (var i = 0; i < records.length; i++) {
      final entry = records[i];
      if (_gone.contains(entry)) continue;
      _placed[entry] = _checked(_position);
      final end = _layout.recordEnd(i);
      // The record's first chunk: what the header is checked on, and the
      // first bytes of what is copied.
      final room = end - entry.localOffset;
      final got = room < _chunk ? room : _chunk;
      _input.setPositionSync(entry.localOffset);
      _readHead(got);
      final local = ZipLocal.parse(
        Uint8List.sublistView(_buffer, 0, got),
        entry,
        _nameBytes(entry),
        end,
      );
      final data = _targets[entry];
      if (data == null) {
        _out.writeFromSync(_buffer, 0, got);
        _position += got;
        _copy(entry.localOffset + got, end);
      } else {
        _replace(entry, local, data, end);
      }
    }
    final added = <Uint8List>[];
    for (final entry in _fresh) {
      added.add(entry.row(_checked(_position)));
      _put(entry.header);
      _put(entry.data.stored);
    }
    final directoryAt = _checked(_position);
    _putDirectory(added);
    final directoryLength = _position - directoryAt;
    _copy(_layout.directoryEnd, _layout.endAt);
    _writeEnd(directoryAt, directoryLength);
  }

  void _readHead(int length) {
    var got = 0;
    while (got < length) {
      final read = _input.readIntoSync(_buffer, got, length);
      if (read <= 0) {
        throw const ZipUnsupported(ZipProblem.damaged, 'the zip ended early');
      }
      got += read;
    }
  }

  Uint8List _nameBytes(ZipEntry entry) => Uint8List.sublistView(
    _layout.directory,
    entry.at + zipRowFixed,
    entry.at + zipRowFixed + entry.nameLength,
  );

  int _checked(int offset) {
    if (offset > _classicLimit) {
      throw const ZipUnsupported(
        ZipProblem.zip64,
        'the written zip would pass 4 GiB, which needs Zip64',
      );
    }
    return offset;
  }

  void _replace(ZipEntry entry, ZipLocal local, ZipNewData data, int end) {
    final descriptor = local.descriptorLength(_input, entry, end);
    final header = Uint8List.fromList(local.bytes);
    data.intoLocal(header, entry.method);
    _put(header);
    _put(data.stored);
    _copy(local.dataEnd(entry) + descriptor, end);
  }

  /// The directory as it is now: every row where its record went, the
  /// replaced entries' rows with what they hold, no row of one taken out, and
  /// the [added] rows last.
  void _putDirectory(List<Uint8List> added) {
    final directory = Uint8List.fromList(_layout.directory);
    final view = ByteData.sublistView(directory);
    for (final entry in _layout.entries) {
      if (_gone.contains(entry)) continue;
      view.setUint32(entry.at + 42, _placed[entry]!, Endian.little);
      _targets[entry]?.intoRow(
        Uint8List.sublistView(directory, entry.at, entry.at + entry.length),
        entry.method,
      );
    }
    if (_gone.isEmpty) {
      _put(directory);
    } else {
      for (final entry in _layout.entries) {
        if (_gone.contains(entry)) continue;
        _put(
          Uint8List.sublistView(directory, entry.at, entry.at + entry.length),
        );
      }
    }
    added.forEach(_put);
  }

  void _writeEnd(int directoryAt, int directoryLength) {
    final end = readExactly(
      _input,
      _layout.endAt,
      _layout.length - _layout.endAt,
    );
    final count = _layout.entries.length - _gone.length + _fresh.length;
    ByteData.sublistView(end)
      ..setUint16(8, count, Endian.little)
      ..setUint16(10, count, Endian.little)
      ..setUint32(12, directoryLength, Endian.little)
      ..setUint32(16, directoryAt, Endian.little);
    _put(end);
  }

  void _put(Uint8List bytes) {
    _out.writeFromSync(bytes);
    _position += bytes.length;
  }

  /// Copies [from] up to [to] of the source, in chunks.
  void _copy(int from, int to) {
    _input.setPositionSync(from);
    var left = to - from;
    while (left > 0) {
      final want = left < _chunk ? left : _chunk;
      final got = _input.readIntoSync(_buffer, 0, want);
      if (got <= 0) {
        throw const ZipUnsupported(ZipProblem.damaged, 'the zip ended early');
      }
      _out.writeFromSync(_buffer, 0, got);
      _position += got;
      left -= got;
    }
  }
}
