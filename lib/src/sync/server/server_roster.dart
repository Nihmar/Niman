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
    this.removedAt,
  });

  /// What was signed about them.
  final ServerCertificate certificate;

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
  const new _(this.members);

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
      if (!keys.any((key) => toHex(key) == toHex(cert.sign))) {
        throw const ServerForged("a member's key");
      }
      found[cert.user] = ServerMember(
        certificate: cert,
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
    // From the creator outwards: each is vouched for by an owner who already
    // is. An owner who stops being one has theirs signed again by another
    // (`ServerPeople`), so the role asked of them is today's.
    final trusted = <String>{};
    for (var grew = true; grew;) {
      grew = false;
      for (final member in found.values) {
        final cert = member.certificate;
        if (trusted.contains(member.user)) continue;
        final by = found[cert.by];
        if (by == null) continue;
        final starts = member.user == creator && cert.by == creator;
        if (!starts && !trusted.contains(by.user)) continue;
        if (by.role != ServerRole.owner) {
          throw ServerForged('${member.user}, let in by one who may not');
        }
        if (!await cert.vouchedFor(space, by.keys)) {
          throw ServerForged('the certificate of ${member.user}');
        }
        trusted.add(member.user);
        grew = true;
      }
    }
    if (trusted.length != found.length) {
      throw const ServerForged('a member nobody vouches for');
    }
    return ServerRoster._(Map.unmodifiable(found));
  }

  /// Everyone, those who left included, by name.
  final Map<String, ServerMember> members;

  /// Those who are in.
  Iterable<ServerMember> get present =>
      members.values.where((member) => member.removedAt == null);
}
