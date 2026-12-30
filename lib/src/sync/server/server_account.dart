import 'dart:convert';
import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:niman/src/sync/sync_secrets.dart';

/// What a device holds to be a person's on a sync server.
@immutable
final class ServerAccount {
  /// The device [device] of [user] on the server at [url].
  const new({
    required this.url,
    required this.server,
    required this.user,
    required this.device,
    required this.token,
    required this.seeds,
    required this.box,
    this.name = '',
    this.fingerprint,
    this.recoveryShown = false,
    this.live = true,
  });

  /// Reads [encode]'s text, or null when it is not one.
  static ServerAccount? decode(String? text) {
    if (text == null) return null;
    try {
      final json = jsonDecode(text) as Map<String, Object?>;
      return ServerAccount(
        url: Uri.parse(json['url']! as String),
        server: json['server']! as String,
        user: json['user']! as String,
        device: json['device']! as String,
        token: json['token']! as String,
        seeds: [
          for (final seed in json['seeds']! as List<Object?>)
            base64.decode(seed! as String),
        ],
        box: base64.decode(json['box']! as String),
        name: json['name'] as String? ?? '',
        fingerprint: json['fingerprint'] as String?,
        recoveryShown: json['recovery'] == true,
        live: json['live'] != false,
      );
    } on Object {
      return null;
    }
  }

  /// The server's address.
  final Uri url;

  /// The server's own name, which stays when the address changes.
  final String server;

  /// The person.
  final String user;

  /// This device.
  final String device;

  /// What the server knows this device by.
  final String token;

  /// The person's secrets, oldest first (`ServerIdentity`).
  final List<Uint8List> seeds;

  /// This device's own secret, for a new identity to be sealed to.
  final Uint8List box;

  /// The person's name, as the others in a shared library see it.
  final String name;

  /// The certificate confirmed for the server, or null.
  final String? fingerprint;

  /// Whether the person has said they keep the recovery code.
  final bool recoveryShown;

  /// Whether this device writes open notes together with others.
  final bool live;

  /// This with what is given changed.
  ServerAccount copyWith({
    Uri? url,
    List<Uint8List>? seeds,
    String? name,
    String? fingerprint,
    bool? recoveryShown,
    bool? live,
  }) => ServerAccount(
    url: url ?? this.url,
    server: server,
    user: user,
    device: device,
    token: token,
    seeds: seeds ?? this.seeds,
    box: box,
    name: name ?? this.name,
    fingerprint: fingerprint ?? this.fingerprint,
    recoveryShown: recoveryShown ?? this.recoveryShown,
    live: live ?? this.live,
  );

  /// As it is kept, in the system's secure storage and nowhere else.
  String encode() => jsonEncode({
    'url': '$url',
    'server': server,
    'user': user,
    'device': device,
    'token': token,
    'seeds': [for (final seed in seeds) base64.encode(seed)],
    'box': base64.encode(box),
    'name': name,
    'fingerprint': ?fingerprint,
    'recovery': recoveryShown,
    'live': live,
  });
}

/// Where the accounts are kept: beside the passwords of the other
/// destinations, one for each server.
final class ServerAccountStore {
  /// The accounts in [secrets].
  const new(this.secrets);

  /// The secure storage.
  final SyncSecretStore secrets;

  static String _key(Uri url) => 'server/${url.host}:${url.port}${url.path}';

  /// The account on the server at [url], or null.
  Future<ServerAccount?> read(Uri url) async =>
      ServerAccount.decode(await secrets.read(_key(url)));

  /// Keeps [account].
  Future<void> write(ServerAccount account) =>
      secrets.write(_key(account.url), account.encode());

  /// Forgets the account on the server at [url].
  Future<void> delete(Uri url) => secrets.delete(_key(url));
}
