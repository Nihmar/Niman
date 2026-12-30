/// What passes from hand to hand: the link that lets in a device or a person,
/// and the recovery code.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hash;
import 'package:meta/meta.dart';
import 'package:niman/src/sync/server/server_cipher.dart';
import 'package:niman/src/sync/server/server_format.dart';
import 'package:niman/src/sync/server/server_url.dart';

/// A link with a secret of its own. The server knows the code made from the
/// secret and keeps what is encrypted with it, and can read none of it: in an
/// address, what comes after `#` is never sent.
@immutable
final class ServerLink {
  /// The link to [server] with [secret].
  const new(this.server, this.secret, {this.fingerprint});

  /// A new one.
  factory create(Uri server, {String? fingerprint}) =>
      ServerLink(server, randomBytes(32), fingerprint: fingerprint);

  /// Reads the link in [text], or null when there is none.
  static ServerLink? parse(String text) {
    final uri = Uri.tryParse(text.trim());
    if (uri == null || !uri.hasFragment) return null;
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty || segments.last != 'join') return null;
    final at = uri.removeFragment().replace(
      pathSegments: segments.take(segments.length - 1),
    );
    final server = parseServerAddress('$at');
    final [code, ...rest] = uri.fragment.split('.');
    try {
      final secret = base64Url.decode(base64Url.normalize(code));
      if (server == null || secret.length != 32) return null;
      return ServerLink(
        server,
        secret,
        fingerprint: rest.isEmpty ? null : rest.first,
      );
    } on FormatException {
      return null;
    }
  }

  /// The server's address.
  final Uri server;

  /// 32 random bytes.
  final Uint8List secret;

  /// The certificate to trust, when the server's is one no device can verify.
  final String? fingerprint;

  /// What the server knows the link by.
  Uint8List get code => subkey(secret, 'link code');

  /// The seed of the key that signs the newcomer in.
  Uint8List get signingSeed => subkey(secret, 'link sign');

  /// Encrypts [payload] for whoever holds the link.
  Future<Uint8List> seal(Map<String, Object?> payload) => ServerCipher.seal(
    utf8.encode(jsonEncode(payload)),
    key: secret,
    epoch: 0,
    purpose: 'link',
    context: '',
  );

  /// Opens what [seal] made.
  Future<Map<String, Object?>> open(Uint8List payload) async => jsonDecode(
    utf8.decode(
      await ServerCipher.open(
        payload,
        key: secret,
        purpose: 'link',
        context: '',
      ),
    ),
  ) as Map<String, Object?>;

  @override
  String toString() {
    final at = server.replace(
      pathSegments: [...server.pathSegments.where((s) => s.isNotEmpty), 'join'],
    );
    final code = base64Url.encode(secret).replaceAll('=', '');
    final trust = fingerprint?.replaceAll(':', '');
    return '$at#$code${trust == null ? '' : '.$trust'}';
  }
}

// No letter that looks like a digit, or like another when read aloud.
const _letters = 'ABCDEFGHJKMNPQRSTVWXYZ0123456789';

/// The recovery code of [seed]: 56 letters and digits, the last few of which
/// tell a slip of the pen.
String recoveryCode(Uint8List seed) {
  final bytes = [...seed, ...hash.sha256.convert(seed).bytes.take(3)];
  final out = StringBuffer();
  var bits = 0;
  var value = 0;
  var count = 0;
  void put(int five) {
    if (count > 0 && count % 4 == 0) out.write('-');
    out.write(_letters[five]);
    count++;
  }

  for (final byte in bytes) {
    value = (value << 8) | byte;
    bits += 8;
    while (bits >= 5) {
      bits -= 5;
      put((value >> bits) & 31);
      value &= (1 << bits) - 1;
    }
  }
  return '$out';
}

/// The secret in [code], or null when it is not a recovery code written right.
Uint8List? readRecoveryCode(String code) {
  final bytes = <int>[];
  var bits = 0;
  var value = 0;
  for (final letter in code.toUpperCase().split('')) {
    if ('- \n\t'.contains(letter)) continue;
    final five = _letters.indexOf(switch (letter) {
      'O' => '0',
      'I' || 'L' => '1',
      _ => letter,
    });
    if (five < 0) return null;
    value = (value << 5) | five;
    bits += 5;
    if (bits >= 8) {
      bits -= 8;
      bytes.add((value >> bits) & 255);
      value &= (1 << bits) - 1;
    }
  }
  if (bytes.length != 35) return null;
  final seed = Uint8List.fromList(bytes.sublist(0, 32));
  final check = hash.sha256.convert(seed).bytes;
  for (var i = 0; i < 3; i++) {
    if (check[i] != bytes[32 + i]) return null;
  }
  return seed;
}
