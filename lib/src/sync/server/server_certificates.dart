/// Who is in a space, and how a device knows without trusting the server: a
/// chain of signatures from the space's name, which says who made it.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:niman/src/sync/server/server_format.dart';
import 'package:niman/src/sync/server/server_identity.dart';

/// What a member may do.
enum ServerRole {
  /// Writes, and manages people.
  owner,

  /// Writes.
  editor,

  /// Reads.
  reader;

  /// Whether files may be changed.
  bool get writes => this != reader;

  /// The role named [name]; throws a [FormatException] for one there is not.
  static ServerRole parse(Object? name) => values.firstWhere(
    (role) => role.name == name,
    orElse: () => throw FormatException('no such role: $name'),
  );
}

/// An invitation's own key, signed by an owner: it may bring one person in.
@immutable
final class ServerInvitation {
  /// The parts, as they travel.
  const new({
    required this.pub,
    required this.role,
    required this.expires,
    required this.sig,
  });

  /// Reads [json].
  factory fromJson(Map<String, Object?> json) => ServerInvitation(
    pub: bytesIn(json['pub']),
    role: ServerRole.parse(json['role']),
    expires: json['expires']! as int,
    sig: bytesIn(json['sig']),
  );

  /// Makes one for [space]; the holder of [pub]'s other half may join.
  static Future<ServerInvitation> make({
    required String space,
    required Uint8List pub,
    required ServerRole role,
    required int expires,
    required SigningKey owner,
  }) async => ServerInvitation(
    pub: pub,
    role: role,
    expires: expires,
    sig: await owner.sign(_text(space, pub, role, expires)),
  );

  /// The invitation's public key.
  final Uint8List pub;

  /// What the newcomer may do.
  final ServerRole role;

  /// When it stops being good, in seconds since the epoch; the server is who
  /// keeps to it.
  final int expires;

  /// The owner's signature.
  final Uint8List sig;

  static String _text(
    String space,
    Uint8List pub,
    ServerRole role,
    int expires,
  ) => ['niman-invite-1', space, toHex(pub), role.name, '$expires'].join('\n');

  Future<bool> _signedBy(String space, List<int> key) =>
      verifyText(_text(space, pub, role, expires), sig, key);

  /// As it travels.
  Map<String, Object?> toJson() => {
    'pub': base64.encode(pub),
    'role': role.name,
    'expires': expires,
    'sig': base64.encode(sig),
  };
}

/// Says that a person is in a space, with which keys and which role.
@immutable
final class ServerCertificate {
  /// The parts, as they travel.
  const new({
    required this.user,
    required this.sign,
    required this.box,
    required this.role,
    required this.number,
    required this.by,
    required this.name,
    required this.sig,
    this.via,
  });

  /// Reads [json].
  factory fromJson(Map<String, Object?> json) => ServerCertificate(
    user: json['user']! as String,
    sign: bytesIn(json['sign']),
    box: bytesIn(json['box']),
    role: ServerRole.parse(json['role']),
    number: json['n']! as int,
    by: json['by']! as String,
    name: bytesIn(json['name']),
    sig: bytesIn(json['sig']),
    via: switch (json['via']) {
      final Map<String, Object?> via => ServerInvitation.fromJson(via),
      _ => null,
    },
  );

  /// Makes one, signed by [with_]: the owner [by], or the key of the
  /// invitation [via] that owner made.
  static Future<ServerCertificate> make({
    required String space,
    required String user,
    required Uint8List sign,
    required Uint8List box,
    required ServerRole role,
    required int number,
    required String by,
    required Uint8List name,
    required SigningKey with_,
    ServerInvitation? via,
  }) async => ServerCertificate(
    user: user,
    sign: sign,
    box: box,
    role: role,
    number: number,
    by: by,
    name: name,
    via: via,
    sig: await with_.sign(_text(space, user, sign, box, role, number, name)),
  );

  /// The person.
  final String user;

  /// Their signing key when this was made.
  final Uint8List sign;

  /// The key secrets are sealed to them with.
  final Uint8List box;

  /// What they may do.
  final ServerRole role;

  /// Greater in each certificate that takes another's place.
  final int number;

  /// The owner who vouches for them.
  final String by;

  /// Their name, encrypted for the space's members.
  final Uint8List name;

  /// The signature.
  final Uint8List sig;

  /// The invitation they came by, or null when an owner signed for them.
  final ServerInvitation? via;

  static String _text(
    String space,
    String user,
    Uint8List sign,
    Uint8List box,
    ServerRole role,
    int number,
    Uint8List name,
  ) => [
    'niman-member-1',
    space,
    user,
    toHex(sign),
    toHex(box),
    role.name,
    '$number',
    hashHex(name),
  ].join('\n');

  /// Whether one of the keys of the owner [by] stands behind this.
  Future<bool> vouchedFor(String space, Iterable<List<int>> owner) async {
    final text = _text(space, user, sign, box, role, number, name);
    final invited = via;
    if (invited != null) {
      if (invited.role != role || !await verifyText(text, sig, invited.pub)) {
        return false;
      }
    }
    for (final key in owner) {
      if (invited == null
          ? await verifyText(text, sig, key)
          : await invited._signedBy(space, key)) {
        return true;
      }
    }
    return false;
  }

  /// As it travels.
  Map<String, Object?> toJson() => {
    'user': user,
    'sign': base64.encode(sign),
    'box': base64.encode(box),
    'role': role.name,
    'n': number,
    'by': by,
    'name': base64.encode(name),
    'sig': base64.encode(sig),
    if (via case final via?) 'via': via.toJson(),
  };
}

/// A person's change of keys, signed with the ones before.
@immutable
final class ServerSuccession {
  /// The parts, as they travel.
  const new({
    required this.old,
    required this.sign,
    required this.box,
    required this.sig,
  });

  /// Reads [json].
  factory fromJson(Map<String, Object?> json) => ServerSuccession(
    old: bytesIn(json['old']),
    sign: bytesIn(json['new']),
    box: bytesIn(json['box']),
    sig: bytesIn(json['sig']),
  );

  /// Makes the one of [user] from the identity [old] to [next].
  static Future<ServerSuccession> make(
    String user,
    ServerIdentity old,
    ServerIdentity next,
  ) async => ServerSuccession(
    old: old.signing.public,
    sign: next.signing.public,
    box: next.box.public,
    sig: await old.signing.sign(
      _text(user, next.signing.public, next.box.public),
    ),
  );

  /// The signing key before.
  final Uint8List old;

  /// The signing key after.
  final Uint8List sign;

  /// The key secrets are sealed with after.
  final Uint8List box;

  /// Signed with [old].
  final Uint8List sig;

  static String _text(String user, Uint8List sign, Uint8List box) =>
      ['niman-succession-1', user, toHex(sign), toHex(box)].join('\n');

  /// Whether [old] signed it for [user].
  Future<bool> holds(String user) =>
      verifyText(_text(user, sign, box), sig, old);

  /// As it travels.
  Map<String, Object?> toJson() => {
    'old': base64.encode(old),
    'new': base64.encode(sign),
    'box': base64.encode(box),
    'sig': base64.encode(sig),
  };
}

/// What is signed for a space's key [sealed] to [user].
String sealedKeyText(String space, int epoch, String user, List<int> sealed) =>
    ['niman-key-1', space, '$epoch', user, hashHex(sealed)].join('\n');
