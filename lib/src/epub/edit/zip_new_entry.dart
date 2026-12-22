import 'dart:convert';
import 'dart:typed_data';

import 'package:niman/src/epub/edit/zip_layout.dart';
import 'package:niman/src/epub/edit/zip_new_data.dart';

/// An entry a zip did not have: its name, its content and when it was made,
/// as its local header and its row of the directory say them.
final class ZipNewEntry {
  /// The entry [name] holding [data], dated [made].
  new(String name, this.data, DateTime made)
    : _name = utf8.encode(name),
      _made = made;

  /// The content.
  final ZipNewData data;

  final Uint8List _name;
  final DateTime _made;

  /// Bit 11, for a name that is not ASCII: it is UTF-8.
  int get _flags => _name.any((byte) => byte >= 0x80) ? 0x0800 : 0;

  int get _version => data.method == 8 ? 20 : 10;

  int get _time =>
      (_made.hour << 11) | (_made.minute << 5) | (_made.second >> 1);

  int get _date =>
      ((_made.year.clamp(1980, 2107) - 1980) << 9) |
      (_made.month << 5) |
      _made.day;

  /// What the header and the row have in common, written into [view] from
  /// [at]: the version needed to the length of the name.
  void _common(ByteData view, int at) => view
    ..setUint16(at, _version, Endian.little)
    ..setUint16(at + 2, _flags, Endian.little)
    ..setUint16(at + 4, data.method, Endian.little)
    ..setUint16(at + 6, _time, Endian.little)
    ..setUint16(at + 8, _date, Endian.little)
    ..setUint32(at + 10, data.crc, Endian.little)
    ..setUint32(at + 14, data.compressedSize, Endian.little)
    ..setUint32(at + 18, data.uncompressedSize, Endian.little)
    ..setUint16(at + 22, _name.length, Endian.little);

  /// The local header, which the data follows.
  Uint8List get header {
    final bytes = Uint8List(zipLocalFixed + _name.length)
      ..setAll(zipLocalFixed, _name);
    final view = ByteData.sublistView(bytes)
      ..setUint32(0, zipLocalSignature, Endian.little);
    _common(view, 4);
    return bytes;
  }

  /// The row of the directory, for a record that is at [offset].
  Uint8List row(int offset) {
    final bytes = Uint8List(zipRowFixed + _name.length)
      ..setAll(zipRowFixed, _name);
    final view = ByteData.sublistView(bytes)
      ..setUint32(0, zipRowSignature, Endian.little)
      ..setUint16(4, 20, Endian.little);
    _common(view, 6);
    view.setUint32(42, offset, Endian.little);
    return bytes;
  }
}
