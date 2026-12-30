/// The names and hashes both sides of the sync server work out the same way
/// (docs/records/shared-sync-server.md); the other side is `server/crypt.go`,
/// and `server/testdata/format.json` holds examples the tests of both read.
///
/// **Nothing here may change** for libraries already encrypted: a new format
/// takes a new version number in the text that is hashed or signed.
library;

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// The protocol spoken with the server.
const int serverProtocol = 1;

/// The first byte of everything encrypted.
const int blobVersion = 1;

/// The most of a file that goes into one encrypted piece.
const int pieceSize = 4 << 20;

/// The largest encrypted piece that travels inside a commit.
const int inlineLimit = 64 << 10;

final Random _random = Random.secure();

/// [length] random bytes from the system's generator.
Uint8List randomBytes(int length) =>
    Uint8List.fromList([for (var i = 0; i < length; i++) _random.nextInt(256)]);

/// [bytes] as lowercase hex.
String toHex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

/// The SHA-256 of [bytes] as lowercase hex.
String hashHex(List<int> bytes) => sha256.convert(bytes).toString();

String _named(String purpose, List<int> bytes) =>
    hashHex([...utf8.encode(purpose), ...bytes]).substring(0, 32);

/// The name of the person whose first signing key is [sign]: nobody else can
/// take it, since it is made from the key.
String userIdOf(List<int> sign) => _named('niman-user-1', sign);

/// The name of the space the owner of [sign] made with [nonce]: it says who
/// its first owner is.
String spaceIdOf(List<int> sign, List<int> nonce) =>
    _named('niman-space-1', [...sign, ...nonce]);

/// What is signed for one file's new version.
String entryText({
  required String space,
  required String path,
  required int base,
  required bool deleted,
  required String owner,
  required List<int> blob,
}) => [
  'niman-entry-1',
  space,
  path,
  '$base',
  if (deleted) '1' else '0',
  owner,
  hashHex(blob),
].join('\n');

/// The digest of a commit whose entries have the signed texts and signatures
/// [entries], ordered by path.
String commitDigest(Iterable<({String text, List<int> sig})> entries) =>
    hashHex(
      utf8.encode(
        entries.map((e) => hashHex([...utf8.encode(e.text), ...e.sig])).join(),
      ),
    );

/// The hash of commit [seq], which holds every commit before it through
/// [previous]; the first one's is the space's name.
String chainHash({
  required String previous,
  required int seq,
  required String digest,
  required String user,
  required String device,
  required int at,
}) => hashHex(
  utf8.encode(
    [
      'niman-commit-1',
      previous,
      '$seq',
      digest,
      user,
      device,
      '$at',
    ].join('\n'),
  ),
);

/// Reads the bytes of a JSON value the server sent, or throws a
/// [FormatException].
Uint8List bytesIn(Object? json) => json is String
    ? base64.decode(json)
    : throw const FormatException('bytes expected');
