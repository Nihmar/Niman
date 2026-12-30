/// How a file is encrypted on this device: in pieces, so that one can be read
/// or written alone.
///
///     "NIMANSL" 1 | salt (16) | piece | piece | …
///     piece: nonce (12) | up to 64 KB encrypted | tag (16)
///
/// Every file has a key of its own, out of the library's and its salt, and
/// every piece a nonce drawn each time it is written. A piece is bound to its
/// place and to whether it is the last, so none can be moved, repeated or cut
/// off without it being noticed.
library;

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hash;
import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';

/// How much of the content is in a piece.
const int sealedPiece = 64 << 10;

const int _nonce = 12;
const int _tag = 16;

/// How much longer a piece is once encrypted.
const int sealedExtra = _nonce + _tag;

const List<int> _magic = [0x4e, 0x49, 0x4d, 0x41, 0x4e, 0x53, 0x4c, 1];
const int _salt = 16;

/// Where the pieces begin.
const int sealedHeader = 24;

final math.Random _random = math.Random.secure();

/// [count] random bytes.
Uint8List sealedRandom(int count) {
  final out = Uint8List(count);
  for (var i = 0; i < count; i++) {
    out[i] = _random.nextInt(256);
  }
  return out;
}

/// The place of the last piece of a content [length] long: an empty one has a
/// piece too, which says that it is empty.
int lastPiece(int length) => length == 0 ? 0 : (length - 1) ~/ sealedPiece;

/// Where piece [index] is in the file.
int pieceOffset(int index) =>
    sealedHeader + index * (sealedPiece + sealedExtra);

/// How long a content [length] long is once encrypted.
int sealedLength(int length) =>
    sealedHeader + length + (lastPiece(length) + 1) * sealedExtra;

/// How long the content of an encrypted file [length] long is. One of nothing
/// at all is empty: it was made, and not written yet.
int openedLength(int length) {
  if (length < sealedHeader + sealedExtra) return 0;
  final body = length - sealedHeader;
  const whole = sealedPiece + sealedExtra;
  return body - ((body + whole - 1) ~/ whole) * sealedExtra;
}

/// What encrypts and opens the pieces of one file.
final class PieceCipher {
  new _(this.header, List<int> key) : _key = SecretKeyData(key);

  /// For a new file, under [key].
  factory fresh(List<int> key) {
    final header = Uint8List(sealedHeader)
      ..setAll(0, _magic)
      ..setAll(_magic.length, sealedRandom(_salt));
    return PieceCipher._(header, _fileKey(key, header));
  }

  /// For the file at [path] that begins with [header].
  factory of(List<int> key, Uint8List header, String path) {
    var known = header.length >= sealedHeader;
    for (var i = 0; known && i < _magic.length; i++) {
      known = header[i] == _magic[i];
    }
    if (!known) throw FileSystemException('Not an encrypted file', path);
    final own = Uint8List.fromList(header.sublist(0, sealedHeader));
    return PieceCipher._(own, _fileKey(key, own));
  }

  static List<int> _fileKey(List<int> key, Uint8List header) =>
      hash.Hmac(hash.sha256, key).convert(header).bytes;

  static const _cipher = DartChacha20.poly1305Aead();

  /// The start of the file.
  final Uint8List header;

  final SecretKeyData _key;

  static Uint8List _bound(int index, {required bool last}) {
    final out = Uint8List(9);
    ByteData.sublistView(out).setUint64(0, index);
    out[8] = last ? 1 : 0;
    return out;
  }

  DartCipherState _state(
    List<int> nonce,
    int index, {
    required bool last,
    required bool seal,
  }) => _cipher.newState()
    ..initializeSync(
      isEncrypting: seal,
      secretKey: _key,
      nonce: nonce,
      aad: _bound(index, last: last),
    );

  /// Encrypts [data], piece [index] of the file.
  // ponytail: about 40 MB/s in plain Dart; a native ChaCha20 if big files
  // turn out slow on phones.
  Uint8List seal(List<int> data, int index, {required bool last}) {
    final nonce = sealedRandom(_nonce);
    final state = _state(nonce, index, last: last, seal: true);
    final text = data.isEmpty ? data : Uint8List.fromList(data);
    final sealed = state.convertSync(text);
    return Uint8List(data.length + sealedExtra)
      ..setAll(0, nonce)
      ..setAll(_nonce, sealed)
      ..setAll(_nonce + data.length, state.mac.bytes);
  }

  /// Opens [piece], number [index] of the file at [path].
  Uint8List open(
    Uint8List piece,
    int index, {
    required bool last,
    required String path,
  }) {
    final end = piece.length - _tag;
    if (end < _nonce) throw FileSystemException('The file is cut short', path);
    try {
      final data =
          _state(
            Uint8List.sublistView(piece, 0, _nonce),
            index,
            last: last,
            seal: false,
          ).convertSync(
            Uint8List.fromList(Uint8List.sublistView(piece, _nonce, end)),
            expectedMac: Mac(Uint8List.sublistView(piece, end)),
          );
      return data is Uint8List ? data : Uint8List.fromList(data);
    } on SecretBoxAuthenticationError {
      throw FileSystemException('The file was changed or is damaged', path);
    }
  }
}

/// Encrypts a whole content with [key].
Uint8List sealBytes(List<int> key, List<int> data) {
  final cipher = PieceCipher.fresh(key);
  final bytes = data is Uint8List ? data : Uint8List.fromList(data);
  final out = Uint8List(sealedLength(bytes.length))..setAll(0, cipher.header);
  final last = lastPiece(bytes.length);
  for (var i = 0; i <= last; i++) {
    final piece = Uint8List.sublistView(
      bytes,
      i * sealedPiece,
      math.min((i + 1) * sealedPiece, bytes.length),
    );
    out.setAll(pieceOffset(i), cipher.seal(piece, i, last: i == last));
  }
  return out;
}

/// Opens a whole file [sealBytes] made, the one at [path].
Uint8List openBytes(List<int> key, Uint8List file, String path) {
  if (file.isEmpty) return Uint8List(0);
  final cipher = PieceCipher.of(key, file, path);
  final out = Uint8List(openedLength(file.length));
  final last = lastPiece(out.length);
  for (var i = 0; i <= last; i++) {
    final from = pieceOffset(i);
    final piece = Uint8List.sublistView(
      file,
      math.min(from, file.length),
      math.min(from + sealedPiece + sealedExtra, file.length),
    );
    out.setAll(
      i * sealedPiece,
      cipher.open(piece, i, last: i == last, path: path),
    );
  }
  return out;
}
