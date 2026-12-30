import 'dart:convert';
import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:niman/src/sync/server/server_account.dart';
import 'package:niman/src/sync/server/server_api.dart';
import 'package:niman/src/sync/server/server_certificates.dart';
import 'package:niman/src/sync/server/server_cipher.dart';
import 'package:niman/src/sync/server/server_entry.dart';
import 'package:niman/src/sync/server/server_file.dart';
import 'package:niman/src/sync/server/server_format.dart';
import 'package:niman/src/sync/server/server_identity.dart';
import 'package:niman/src/sync/server/server_keys.dart';
import 'package:niman/src/sync/server/server_link.dart';
import 'package:niman/src/sync/server/server_roster.dart';
import 'package:niman/src/sync/server/server_space.dart';

/// A device of the person using the app.
typedef ServerDevice = ({
  String id,
  String label,
  DateTime seen,
  bool current,
  Uint8List box,
});

/// A space the person is in.
typedef ServerSpaceSummary = ({
  String id,
  String kind,
  ServerRole role,
  String title,
});

/// The person's own page on the server.
@immutable
final class ServerMe {
  /// What the server answered.
  const new({
    required this.admin,
    required this.creates,
    required this.devices,
  });

  /// Whether the server is theirs.
  final bool admin;

  /// Whether they may add a library to it.
  final bool creates;

  /// Their devices.
  final List<ServerDevice> devices;
}

/// Someone in a space, for a screen.
typedef ServerPerson = ({
  String user,
  String name,
  ServerRole role,
  bool me,
  bool automatic,
});

/// A space's people and settings.
@immutable
final class ServerSpaceInfo {
  /// What the server answered, checked.
  const new({
    required this.people,
    required this.role,
    required this.title,
    required this.plainFolder,
  });

  /// Those who are in.
  final List<ServerPerson> people;

  /// What this person may do.
  final ServerRole role;

  /// What it is called.
  final String title;

  /// The folder the server writes its files to, readable by whoever runs it,
  /// or null.
  final String? plainFolder;
}

/// A version of a file on the server.
typedef ServerVersion = ({
  String space,
  ServerContent content,
  bool personal,
  int seq,
  DateTime at,
  String by,
  bool deleted,
  bool kept,
});

/// What a person does on a server besides syncing: people, devices, links,
/// history. Each call asks the server anew and checks what it says.
final class ServerClient {
  /// The server as [account] sees it.
  new(this.account)
    : api = ServerApi(
        account.url,
        token: account.token,
        fingerprint: account.fingerprint,
      );

  /// Who this device is.
  ServerAccount account;

  /// The requests.
  final ServerApi api;

  Future<ServerIdentity>? _identity;

  Future<ServerIdentity> get _me =>
      _identity ??= ServerIdentity.of(account.seeds);

  /// Ends the connections.
  void close() => api.close();

  Future<({ServerRoster roster, ServerKeys keys, Map<String, Object?> json})>
  _open(String space) async {
    final json = await api.call('GET', 'spaces/$space');
    final read = await ServerKeys.read(
      json,
      identity: await _me,
      user: account.user,
    );
    return (roster: read.roster, keys: read.keys, json: json);
  }

  // --- the person ---------------------------------------------------------

  /// Reads the person's page. When another device of theirs gave them new
  /// keys, [account] is the one with them, to be kept.
  Future<ServerMe> me() async {
    final json = await api.call('GET', 'me');
    if (json['seed'] case final String sealed) {
      await _follow(bytesIn(sealed));
    }
    final identity = await _me;
    return ServerMe(
      admin: json['admin'] == true,
      creates: json['creates'] == true,
      devices: [
        for (final one in json['devices']! as List<Object?>)
          await _device(one! as Map<String, Object?>, identity),
      ],
    );
  }

  static Future<ServerDevice> _device(
    Map<String, Object?> json,
    ServerIdentity identity,
  ) async {
    var label = '';
    try {
      final sealed = bytesIn(json['label']);
      label = utf8.decode(
        await ServerCipher.open(
          sealed,
          key: identity.personalKey(ServerCipher.epochOf(sealed)),
          purpose: 'label',
          context: '',
        ),
      );
    } on ServerSealed {
      // A device named with keys this one never had: it is shown without.
    }
    return (
      id: json['id']! as String,
      label: label,
      seen: DateTime.fromMillisecondsSinceEpoch((json['seen']! as int) * 1000),
      current: json['current'] == true,
      box: bytesIn(json['box']),
    );
  }

  static String _seedText(String user, List<int> seed) =>
      ['niman-seed-1', user, hashHex(seed)].join('\n');

  /// Takes the identity another device of this person drew. It has to be
  /// signed with the one held: the server could seal one of its own.
  Future<void> _follow(Uint8List sealed) async {
    final box = await BoxKey.fromSeed(account.box);
    final json = jsonDecode(
      utf8.decode(await box.open(sealed, context: 'seed/${account.user}')),
    ) as Map<String, Object?>;
    final seeds = [
      for (final seed in json['seeds']! as List<Object?>) bytesIn(seed),
    ];
    if (seeds.length <= account.seeds.length) return;
    final held = await _me;
    if (toHex(seeds[account.seeds.length - 1]) != toHex(account.seeds.last) ||
        !await verifyText(
          _seedText(account.user, seeds.last),
          bytesIn(json['sig']),
          held.signing.public,
        )) {
      throw const ServerForged('a new identity');
    }
    account = account.copyWith(seeds: seeds, recoveryShown: false);
    _identity = null;
  }

  /// A link that lets in another device of this person.
  Future<ServerLink> deviceLink() async {
    final link = ServerLink.create(
      account.url,
      fingerprint: account.fingerprint,
    );
    await api.call(
      'POST',
      'links',
      body: {
        'code': base64.encode(_hashed(link.code)),
        'kind': 'device',
        'payload': base64.encode(
          await link.seal({
            'seeds': [for (final seed in account.seeds) base64.encode(seed)],
            'from': account.name,
          }),
        ),
      },
    );
    return link;
  }

  static List<int> _hashed(List<int> code) {
    final hex = hashHex(code);
    return [
      for (var at = 0; at < 64; at += 2)
        int.parse(hex.substring(at, at + 2), radix: 16),
    ];
  }

  /// Takes the device [id] off the server, and draws new keys: it held the
  /// ones there were. [account] is then the one with the new keys, to be kept,
  /// and the recovery code is another.
  Future<void> removeDevice(String id) async {
    await api.call('DELETE', 'devices/$id');
    final old = await _me;
    final seeds = [...account.seeds, randomBytes(32)];
    final next = await ServerIdentity.of(seeds);
    final spaces = await this.spaces();
    final open = [for (final space in spaces) await _open(space.id)];
    final page = await api.call('GET', 'me');
    final payload = utf8.encode(
      jsonEncode({
        'seeds': [for (final seed in seeds) base64.encode(seed)],
        'sig': base64.encode(
          await old.signing.sign(_seedText(account.user, seeds.last)),
        ),
      }),
    );
    final change = await ServerSuccession.make(account.user, old, next);
    await api.call(
      'POST',
      'me/identity',
      body: {
        ...change.toJson(),
        'past': base64.encode(await next.sealPast()),
        'seeds': {
          for (final one in page['devices']! as List<Object?>)
            if (one! case {'id': final String device, 'box': final Object box}
                when device != account.device)
              device: base64.encode(
                await BoxKey.sealTo(
                  bytesIn(box),
                  payload,
                  context: 'seed/${account.user}',
                ),
              ),
        },
        'keys': [
          for (final space in open)
            await space.keys.sealFor(
              user: account.user,
              box: next.box.public,
              by: account.user,
              signing: next.signing,
            ),
        ],
      },
    );
    account = account.copyWith(seeds: seeds, recoveryShown: false);
    _identity = Future.value(next);
    for (final space in spaces) {
      if (space.role == ServerRole.owner) await _rekey(space.id);
    }
  }

  /// A code that opens the server's own page.
  Future<String> pageCode() async =>
      (await api.call('POST', 'admin/code'))['code']! as String;

  // --- spaces -------------------------------------------------------------

  /// The spaces the person is in, with the name each was given.
  Future<List<ServerSpaceSummary>> spaces() async {
    final json = await api.call('GET', 'me');
    return [
      for (final one in json['spaces']! as List<Object?>)
        if (one! case {
          'id': final String id,
          'kind': final String kind,
          'role': final String role,
        })
          (
            id: id,
            kind: kind,
            role: ServerRole.parse(role),
            title: (await info(id)).title,
          ),
    ];
  }

  /// Makes a space called [title]; answers its name on the server.
  Future<String> createSpace(String title, {String kind = 'library'}) async {
    final identity = await _me;
    final nonce = randomBytes(16);
    final id = spaceIdOf(identity.signing.public, nonce);
    final keys = ServerKeys.first(id);
    await api.call(
      'POST',
      'spaces',
      body: {
        'id': id,
        'nonce': base64.encode(nonce),
        'kind': kind,
        'cert': (await _certify(
          keys,
          user: account.user,
          sign: identity.signing.public,
          box: identity.box.public,
          role: ServerRole.owner,
          name: await sealMemberName(keys, name: account.name, title: title),
        )).toJson(),
        'key': await keys.sealFor(
          user: account.user,
          box: identity.box.public,
          by: account.user,
          signing: identity.signing,
        ),
      },
    );
    return id;
  }

  Future<ServerCertificate> _certify(
    ServerKeys keys, {
    required String user,
    required Uint8List sign,
    required Uint8List box,
    required ServerRole role,
    required Uint8List name,
  }) async => await ServerCertificate.make(
    space: keys.space,
    user: user,
    sign: sign,
    box: box,
    role: role,
    number: DateTime.now().millisecondsSinceEpoch,
    by: account.user,
    name: name,
    with_: (await _me).signing,
  );

  /// Reads who is in [space] and how it is set.
  Future<ServerSpaceInfo> info(String space) async {
    final open = await _open(space);
    final people = <ServerPerson>[];
    var title = '';
    for (final member in open.roster.present) {
      final named = await openMemberName(open.keys, member.certificate.name);
      final me = member.user == account.user;
      if (me) title = named.title;
      people.add((
        user: member.user,
        name: named.name,
        role: member.role,
        me: me,
        automatic: named.automatic,
      ));
    }
    people.sort((a, b) => a.role.index.compareTo(b.role.index));
    final plain = open.json['plain'] as String? ?? '';
    return ServerSpaceInfo(
      people: people,
      role: open.roster.members[account.user]!.role,
      title: title,
      plainFolder: plain.isEmpty ? null : plain,
    );
  }

  /// A link that lets one person into [space] as [role].
  Future<ServerLink> invite(String space, ServerRole role) async {
    final open = await _open(space);
    final link = ServerLink.create(
      account.url,
      fingerprint: account.fingerprint,
    );
    final signing = await SigningKey.fromSeed(link.signingSeed);
    final expires =
        DateTime.now().add(const Duration(days: 3)).millisecondsSinceEpoch ~/
        1000;
    final invitation = await ServerInvitation.make(
      space: space,
      pub: signing.public,
      role: role,
      expires: expires,
      owner: (await _me).signing,
    );
    final mine = await openMemberName(
      open.keys,
      open.roster.members[account.user]!.certificate.name,
    );
    await api.call(
      'POST',
      'links',
      body: {
        'code': base64.encode(_hashed(link.code)),
        'kind': 'invite',
        'space': space,
        'role': role.name,
        'payload': base64.encode(
          await link.seal({
            'title': mine.title,
            'from': account.name,
            'by': account.user,
            'invitation': invitation.toJson(),
            'keys': {
              for (final MapEntry(:key, :value) in open.keys.byEpoch.entries)
                '$key': base64.encode(value),
            },
          }),
        ),
      },
    );
    return link;
  }

  /// Gives [user] another [role] in [space].
  Future<void> setRole(String space, String user, ServerRole role) async {
    final open = await _open(space);
    if (user == account.user && role != ServerRole.owner) {
      // Those this owner let in stay in by the word of another.
      await _vouchAgain(open, {user});
    }
    await _put(open.keys, open.roster.members[user]!, role);
  }

  Future<void> _put(
    ServerKeys keys,
    ServerMember member,
    ServerRole role, {
    Uint8List? name,
    bool withKey = false,
  }) async {
    final identity = await _me;
    await api.call(
      'PUT',
      'spaces/${keys.space}/members/${member.user}',
      body: {
        'cert': (await _certify(
          keys,
          user: member.user,
          sign: member.keys.last,
          box: member.box,
          role: role,
          name: name ?? member.certificate.name,
        )).toJson(),
        if (withKey)
          'key': await keys.sealFor(
            user: member.user,
            box: member.box,
            by: account.user,
            signing: identity.signing,
          ),
      },
    );
  }

  /// Signs again for those let in by [leaving], who will not be owners.
  Future<void> _vouchAgain(
    ({ServerRoster roster, ServerKeys keys, Map<String, Object?> json}) open,
    Set<String> leaving,
  ) async {
    for (final member in open.roster.present) {
      if (leaving.contains(member.certificate.by) &&
          !leaving.contains(member.user) &&
          member.user != account.user) {
        await _put(open.keys, member, member.role);
      }
    }
  }

  /// Takes [user] out of [space], which gets a new key: what is written from
  /// now on is not for them, wherever they find it.
  Future<void> removePerson(String space, String user) async {
    await _vouchAgain(await _open(space), {user});
    await _rekey(space, remove: {user});
  }

  Future<void> _rekey(String space, {Set<String> remove = const {}}) async {
    final open = await _open(space);
    final next = open.keys.next();
    final identity = await _me;
    await api.call(
      'POST',
      'spaces/$space/rekey',
      body: {
        'epoch': next.epoch,
        'previous': base64.encode(await next.wrapPrevious()),
        'remove': [...remove],
        'keys': [
          for (final member in open.roster.present)
            if (!remove.contains(member.user))
              await next.sealFor(
                user: member.user,
                box: member.box,
                by: account.user,
                signing: identity.signing,
              ),
        ],
      },
    );
    final plain = open.json['plain'] as String? ?? '';
    if (plain.isNotEmpty) await _setPlain(next, plain);
  }

  /// Leaves [space].
  Future<void> leave(String space) =>
      api.call('DELETE', 'spaces/$space/members/${account.user}');

  /// Deletes [space] from the server, with its history. The files on each
  /// device stay.
  Future<void> deleteSpace(String space) => api.call('DELETE', 'spaces/$space');

  /// Has the server write the files of [space] in a folder of its own, called
  /// [name], where whoever runs it can read them; null stops it and deletes
  /// the folder, and draws a new key, since the server knew this one.
  Future<void> setPlain(String space, String? name) async {
    if (name != null) return await _setPlain((await _open(space)).keys, name);
    await api.call('PUT', 'spaces/$space/plain', body: <String, Object?>{});
    await _rekey(space);
  }

  Future<void> _setPlain(ServerKeys keys, String name) => api.call(
    'PUT',
    'spaces/${keys.space}/plain',
    body: {
      'name': name,
      'keys': {
        for (final MapEntry(:key, :value) in keys.byEpoch.entries)
          '$key': base64.encode(value),
      },
    },
  );

  /// Brings the people of the shared folders [mounts] in line with those of
  /// the [library] around them: whoever is in the library has its folders,
  /// with the same role. Only an owner can; for anyone else it does nothing.
  Future<void> alignMounts(String library, Iterable<String> mounts) async {
    final around = await _open(library);
    if (around.roster.members[account.user]?.role != ServerRole.owner) return;
    for (final mount in mounts) {
      final open = await _open(mount);
      if (open.roster.members[account.user]?.role != ServerRole.owner) continue;
      final title = (await openMemberName(
        open.keys,
        open.roster.members[account.user]!.certificate.name,
      )).title;
      for (final member in around.roster.present) {
        final there = open.roster.members[member.user];
        final named = there == null
            ? null
            : await openMemberName(open.keys, there.certificate.name);
        final present = there != null && there.removedAt == null;
        // Invited to the folder by itself: that role is the one meant.
        if (member.user == account.user ||
            (present && (!named!.automatic || there.role == member.role))) {
          continue;
        }
        final name = await openMemberName(around.keys, member.certificate.name);
        await _put(
          open.keys,
          member,
          member.role,
          name: await sealMemberName(
            open.keys,
            name: name.name,
            title: title,
            automatic: true,
          ),
          withKey: !present,
        );
      }
      final gone = <String>{};
      for (final member in open.roster.present) {
        final here = around.roster.members[member.user];
        if ((here == null || here.removedAt != null) &&
            (await openMemberName(
              open.keys,
              member.certificate.name,
            )).automatic) {
          gone.add(member.user);
        }
      }
      if (gone.isNotEmpty) await _rekey(mount, remove: gone);
    }
  }

  // --- history ------------------------------------------------------------

  Future<List<ServerVersion>> _versions(
    String space,
    List<Object?> entries,
  ) async {
    final open = await _open(space);
    final identity = await _me;
    final names = <String, String>{};
    for (final member in open.roster.members.values) {
      names[member.user] = (await openMemberName(
        open.keys,
        member.certificate.name,
      )).name;
    }
    final out = <ServerVersion>[];
    for (final one in entries) {
      final entry = one! as Map<String, Object?>;
      final blob = bytesIn(entry['blob']);
      final path = entry['path']! as String;
      final personal = (entry['owner'] as String? ?? '').isNotEmpty;
      final epoch = ServerCipher.epochOf(blob);
      final content = ServerContent.fromJson(
        jsonDecode(
          utf8.decode(
            await ServerCipher.open(
              blob,
              key: personal
                  ? identity.personalKey(epoch)
                  : open.keys.keyOf(epoch),
              purpose: 'entry',
              context: '$space/$path',
            ),
          ),
        ) as Map<String, Object?>,
      );
      if (content.mount != null) continue;
      out.add((
        space: space,
        content: content,
        personal: personal,
        seq: entry['seq']! as int,
        at: DateTime.fromMillisecondsSinceEpoch(entry['at']! as int),
        by: names[entry['user']] ?? '',
        deleted: entry['del'] == true,
        kept: entry['keep'] == true,
      ));
    }
    return out;
  }

  /// The versions the server has of the file it calls [id] in [space], newest
  /// first.
  Future<List<ServerVersion>> versions(String space, String id) async {
    final json = await api.call('GET', 'spaces/$space/files/$id/versions');
    return await _versions(space, json['versions']! as List<Object?>);
  }

  /// The files that are gone from [space], each as it was last.
  Future<List<ServerVersion>> deleted(String space) async {
    final json = await api.call('GET', 'spaces/$space/deleted');
    return await _versions(space, json['files']! as List<Object?>);
  }

  /// The content of [version].
  Future<Uint8List> contentOf(ServerVersion version) async {
    final keys = (await _open(version.space)).keys;
    final identity = await _me;
    final out = BytesBuilder(copy: false);
    await openPieces(
      api,
      version.space,
      version.content,
      version.personal ? identity.personalKey : keys.keyOf,
    ).forEach(out.add);
    return out.takeBytes();
  }

  /// Marks [version] of the file [id] to be kept for ever, or not.
  Future<void> keep(ServerVersion version, String id, {required bool keep}) =>
      api.call(
        'POST',
        'spaces/${version.space}/files/$id/keep',
        body: {'seq': version.seq, 'keep': keep},
      );

  /// Forgets the deleted file [id] of [space], its past included.
  Future<void> erase(String space, String id) =>
      api.call('DELETE', 'spaces/$space/files/$id');
}
