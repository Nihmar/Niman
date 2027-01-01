import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/sync/server/server_certificates.dart';
import 'package:niman/src/sync/server/server_cipher.dart';
import 'package:niman/src/sync/server/server_format.dart';
import 'package:niman/src/sync/server/server_identity.dart';
import 'package:niman/src/sync/server/server_roster.dart';
import 'package:path/path.dart' as p;

/// The examples the server's tests read too (`server/server_test.go`). Both
/// sides failing here means the encrypted format changed, and every library
/// already on a server with it.
final _examples = File(p.join('server', 'testdata', 'format.json'));

Uint8List _fill(int byte, [int length = 32]) =>
    Uint8List(length)..fillRange(0, length, byte);

Future<Map<String, Object?>> _make() async {
  final key = _fill(7);
  final owner = await ServerIdentity.of([_fill(1)]);
  final guest = await ServerIdentity.of([_fill(2)]);
  final invite = await SigningKey.fromSeed(_fill(3));
  final nonce = _fill(4, 16);
  final space = spaceIdOf(owner.signing.public, nonce);
  final user = userIdOf(owner.signing.public);
  final path = '0123456789abcdef' * 2;
  final text = 'Città, naïveté, 数学, 🎵\n' * 20;
  final object = await ServerCipher.seal(
    utf8.encode(text),
    key: key,
    epoch: 3,
    purpose: 'object',
    context: space,
    nonce: _fill(5, 24),
  );
  final content = {
    'p': 'Notes/Città 🎵.md',
    's': utf8.encode(text).length,
    'm': 1700000000,
    'o': [hashHex(object)],
  };
  final blob = await ServerCipher.seal(
    utf8.encode(jsonEncode(content)),
    key: key,
    epoch: 3,
    purpose: 'entry',
    context: '$space/$path',
    nonce: _fill(6, 24),
  );
  final signed = entryText(
    space: space,
    path: path,
    base: 12,
    deleted: false,
    owner: '',
    blob: blob,
  );
  final sig = await owner.signing.sign(signed);
  final digest = commitDigest([(text: signed, sig: sig)]);
  Future<ServerCertificate> cert(
    ServerIdentity of,
    ServerRole role,
    SigningKey with_, [
    ServerInvitation? via,
  ]) => ServerCertificate.make(
    space: space,
    user: userIdOf(of.signing.public),
    sign: of.signing.public,
    box: of.box.public,
    role: role,
    number: 1,
    by: user,
    name: _fill(9, 50),
    with_: with_,
    via: via,
  );
  final sealed = _fill(8, 90);
  return {
    'Key': base64.encode(key),
    'Object': base64.encode(object),
    'Text': text,
    'Space': space,
    'Content': content,
    'Entry': {
      'path': path,
      'base': 12,
      'blob': base64.encode(blob),
      'sig': base64.encode(sig),
      'objects': content['o'],
    },
    'Digest': digest,
    'Device': 'd1',
    'At': 1700000000123,
    'Chain': chainHash(
      previous: space,
      seq: 1,
      digest: digest,
      user: user,
      device: 'd1',
      at: 1700000000123,
    ),
    'Owner': base64.encode(owner.signing.public),
    'Nonce': base64.encode(nonce),
    'User': user,
    'Cert': (await cert(owner, ServerRole.owner, owner.signing)).toJson(),
    'Invited': (await cert(
      guest,
      ServerRole.reader,
      invite,
      await ServerInvitation.make(
        space: space,
        pub: invite.public,
        role: ServerRole.reader,
        expires: 1700000000,
        owner: owner.signing,
      ),
    )).toJson(),
    'SealedKey': {
      'epoch': 1,
      'user': user,
      'by': user,
      'sealed': base64.encode(sealed),
      'sig': base64.encode(
        await owner.signing.sign(sealedKeyText(space, 1, user, sealed)),
      ),
    },
    'Succession': (await ServerSuccession.make(user, owner, guest)).toJson(),
  };
}

void main() {
  test('the format is the one libraries are encrypted with', () async {
    final made = const JsonEncoder.withIndent('  ').convert(await _make());
    if (!_examples.existsSync()) _examples.writeAsStringSync('$made\n');
    expect(jsonDecode(made), jsonDecode(_examples.readAsStringSync()));
  });

  group('what is encrypted', () {
    final key = randomBytes(32);
    Future<Uint8List> seal(List<int> data) => ServerCipher.seal(
      data,
      key: key,
      epoch: 1,
      purpose: 'object',
      context: 's',
    );

    test('opens to what it was, compressed or not', () async {
      for (final data in [
        Uint8List(0),
        _fill(65, 100),
        randomBytes(100000),
        _fill(65, 100000),
      ]) {
        final blob = await seal(data);
        expect(
          await ServerCipher.open(
            blob,
            key: key,
            purpose: 'object',
            context: 's',
          ),
          data,
        );
      }
      expect((await seal(_fill(65, 100000))).length, lessThan(1000));
    });

    test('does not open changed, elsewhere, or with another key', () async {
      final blob = await seal([1, 2, 3]);
      Future<void> refused(
        Uint8List blob, {
        List<int>? with_,
        String purpose = 'object',
        String context = 's',
      }) => expectLater(
        ServerCipher.open(
          blob,
          key: with_ ?? key,
          purpose: purpose,
          context: context,
        ),
        throwsA(isA<ServerSealed>()),
      );
      for (final at in [4, 10, 30, blob.length - 1]) {
        await refused(Uint8List.fromList(blob)..[at] ^= 1);
      }
      await refused(blob, with_: randomBytes(32));
      await refused(blob, purpose: 'entry');
      await refused(blob, context: 't');
      await refused(Uint8List.sublistView(blob, 0, 20));
      expect(
        () => ServerCipher.epochOf(Uint8List.fromList(blob)..[0] = 2),
        throwsA(isA<ServerTooNew>()),
      );
    });

    test('a box opens for the one it was sealed to', () async {
      final me = await BoxKey.fromSeed(randomBytes(32));
      final other = await BoxKey.fromSeed(randomBytes(32));
      final sealed = await BoxKey.sealTo(me.public, [1, 2, 3], context: 'c');
      expect(await me.open(sealed, context: 'c'), [1, 2, 3]);
      await expectLater(
        other.open(sealed, context: 'c'),
        throwsA(isA<ServerSealed>()),
      );
      await expectLater(
        me.open(sealed, context: 'd'),
        throwsA(isA<ServerSealed>()),
      );
    });

    test('the recovery code finds the secrets before it', () async {
      final seeds = [randomBytes(32), randomBytes(32), randomBytes(32)];
      final all = await ServerIdentity.of(seeds);
      final back = await ServerIdentity.withPast(
        seeds.last,
        await all.sealPast(),
      );
      expect(back.seeds, seeds);
    });
  });

  group('who is in a space', () {
    late ServerIdentity owner;
    late ServerIdentity editor;
    late ServerIdentity stranger;
    late String space;
    final nonce = randomBytes(16);
    String id(ServerIdentity of) => userIdOf(of.signing.public);

    setUp(() async {
      owner = await ServerIdentity.create();
      editor = await ServerIdentity.create();
      stranger = await ServerIdentity.create();
      space = spaceIdOf(owner.signing.public, nonce);
    });

    Future<Map<String, Object?>> member(
      ServerIdentity of,
      ServerRole role, {
      required ServerIdentity by,
      List<ServerSuccession> changes = const [],
      String? user,
    }) async {
      final cert = await ServerCertificate.make(
        space: space,
        user: user ?? id(of),
        sign: of.signing.public,
        box: of.box.public,
        role: role,
        number: 1,
        by: id(by),
        name: Uint8List(0),
        with_: by.signing,
      );
      return {
        'user': cert.user,
        'cert': cert.toJson(),
        'successions': [for (final change in changes) change.toJson()],
      };
    }

    Future<ServerRoster> check(List<Map<String, Object?>> members) =>
        ServerRoster.check(
          space: space,
          creator: id(owner),
          nonce: nonce,
          members: members,
        );

    test('those an owner let in, and nobody else', () async {
      final me = await member(owner, ServerRole.owner, by: owner);
      final they = await member(editor, ServerRole.editor, by: owner);
      final roster = await check([they, me]);
      expect(roster.members[id(editor)]!.role, ServerRole.editor);

      final forged = throwsA(isA<ServerForged>());
      // The server adds someone who signs for themself.
      await expectLater(
        check([me, await member(stranger, ServerRole.owner, by: stranger)]),
        forged,
      );
      // An editor lets a friend in.
      await expectLater(
        check([
          me,
          they,
          await member(stranger, ServerRole.reader, by: editor),
        ]),
        forged,
      );
      // The server gives an editor another role.
      final raised = jsonDecode(jsonEncode(they)) as Map<String, Object?>;
      (raised['cert']! as Map<String, Object?>)['role'] = 'owner';
      await expectLater(check([me, raised]), forged);
      // Another person's space, with their own certificate.
      await expectLater(
        ServerRoster.check(
          space: space,
          creator: id(stranger),
          nonce: nonce,
          members: [await member(stranger, ServerRole.owner, by: stranger)],
        ),
        forged,
      );
    });

    test('those let in by someone who was an owner then', () async {
      final me = await member(owner, ServerRole.owner, by: owner);
      final was = await member(editor, ServerRole.owner, by: owner);
      final they = await member(stranger, ServerRole.owner, by: editor);
      final now = await member(editor, ServerRole.reader, by: stranger);
      final roster = await check([
        me,
        they,
        {
          ...now,
          'past': [was['cert']],
        },
      ]);
      expect(roster.members[id(editor)]!.role, ServerRole.reader);
      expect(roster.owners, {id(owner), id(editor), id(stranger)});
      // Two who vouch for each other, and no owner for either.
      final forged = throwsA(isA<ServerForged>());
      await expectLater(check([me, they, now]), forged);
      await expectLater(
        check([
          me,
          they,
          {
            ...now,
            'past': [
              (await member(editor, ServerRole.owner, by: editor))['cert'],
            ],
          },
        ]),
        forged,
      );
    });

    test('someone with new keys is still who they were', () async {
      final next = await ServerIdentity.create();
      final user = id(owner);
      final change = await ServerSuccession.make(user, owner, next);
      final roster = await check([
        await member(owner, ServerRole.owner, by: owner, changes: [change]),
      ]);
      expect(roster.members[user]!.keys, hasLength(2));
      expect(roster.members[user]!.box, next.box.public);

      final stolen = await ServerSuccession.make(user, stranger, stranger);
      await expectLater(
        check([
          await member(owner, ServerRole.owner, by: owner, changes: [stolen]),
        ]),
        throwsA(isA<ServerForged>()),
      );
    });
  });
}
