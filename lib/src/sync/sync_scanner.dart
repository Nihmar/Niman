import 'dart:io';

import 'package:crypto/crypto.dart' show sha1;
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/sync/reconcile.dart';
import 'package:niman/src/sync/server/server_dav.dart';
import 'package:niman/src/sync/server/server_url.dart';
import 'package:niman/src/sync/sync_folder_listing.dart';
import 'package:niman/src/sync/sync_folder_memory.dart';
import 'package:niman/src/sync/sync_scanner_blocking.dart';
import 'package:niman/src/sync/sync_sides.dart';
import 'package:niman/src/sync/sync_step_pool.dart';
import 'package:niman/src/sync/sync_store.dart';
import 'package:niman/src/sync/sync_walk.dart';
import 'package:niman/src/sync/transfers/sync_transfers.dart';
import 'package:niman/src/sync/webdav/webdav_client.dart';
import 'package:niman/src/sync/webdav/webdav_failure.dart';
import 'package:niman/src/sync/webdav/webdav_multistatus.dart';
import 'package:niman/src/sync/webdav/webdav_probe.dart';
import 'package:path/path.dart' as p;

/// The rows both sides last agreed on, by library-relative path.
typedef SyncRows = Map<String, SyncItem>;

/// What a scan found: files on both sides, the remote folders known to
/// exist, and the agreed rows in scope.
typedef SyncScan = ({
  Map<String, LocalFileState> local,
  Map<String, WebDavResource> remote,
  Set<String> folders,
  SyncRows rows,
});

/// Looks at both sides before a run plans: what the server can do, the
/// files on either side — the whole trees, or only a quick sync's queued
/// paths — and the hashes a plan asks for.
final class SyncScanner {
  /// A scanner for the library at [root]; [now] is the device clock the
  /// capabilities are dated with.
  new({
    required this.root,
    required this.store,
    DateTime Function()? now,
    this.transferConcurrency = kSyncTransferConcurrency,
  }) : _now = now ?? DateTime.now;

  /// Absolute path of the library root.
  final String root;

  /// The sync state, where probed capabilities are kept.
  final SyncStore store;

  /// How many folders are listed, or remote files downloaded to be hashed, at
  /// once.
  final int transferConcurrency;

  final DateTime Function() _now;

  static const _log = AppLogger(name: 'sync');

  // --- capabilities ---------------------------------------------------

  /// What the server at [destination] can do: as stored, or probed again
  /// through [client] when never probed or stale.
  Future<WebDavCapabilities> capabilities(
    WebDavClient client,
    SyncDestination destination,
  ) async {
    // The adapter in front of a sync server is this app's own: a probe would
    // only leave its traces in the library's history.
    if (isServerUrl(destination.url)) return serverCapabilities(_now());
    final stored = WebDavCapabilities.decode(destination.capabilities);
    if (stored != null && !stored.isStale(_now())) {
      _log.debug('capabilities: stored, ${stored.describe()}');
      return stored;
    }
    _log.info(
      'capabilities: ${stored == null ? 'never probed' : 'stale'}, probing',
    );
    final probed = await probeWebDav(client, now: _now);
    await store.setCapabilities(root, probed);
    return probed;
  }

  // --- scanning -------------------------------------------------------

  /// Every syncable local file — or only those under the folder [under] —
  /// with size and mtime, listed off the UI isolate.
  Future<Map<String, LocalFileState>> scanLocal({String under = ''}) =>
      _scanLocal(root, under: under);

  static Future<Map<String, LocalFileState>> _scanLocal(
    String root, {
    String under = '',
  }) => runApart(() => scanLocalFiles(root, under: under));

  /// The sides of the queued [hints]' paths only: each path (and a move's
  /// source) is a file or a folder on either side; a folder brings every
  /// file under it, locally, remotely and in the rows. One `PROPFIND
  /// Depth: 0` per path, a few at a time, plus the walk of the folders among
  /// them.
  Future<SyncScan> scanQuick(WebDavClient client, List<SyncOp> hints) async {
    final scope = <String>{
      for (final hint in hints) ...[hint.path, ?hint.fromPath],
    }..removeWhere((path) => path.isEmpty || !_inSyncScope(path));
    final local = <String, LocalFileState>{};
    final remote = <String, WebDavResource>{};
    final rows = await store.itemsUnder(root, scope);
    final folders = <String>{''};
    final folderLike = <String>{''};
    for (final path in scope) {
      final under = '$path/';
      final localDir = await FileSystemEntity.isDirectory(p.join(root, path));
      if (localDir) {
        local.addAll(await scanLocal(under: path));
      } else {
        final state = await SyncSides.statIn(root, path);
        if (state != null && isSyncablePath(path)) local[path] = state;
      }
      if (localDir || rows.keys.any((key) => key.startsWith(under))) {
        folderLike.add(path);
      }
    }
    final items = <String, WebDavResource>{};
    await walkOverlapping(['', ...scope], (path) async {
      final item = await client.stat(
        path,
        collection: folderLike.contains(path),
      );
      if (item != null) items[path] = item;
      return const [];
    }, limit: transferConcurrency);
    // A missing destination must stop the run, not read as "every hinted
    // file is gone remotely".
    if (!(items['']?.isCollection ?? false)) {
      throw const WebDavNotFound('the destination folder is gone');
    }
    for (final path in scope) {
      final item = items[path];
      if (item == null) continue;
      _addFolderChain(folders, _parentOf(path));
      if (item.isCollection) {
        final walked = await scanRemote(client, from: path);
        remote.addAll(walked.files);
        folders.addAll(walked.folders);
      } else if (isSyncablePath(path)) {
        remote[path] = item;
      }
    }
    return (local: local, remote: remote, folders: folders, rows: rows);
  }

  /// Whether [path] can hold syncable files: a syncable file, or a folder
  /// the scans walk.
  static bool _inSyncScope(String path) =>
      isSyncablePath(path) || syncDescends(path);

  static String _parentOf(String path) {
    final slash = path.lastIndexOf('/');
    return slash < 0 ? '' : path.substring(0, slash);
  }

  static void _addFolderChain(Set<String> folders, String folder) {
    var current = folder;
    while (current.isNotEmpty && folders.add(current)) {
      current = _parentOf(current);
    }
  }

  /// The syncable remote files and the walked folders, from the folder
  /// [from] down (the whole destination by default), a few folders listed at
  /// a time.
  ///
  /// With a [memory] (a full run on a server whose collection ETags change
  /// with the subtree, #1492) a folder whose ETag is the one remembered is
  /// not listed: what was listed under it is taken from the memory, and so
  /// is what is under that. The folder [from] itself is always listed — it
  /// has no parent listing to give its ETag — and the memory keeps what the
  /// walk learned only when the walk reached its end.
  Future<({Map<String, WebDavResource> files, Set<String> folders})> scanRemote(
    WebDavClient client, {
    String from = '',
    SyncFolderMemory? memory,
  }) async {
    final files = <String, WebDavResource>{};
    final folders = <String>{from};
    // The stamp each queued folder's parent listing gave it.
    final stamps = <String, String>{};
    await memory?.load();

    // Takes the folder [path] and what is under it from the memory; false
    // when any of it is not there, and the folder is walked instead.
    Future<bool> reuse(String path) async {
      final taken = <String, FolderListing>{};
      final pending = [path];
      while (pending.isNotEmpty) {
        final next = pending.removeLast();
        final listing = await memory!.reuse(next);
        if (listing == null) return false;
        taken[next] = listing;
        pending.addAll(listing.folders);
      }
      for (final entry in taken.entries) {
        folders.add(entry.key);
        for (final file in entry.value.files) {
          files[file.path] = file;
        }
      }
      memory!.skipped += taken.length;
      return true;
    }

    await walkOverlapping([from], (folder) async {
      final walk = <String>[];
      final childFiles = <WebDavResource>[];
      final childFolders = <String>[];
      memory?.listed++;
      for (final item in await client.list(folder)) {
        if (item.isCollection) {
          if (!syncDescends(item.path)) continue;
          folders.add(item.path);
          childFolders.add(item.path);
          final stamp = memory?.stamp(item.etag);
          if (memory != null &&
              memory.unchanged(item.path, stamp) &&
              await reuse(item.path)) {
            continue;
          }
          if (stamp != null) stamps[item.path] = stamp;
          walk.add(item.path);
        } else if (isSyncablePath(item.path)) {
          files[item.path] = item;
          childFiles.add(item);
        }
      }
      final stamp = stamps[folder];
      if (memory != null && stamp != null) {
        memory.record(folder, stamp, FolderListing(childFiles, childFolders));
      }
      return walk;
    }, limit: transferConcurrency);
    // The library's own files live in a dot folder, and some servers — or
    // the proxy in front of them — leave dot entries out of a folder listing
    // while still serving them by path. The listing then says the file is not
    // there, the check before the upload finds it, and the upload is skipped
    // as "changed during the sync" on every run. So a walk from the root that
    // did not see their folder asks for them by name: one `Depth: 0` request
    // each, and only when the listing hid them. What the listing showed is
    // settled before the first is asked for: a file found by name makes its
    // folder known, which says nothing of the others in it.
    if (from.isEmpty) {
      final hidden = [
        for (final path in libraryStateFiles)
          if (!files.containsKey(path) && !folders.contains(_parentOf(path)))
            path,
      ];
      for (final path in hidden) {
        final item = await client.stat(path);
        if (item == null || item.isCollection) continue;
        files[path] = item;
        _addFolderChain(folders, _parentOf(path));
      }
    }
    // The walk reached its end: what it learned is kept.
    await memory?.save(folders);
    return (files: files, folders: folders);
  }

  // --- hashing --------------------------------------------------------

  /// The paths [plan] takes for conflicts whose two sides are the same file,
  /// by the size and the SHA-1 the server lists: they need no download to
  /// find that out. A path with no SHA-1 is not among them.
  Future<Set<String>> sameByChecksum(SyncPlan plan, SyncScan scan) async {
    final listed = {
      for (final d in plan.decisions)
        if (d.kind == SyncActionKind.conflict &&
            scan.local[d.path]?.size == scan.remote[d.path]?.size)
          d.path: ?scan.remote[d.path]?.checksums['sha1'],
    };
    if (listed.isEmpty) return const {};
    final here = await SyncSides.hashLocalIn(root, [
      ...listed.keys,
    ], algorithm: sha1);
    final same = {
      for (final MapEntry(key: path, value: sum) in listed.entries)
        if (here[path] == sum) path,
    };
    _log.info(
      'hash: ${same.length} of ${listed.length} files on both sides are the '
      "same by the server's checksum",
    );
    return same;
  }

  /// Hashes the local and remote paths [plan] is waiting for into
  /// [localSha] and [remoteSha]; a remote file gone since the listing
  /// stays unhashed.
  Future<void> hash(
    SyncTransfers transfers,
    SyncPlan plan,
    Map<String, String> localSha,
    Map<String, String> remoteSha,
  ) async {
    final clock = Stopwatch()..start();
    final localPaths = [
      for (final d in plan.decisions)
        if (d.kind == SyncActionKind.hashLocal) d.path,
    ];
    if (localPaths.isNotEmpty) {
      localSha.addAll(await SyncSides.hashLocalIn(root, localPaths));
    }
    final remotePaths = [
      for (final d in plan.decisions)
        if (d.kind == SyncActionKind.hashRemote) d.path,
    ];
    // Downloaded a few at a time: each is a round trip and a body, and the
    // files are independent. A failure other than a vanished file ends the
    // phase and cancels the others (#1107).
    final pool = SyncStepPool<String>(
      concurrency: transferConcurrency,
      isParallel: (_) => true,
      keyOf: (path) => path,
      onFatal: (_) => transfers.cancel(),
    );
    await pool.run(remotePaths, (path) async {
      try {
        remoteSha[path] = await transfers.hashRemote(path);
      } on WebDavNotFound {
        // Gone since the listing: it stays unhashed and fails as a path,
        // not as a missing destination.
        _log.info('hash: remote $path vanished since the listing');
      }
    });
    _log.info(
      'hash: ${localPaths.length} local, ${remotePaths.length} remote '
      '(${clock.elapsedMilliseconds} ms)',
    );
  }
}
