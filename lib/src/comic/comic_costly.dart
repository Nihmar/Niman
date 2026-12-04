/// Which comic archives are costly to read a page from (#1420).
///
/// A zip, a tar and a RAR packed file by file give any page for what that
/// page costs. A 7z packs its files in blocks, and a solid RAR packs them as
/// one stream: a page deep in one is reached by decoding what comes before
/// it, and the reader holds what it decoded. Those archives are read once,
/// in the order they are packed in, into the page cache.
library;

import 'dart:typed_data';

/// The bytes of a RAR file a main header lies in: past its signature, the
/// header is a few dozen bytes.
const int rarHeadLength = 64;

/// Whether the RAR archive whose first bytes are [head] is solid: null when
/// they are not a RAR header this can read (a self-extracting stub ahead of
/// it, a version it does not know).
bool? rarIsSolid(Uint8List head) {
  // RAR 5: the signature, then the main header: its CRC (4), its size, its
  // type (1), its flags and, when they say so, its extra size, then the
  // archive flags, whose 0x0004 says solid.
  if (_startsWith(head, const [0x52, 0x61, 0x72, 0x21, 0x1A, 0x07, 0x01, 0])) {
    final size = _vint(head, 8 + 4);
    if (size == null) return null;
    var at = size.next;
    final type = _vint(head, at);
    if (type == null || type.value != 1) return null;
    final flags = _vint(head, type.next);
    if (flags == null) return null;
    at = flags.next;
    if (flags.value & 0x1 != 0) {
      final extra = _vint(head, at);
      if (extra == null) return null;
      at = extra.next;
    }
    if (flags.value & 0x2 != 0) {
      final data = _vint(head, at);
      if (data == null) return null;
      at = data.next;
    }
    final archive = _vint(head, at);
    return archive == null ? null : archive.value & 0x4 != 0;
  }
  // RAR 4: the signature, then the main header: its CRC (2), its type
  // (0x73) and its flags (2), whose 0x0008 says solid.
  if (_startsWith(head, const [0x52, 0x61, 0x72, 0x21, 0x1A, 0x07, 0x00])) {
    if (head.length < 7 + 5 || head[9] != 0x73) return null;
    return (head[10] | (head[11] << 8)) & 0x0008 != 0;
  }
  return null;
}

bool _startsWith(Uint8List bytes, List<int> prefix) {
  if (bytes.length < prefix.length) return false;
  for (var i = 0; i < prefix.length; i++) {
    if (bytes[i] != prefix[i]) return false;
  }
  return true;
}

/// A RAR 5 variable-length integer at [at]: seven bits a byte, the high bit
/// saying another follows; null when [bytes] end inside it.
({int value, int next})? _vint(Uint8List bytes, int at) {
  var value = 0;
  var next = at;
  for (var shift = 0; shift < 63 && next < bytes.length; shift += 7) {
    final byte = bytes[next++];
    value |= (byte & 0x7F) << shift;
    if (byte & 0x80 == 0) return (value: value, next: next);
  }
  return null;
}
