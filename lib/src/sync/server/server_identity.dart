/// Who a person is to a sync server: one secret of 32 bytes, from which their
/// keys are made. Each of their devices holds it, and so does the recovery
/// code they print.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
import 'package:niman/src/sync/server/server_cipher.dart';
import 'package:niman/src/sync/server/server_format.dart';

final _ed25519 = DartEd25519();
const _x25519 = DartX25519();

/// Whether [sig] is [text] signed by the key [sign].
Future<bool> verifyText(String text, List<int> sig, List<int> sign) async {
  if (sig.length != 64 || sign.length != 32) return false;
  return await _ed25519.verify(
    utf8.encode(text),
    signature: Signature(
      sig,
      publicKey: SimplePublicKey(sign, type: KeyPairType.ed25519),
    ),
  );
}

/// A key pair that signs.
final class SigningKey {
  new _(this._pair, this.public);

  /// The pair made from the 32 bytes of [seed].
  static Future<SigningKey> fromSeed(List<int> seed) async {
    final pair = await _ed25519.newKeyPairFromSeed(seed);
    final public = await pair.extractPublicKey();
    return SigningKey._(pair, Uint8List.fromList(public.bytes));
  }

  final SimpleKeyPair _pair;

  /// The key others check a signature with.
  final Uint8List public;

  /// Signs [text].
  Future<Uint8List> sign(String text) async {
    final made = await _ed25519.sign(utf8.encode(text), keyPair: _pair);
    return Uint8List.fromList(made.bytes);
  }
}

/// A key pair that secrets are sealed to.
final class BoxKey {
  new _(this._pair, this.public);

  /// The pair made from the 32 bytes of [seed].
  static Future<BoxKey> fromSeed(List<int> seed) async {
    final pair = await _x25519.newKeyPairFromSeed(seed);
    final public = await pair.extractPublicKey();
    return BoxKey._(pair, Uint8List.fromList(public.bytes));
  }

  final SimpleKeyPair _pair;

  /// The key others seal with.
  final Uint8List public;

  static Future<List<int>> _shared(
    SimpleKeyPair mine,
    List<int> theirs,
    List<int> once,
    List<int> box,
  ) async {
    final secret = await _x25519.sharedSecretKey(
      keyPair: mine,
      remotePublicKey: SimplePublicKey(theirs, type: KeyPairType.x25519),
    );
    // Both public keys go in, so a box moved to another key does not open.
    return [...await secret.extractBytes(), ...once, ...box];
  }

  /// Seals [data] to whoever holds the other half of [box]; nobody else opens
  /// it, the one who sealed it included.
  static Future<Uint8List> sealTo(
    List<int> box,
    List<int> data, {
    required String context,
  }) async {
    final once = await fromSeed(randomBytes(32));
    final blob = await ServerCipher.seal(
      data,
      key: await _shared(once._pair, box, once.public, box),
      epoch: 0,
      purpose: 'box',
      context: context,
    );
    return Uint8List.fromList([...once.public, ...blob]);
  }

  /// Opens what [sealTo] made for this key; throws [ServerSealed].
  Future<Uint8List> open(Uint8List sealed, {required String context}) async {
    if (sealed.length < 33) throw const ServerSealed('box');
    final once = Uint8List.sublistView(sealed, 0, 32);
    return await ServerCipher.open(
      Uint8List.sublistView(sealed, 32),
      key: await _shared(_pair, once, once, public),
      purpose: 'box',
      context: context,
    );
  }
}

/// A person's secrets: the one in use, and those before it, which their older
/// files were encrypted with.
final class ServerIdentity {
  new _(this.seeds, this.signing, this.box);

  /// The identity of [seeds], oldest first.
  static Future<ServerIdentity> of(List<Uint8List> seeds) async =>
      ServerIdentity._(
        List.unmodifiable(seeds),
        await SigningKey.fromSeed(subkey(seeds.last, 'sign')),
        await BoxKey.fromSeed(subkey(seeds.last, 'box')),
      );

  /// A new person.
  static Future<ServerIdentity> create() => of([randomBytes(32)]);

  /// The secrets, oldest first; the last is the one in use.
  final List<Uint8List> seeds;

  /// Signs what this person writes.
  final SigningKey signing;

  /// Opens what is sealed to this person.
  final BoxKey box;

  /// The generation of [seeds] in use, from 1.
  int get epoch => seeds.length;

  /// The key of this person's own files, of generation [epoch].
  Uint8List personalKey(int epoch) {
    if (epoch < 1 || epoch > seeds.length) {
      throw const ServerSealed('an identity this device does not have');
    }
    return subkey(seeds[epoch - 1], 'personal');
  }

  /// The earlier secrets, encrypted with the one in use, for a device that
  /// starts from the recovery code.
  Future<Uint8List> sealPast() => ServerCipher.seal(
    [for (final seed in seeds.take(seeds.length - 1)) ...seed],
    key: personalKey(epoch),
    epoch: epoch,
    purpose: 'past',
    context: '',
  );

  /// The identity of the one secret [seed] with the [past] the server kept.
  static Future<ServerIdentity> withPast(Uint8List seed, Uint8List past) async {
    final bytes = await ServerCipher.open(
      past,
      key: subkey(seed, 'personal'),
      purpose: 'past',
      context: '',
    );
    return await of([
      for (var at = 0; at + 32 <= bytes.length; at += 32)
        Uint8List.sublistView(bytes, at, at + 32),
      seed,
    ]);
  }
}
