/// The keys of a space, one for each generation: a new one is drawn when
/// somebody is removed.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hash;
import 'package:niman/src/sync/server/server_certificates.dart';
import 'package:niman/src/sync/server/server_cipher.dart';
import 'package:niman/src/sync/server/server_format.dart';
import 'package:niman/src/sync/server/server_identity.dart';
import 'package:niman/src/sync/server/server_roster.dart';

/// Opens and seals with a space's keys.
final class ServerKeys {
  /// The keys of [space], by generation; every one from 1 to the last.
  new(this.space, this.byEpoch)
    : epoch = byEpoch.keys.reduce((a, b) => a > b ? a : b),
      // The names of files keep the first key whatever comes after, or each
      // new key would make every file another.
      _names = subkey(byEpoch[1]!, 'path');

  /// A new space's first key.
  factory first(String space) => ServerKeys(space, {1: randomBytes(32)});

  /// The space.
  final String space;

  /// The keys.
  final Map<int, Uint8List> byEpoch;

  /// The generation in use.
  final int epoch;

  final Uint8List _names;

  /// The name the server knows the file [path] by.
  String pathId(String path) => _mac(_names, path);

  /// The name of a file of [identity]'s own.
  static String personalPathId(ServerIdentity identity, String path) =>
      _mac(subkey(identity.seeds.first, 'path'), path);

  static String _mac(List<int> key, String path) => toHex(
    hash.Hmac(hash.sha256, key).convert(utf8.encode(path)).bytes.sublist(0, 16),
  );

  /// The key of generation [epoch]; throws [ServerSealed].
  Uint8List keyOf(int epoch) =>
      byEpoch[epoch] ?? (throw const ServerSealed('a key not received'));

  /// Reads the answer of the server about a space: checks who is in, and
  /// opens the keys with [identity], whose name there is [user].
  static Future<({ServerRoster roster, ServerKeys keys})> read(
    Map<String, Object?> json, {
    required ServerIdentity identity,
    required String user,
  }) async {
    final space = json['id']! as String;
    final roster = await ServerRoster.check(
      space: space,
      creator: json['creator']! as String,
      nonce: bytesIn(json['nonce']),
      members: [
        for (final one in json['members']! as List<Object?>)
          one! as Map<String, Object?>,
      ],
    );
    final key = json['key'];
    if (key is! Map<String, Object?>) throw const ServerSealed('no key');
    final epoch = key['epoch']! as int;
    final sealed = bytesIn(key['sealed']);
    final by = roster.members[key['by']];
    // From an owner, who may be one no more, or from this person to themself:
    // anyone else could hand out a key they know, and read all that follows.
    if (by == null || (!roster.owners.contains(by.user) && by.user != user)) {
      throw const ServerForged('a key');
    }
    final text = sealedKeyText(space, epoch, user, sealed);
    final sig = bytesIn(key['sig']);
    var signed = false;
    for (final sign in by.keys) {
      signed = signed || await verifyText(text, sig, sign);
    }
    if (!signed) throw const ServerForged('a key');
    var current = await identity.box.open(sealed, context: '$space/$epoch');
    final all = <int, Uint8List>{epoch: current};
    final wrapped = {
      for (final one in json['epochs']! as List<Object?>)
        (one! as Map<String, Object?>)['epoch']! as int: bytesIn(
          (one as Map<String, Object?>)['previous'],
        ),
    };
    for (var at = epoch; at > 1; at--) {
      final previous = wrapped[at];
      if (previous == null) throw const ServerSealed('an older key');
      current = await ServerCipher.open(
        previous,
        key: current,
        purpose: 'epoch',
        context: '$space/$at',
      );
      all[at - 1] = current;
    }
    return (roster: roster, keys: ServerKeys(space, all));
  }

  /// The key in use, sealed to the [box] of [user] and signed with [signing]
  /// by [by].
  Future<Map<String, Object?>> sealFor({
    required String user,
    required Uint8List box,
    required String by,
    required SigningKey signing,
  }) async {
    final sealed = await BoxKey.sealTo(
      box,
      keyOf(epoch),
      context: '$space/$epoch',
    );
    return {
      'space': space,
      'epoch': epoch,
      'user': user,
      'by': by,
      'sealed': base64.encode(sealed),
      'sig': base64.encode(
        await signing.sign(sealedKeyText(space, epoch, user, sealed)),
      ),
    };
  }

  /// These keys and a new one; [ServerKeys.wrapPrevious] is how the others
  /// get from it to the ones before.
  ServerKeys next() =>
      ServerKeys(space, {...byEpoch, epoch + 1: randomBytes(32)});

  /// The key before the one in use, encrypted with it.
  Future<Uint8List> wrapPrevious() => ServerCipher.seal(
    keyOf(epoch - 1),
    key: keyOf(epoch),
    epoch: epoch,
    purpose: 'epoch',
    context: '$space/$epoch',
  );
}
