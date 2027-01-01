import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/sync/server/live_base.dart';
import 'package:niman/src/sync/server/live_files.dart';
import 'package:niman/src/sync/server/server_account.dart';
import 'package:niman/src/sync/server/server_certificates.dart';
import 'package:niman/src/sync/server/server_client.dart';
import 'package:niman/src/sync/server/server_connection.dart';
import 'package:niman/src/sync/server/server_dav.dart';
import 'package:niman/src/sync/server/server_entry.dart';
import 'package:niman/src/sync/server/server_failure.dart';
import 'package:niman/src/sync/server/server_host.dart';
import 'package:niman/src/sync/server/server_library_copy.dart';
import 'package:niman/src/sync/server/server_past.dart';
import 'package:niman/src/sync/server/server_url.dart';
import 'package:niman/src/sync/sync_test_outcome.dart';
import 'package:niman/src/sync/sync_test_result.dart';

/// What a move does across the edges of the shared folders: those it takes
/// files out of, the one it brings them into, and whether something shared
/// would end inside something else that is.
typedef SharedCrossing = ({Set<String> outOf, String? into, bool nested});

/// What a library does with a sync server besides the sync's own runs: it
/// gets in, hears what others change, and asks about people, devices and the
/// past. Idle while the library's destination is of another kind.
final class ServerSync extends ChangeNotifier {
  /// For the library at [root], over the [host]'s connection. [url] is its
  /// destination now, [onPaths] hears what others changed and [connectTo]
  /// makes a place on a server the library's destination.
  new({
    required this.root,
    required this.host,
    required this.url,
    required this.onPaths,
    required this.connectTo,
    required this.settle,
    required this.agreed,
    required this.automatic,
  }) {
    _hearing = host.events.listen(_heard);
  }

  /// The library.
  final String root;

  /// The connection.
  final ServerHost host;

  /// The library's destination now, or empty.
  final String Function() url;

  /// Hears the paths other devices changed.
  final void Function(Iterable<String> paths) onPaths;

  /// Makes [ServerSync.place] of the library: its address, and the user.
  final Future<void> Function(String url, String user) connectTo;

  /// Syncs what waits, before something is shared.
  final Future<void> Function() settle;

  /// The version of the note at a path that was last agreed with the server.
  final Future<LiveBase?> Function(String path) agreed;

  /// Whether the library is synced by itself on this device.
  final bool Function() automatic;

  /// Whether open notes are written together with others on this device.
  bool get liveOn => _liveOn ?? connection?.account.live ?? true;
  bool? _liveOn;

  /// Turns [liveOn] on or off.
  Future<void> setLive({required bool on}) async {
    _liveOn = on;
    notifyListeners();
    final account = await this.account;
    if (account != null) {
      await host.accounts.write(account.copyWith(live: on));
    }
  }

  /// A sync ended: a note may be on the server from now on.
  void synced() {
    if (active) notifyListeners();
  }

  /// The notes open together with others, and their files.
  LiveFiles get files => host.live;

  late final StreamSubscription<ServerEvent> _hearing;
  final StreamController<Map<String, Object?>> _live =
      StreamController<Map<String, Object?>>.broadcast();

  static const _log = AppLogger(name: 'sync');

  /// The server and the space the library is on, or null.
  ({Uri server, String space})? get place => serverPlace(url());

  /// Whether the library is on a sync server.
  bool get active => place != null;

  /// The connection there is, or null.
  ServerConnection? get connection => active ? host.current : null;

  /// Whether what others change is heard now.
  bool get connected => connection?.connected ?? false;

  /// Whether the file at [path] may only be read here.
  bool isReadOnly(String path) => connection?.isReadOnly(path) ?? false;

  /// Messages of live sessions.
  Stream<Map<String, Object?>> get liveMessages => _live.stream;

  void _heard(ServerEvent event) {
    switch (event) {
      case ServerChanged(:final paths):
        onPaths(paths);
      case ServerLiveMessage(:final message):
        _live.add(message);
      case ServerStateChanged():
        if (connected) unawaited(_align());
        notifyListeners();
      case ServerMembersChanged(:final space):
        if (space == place?.space) {
          _aligned = false;
          unawaited(_align());
        }
        notifyListeners();
      case ServerWentBack() || ServerRefused() || ServerNewKeys():
        notifyListeners();
    }
  }

  bool _aligned = false;

  /// Gives the library's people its shared folders, and takes them back from
  /// who left: an owner's device does it, whichever is there first.
  Future<void> _align() async {
    if (_aligned) return;
    final open = connection;
    if (open == null || open.role != ServerRole.owner.name) return;
    _aligned = true;
    try {
      final mounts = await open.mounts();
      if (mounts.isEmpty) return;
      await use(
        (client) =>
            client.alignMounts(open.space, [for (final m in mounts) m.space]),
      );
    } on Object catch (e) {
      _aligned = false;
      _log.warning('server: the shared folders keep their people: $e');
    }
  }

  // --- the past ------------------------------------------------------------

  Future<T> _past<T>(Future<T> Function(ServerPast past) work) =>
      use((client) => work(ServerPast(client)));

  ServerConnection get _open =>
      connection ?? (throw const ServerFailure.offline('no connection'));

  /// The versions the server has of the file at [path], newest first.
  Future<List<ServerVersion>> versionsOf(String path) async {
    final at = await _open.locate(path);
    return await _past((past) => past.versions(at.space, at.id));
  }

  /// The content of [version].
  Future<Uint8List> contentOf(ServerVersion version) =>
      _past((past) => past.contentOf(version));

  /// Marks [version] to be kept for ever, or not.
  Future<void> keepVersion(ServerVersion version, {required bool keep}) =>
      _past((past) => past.keep(version, keep: keep));

  /// The files deleted from the library, newest first, each with where it was.
  /// One moved elsewhere is not among them.
  Future<List<({String path, ServerVersion file})>> deletedFiles() async {
    final open = _open;
    final present = await open.hashes();
    final places = {
      open.space: '',
      for (final mount in await open.mounts())
        if (!mount.note) mount.space: '${mount.path}/',
    };
    final found = [
      for (final MapEntry(:key, :value) in places.entries)
        for (final file in await _past((past) => past.deleted(key)))
          if (!present.contains(file.content.hash))
            (path: '$value${file.content.path}', file: file),
    ];
    return found..sort((a, b) => b.file.at.compareTo(a.file.at));
  }

  /// Puts back the deleted [file], which was at [path], on every device.
  Future<void> restoreDeleted(String path, ServerVersion file) async {
    await _open.restore(file.space, file.content);
    onPaths([path]);
  }

  /// Forgets the deleted [file] for good.
  Future<void> eraseDeleted(ServerVersion file) =>
      _past((past) => past.erase(file));

  // --- getting in ---------------------------------------------------------

  /// What this device calls itself to the person's other ones.
  static String get deviceName {
    final system = Platform.isIOS
        ? 'iOS'
        : Platform.isMacOS
        ? 'macOS'
        : '${Platform.operatingSystem[0].toUpperCase()}'
              '${Platform.operatingSystem.substring(1)}';
    final name = Platform.localHostname;
    return name.isEmpty || name == 'localhost' ? system : '$name · $system';
  }

  /// The ways in, as this device.
  ServerEntry get entry => ServerEntry(label: deviceName);

  /// This device's account on the server at [server], or null.
  Future<ServerAccount?> accountOn(Uri server) => host.accounts.read(server);

  /// Keeps [account].
  Future<void> keep(ServerAccount account) async {
    await host.accounts.write(account);
    // The worker holds the old keys.
    if (connection?.account.url == account.url) await host.drop();
    notifyListeners();
  }

  /// Puts the library in [space] of [account]'s server. The files are copied
  /// first, beside the app's own data: the server is new, and the copy is the
  /// way back. Answers where the copy is.
  Future<String?> connect(ServerAccount account, String space) async {
    final copy = await copyLibrary(root);
    await host.accounts.write(account);
    _aligned = false;
    await connectTo('${serverUrl(account.url, space)}', account.user);
    notifyListeners();
    return copy;
  }

  /// Runs [action] with a client of the library's server, or of [on]'s; the
  /// keys another device changed meanwhile are followed and kept.
  Future<T> use<T>(
    Future<T> Function(ServerClient client) action, {
    ServerAccount? on,
  }) async {
    final account = on ?? await _account();
    final client = ServerClient(account);
    try {
      return await action(client);
    } finally {
      client.close();
      // What failed after the keys changed did not change them back.
      if (!identical(client.account, account)) await keep(client.account);
    }
  }

  Future<ServerAccount> _account() async {
    final server = place?.server;
    final account = server == null ? null : await accountOn(server);
    if (account == null) throw const ServerFailure(401, 'no-account');
    return account;
  }

  /// The account the library syncs with.
  Future<ServerAccount?> get account async {
    final server = place?.server;
    return server == null ? null : await accountOn(server);
  }

  /// The recovery code was put away by the person.
  Future<void> recoveryShown() async {
    final account = await _account();
    await host.accounts.write(account.copyWith(recoveryShown: true));
  }

  /// Asks the library's server whether this device is still in.
  Future<SyncTestResult> test() async {
    final clock = Stopwatch()..start();
    try {
      await use((client) => client.me());
      return SyncTestResult(
        outcome: SyncTestOutcome.ok,
        capabilities: serverCapabilities(DateTime.now()),
        elapsedMs: clock.elapsedMilliseconds,
      );
    } on ServerFailure catch (e) {
      return SyncTestResult(
        outcome: e.offline
            ? SyncTestOutcome.offline
            : SyncTestOutcome.authentication,
        elapsedMs: clock.elapsedMilliseconds,
        detail: '$e',
      );
    }
  }

  // --- sharing ------------------------------------------------------------

  /// Moves the folder at [path] to a space of its own; its people are for
  /// [ServerClient.invite]. Answers the space.
  Future<String> shareFolder(String path) =>
      _share(path, 'folder', (open, space) => open.shareFolder(path, space));

  /// Moves the note at [path], and the [files] it shows, to a space of their
  /// own.
  Future<String> shareNote(String path, List<String> files) =>
      _share(path, 'note', (open, space) => open.shareNote(path, space, files));

  Future<String> _share(
    String path,
    String kind,
    Future<void> Function(ServerConnection open, String space) move,
  ) async {
    final open = connection;
    if (open == null) throw const ServerFailure.offline('no connection');
    final shared = await sharedAt(path);
    if (shared != null) return shared;
    return await use((client) async {
      final name = path.split('/').last;
      final space = await client.createSpace(
        kind == 'note' && name.endsWith('.md')
            ? name.substring(0, name.length - 3)
            : name,
        kind: kind,
      );
      try {
        // Those of the library are in it before it stands in its place: at no
        // moment does the folder go from under them.
        await client.alignMounts(open.space, [space]);
        await move(open, space);
      } on Object {
        // Only what the library does not point to: the answer may be all that
        // was lost, and the files be there and nowhere else. Where that cannot
        // be asked, the space stays.
        final mounts = await open.mounts();
        if (mounts.any((mount) => mount.space == space)) return space;
        await client.deleteSpace(space);
        rethrow;
      }
      return space;
    });
  }

  /// The space of what is shared exactly at [path], or null.
  Future<String?> sharedAt(String path) async {
    final open = connection;
    if (open == null) return null;
    for (final mount in await open.mounts()) {
      if (mount.path == path) return mount.space;
    }
    return null;
  }

  /// What putting [paths] in [folder] (`''` for the root) does to those the
  /// library's folders are shared with. A shared folder, and the files of a
  /// shared note, stay shared wherever they are put.
  Future<SharedCrossing> crossingOf(List<String> paths, String folder) async {
    final mounts = await _open.mounts();
    bool holds(String outer, String inner) => inner.startsWith('$outer/');
    String? into;
    for (final mount in mounts) {
      if (mount.note) continue;
      if (folder == mount.path || holds(mount.path, folder)) into = mount.path;
    }
    final outOf = <String>{};
    var enters = false;
    var nested = false;
    for (final path in paths) {
      final from = mounts
          .where((mount) => !mount.note && holds(mount.path, path))
          .firstOrNull
          ?.path;
      if (from == into) continue;
      if (from != null) outOf.add(from);
      if (into == null) continue;
      enters = true;
      nested =
          nested ||
          mounts.any((mount) => mount.path == path || holds(path, mount.path));
    }
    return (outOf: outOf, into: enters ? into : null, nested: nested);
  }

  /// Brings what is shared as [space] back into the library: its people lose
  /// it, and their copies stay theirs.
  Future<void> unshare(String space) async {
    final open = connection;
    if (open == null) throw const ServerFailure.offline('no connection');
    await open.unshare(space);
    await use((client) => client.deleteSpace(space));
  }

  @override
  void dispose() {
    unawaited(_hearing.cancel());
    unawaited(_live.close());
    super.dispose();
  }
}
