/// A picture's size read from the head of its file (#1420), without
/// decoding it.
library;

import 'dart:typed_data';

/// The width and the height of a picture, in pixels.
typedef PictureSize = ({int width, int height});

/// The size of the picture whose first bytes are [head], or null when they
/// are not a JPEG, PNG, GIF, WebP or BMP header, or stop before the size.
///
/// A few hundred bytes hold it in every format but a JPEG with a large
/// thumbnail or profile ahead of its frame header, which can take tens of
/// kilobytes.
PictureSize? pictureSizeOf(Uint8List head) {
  final size = _read(head);
  if (size == null || size.width <= 0 || size.height <= 0) return null;
  return size;
}

PictureSize? _read(Uint8List b) {
  if (b.length < 12) return null;
  if (b[0] == 0xFF && b[1] == 0xD8) return _jpeg(b);
  if (b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47) {
    return _png(b);
  }
  if (b[0] == 0x47 && b[1] == 0x49 && b[2] == 0x46) return _gif(b);
  if (b[0] == 0x42 && b[1] == 0x4D) return _bmp(b);
  if (_is(b, 0, 'RIFF') && _is(b, 8, 'WEBP')) return _webp(b);
  return null;
}

bool _is(Uint8List b, int at, String tag) {
  if (at + tag.length > b.length) return false;
  for (var i = 0; i < tag.length; i++) {
    if (b[at + i] != tag.codeUnitAt(i)) return false;
  }
  return true;
}

int _be16(Uint8List b, int at) => (b[at] << 8) | b[at + 1];

int _be32(Uint8List b, int at) =>
    (b[at] << 24) | (b[at + 1] << 16) | (b[at + 2] << 8) | b[at + 3];

int _le16(Uint8List b, int at) => b[at] | (b[at + 1] << 8);

int _le24(Uint8List b, int at) => b[at] | (b[at + 1] << 8) | (b[at + 2] << 16);

int _le32(Uint8List b, int at) => _le24(b, at) | (b[at + 3] << 24);

/// The segments are walked by their lengths, so the thumbnail an Exif
/// segment holds is skipped with it and its own frame header is not taken
/// for the picture's.
PictureSize? _jpeg(Uint8List b) {
  var at = 2;
  while (at + 4 <= b.length) {
    if (b[at] != 0xFF) return null;
    final marker = b[at + 1];
    if (marker == 0xFF) {
      at++;
      continue;
    }
    // Standalone markers carry no length.
    if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD9)) {
      if (marker == 0xD9) {
        return null;
      }
      at += 2;
      continue;
    }
    final isFrame =
        marker >= 0xC0 &&
        marker <= 0xCF &&
        marker != 0xC4 &&
        marker != 0xC8 &&
        marker != 0xCC;
    if (isFrame) {
      if (at + 9 > b.length) return null;
      return (width: _be16(b, at + 7), height: _be16(b, at + 5));
    }
    at += 2 + _be16(b, at + 2);
  }
  return null;
}

PictureSize? _png(Uint8List b) {
  if (b.length < 24 || !_is(b, 12, 'IHDR')) return null;
  return (width: _be32(b, 16), height: _be32(b, 20));
}

PictureSize? _gif(Uint8List b) {
  if (b.length < 10) return null;
  return (width: _le16(b, 6), height: _le16(b, 8));
}

PictureSize? _bmp(Uint8List b) {
  if (b.length < 26) return null;
  final header = _le32(b, 14);
  if (header == 12) return (width: _le16(b, 18), height: _le16(b, 20));
  // The height is negative in a picture stored from the top.
  final width = _signed32(_le32(b, 18));
  final height = _signed32(_le32(b, 22));
  return (width: width.abs(), height: height.abs());
}

int _signed32(int value) => value >= 0x80000000 ? value - 0x100000000 : value;

PictureSize? _webp(Uint8List b) {
  if (_is(b, 12, 'VP8X')) {
    if (b.length < 30) return null;
    return (width: _le24(b, 24) + 1, height: _le24(b, 27) + 1);
  }
  if (_is(b, 12, 'VP8L')) {
    if (b.length < 25 || b[20] != 0x2F) return null;
    final bits = _le32(b, 21);
    return (width: (bits & 0x3FFF) + 1, height: ((bits >> 14) & 0x3FFF) + 1);
  }
  if (_is(b, 12, 'VP8 ')) {
    final startCode = b.length >= 30 && b[23] == 0x9D && b[24] == 0x01;
    if (!startCode || b[25] != 0x2A) return null;
    return (width: _le16(b, 26) & 0x3FFF, height: _le16(b, 28) & 0x3FFF);
  }
  return null;
}
