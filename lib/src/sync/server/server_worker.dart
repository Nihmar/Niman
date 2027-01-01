import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:niman/src/core/logging.dart';
import 'package:niman/src/sync/server/server_api.dart';
import 'package:niman/src/sync/server/server_cipher.dart';
import 'package:niman/src/sync/server/server_dav.dart';
import 'package:niman/src/sync/server/server_failure.dart';
import 'package:niman/src/sync/server/server_file.dart';
import 'package:niman/src/sync/server/server_format.dart';
import 'package:niman/src/sync/server/server_identity.dart';
import 'package:niman/src/sync/server/server_index.dart';
import 'package:niman/src/sync/server/server_space.dart';
import 'package:niman/src/sync/server/server_tree.dart';
import 'package:path/path.dart' as p;

/// What a [ServerWorker] needs to start, sent to its isolate.
typedef ServerWorkerStart = ({
  Uri url,
  String token,
  String? fingerprint,
  String user,
  String device,
  List<Uint8List> seeds,
  String space,
  String? folder,
  SendPort out,
});

/// The library on a sync server, on an isolate of its own: it encrypts, keeps
/// the list of files, holds the live channel, and serves the adapter
/// ([ServerDav]) the sync engine talks to.
final class ServerWorker {
  new _(this._start, this._identity)
    : _api = ServerApi(
        _start.url,
        token: _start.token,
        fingerprint: _start.fingerprint,
      ) {
    final root = _space(_start.space);
    _tree = ServerTree(
      root,
      open: _open,
      onChanged: (paths) {
        if (!_wentBack) _say('changed', paths.toList());
      },
    );
  }

  /// The isolate's entry.
  static Future<void> run(ServerWorkerStart start) async {
    final worker = ServerWorker._(start, await ServerIdentity.of(start.seeds));
    await worker._serve();
  }

  final ServerWorkerStart _start;
  final ServerIdentity _identity;
  final ServerApi _api;
  late final ServerTree _tree;
  final ReceivePort _in = ReceivePort();
  HttpServer? _server;
  WebSocket? _socket;
  bool _closed = false;

  static const _log = AppLogger(name: 'sync');

  void _say(String what, [Object? data]) => _start.out.send((what, data));

  ServerSpace _space(String id) {
    late final ServerSpace space;
    final folder = _start.folder;
    return space = ServerSpace(
      api: _api,
      id: id,
      user: _start.user,
      device: _start.device,
      identity: _identity,
      index: ServerIndex(
        folder == null ? null : p.join(folder, '$id-${_start.user}.db'),
      ),
      onChanges: (changes, {required mine}) =>
          _tree.heard(space, changes, mine: mine),
      onReset: () {
        _wentBack = true;
        _say('reset');
      },
    );
  }

  final Map<String, ServerSpace> _open_ = {};

  Future<ServerSpace?> _open(String id) async {
    final space = _open_[id] ??= _space(id);
    if (await space.keepUp()) return space;
    _open_.remove(id);
    await space.close();
    return null;
  }

  // --- the adapter --------------------------------------------------------

  Future<void> _serve() async {
    final password = base64Url.encode(randomBytes(24));
    final dav = ServerDav(
      _tree,
      password: password,
      fresh: _fresh,
      liveMark: (path, hash) => _marks['$path\n$hash'],
    );
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0)
      ..listen((request) => unawaited(dav.handle(request)));
    _server = server;
    _in.listen(_hear);
    _say('ready', (server.port, password, _in.sendPort));
    unawaited(_stayConnected());
  }

  /// Whether something may have changed since the tree was last brought up to
  /// date. Without the live channel nobody would say, so it always may.
  bool _stale = true;
  Future<void>? _refreshing;

  /// Set for good once the server is found to have another past. A run that
  /// was going compares with what was agreed before, takes what the server lost
  /// for deleted, and would delete it here: this worker answers nothing more,
  /// and the app starts another once it has forgotten (`ServerHost`).
  bool _wentBack = false;

  Future<void> _fresh({bool ask = false}) async {
    if (ask) _stale = true;
    await _upToDate();
    if (_wentBack) throw const ServerFailure.offline('the server went back');
  }

  Future<void> _upToDate() async {
    while (_refreshing != null) {
      await _refreshing;
    }
    if (!_stale && _socket != null) return;
    final running = _refresh();
    _refreshing = running;
    try {
      await running;
    } finally {
      _refreshing = null;
    }
  }

  Future<void> _refresh() async {
    _stale = false;
    try {
      if (_tree.root.started) {
        await _tree.root.refresh();
      } else {
        await _tree.root.start();
      }
      for (final (:space, at: _) in [..._tree.mounts.values]) {
        await space.keepUp();
      }
      await _tree.openMounts();
      _say('role', _tree.root.role.name);
      _say('readonly', _readOnly());
    } on Object catch (e) {
      _stale = true;
      _sealed(e);
      rethrow;
    }
  }

  /// Says that the keys are not the ones held here, which is how this device
  /// hears that another of the same person drew new ones.
  void _sealed(Object error) {
    if (error is ServerSealed) _say('sealed');
  }

  /// The places this member may only read: folders with a slash at the end,
  /// notes and their files without, `''` for the whole library.
  List<String> _readOnly() => [
    if (!_tree.root.role.writes) '',
    for (final (:space, :at) in _tree.mounts.values)
      if (!space.role.writes)
        if (at.mount!.note == null)
          '${at.path}/'
        else ...[
          at.path,
          ...at.mount!.files.values,
        ],
  ];

  // --- the live channel ---------------------------------------------------

  Future<void> _stayConnected() async {
    var wait = 1;
    while (!_closed) {
      try {
        final socket = await _api.live();
        _socket = socket;
        wait = 1;
        await for (final text in socket) {
          if (text is String) {
            _heardFromServer(jsonDecode(text) as Map<String, Object?>);
          }
        }
      } on ServerFailure catch (e) {
        _log.debug('server: no live channel: $e');
        if (e.status == 401) _say('unauthorized');
      } on Object catch (e) {
        _log.warning('server: the live channel broke: $e');
      }
      if (_socket != null) _say('connected', false);
      _socket = null;
      if (_closed) return;
      await Future<void>.delayed(Duration(seconds: wait));
      wait = wait >= 32 ? 60 : wait * 2;
    }
  }

  Iterable<ServerSpace> get _spaces => [_tree.root, ..._open_.values];

  void _heardFromServer(Map<String, Object?> message) {
    switch (message['t']) {
      case 'hello':
        _say('peer', message['by']);
        _say('connected', true);
        // What was missed while there was no channel.
        _stale = true;
        _catchUp();
      case 'commit':
        // This device's own come back too.
        if (message['by'] == _start.device) return;
        _stale = true;
        _catchUp();
      case 'members':
        unawaited(_readMembers(message['s']));
      default:
        _inbound = _inbound.then((_) => _openLive(message));
    }
  }

  // Encrypting takes its time: one after the other, or a batch would overtake
  // the one before it.
  Future<void> _inbound = Future.value();
  Future<void> _outbound = Future.value();

  /// The rooms open here, by space and note.
  final Map<String, String> _rooms = {};

  ServerSpace? _spaceOf(Object? id) =>
      _spaces.where((space) => space.id == id).firstOrNull;

  String _liveContext(Map<String, Object?> message, String what) {
    final at = '${message['s']}/${message['d']}';
    return '$at/${_rooms[at]}/$what';
  }

  /// Tells the app [message], decrypted.
  Future<void> _openLive(Map<String, Object?> message) async {
    final at = '${message['s']}/${message['d']}';
    if (message['t'] == 'opened') _rooms[at] = message['room']! as String;
    Future<Map<String, Object?>> clear(
      Map<String, Object?> one,
      String what,
    ) async {
      final data = one['data'];
      if (data is! String) return one;
      final blob = bytesIn(data);
      final keys = _spaceOf(message['s'])!.keys;
      return {
        ...one,
        'data': await ServerCipher.open(
          blob,
          key: keys.keyOf(ServerCipher.epochOf(blob)),
          purpose: 'live',
          context: _liveContext(message, what),
        ),
      };
    }

    try {
      final snap = message['snap'];
      final ops = message['ops'];
      _say('live', {
        ...await clear(message, '${message['t']}'),
        if (snap is Map<String, Object?>) 'snap': await clear(snap, 'snap'),
        if (ops is List<Object?>)
          'ops': [
            for (final op in ops)
              await clear(op! as Map<String, Object?>, 'op'),
          ],
      });
    } on Object catch (e) {
      // A key not received yet, or not ours: the note starts over.
      _log.warning('server: a live message: $e');
      _say('live', {'t': 'reset', 's': message['s'], 'd': message['d']});
    }
  }

  Future<bool> _sendLive(Map<String, Object?> message) async {
    final data = message['data'];
    final space = _spaceOf(message['s']);
    if (_socket == null || space == null) return false;
    if (data is List<int>) {
      message['data'] = base64.encode(
        await ServerCipher.seal(
          data,
          key: space.keys.keyOf(space.keys.epoch),
          epoch: space.keys.epoch,
          purpose: 'live',
          context: _liveContext(message, '${message['t']}'),
        ),
      );
    }
    _socket?.add(jsonEncode(message));
    return _socket != null;
  }

  Timer? _catching;

  /// Brings the tree up to date by itself after a signal; what changed is
  /// then told, and the sync runs for those files alone.
  void _catchUp() {
    // Several in a row, as a first sync makes, are looked at once.
    _catching ??= Timer(const Duration(milliseconds: 200), () async {
      _catching = null;
      try {
        await _fresh();
      } on Object catch (e) {
        _log.debug('server: not caught up: $e');
      }
    });
  }

  Future<void> _readMembers(Object? id) async {
    for (final space in _spaces.toList()) {
      if (space.id != id || !space.started) continue;
      try {
        await space.readMembers();
      } on Object catch (e) {
        _log.warning('server: who is in $id: $e');
        _sealed(e);
      }
    }
    // A mount may be open to this member now, or no longer.
    _stale = true;
    _say('members', id);
    _catchUp();
  }

  Future<void> _share(
    String id,
    ServerContent at,
    Map<String, String> paths,
  ) async {
    final into = await _open(id);
    if (into == null) throw const ServerFailure(404, 'not-found');
    await _tree.share(into, at, paths);
    _say('readonly', _readOnly());
  }

  // --- requests of the app ------------------------------------------------

  /// The points of a live session texts were at, by path and hash.
  final Map<String, String> _marks = {};

  Future<void> _hear(Object? message) async {
    final (int id, String what, Object? data) =
        message! as (int, String, Object?);
    try {
      _say('answer', (id, await _do(what, data), null));
    } on Object catch (e) {
      // It may have gone through, and only the server's answer be lost.
      _stale = true;
      _say('answer', (id, null, e is ServerFailure ? e : '$e'));
    }
  }

  Future<Object?> _do(String what, Object? data) async {
    switch (what) {
      case 'send':
        final message = {...data! as Map<String, Object?>};
        final sent = _outbound.then((_) => _sendLive(message));
        _outbound = sent.then((_) {}, onError: (_) {});
        return await sent;
      case 'mark':
        final (String path, String hash, String mark) =
            data! as (String, String, String);
        _marks.removeWhere((key, _) => key.startsWith('$path\n'));
        _marks['$path\n$hash'] = mark;
        return null;
      case 'locate':
        await _fresh();
        final (:space, :inner) = _tree.locate(data! as String);
        final head = _tree.file(data as String)?.head;
        return (
          space: space.id,
          inner: inner,
          id: space.keys.pathId(inner),
          writes: space.role.writes,
          hash: head?.content.hash,
          live: head?.content.live,
          seq: head?.seq ?? 0,
        );
      case 'hashes':
        await _fresh();
        return {for (final place in _tree.files) place.value.head.content.hash};
      case 'restore':
        final (String id, ServerContent content) =
            data! as (String, ServerContent);
        await _fresh();
        final space = _spaceOf(id);
        if (space == null) throw const ServerFailure(404, 'not-found');
        await space.commit([
          ServerEdit.put(
            content,
            personal: personalFiles.contains(content.path),
            fresh: true,
          ),
        ]);
        return null;
      case 'mounts':
        await _fresh();
        return [
          for (final (:space, :at) in _tree.mounts.values)
            if (!space.lost)
              (space: space.id, path: at.path, note: at.mount!.note != null),
        ];
      case 'share-folder':
        final (String id, String path) = data! as (String, String);
        await _fresh();
        await _share(
          id,
          ServerContent(
            path: path,
            mount: ServerMount(space: id),
          ),
          {
            for (final MapEntry(:key) in _tree.files)
              if (key.startsWith('$path/')) key: key.substring(path.length + 1),
          },
        );
        return null;
      case 'share':
        final (String id, ServerContent at, Map<String, String> paths) =
            data! as (String, ServerContent, Map<String, String>);
        await _fresh();
        await _share(id, at, paths);
        return null;
      case 'moved':
        await _fresh();
        for (final (from, to) in data! as List<(String, String)>) {
          await _tree.moveMounts(from, to);
        }
        return null;
      case 'unshare':
        await _fresh();
        await _tree.unshare(data! as String);
        return null;
      case 'close':
        _closed = true;
        _catching?.cancel();
        // By force: a run that waits for an answer must not wait it out.
        await _server?.close(force: true);
        await _socket?.close();
        for (final space in _spaces) {
          await space.close();
        }
        _api.close();
        return null;
    }
    throw ArgumentError(what);
  }
}
