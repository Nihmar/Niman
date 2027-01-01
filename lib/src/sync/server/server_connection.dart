import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/sync/server/server_account.dart';
import 'package:niman/src/sync/server/server_dav.dart';
import 'package:niman/src/sync/server/server_failure.dart';
import 'package:niman/src/sync/server/server_file.dart';
import 'package:niman/src/sync/server/server_tree.dart';
import 'package:niman/src/sync/server/server_worker.dart';

/// Something a library's [ServerConnection] tells.
sealed class ServerEvent {
  const new();
}

/// Other devices changed the files at [paths].
final class ServerChanged extends ServerEvent {
  /// They changed [paths].
  const new(this.paths);

  /// The files, by their path in the library.
  final Set<String> paths;
}

/// The server's past is not the one seen before: what was agreed with it no
/// longer counts, and this connection answers nothing more.
final class ServerWentBack extends ServerEvent {
  /// It went back.
  const new();
}

/// Another device of the same person drew new keys, which the connection was
/// not started with.
final class ServerNewKeys extends ServerEvent {
  /// It drew them.
  const new();
}

/// The server no longer lets this device in.
final class ServerRefused extends ServerEvent {
  /// It was refused.
  const new();
}

/// Who is in [space] changed.
final class ServerMembersChanged extends ServerEvent {
  /// They changed in [space].
  const new(this.space);

  /// The space.
  final String space;
}

/// The live channel opened or broke, or the places to read only changed: see
/// [ServerConnection].
final class ServerStateChanged extends ServerEvent {
  /// Something did.
  const new();
}

/// A message of the live channel about an open note.
final class ServerLiveMessage extends ServerEvent {
  /// The [message], as the server sent it.
  const new(this.message);

  /// The message.
  final Map<String, Object?> message;
}

/// Where a file of the library is on the server.
typedef ServerLocation = ({
  String space,
  String inner,
  String id,
  bool writes,
  String? hash,
  String? live,
  int seq,
});

/// The app's end of a [ServerWorker].
final class ServerConnection {
  new _(this.account, this.space, this._isolate);

  /// Starts a worker for [space] as [account]; what it remembers goes in
  /// [folder], or nowhere.
  static Future<ServerConnection> start(
    ServerAccount account,
    String space, {
    String? folder,
  }) async {
    final port = ReceivePort();
    final ready = Completer<(int, String, SendPort)>();
    final broken = ReceivePort();
    late final ServerConnection connection;
    final isolate = await Isolate.spawn(
      inApart(ServerWorker.run),
      (
        url: account.url,
        token: account.token,
        fingerprint: account.fingerprint,
        user: account.user,
        device: account.device,
        seeds: account.seeds,
        space: space,
        folder: folder,
        out: port.sendPort,
      ),
      onError: broken.sendPort,
      onExit: broken.sendPort,
      errorsAreFatal: false,
      debugName: 'sync server',
    );
    broken.listen((message) {
      if (message == null) {
        broken.close();
        port.close();
        if (!ready.isCompleted) {
          ready.completeError(const ServerFailure.offline('ended'));
        }
        return;
      }
      _log.error('server: in the worker: $message');
      if (!ready.isCompleted) {
        ready.completeError(ServerFailure.offline('$message'));
      }
    });
    connection = ServerConnection._(account, space, isolate);
    port.listen((message) {
      final (String what, Object? data) = message as (String, Object?);
      if (what == 'ready') {
        ready.complete(data! as (int, String, SendPort));
      } else {
        connection._heard(what, data);
      }
    });
    final (at, password, out) = await ready.future;
    return connection
      ..url = Uri.parse('http://127.0.0.1:$at/$serverDavMount/')
      ..password = password
      .._out = out;
  }

  static const _log = AppLogger(name: 'sync');

  /// Who this device is.
  final ServerAccount account;

  /// The library's space.
  final String space;

  final Isolate _isolate;
  final StreamController<ServerEvent> _events =
      StreamController<ServerEvent>.broadcast();

  /// The address the sync engine reaches the library at.
  late final Uri url;

  /// The password the adapter asks for, with [serverDavUser].
  late final String password;

  late final SendPort _out;
  final Map<int, Completer<Object?>> _asked = {};
  int _next = 0;
  bool _closed = false;

  /// Whether the live channel is open.
  bool get connected => _connected;
  bool _connected = false;

  /// The places this member may only read (`ServerWorker`).
  List<String> get readOnly => _readOnly;
  List<String> _readOnly = const [];

  /// This device's name on the live channel, new at each connection.
  String get peer => _peer;
  String _peer = '';

  /// This member's role in the library, once known.
  String? get role => _role;
  String? _role;

  /// Whether [close] was called.
  bool get closed => _closed;

  /// What happens.
  Stream<ServerEvent> get events => _events.stream;

  /// Whether the file at [path] may only be read.
  bool isReadOnly(String path) => _readOnly.any(
    (place) =>
        place.isEmpty ||
        place == path ||
        (place.endsWith('/') && path.startsWith(place)),
  );

  void _heard(String what, Object? data) {
    if (what == 'answer') {
      final (int id, Object? value, Object? error) =
          data! as (int, Object?, Object?);
      final asked = _asked.remove(id);
      if (error == null) {
        asked?.complete(value);
      } else {
        asked?.completeError(error);
      }
      return;
    }
    final ServerEvent event;
    switch (what) {
      case 'changed':
        event = ServerChanged({...(data! as List<Object?>).cast<String>()});
      case 'reset':
        event = const ServerWentBack();
      case 'sealed':
        event = const ServerNewKeys();
      case 'unauthorized':
        event = const ServerRefused();
      case 'members':
        event = ServerMembersChanged(data! as String);
      case 'live':
        event = ServerLiveMessage(data! as Map<String, Object?>);
      case 'connected':
        _connected = data! as bool;
        event = const ServerStateChanged();
      case 'peer':
        _peer = data! as String;
        return;
      case 'role':
        if (_role == data) return;
        _role = data! as String;
        event = const ServerStateChanged();
      case 'readonly':
        final next = (data! as List<Object?>).cast<String>();
        if (listEquals(next, _readOnly)) return;
        _readOnly = List.unmodifiable(next);
        event = const ServerStateChanged();
      default:
        return;
    }
    if (!_events.isClosed) _events.add(event);
  }

  Future<Object?> _ask(String what, [Object? data]) {
    if (_closed && what != 'close') {
      throw const ServerFailure.offline('closed');
    }
    final id = _next++;
    final asked = _asked[id] = Completer<Object?>();
    _out.send((id, what, data));
    return asked.future;
  }

  /// Sends [message] over the live channel, its data encrypted on the way;
  /// false when there is none.
  Future<bool> send(Map<String, Object?> message) async =>
      await _ask('send', message) == true;

  /// Says that the text of [path] with this SHA-1 [hash] is at the point
  /// [mark] of a live session.
  Future<void> mark(String path, String hash, String mark) =>
      _ask('mark', (path, hash, mark));

  /// Where the file at [path] is.
  Future<ServerLocation> locate(String path) async =>
      (await _ask('locate', path))! as ServerLocation;

  /// The contents of the library's files, by their SHA-1.
  Future<Set<String>> hashes() async => (await _ask('hashes'))! as Set<String>;

  /// Puts the deleted [file] back in its [space], where there is none now.
  Future<void> restore(String space, ServerContent file) =>
      _ask('restore', (space, file));

  /// The folders and notes shared out of this library.
  Future<List<({String space, String path, bool note})>> mounts() async =>
      (await _ask('mounts'))! as List<({String space, String path, bool note})>;

  /// Moves what is in the folder at [path] into [space], which then stands
  /// in its place.
  Future<void> shareFolder(String path, String space) =>
      _ask('share-folder', (space, path));

  /// Moves the note at [path] and the [files] that go with it into [space],
  /// which then stands in their place. A file below the note's folder keeps
  /// its place beside the note, one from elsewhere goes in `attachments`.
  Future<void> shareNote(String path, String space, List<String> files) {
    final (folder, name) = splitPath(path);
    final inside = folder.isEmpty ? '' : '$folder/';
    final names = <String, String>{path: name};
    for (final file in files) {
      if (names.containsKey(file)) continue;
      final near = file.startsWith(inside);
      final (to, wanted) = near
          ? splitPath(file.substring(inside.length))
          : ('attachments', splitPath(file).$2);
      final start = to.isEmpty ? '' : '$to/';
      var given = '$start$wanted';
      for (var i = 2; names.containsValue(given); i++) {
        given = '$start$i-$wanted';
      }
      names[file] = given;
    }
    return _ask('share', (
      space,
      ServerContent(
        path: path,
        mount: ServerMount(
          space: space,
          note: name,
          files: {
            for (final MapEntry(:key, :value) in names.entries)
              if (key != path) value: key,
          },
        ),
      ),
      names,
    ));
  }

  /// Says which files and folders were moved here, each from and to, so that
  /// what is shared in them stays shared.
  Future<void> moved(List<(String, String)> moves) => _ask('moved', moves);

  /// Brings what was shared as [space] back into the library.
  Future<void> unshare(String space) => _ask('unshare', space);

  /// Ends the worker.
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    try {
      await _ask('close').timeout(const Duration(seconds: 3));
    } on Object catch (e) {
      _log.debug('server: the worker did not close in time: $e');
    }
    _isolate.kill();
    for (final asked in _asked.values) {
      asked.completeError(const ServerFailure.offline('closed'));
    }
    _asked.clear();
    await _events.close();
  }
}
