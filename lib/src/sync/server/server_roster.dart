/// The members of a space, checked.
library;

import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:niman/src/sync/server/server_certificates.dart';
import 'package:niman/src/sync/server/server_format.dart';

/// Someone in a space, or who was.
@immutable
final class ServerMember {
  /// A member whose certificate was checked.
  const new({
    required this.certificate,
    required this.keys,
    required this.box,
    this.past = const [],
    this.removedAt,
  });

  /// What was signed about them.
  final ServerCertificate certificate;

  /// What was signed about them before, when they had another role.
  final List<ServerCertificate> past;

  /// Every signing key they have had, oldest first.
  final List<Uint8List> keys;

  /// The key secrets are sealed to them with now.
  final Uint8List box;

  /// The commit after which they were out, or null while they are in.
  final int? removedAt;

  /// Their name on the server.
  String get user => certificate.user;

  /// What they may do.
  ServerRole get role => certificate.role;
}

/// The server's list of members does not hold together.
final class ServerForged implements Exception {
  /// What does not hold, for the log.
  const new(this.what);

  /// What does not hold.
  final String what;

  @override
  String toString() => 'not signed as it should be: $what';
}

/// The people of a space whose certificates lead back to who made it.
@immutable
final class ServerRoster {
  const new _(this.members, this.owners);

  /// Checks the answer of the server about the space [space], made with
  /// [nonce] by [creator]. A member who cannot be traced to the creator
  /// through owners is a [ServerForged]: the server, or someone in it, made
  /// them up.
  static Future<ServerRoster> check({
    required String space,
    required String creator,
    required Uint8List nonce,
    required List<Map<String, Object?>> members,
  }) async {
    final found = <String, ServerMember>{};
    for (final json in members) {
      final cert = ServerCertificate.fromJson(
        json['cert']! as Map<String, Object?>,
      );
      if (cert.user != json['user']) throw const ServerForged('a member');
      final past = [
        for (final one in json['past'] as List<Object?>? ?? const [])
          ServerCertificate.fromJson(one! as Map<String, Object?>),
      ];
      final changes = [
        for (final one in json['successions'] as List<Object?>? ?? const [])
          ServerSuccession.fromJson(one! as Map<String, Object?>),
      ];
      final keys = <Uint8List>[
        if (changes.isEmpty) cert.sign else changes.first.old,
      ];
      // A person's name is made from their first key; each later one is
      // signed by the one before.
      if (userIdOf(keys.first) != cert.user) {
        throw const ServerForged("a member's key");
      }
      for (final change in changes) {
        if (toHex(change.old) != toHex(keys.last) ||
            !await change.holds(cert.user)) {
          throw const ServerForged("a member's new key");
        }
        keys.add(change.sign);
      }
      for (final one in [cert, ...past]) {
        if (one.user != cert.user ||
            !keys.any((key) => toHex(key) == toHex(one.sign))) {
          throw const ServerForged("a member's key");
        }
      }
      found[cert.user] = ServerMember(
        certificate: cert,
        past: past,
        keys: List.unmodifiable(keys),
        box: changes.isEmpty ? cert.box : changes.last.box,
        removedAt: json['removed'] as int?,
      );
    }
    final first = found[creator];
    if (first == null ||
        !first.keys.any((key) => spaceIdOf(key, nonce) == space)) {
      throw const ServerForged('who made the space');
    }
    // From the creator outwards: each certificate is vouched for by someone who
    // is an owner, or was one.
    final owners = {creator};
    final trusted = <String>{};
    final open = [
      for (final member in found.values)
        for (final cert in [member.certificate, ...member.past]) (member, cert),
    ];
    for (var grew = true; grew;) {
      grew = false;
      for (final one in [...open]) {
        final (member, cert) = one;
        if (!owners.contains(cert.by)) continue;
        if (!await cert.vouchedFor(space, found[cert.by]!.keys)) {
          throw ServerForged('the certificate of ${member.user}');
        }
        open.remove(one);
        if (identical(cert, member.certificate)) trusted.add(member.user);
        if (cert.role == ServerRole.owner) owners.add(member.user);
        grew = true;
      }
    }
    if (trusted.length != found.length) {
      throw const ServerForged('a member nobody vouches for');
    }
    return ServerRoster._(Map.unmodifiable(found), owners);
  }

  /// Everyone, those who left included, by name.
  final Map<String, ServerMember> members;

  /// The members who are owners, or were: a certificate or a key they signed
  /// then is good whatever they are now. The server is who takes none from
  /// them since.
  final Set<String> owners;

  /// Those who are in.
  Iterable<ServerMember> get present =>
      members.values.where((member) => member.removedAt == null);
}
