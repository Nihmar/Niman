/// Encryption with a key both ends hold: the pieces and the entries of a
/// library's files, the payload of a link.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hash;
import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
import 'package:niman/src/sync/server/server_format.dart';

/// Something encrypted that this device cannot open: another key made it, or
/// it was changed on the way.
final class ServerSealed implements Exception {
  /// What could not be opened, for the log.
  const new(this.what);

  /// What could not be opened.
  final String what;

  @override
  String toString() => 'cannot be opened: $what';
}

/// Something made by a newer Niman, in a format this one does not know.
final class ServerTooNew implements Exception {
  /// A newer format was met.
  const new();

  @override
  String toString() => 'made by a newer version of Niman';
}

/// The key for one [purpose] out of [key] (HKDF-SHA256 with no salt, one
/// block), so that no two uses of a key ever share one.
Uint8List subkey(List<int> key, String purpose) {
  final extracted = hash.Hmac(hash.sha256, Uint8List(32)).convert(key).bytes;
  return Uint8List.fromList(
    hash.Hmac(
      hash.sha256,
      extracted,
    ).convert([...utf8.encode('niman $purpose'), 1]).bytes,
  );
}

const Cipher _xchacha = DartXchacha20.poly1305Aead();

/// XChaCha20-Poly1305 blobs: a version, the key's generation, a random nonce,
/// then the content, compressed when that makes it smaller.
abstract final class ServerCipher {
  static const _header = 5;
  static const _nonce = 24;
  static const _tag = 16;

  static List<int> _bound(String purpose, String context, List<int> header) => [
    ...utf8.encode('$purpose|$context|'),
    ...header,
  ];

  /// Which generation of the key [blob] was made with.
  static int epochOf(Uint8List blob) {
    if (blob.length < _header + _nonce + _tag) {
      throw const ServerSealed('too short');
    }
    if (blob[0] != blobVersion) {
      if (blob[0] > blobVersion) throw const ServerTooNew();
      throw const ServerSealed('not of this format');
    }
    return ByteData.sublistView(blob).getUint32(1);
  }

  /// Encrypts [data] with [key], of generation [epoch], for [purpose] in
  /// [context]: it opens only when both are named again. [nonce] is for the
  /// examples of the tests alone.
  static Future<Uint8List> seal(
    List<int> data, {
    required List<int> key,
    required int epoch,
    required String purpose,
    required String context,
    List<int>? nonce,
  }) async {
    final header = Uint8List(_header)..[0] = blobVersion;
    ByteData.sublistView(header).setUint32(1, epoch);
    final with_ = nonce ?? randomBytes(_nonce);
    final box = await _xchacha.encrypt(
      _pack(data),
      secretKey: SecretKeyData(subkey(key, purpose)),
      nonce: with_,
      aad: _bound(purpose, context, header),
    );
    final out = BytesBuilder(copy: false)
      ..add(header)
      ..add(with_)
      ..add(box.cipherText)
      ..add(box.mac.bytes);
    return out.takeBytes();
  }

  /// Opens a [blob] made by [seal]; throws [ServerSealed].
  static Future<Uint8List> open(
    Uint8List blob, {
    required List<int> key,
    required String purpose,
    required String context,
  }) async {
    epochOf(blob);
    final end = blob.length - _tag;
    try {
      final packed = await _xchacha.decrypt(
        SecretBox(
          Uint8List.sublistView(blob, _header + _nonce, end),
          nonce: Uint8List.sublistView(blob, _header, _header + _nonce),
          mac: Mac(Uint8List.sublistView(blob, end)),
        ),
        secretKey: SecretKeyData(subkey(key, purpose)),
        aad: _bound(purpose, context, Uint8List.sublistView(blob, 0, _header)),
      );
      return _unpack(packed);
    } on SecretBoxAuthenticationError {
      throw ServerSealed(purpose);
    }
  }

  static final ZLibEncoder _zip = ZLibEncoder();

  static Uint8List _pack(List<int> data) {
    // Photographs and archives do not get smaller: a look at the start says
    // so without compressing all of it.
    const sample = 16 << 10;
    final small = data.length > sample * 4
        ? _zip.convert(data.sublist(0, sample)).length < sample * 9 ~/ 10
        : data.length > 64;
    final zipped = small ? _zip.convert(data) : null;
    final smaller = zipped != null && zipped.length < data.length;
    final body = smaller ? zipped : data;
    return Uint8List(body.length + 1)
      ..[0] = smaller ? 1 : 0
      ..setRange(1, body.length + 1, body);
  }

  static Uint8List _unpack(List<int> packed) {
    if (packed.isEmpty) throw const ServerSealed('empty');
    final body = packed.sublist(1);
    if (packed.first == 0) return Uint8List.fromList(body);
    // Counted as it grows: a few bytes can say they are gigabytes.
    final sink = _Bounded(pieceSize + (64 << 10));
    ZLibDecoder().startChunkedConversion(sink)
      ..add(body)
      ..close();
    return sink.out.takeBytes();
  }
}

final class _Bounded implements Sink<List<int>> {
  new(this.limit);

  final int limit;
  final BytesBuilder out = BytesBuilder(copy: false);

  @override
  void add(List<int> data) {
    out.add(data);
    if (out.length > limit) throw const ServerSealed('larger than a piece');
  }

  @override
  void close() {}
}
