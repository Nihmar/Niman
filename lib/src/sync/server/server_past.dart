import 'dart:convert';
import 'dart:typed_data';

import 'package:niman/src/sync/server/server_cipher.dart';
import 'package:niman/src/sync/server/server_client.dart';
import 'package:niman/src/sync/server/server_entry.dart';
import 'package:niman/src/sync/server/server_file.dart';
import 'package:niman/src/sync/server/server_format.dart';
import 'package:niman/src/sync/server/server_space.dart';

/// A version of a file on the server.
typedef ServerVersion = ({
  String space,
  String id,
  ServerContent content,
  bool personal,
  int seq,
  DateTime at,
  String by,
  bool deleted,
  bool kept,
});

/// What the server keeps of the files as they were: every version, from every
/// device, and the files that were deleted.
final class ServerPast {
  /// The past of the spaces [client]'s person is in.
  const new(this.client);

  /// The server.
  final ServerClient client;

  Future<List<ServerVersion>> _versions(
    String space,
    List<Object?> entries,
  ) async {
    final open = await client.opened(space);
    final identity = await client.person;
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
        id: path,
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
    final json = await client.api.call(
      'GET',
      'spaces/$space/files/$id/versions',
    );
    return await _versions(space, json['versions']! as List<Object?>);
  }

  /// The files that are gone from [space], each as it was last.
  Future<List<ServerVersion>> deleted(String space) async {
    final json = await client.api.call('GET', 'spaces/$space/deleted');
    return await _versions(space, json['files']! as List<Object?>);
  }

  /// The content of [version].
  Future<Uint8List> contentOf(ServerVersion version) async {
    final keys = (await client.opened(version.space)).keys;
    final identity = await client.person;
    final out = BytesBuilder(copy: false);
    await openPieces(
      client.api,
      version.space,
      version.content,
      version.personal ? identity.personalKey : keys.keyOf,
    ).forEach(out.add);
    return out.takeBytes();
  }

  /// Marks [version] to be kept for ever, or not.
  Future<void> keep(ServerVersion version, {required bool keep}) =>
      client.api.call(
        'POST',
        'spaces/${version.space}/files/${version.id}/keep',
        body: {'seq': version.seq, 'keep': keep},
      );

  /// Forgets the deleted [file], its past included.
  Future<void> erase(ServerVersion file) =>
      client.api.call('DELETE', 'spaces/${file.space}/files/${file.id}');
}
