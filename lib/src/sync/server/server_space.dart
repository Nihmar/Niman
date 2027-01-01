import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hash;
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/sync/server/server_api.dart';
import 'package:niman/src/sync/server/server_certificates.dart';
import 'package:niman/src/sync/server/server_cipher.dart';
import 'package:niman/src/sync/server/server_failure.dart';
import 'package:niman/src/sync/server/server_file.dart';
import 'package:niman/src/sync/server/server_format.dart';
import 'package:niman/src/sync/server/server_identity.dart';
import 'package:niman/src/sync/server/server_index.dart';
import 'package:niman/src/sync/server/server_keys.dart';
import 'package:niman/src/sync/server/server_roster.dart';

/// The pieces of [content] in [space], decrypted with the key [keyOf] each
/// one's generation.
Stream<Uint8List> openPieces(
  ServerApi api,
  String space,
  ServerContent content,
  Uint8List Function(int epoch) keyOf,
) async* {
  for (final name in content.objects) {
    final blob = await api.object(space, name);
    if (hashHex(blob) != name) throw const ServerSealed('a piece');
    yield await ServerCipher.open(
      blob,
      key: keyOf(ServerCipher.epochOf(blob)),
      purpose: 'object',
      context: space,
    );
  }
}

/// One file to change in a commit.
final class ServerEdit {
  /// Puts [content] at its path.
  new put(
    ServerContent this.content, {
    this.personal = false,
    this.expected,
    this.fresh = false,
  }) : path = content.path;

  /// Deletes the file at [path].
  new delete(this.path, {this.personal = false, this.expected})
    : content = null,
      fresh = false;

  /// Where the file is in the space.
  final String path;

  /// What it becomes, or null to delete it.
  final ServerContent? content;

  /// Whether it is the member's own.
  final bool personal;

  /// The hash of the version this replaces; null replaces whatever is there.
  final String? expected;

  /// Whether nothing may be there.
  final bool fresh;
}

final class _Unit {
  new(this.edits, this.inline);

  final List<ServerEdit> edits;
  Map<String, Uint8List> inline;
  final Completer<void> done = Completer<void>();

  int get size => inline.values.fold(0, (sum, blob) => sum + blob.length);
}

/// How files changed: before and after, by the server's name, null for none.
typedef ServerChanges = Map<String, (ServerHead?, ServerHead?)>;

/// A space on a sync server, as one member's device sees it: its files, kept
/// up with the server's log, and the commits this device makes.
///
/// Runs on the isolate of `ServerWorker`, since it encrypts.
final class ServerSpace {
  /// The space [id] for the member [user] who is [identity].
  new({
    required this.api,
    required this.id,
    required this.user,
    required this.device,
    required this.identity,
    required this._index,
    this.onChanges,
    this.onReset,
  });

  /// The server.
  final ServerApi api;

  /// The space's name.
  final String id;

  /// This member.
  final String user;

  /// This device: its own commits are no news.
  final String device;

  /// This member's keys.
  ServerIdentity identity;

  final ServerIndex _index;

  /// Hears the files that changed; `mine` when this device changed them.
  final void Function(ServerChanges changes, {required bool mine})? onChanges;

  /// Hears that the server's past is not the one seen before: a backup was
  /// restored. What was agreed with it no longer counts.
  final void Function()? onReset;

  static const _log = AppLogger(name: 'sync');

  /// The files, by the server's name.
  final Map<String, ServerHead> heads = {};

  ServerKeys? _keys;
  late ServerRoster _roster;
  ({int seq, String hash})? _last;
  ServerRole _role = ServerRole.reader;

  /// Who is in.
  ServerRoster get roster => _roster;

  /// The space's keys.
  ServerKeys get keys => _keys ?? (throw const ServerFailure(404, 'not-found'));

  /// What this member may do.
  ServerRole get role => _role;

  /// Whether [start] went through.
  bool get started => _keys != null;

  /// Whether this member was taken out of the space: what the device remembers
  /// of it stays as it is, to read ([keepUp]).
  bool get lost => _lost;
  bool _lost = false;

  Future<void> _lock = Future<void>.value();

  Future<T> _exclusively<T>(Future<T> Function() body) {
    final next = _lock.then((_) => body());
    _lock = next.then<void>((_) {}, onError: (Object _) {});
    return next;
  }

  /// Reads what the device remembers, who is in, and what is new.
  Future<void> start() => _exclusively(() async {
    if (started) return;
    await _readMembers();
    for (final head in _index.heads()) {
      heads[head.id] = head;
    }
    _last = _index.last;
    if (heads.isNotEmpty) {
      onChanges?.call({
        for (final head in heads.values) head.id: (null, head),
      }, mine: true);
    }
    await _refresh();
  });

  /// Reads again who is in and the keys, after either changed.
  Future<void> readMembers() => _exclusively(_readMembers);

  Future<void> _readMembers() async {
    final read = await ServerKeys.read(
      await api.call('GET', 'spaces/$id'),
      identity: identity,
      user: user,
    );
    _roster = read.roster;
    _keys = read.keys;
    _role = read.roster.members[user]?.role ?? ServerRole.reader;
  }

  // --- what is new ------------------------------------------------------

  /// Asks the server what changed since the last time.
  Future<void> refresh() => _exclusively(_refresh);

  /// Brings up to date a space shared out of a library. One that is closed to
  /// this member now stays as it was seen last, and may not be written: what
  /// they have is theirs. False when nothing was ever seen of it.
  Future<bool> keepUp() async {
    try {
      if (_lost && started) await readMembers();
      await (started ? refresh() : start());
      _lost = false;
      return true;
    } on ServerFailure catch (e) {
      if (e.status != 404) rethrow;
      _lost = true;
      _role = ServerRole.reader;
      if (!started) heads.addAll({for (final h in _index.heads()) h.id: h});
      return heads.isNotEmpty;
    }
  }

  Future<void> _refresh() async {
    var last = _last;
    if (last == null) return await _readAll();
    while (true) {
      final Map<String, Object?> page;
      try {
        page = await api.call(
          'GET',
          'spaces/$id/changes',
          query: {'after': '${last!.seq}', 'hash': last.hash},
        );
      } on ServerFailure catch (e) {
        if (e.code != 'reset') rethrow;
        return await _wentBack();
      }
      final commits = page['commits']! as List<Object?>;
      final changes = <String, ServerHead?>{};
      var mine = true;
      for (final one in commits) {
        final commit = one! as Map<String, Object?>;
        final entries = [
          for (final entry in commit['entries']! as List<Object?>)
            entry! as Map<String, Object?>,
        ];
        final hash = _follows(last!, commit, entries);
        if (hash == null) return await _wentBack();
        for (final entry in entries) {
          final head = await _read(entry, commit);
          changes[entry['path']! as String] = head;
          mine = mine && commit['device'] == device;
        }
        last = (seq: commit['seq']! as int, hash: hash);
      }
      _apply(changes, last!, mine: mine);
      if (commits.isEmpty || last.seq >= (page['last']! as int)) return;
    }
  }

  /// The hash of [commit] after [last], or null when it does not follow from
  /// what this device saw.
  String? _follows(
    ({int seq, String hash}) last,
    Map<String, Object?> commit,
    List<Map<String, Object?>> entries,
  ) {
    final seq = commit['seq']! as int;
    final digest = commit['digest']! as String;
    // Versions thinned away, and other members' own files, leave a commit
    // whose sum cannot be done again.
    if (commit['partial'] != true) {
      final sum = commitDigest([
        for (final entry in entries)
          (text: _text(entry), sig: bytesIn(entry['sig'])),
      ]);
      if (sum != digest) return null;
    }
    final hash = chainHash(
      previous: last.hash,
      seq: seq,
      digest: digest,
      user: commit['user']! as String,
      device: commit['device']! as String,
      at: commit['at']! as int,
    );
    return seq == last.seq + 1 && hash == commit['hash'] ? hash : null;
  }

  String _text(Map<String, Object?> entry) => entryText(
    space: id,
    path: entry['path']! as String,
    base: entry['base']! as int,
    deleted: entry['del'] == true,
    owner: entry['owner'] as String? ?? '',
    blob: bytesIn(entry['blob']),
  );

  Future<void> _wentBack() async {
    _log.warning('server: space $id has another past, reading it all again');
    onReset?.call();
    await _readAll();
  }

  /// Reads the whole list, which is what a new device starts from.
  Future<void> _readAll() async {
    final found = <String, ServerHead>{};
    ({int seq, String hash})? last;
    var after = '';
    while (true) {
      final page = await api.call(
        'GET',
        'spaces/$id/heads',
        query: {'after': after},
      );
      // As of the first page: what changes while the others are read comes
      // with the changes after it.
      last ??= (seq: page['last']! as int, hash: page['hash']! as String);
      final entries = page['entries']! as List<Object?>;
      for (final one in entries) {
        final entry = one! as Map<String, Object?>;
        after = entry['path']! as String;
        found[after] = (await _read(entry, entry))!;
      }
      if (page['more'] != true) break;
    }
    final changes = <String, ServerHead?>{
      for (final id in heads.keys)
        if (!found.containsKey(id)) id: null,
      ...found,
    };
    _index.write(found, last: last, all: true);
    _apply(changes, last, mine: false, write: false);
    await _refresh();
  }

  void _apply(
    Map<String, ServerHead?> changes,
    ({int seq, String hash}) last, {
    required bool mine,
    bool write = true,
  }) {
    final heard = <String, (ServerHead?, ServerHead?)>{};
    changes.forEach((id, head) {
      final before = heads[id];
      if (before == null && head == null) return;
      // The number alone does not say it, on a server that went back.
      if (before != null &&
          before.seq == head?.seq &&
          before.content.hash == head?.content.hash) {
        return;
      }
      heard[id] = (before, head);
      if (head == null) {
        heads.remove(id);
      } else {
        heads[id] = head;
      }
    });
    if (write && last != _last) _index.write(changes, last: last);
    _last = last;
    if (heard.isNotEmpty) onChanges?.call(heard, mine: mine);
  }

  Uint8List _keyFor(int epoch, {required bool personal}) =>
      personal ? identity.personalKey(epoch) : keys.keyOf(epoch);

  /// Opens [entry] of a commit by [by]; null for a deletion.
  Future<ServerHead?> _read(
    Map<String, Object?> entry,
    Map<String, Object?> by,
  ) async {
    final path = entry['path']! as String;
    final blob = bytesIn(entry['blob']);
    final personal = (entry['owner'] as String? ?? '').isNotEmpty;
    final epoch = ServerCipher.epochOf(blob);
    if (!personal && epoch > keys.epoch) await _readMembers();
    final content = ServerContent.fromJson(
      jsonDecode(
        utf8.decode(
          await ServerCipher.open(
            blob,
            key: _keyFor(epoch, personal: personal),
            purpose: 'entry',
            context: '$id/$path',
          ),
        ),
      ) as Map<String, Object?>,
    );
    final proof = ServerProof(
      user: by['user']! as String,
      text: _text(entry),
      sig: bytesIn(entry['sig']),
      at: by['at']! as int,
    );
    final deleted = entry['del'] == true;
    final head = ServerHead(
      id: path,
      seq: (entry['seq'] ?? by['seq'])! as int,
      content: content,
      personal: personal,
      proof: proof,
    );
    // What acts by being there is checked now; a file, when it is opened.
    if (deleted || content.mount != null) {
      await _prove(head);
      return deleted ? null : head.proven;
    }
    return head;
  }

  Future<void> _prove(ServerHead head) async {
    final proof = head.proof;
    if (proof == null) return;
    var member = roster.members[proof.user];
    if (member == null) {
      // In since the list was read.
      await _readMembers();
      member = roster.members[proof.user];
    }
    if (member == null) throw const ServerForged('a file by nobody');
    final cert = member.certificate;
    final out = member.removedAt;
    // Someone made a reader, or invited again as one, wrote before that.
    final wrote =
        head.personal ||
        cert.role.writes ||
        (proof.at < cert.number && member.past.any((was) => was.role.writes));
    if (!wrote || (out != null && head.seq > out)) {
      throw const ServerForged('a file by one who may not write');
    }
    for (final key in member.keys.reversed) {
      if (await verifyText(proof.text, proof.sig, key)) return;
    }
    throw const ServerForged("a file's signature");
  }

  // --- content ----------------------------------------------------------

  /// The content of [head], piece by piece, once who wrote it is checked.
  Stream<Uint8List> read(ServerHead head) async* {
    if (head.proof != null) {
      await _prove(head);
      if (heads[head.id]?.seq == head.seq) {
        heads[head.id] = head.proven;
        _index.write({head.id: head.proven});
      }
    }
    yield* openPieces(
      api,
      id,
      head.content,
      (epoch) => _keyFor(epoch, personal: head.personal),
    );
  }

  /// Encrypts [data] for the file at [path] and sends the large pieces ahead;
  /// the small one, if there is one, comes back to travel in the commit.
  Future<({ServerContent content, Map<String, Uint8List> inline})> upload(
    String path,
    Stream<List<int>> data, {
    required int modified,
    required bool personal,
  }) async {
    final objects = <String>[];
    final inline = <String, Uint8List>{};
    var size = 0;
    final digest = _Digest();
    final sum = hash.sha1.startChunkedConversion(digest);
    Future<void> send(Uint8List piece) async {
      final epoch = personal ? identity.epoch : keys.epoch;
      final blob = await ServerCipher.seal(
        piece,
        key: _keyFor(epoch, personal: personal),
        epoch: epoch,
        purpose: 'object',
        context: id,
      );
      final name = hashHex(blob);
      objects.add(name);
      if (blob.length <= inlineLimit) {
        inline[name] = blob;
      } else {
        await api.putObject(id, name, blob);
      }
    }

    final pending = BytesBuilder(copy: false);
    await for (final chunk in data) {
      sum.add(chunk);
      size += chunk.length;
      pending.add(chunk);
      while (pending.length >= pieceSize) {
        final all = pending.takeBytes();
        await send(Uint8List.sublistView(all, 0, pieceSize));
        pending.add(Uint8List.sublistView(all, pieceSize));
      }
    }
    if (pending.isNotEmpty) await send(pending.takeBytes());
    sum.close();
    return (
      content: ServerContent(
        path: path,
        size: size,
        modified: modified,
        hash: '${digest.value}',
        objects: objects,
      ),
      inline: inline,
    );
  }

  // --- commits ----------------------------------------------------------

  /// How much goes in one commit, at most.
  static const _maxEdits = 1000;
  static const int _maxInline = 8 << 20;

  final List<_Unit> _queue = [];
  bool _sending = false;

  /// Records [edits], all or none, with the small pieces [inline]. Fails with
  /// a 412 [ServerFailure] when a file is no longer the version expected.
  ///
  /// Edits asked for while a commit is on its way go together in the next: a
  /// first sync of ten thousand notes is not ten thousand waits.
  Future<void> commit(
    List<ServerEdit> edits, [
    Map<String, Uint8List> inline = const {},
  ]) {
    final unit = _Unit(edits, inline);
    _queue.add(unit);
    if (!_sending) unawaited(_send());
    return unit.done.future;
  }

  Future<void> _send() async {
    _sending = true;
    try {
      while (_queue.isNotEmpty) {
        final batch = <_Unit>[];
        final paths = <String>{};
        var bytes = 0;
        while (_queue.isNotEmpty) {
          final next = _queue.first;
          final size = next.size;
          if (batch.isNotEmpty &&
              (paths.length + next.edits.length > _maxEdits ||
                  bytes + size > _maxInline ||
                  next.edits.any((edit) => paths.contains(edit.path)))) {
            break;
          }
          bytes += size;
          paths.addAll(next.edits.map((edit) => edit.path));
          batch.add(_queue.removeAt(0));
        }
        try {
          await _exclusively(() => _commit(batch));
        } on Object catch (e, stack) {
          for (final unit in batch) {
            if (!unit.done.isCompleted) unit.done.completeError(e, stack);
          }
        }
      }
    } finally {
      _sending = false;
    }
  }

  String _idOf(ServerEdit edit) => edit.personal
      ? ServerKeys.personalPathId(identity, edit.path)
      : keys.pathId(edit.path);

  /// Whether what [edit] replaces is still there.
  bool _holds(ServerEdit edit) {
    final now = heads[_idOf(edit)]?.content;
    if (edit.fresh) return now == null;
    return edit.expected == null || now?.hash == edit.expected;
  }

  Future<void> _commit(List<_Unit> batch) async {
    for (final unit in batch) {
      // A folder that comes back whole: more than one request may carry.
      if (unit.size <= _maxInline) continue;
      for (final MapEntry(:key, :value) in unit.inline.entries) {
        await api.putObject(id, key, value);
      }
      unit.inline = const {};
    }
    for (var attempt = 0; ; attempt++) {
      batch.removeWhere((unit) {
        if (unit.edits.every(_holds)) return false;
        unit.done.completeError(const ServerFailure(412, 'moved'));
        return true;
      });
      final sent = <(Map<String, Object?>, ServerHead?)>[
        for (final unit in batch)
          for (final edit in unit.edits)
            if (edit.content != null || heads.containsKey(_idOf(edit)))
              await _seal(edit),
      ]..sort((a, b) => _path(a).compareTo(_path(b)));
      if (sent.isEmpty) break;
      try {
        final answer = await api.call(
          'POST',
          'spaces/$id/commits',
          body: {
            'entries': [for (final (entry, _) in sent) entry],
            'inline': {
              for (final unit in batch)
                for (final MapEntry(:key, :value) in unit.inline.entries)
                  key: base64.encode(value),
            },
          },
        );
        await _committed(sent, answer);
        break;
      } on ServerFailure catch (e) {
        if (attempt == 5) rethrow;
        // Somebody else was first: whether it matters shows once it is known
        // what they did.
        if (e.code == 'stale') {
          await _refresh();
        } else if (e.code == 'epoch') {
          await _readMembers();
        } else {
          rethrow;
        }
      }
    }
    for (final unit in batch) {
      unit.done.complete();
    }
  }

  static String _path((Map<String, Object?>, ServerHead?) one) =>
      one.$1['path']! as String;

  Future<(Map<String, Object?>, ServerHead?)> _seal(ServerEdit edit) async {
    final path = _idOf(edit);
    final content = edit.content;
    final epoch = edit.personal ? identity.epoch : keys.epoch;
    final blob = await ServerCipher.seal(
      (content ?? ServerContent(path: edit.path)).encode(),
      key: _keyFor(epoch, personal: edit.personal),
      epoch: epoch,
      purpose: 'entry',
      context: '$id/$path',
    );
    final base = heads[path]?.seq ?? 0;
    final owner = edit.personal ? user : '';
    final sig = await identity.signing.sign(
      entryText(
        space: id,
        path: path,
        base: base,
        deleted: content == null,
        owner: owner,
        blob: blob,
      ),
    );
    return (
      {
        'path': path,
        'base': base,
        'blob': base64.encode(blob),
        'sig': base64.encode(sig),
        if (content == null) 'del': true,
        if (content != null && content.objects.isNotEmpty)
          'objects': content.objects,
        if (edit.personal) 'owner': owner,
      },
      content == null
          ? null
          : ServerHead(
              id: path,
              seq: 0,
              content: content,
              personal: edit.personal,
            ),
    );
  }

  Future<void> _committed(
    List<(Map<String, Object?>, ServerHead?)> sent,
    Map<String, Object?> answer,
  ) async {
    final seq = answer['seq']! as int;
    final last = _last!;
    final hash = chainHash(
      previous: last.hash,
      seq: seq,
      digest: commitDigest([
        for (final (entry, _) in sent)
          (text: _text(entry), sig: bytesIn(entry['sig'])),
      ]),
      user: user,
      device: device,
      at: answer['at']! as int,
    );
    if (seq != last.seq + 1 || hash != answer['hash']) {
      // Others committed in between: the changes say all of it, this too.
      return await _refresh();
    }
    _apply(
      {
        for (final (entry, head) in sent)
          entry['path']! as String: head == null
              ? null
              : ServerHead(
                  id: head.id,
                  seq: seq,
                  content: head.content,
                  personal: head.personal,
                ),
      },
      (seq: seq, hash: hash),
      mine: true,
    );
  }

  /// Closes what the device remembers.
  Future<void> close() => _exclusively(() async => _index.close());
}

final class _Digest implements Sink<hash.Digest> {
  hash.Digest value = hash.Digest(const <int>[]);

  @override
  void add(hash.Digest data) => value = data;

  @override
  void close() {}
}
