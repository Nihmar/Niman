/// The ways into a sync server: becoming its owner, a link, the recovery
/// code. Each ends in a [ServerAccount].
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:niman/src/sync/server/server_account.dart';
import 'package:niman/src/sync/server/server_api.dart';
import 'package:niman/src/sync/server/server_certificates.dart';
import 'package:niman/src/sync/server/server_cipher.dart';
import 'package:niman/src/sync/server/server_failure.dart';
import 'package:niman/src/sync/server/server_format.dart';
import 'package:niman/src/sync/server/server_identity.dart';
import 'package:niman/src/sync/server/server_keys.dart';
import 'package:niman/src/sync/server/server_link.dart';

/// What a server says of itself to anyone.
typedef ServerInfo = ({String version, bool needsSetup});

/// What a link is for, before it is used.
@immutable
final class ServerWelcome {
  /// What [link] holds.
  const new({
    required this.link,
    required this.payload,
    required this.space,
    required this.role,
  });

  /// The link.
  final ServerLink link;

  /// What was sealed in it.
  final Map<String, Object?> payload;

  /// The space it lets a person into; empty for another device of one's own.
  final String space;

  /// What they may do there; null for a device.
  final ServerRole? role;

  /// Whether it is for another device of the same person.
  bool get forDevice => role == null;

  /// The name of what is shared, as the owner calls it.
  String get title => payload['title'] as String? ?? '';

  /// Who made the link.
  String get from => payload['from'] as String? ?? '';
}

/// Lets this device into servers.
final class ServerEntry {
  /// Entries as a device its person calls [label].
  const new({required this.label});

  /// The device's name, which only its person can read.
  final String label;

  /// Asks the server at [url] what it is.
  static Future<ServerInfo> info(Uri url, {String? fingerprint}) async {
    final api = ServerApi(
      url,
      fingerprint: fingerprint,
      timeout: const Duration(seconds: 12),
    );
    try {
      return await _info(api);
    } finally {
      api.close();
    }
  }

  static Future<ServerInfo> _info(ServerApi api) async {
    final json = await api.call('GET', 'info');
    if (json['name'] != 'niman-server') {
      throw const ServerFailure(502, 'not-a-niman-server');
    }
    if (!(json['protocols']! as List<Object?>).contains(serverProtocol)) {
      throw const ServerFailure(501, 'other-version');
    }
    return (
      version: json['version'] as String? ?? '',
      needsSetup: json['setup'] == true,
    );
  }

  Future<Map<String, Object?>> _device(
    ServerIdentity identity,
    Uint8List box,
  ) async => {
    'box': base64.encode((await BoxKey.fromSeed(box)).public),
    'label': base64.encode(
      await ServerCipher.seal(
        utf8.encode(label),
        key: identity.personalKey(identity.epoch),
        epoch: identity.epoch,
        purpose: 'label',
        context: '',
      ),
    ),
  };

  static Map<String, Object?> _user(ServerIdentity identity) => {
    'sign': base64.encode(identity.signing.public),
    'box': base64.encode(identity.box.public),
  };

  Future<ServerAccount> _account(
    ServerApi api,
    Map<String, Object?> answer,
    ServerIdentity identity,
    Uint8List box,
    String name,
  ) async => ServerAccount(
    url: api.url,
    server: (await api.call('GET', 'info'))['server']! as String,
    user: answer['user']! as String,
    device: answer['device']! as String,
    token: answer['token']! as String,
    seeds: identity.seeds,
    box: box,
    name: name,
    fingerprint: api.fingerprint,
  );

  /// Becomes the owner of the new server at [url] with the [code] it printed.
  Future<ServerAccount> setup(
    Uri url, {
    required String code,
    required String name,
    String? fingerprint,
  }) async {
    final api = ServerApi(url, fingerprint: fingerprint);
    try {
      await _info(api);
      final identity = await ServerIdentity.create();
      final box = randomBytes(32);
      final answer = await api.call(
        'POST',
        'setup',
        body: {
          'code': code,
          'user': _user(identity),
          'device': await _device(identity, box),
        },
      );
      return await _account(api, answer, identity, box, name);
    } finally {
      api.close();
    }
  }

  /// Reads what [link] is for, and leaves it good.
  Future<ServerWelcome> open(ServerLink link) async {
    final api = ServerApi(link.server, fingerprint: link.fingerprint);
    try {
      await _info(api);
      final answer = await api.call(
        'POST',
        'links/open',
        body: {'code': base64.encode(link.code)},
      );
      return ServerWelcome(
        link: link,
        payload: await link.open(bytesIn(answer['payload'])),
        space: answer['space'] as String? ?? '',
        role: answer['kind'] == 'device'
            ? null
            : ServerRole.parse(answer['role']),
      );
    } finally {
      api.close();
    }
  }

  /// Uses the link behind [welcome]: as [known] when this device is on that
  /// server already, or as someone new called [name].
  Future<ServerAccount> join(
    ServerWelcome welcome, {
    required String name,
    ServerAccount? known,
  }) async {
    final link = welcome.link;
    final api = ServerApi(
      link.server,
      token: welcome.forDevice ? null : known?.token,
      fingerprint: link.fingerprint ?? known?.fingerprint,
    );
    try {
      final payload = welcome.payload;
      if (welcome.forDevice) {
        final identity = await ServerIdentity.of([
          for (final seed in payload['seeds']! as List<Object?>) bytesIn(seed),
        ]);
        final box = randomBytes(32);
        final answer = await api.call(
          'POST',
          'links/use',
          body: {
            'code': base64.encode(link.code),
            'device': await _device(identity, box),
          },
        );
        return await _account(api, answer, identity, box, welcome.from);
      }
      final identity = known == null
          ? await ServerIdentity.create()
          : await ServerIdentity.of(known.seeds);
      final box = known?.box ?? randomBytes(32);
      final user = known?.user ?? userIdOf(identity.signing.public);
      final keys = ServerKeys(welcome.space, {
        for (final MapEntry(:key, :value)
            in (payload['keys']! as Map<String, Object?>).entries)
          int.parse(key): bytesIn(value),
      });
      final certificate = await ServerCertificate.make(
        space: welcome.space,
        user: user,
        sign: identity.signing.public,
        box: identity.box.public,
        role: welcome.role!,
        number: DateTime.now().millisecondsSinceEpoch,
        by: payload['by']! as String,
        name: await sealMemberName(keys, name: name, title: welcome.title),
        with_: await SigningKey.fromSeed(link.signingSeed),
        via: ServerInvitation.fromJson(
          payload['invitation']! as Map<String, Object?>,
        ),
      );
      final answer = await api.call(
        'POST',
        'links/use',
        body: {
          'code': base64.encode(link.code),
          'cert': certificate.toJson(),
          if (known == null) ...{
            'user': _user(identity),
            'device': await _device(identity, box),
          },
        },
      );
      final account = known ?? await _account(api, answer, identity, box, name);
      // The key for the person's other devices, sealed by them to them.
      final own = ServerApi(
        account.url,
        token: account.token,
        fingerprint: account.fingerprint,
      );
      try {
        await own.call(
          'PUT',
          'spaces/${welcome.space}/key',
          body: await keys.sealFor(
            user: user,
            box: identity.box.public,
            by: user,
            signing: identity.signing,
          ),
        );
      } finally {
        own.close();
      }
      return account;
    } finally {
      api.close();
    }
  }

  /// Enters the server at [url] with nothing but the recovery secret [seed].
  Future<ServerAccount> recover(
    Uri url,
    Uint8List seed, {
    required String name,
    String? fingerprint,
  }) async {
    final api = ServerApi(url, fingerprint: fingerprint);
    try {
      await _info(api);
      var identity = await ServerIdentity.of([seed]);
      final box = randomBytes(32);
      final device = await _device(identity, box);
      final nonce = (await api.call('GET', 'challenge'))['nonce']! as String;
      final server = (await api.call('GET', 'info'))['server']! as String;
      final answer = await api.call(
        'POST',
        'recover',
        body: {
          'sign': base64.encode(identity.signing.public),
          'nonce': nonce,
          'sig': base64.encode(
            await identity.signing.sign(
              [
                'niman-recover-1',
                server,
                nonce,
                hashHex(bytesIn(device['box'])),
              ].join('\n'),
            ),
          ),
          'device': device,
        },
      );
      final own = ServerApi(
        url,
        token: answer['token']! as String,
        fingerprint: fingerprint,
      );
      try {
        final me = await own.call('GET', 'me');
        if (me['past'] case final String past) {
          identity = await ServerIdentity.withPast(seed, bytesIn(past));
        }
      } finally {
        own.close();
      }
      final account = await _account(api, answer, identity, box, name);
      return account.copyWith(recoveryShown: true);
    } finally {
      api.close();
    }
  }
}

/// A member's [name] and what they call the space, for the others in it.
/// [automatic] marks one who is in because they are in the library around it.
Future<Uint8List> sealMemberName(
  ServerKeys keys, {
  required String name,
  required String title,
  bool automatic = false,
}) => ServerCipher.seal(
  utf8.encode(jsonEncode({'n': name, 't': title, if (automatic) 'a': true})),
  key: keys.keyOf(keys.epoch),
  epoch: keys.epoch,
  purpose: 'name',
  context: keys.space,
);

/// Opens what [sealMemberName] made.
Future<({String name, String title, bool automatic})> openMemberName(
  ServerKeys keys,
  Uint8List name,
) async {
  final json = jsonDecode(
    utf8.decode(
      await ServerCipher.open(
        name,
        key: keys.keyOf(ServerCipher.epochOf(name)),
        purpose: 'name',
        context: keys.space,
      ),
    ),
  ) as Map<String, Object?>;
  return (
    name: json['n'] as String? ?? '',
    title: json['t'] as String? ?? '',
    automatic: json['a'] == true,
  );
}
