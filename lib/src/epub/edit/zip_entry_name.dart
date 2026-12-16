/// The name `package:archive` resolves a zip entry to.
///
/// The reader finds an entry by that name, so the writer replaces the entry
/// the reader would have found: the same bytes read the same way. Written
/// down again here because the archive's own function is private; a test
/// holds the two together.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart' show getCrc32;

const String _cp437High =
    'ÇüéâäàåçêëèïîìÄÅÉæÆôöòûùÿÖÜ¢£¥₧ƒáíóúñÑªº¿⌐¬½¼¡«»'
    '░▒▓│┤╡╢╖╕╣║╗╝╜╛┐└┴┬├─┼╞╟╚╔╩╦╠═╬╧╨╤╥╙╘╒╓╫╪┘┌█▄▌▐▀'
    'αßΓπΣσµτΦΘΩδ∞φε∩≡±≥≤⌠⌡÷≈°∙·√ⁿ²■ ';

/// The extra field that carries a name in UTF-8 beside the one in the
/// header (Info-ZIP's Unicode Path).
const int _unicodePathId = 0x7075;

/// The name of the entry whose name is [name] and whose extra field is
/// [extra]: the name as UTF-8 when it is valid UTF-8 (whatever the flag
/// says), else as code page 437, and a Unicode Path field that vouches for
/// these very bytes ahead of both.
String zipEntryName(Uint8List name, Uint8List extra) {
  final fromField = _unicodePath(name, extra);
  if (fromField != null) return fromField;
  try {
    return utf8.decode(name);
  } on FormatException {
    return String.fromCharCodes(
      name.map((c) => c < 0x80 ? c : _cp437High.codeUnitAt(c - 0x80)),
    );
  }
}

/// The last well-formed Unicode Path field of [extra] that names [name].
String? _unicodePath(Uint8List name, Uint8List extra) {
  if (extra.length < 4) return null;
  String? found;
  final view = ByteData.sublistView(extra);
  var at = 0;
  while (extra.length - at >= 4) {
    final id = view.getUint16(at, Endian.little);
    var size = view.getUint16(at + 2, Endian.little);
    at += 4;
    if (size > extra.length - at) size = extra.length - at;
    if (id == _unicodePathId) {
      found = _unicodePathOf(name, Uint8List.sublistView(extra, at, at + size));
    }
    at += size;
  }
  return found;
}

String? _unicodePathOf(Uint8List name, Uint8List field) {
  if (field.length < 5 || field[0] != 1) return null;
  final crc = ByteData.sublistView(field).getUint32(1, Endian.little);
  if (crc != getCrc32(name)) return null;
  try {
    final path = utf8.decode(Uint8List.sublistView(field, 5));
    return path.isEmpty ? null : path;
  } on FormatException {
    return null;
  }
}
