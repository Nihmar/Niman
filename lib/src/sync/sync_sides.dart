import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/sync/reconcile.dart';
import 'package:niman/src/sync/sync_conflict.dart';
import 'package:niman/src/sync/sync_run_context.dart';
import 'package:niman/src/sync/sync_step_failure.dart';
import 'package:niman/src/sync/sync_step_outcome.dart';
import 'package:niman/src/sync/sync_store.dart';
import 'package:niman/src/sync/transfers/direct_write.dart';
import 'package:niman/src/sync/transfers/sync_transfers.dart';
import 'package:niman/src/sync/webdav/webdav_client.dart';
import 'package:niman/src/sync/webdav/webdav_multistatus.dart';
import 'package:path/path.dart' as p;

/// Reads, checks and records the two sides of one path, for the steps of
/// a sync run, its conflict merges and the conflict resolutions: the
/// local file's state and hash, the guards that a side is still what the
/// plan saw, the transfers, and the row both sides agree on afterwards.
final class SyncSides {
  /// The sides of the library at [root]; [_now] is the device clock the
  /// rows are stamped with.
  new({
    required this.root,
    required this.ops,
    required this.store,
    required this._now,
    this.directWriteLimit = kSyncDirectWriteMaxBytes,
  });

  /// Absolute path of the library root.
  final String root;

  /// The library's operations: history pins go through them.
  final NoteOps ops;

  /// The sync state, where the agreed rows go.
  final SyncStore store;

  final DateTime Function() _now;

  /// The largest new file a download holds in memory before writing it.
  final int directWriteLimit;

  static const _log = AppLogger(name: 'sync');

  /// The local file at [path], or null when there is no file there.
  Future<LocalFileState?> stat(String path) => statIn(root, path);

  /// The file at [path] of the library at [root], or null when there is no
  /// file there.
  static Future<LocalFileState?> statIn(String root, String path) async {
    final stat = await FileStat.stat(p.join(root, path));
    if (stat.type != FileSystemEntityType.file) return null;
    return LocalFileState(
      size: stat.size,
      mtimeMs: stat.modified.millisecondsSinceEpoch,
    );
  }

  /// The sha256 of each of the local [paths], off the UI isolate; a file
  /// that vanished is left out.
  Future<Map<String, String>> hashLocal(List<String> paths) =>
      hashLocalIn(root, paths);

  /// [hashLocal] for the library at [root].
  static Future<Map<String, String>> hashLocalIn(
    String root,
    List<String> paths, {
    Hash algorithm = sha256,
  }) => runApart(() => hashLocalFiles(root, paths, algorithm: algorithm));

  /// The sha256 of the server's copy of [path], downloaded and dropped.
  Future<String> remoteSha(SyncTransfers transfers, String path) =>
      transfers.hashRemote(path);

  /// The file at [path] still is what the scan saw (both absent counts).
  Future<LocalFileState?> localStillAsPlanned(
    SyncRunContext c,
    String path,
  ) async {
    final now = await stat(path);
    final planned = c.local[path];
    final same = now == null
        ? planned == null
        : planned != null &&
              planned.size == now.size &&
              planned.mtimeMs == now.mtimeMs;
    if (!same) throw const _ChangedDuringSync();
    return now;
  }

  /// The remote at [path] still holds what the plan saw it hold.
  ///
  /// A listing is only as good as its evidence: without file ETags a
  /// same-second rewrite of the same size leaves ETag (null), size and the
  /// one-second mtime all equal, so the listing alone reads as unchanged
  /// and the write would destroy the rewrite. When the listing cannot rule
  /// that out — the test [SyncItem.remoteUnverified] records, applied to
  /// the mtime the server shows now — the content decides: the remote is
  /// hashed and compared with [expectedSha] — the content the write is
  /// based on, the agreed one for an upload or a delete, the fetched copy
  /// for a merge — and a mismatch skips the path (#350).
  ///
  /// Not the row's own flag: the row describes the remote as last agreed,
  /// which for a merge is the version being replaced, not the one the
  /// merge was built from — a row recorded minutes ago reads as verified
  /// while the listing is in the server's current second.
  Future<void> remoteUnchangedSince(
    SyncRunContext c,
    String path, {
    String? expectedSha,
  }) async {
    final now = await c.client.stat(path);
    final planned = c.remote[path];
    final same = now == null
        ? planned == null
        : planned != null &&
              now.etag == planned.etag &&
              now.size == planned.size &&
              now.modified == planned.modified;
    if (!same) throw const _ChangedDuringSync();
    if (now == null) return;
    if (!unverified(c, now.modified)) return;
    final expected = expectedSha ?? c.rows[path]?.localSha256;
    if (expected == null) return;
    if (await remoteSha(c.transfers, path) != expected) {
      throw const _ChangedDuringSync();
    }
  }

  /// Guards a merge upload that carries no If-Match (#350): the merge was
  /// built from the remote [expectedSha] holds, and the remote must still
  /// hold it when the merged text is written over it. On a server that
  /// honors ETags the upload carries If-Match instead, and this does
  /// nothing — unless the ETag is weak, which the upload cannot carry.
  Future<void> guardMergeUpload(
    SyncRunContext c,
    SyncDecision d,
    WebDavResource remote, {
    required String expectedSha,
  }) async {
    if (c.capabilities.ifMatch && remote.guardEtag != null) return;
    await remoteUnchangedSince(c, d.path, expectedSha: expectedSha);
  }

  /// The local content hash of [path] the run knows: the scan's, the
  /// run's, or the agreed one; a [SyncStepFailure] when none.
  String localShaOf(SyncRunContext c, String path) {
    final sha =
        c.local[path]?.sha256 ?? c.localSha[path] ?? c.rows[path]?.localSha256;
    if (sha == null) throw SyncStepFailure('no hash for $path');
    return sha;
  }

  /// Records [d]'s path as a conflict and touches neither side: the merge
  /// screen is where it is resolved.
  SyncStepOutcome reportConflict(
    SyncRunContext c,
    SyncDecision d, {
    required String localSha,
    required String remoteSha,
    required String why,
  }) {
    c.report.conflicts.add(
      SyncConflict(
        path: d.path,
        localSha256: localSha,
        remoteSha256: remoteSha,
        baseVersion: d.baseVersion,
      ),
    );
    _log.warning('conflict ${d.path}: $why; left for the merge');
    return SyncStepOutcome.conflict;
  }

  /// Whether a listing of [modified] cannot rule out a second write within
  /// the same second: no file ETags, and the mtime is the server's current
  /// second (or the server sends no clock at all).
  bool unverified(SyncRunContext c, DateTime? modified) {
    if (c.capabilities.fileEtags) return false;
    final serverNow = c.client.serverDate;
    if (modified == null || serverNow == null) return true;
    return serverNow.difference(modified).inMilliseconds < 2000;
  }

  /// The row both sides agree on for [path] — content [sha], the local
  /// state [local] and the listing [remote] — pinning [sha] as the merge
  /// base unless [pinBase] is false, which keeps [baseVersion].
  Future<SyncItem> row(
    SyncRunContext c,
    String path, {
    required String sha,
    required LocalFileState local,
    required WebDavResource remote,
    int? baseVersion,
    bool pinBase = true,
  }) async {
    var base = baseVersion;
    if (pinBase) {
      try {
        base = await ops.pinSyncBase(path, sha);
      } on Object catch (e) {
        _log.warning('sync base "$path" not pinned: $e');
      }
    }
    return SyncItem(
      baseText: await _agreedStateText(path, sha),
      libraryPath: root,
      path: path,
      localSha256: sha,
      localSize: local.size,
      localMtimeMs: local.mtimeMs,
      remoteEtag: remote.etag,
      remoteSize: remote.size ?? local.size,
      remoteMtimeMs: remote.modified?.millisecondsSinceEpoch ?? 0,
      remoteUnverified: unverified(c, remote.modified),
      remoteFileId: remote.fileId,
      baseVersion: base,
      syncedAtMs: _now().millisecondsSinceEpoch,
    );
  }

  /// For a library state file, its text on disk when it still is the
  /// agreed content [sha] — the base of the next key-by-key merge; null
  /// for every other file, or when the file moved on already.
  Future<String?> _agreedStateText(String path, String sha) async {
    if (!libraryStateFiles.contains(path)) return null;
    final file = p.join(root, path);
    return await runApart(() {
      try {
        final bytes = File(file).readAsBytesSync();
        if (sha256.convert(bytes).toString() != sha) return null;
        return utf8.decode(bytes, allowMalformed: true);
      } on FileSystemException {
        return null;
      }
    });
  }

  /// Runs [action], a skipped outcome when a side turned out to have
  /// changed since the plan.
  Future<SyncStepOutcome> guarded(
    Future<SyncStepOutcome> Function() action,
  ) async {
    try {
      return await action();
    } on _ChangedDuringSync {
      return SyncStepOutcome.skipped;
    }
  }

  /// Uploads the local file at [path] — content [sha], state [local] —
  /// and records the row both sides now agree on, from the listing the
  /// server gives after the upload; throws [notListed] when the file is
  /// not listed then. A server whose `PUT` answers the ETag it lists is not
  /// asked again. [ifMatch], [ifNoneMatch] and [modified] go with the
  /// upload as they are.
  ///
  /// Bytes sent that are not [sha] — the file saved again since it was
  /// hashed — record nothing and throw [changed]; without one, the signal
  /// [guarded] turns into a skipped step. A caller outside [guarded] — a
  /// conflict resolution — passes its own (#763).
  Future<void> uploadAndRecord(
    SyncRunContext c,
    String path, {
    required String sha,
    required LocalFileState local,
    required Exception notListed,
    Exception? changed,
    String? ifMatch,
    bool ifNoneMatch = false,
    DateTime? modified,
  }) async {
    await ensureRemoteParent(c, path);
    final uploaded = await c.transfers.upload(
      path,
      p.join(root, path),
      ifMatch: ifMatch,
      ifNoneMatch: ifNoneMatch,
      modified: modified,
      checksum: c.capabilities.checksums,
    );
    // What was sent, against what the plan hashed: a note rewritten while
    // the sync read it — a save landing between the scan and here, or
    // inside this upload — put bytes on the server that this row would not
    // describe. The path is left for the next run to decide (#723).
    final sent = uploaded.sha256;
    if (sent != null && sent != sha) {
      throw changed ?? const _ChangedDuringSync();
    }
    final listed =
        _answered(c, path, uploaded, local, modified) ??
        await c.client.stat(path);
    if (listed == null) throw notListed;
    // The listing comes after the PUT: another device's write landing in
    // between would be recorded as agreed, and the next edit here would go
    // over it unasked. A PUT that named its ETag says which version is this
    // device's; a listing of another one is left for the next run, which
    // sees both sides changed (#1162).
    final put = uploaded.etag;
    final now = listed.etag;
    if (put != null && now != null && !sameEtag(put, now)) {
      throw changed ?? const _ChangedDuringSync();
    }
    await store.putItems([
      await row(c, path, sha: sent ?? sha, local: local, remote: listed),
    ]);
  }

  /// The remote copy of [path] as the answer to its upload tells it, or null
  /// when only a listing can: the server gives no ETag the listing would, or
  /// gives file ids and this file's is not known yet.
  WebDavResource? _answered(
    SyncRunContext c,
    String path,
    WebDavUpload uploaded,
    LocalFileState local,
    DateTime? modified,
  ) {
    final etag = ifMatchGuard(uploaded.etag);
    final fileId = c.remote[path]?.fileId;
    if (!c.capabilities.putEtags || etag == null) return null;
    if (c.capabilities.fileIds && fileId == null) return null;
    return WebDavResource(
      path: path,
      isCollection: false,
      etag: etag,
      size: local.size,
      // In whole seconds, as the server lists it.
      modified: uploaded.mtimeAccepted && modified != null
          ? DateTime.fromMillisecondsSinceEpoch(
              modified.millisecondsSinceEpoch ~/ 1000 * 1000,
              isUtc: true,
            )
          : null,
      fileId: fileId,
    );
  }

  /// Creates the remote folder [path] goes in, unless the run knows it
  /// exists.
  ///
  /// Uploads overlap (#1107), and the folder is only known to exist once the
  /// `MKCOL` has answered: a second upload into the same new folder waits for
  /// the creation under way rather than sending a `MKCOL` of its own.
  Future<void> ensureRemoteParent(SyncRunContext c, String path) {
    final slash = path.lastIndexOf('/');
    if (slash < 0) return Future<void>.value();
    final parent = path.substring(0, slash);
    if (c.folders.contains(parent)) return Future<void>.value();
    final creating = c.folderCreations[parent];
    if (creating != null) return creating;
    final creation = _createRemoteFolders(c, parent);
    c.folderCreations[parent] = creation;
    return creation.whenComplete(() => c.folderCreations.remove(parent));
  }

  Future<void> _createRemoteFolders(SyncRunContext c, String parent) async {
    await c.client.createFolders(parent);
    var folder = parent;
    while (folder.isNotEmpty) {
      c.folders.add(folder);
      final up = folder.lastIndexOf('/');
      folder = up < 0 ? '' : folder.substring(0, up);
    }
  }

  /// GETs [path] into a temp file next to its target; returns it with the
  /// response's metadata. The temp file is removed on failure.
  Future<({File temp, WebDavDownload download})> fetch(
    SyncRunContext c,
    String path,
  ) async {
    final target = p.join(root, path);
    await Directory(p.dirname(target)).create(recursive: true);
    final temp = File(
      p.join(
        p.dirname(target),
        '.${p.basename(target)}.niman-tmp-sync-'
        '${DateTime.now().microsecondsSinceEpoch}',
      ),
    );
    try {
      // The transfer writes the temp and closes it before it answers: a
      // file with a handle still on it cannot be renamed on Windows
      // (#103, #495; `downloadToFile`).
      final download = await c.transfers.download(path, temp.path);
      // The client already checked Content-Length. A chunked answer has none,
      // so compare with the listing too.
      final listed = c.remote[path];
      checkAgainstListing(
        path,
        download,
        listedSize: listed?.size,
        listedEtag: listed?.etag,
      );
      return (temp: temp, download: download);
    } on Object {
      if (await temp.exists()) await temp.delete();
      rethrow;
    }
  }

  /// GETs [path], which has no local file, straight to its final name: no
  /// temp, no rename (`SyncTransfers.downloadNew`). Missing folders are
  /// created. The file is complete and closed when this answers; when it
  /// fails, nothing is left at the path.
  Future<NewFileDownload> fetchNew(SyncRunContext c, String path) async {
    final target = p.join(root, path);
    await Directory(p.dirname(target)).create(recursive: true);
    final listed = c.remote[path];
    return await c.transfers.downloadNew(
      path,
      target,
      listedSize: listed?.size,
      listedEtag: listed?.etag,
      memoryLimit: directWriteLimit,
    );
  }

  /// The server's copy of [path] as a [download] of it describes it,
  /// with what the listing knew where the response says nothing.
  WebDavResource remoteFrom(
    SyncRunContext c,
    String path,
    WebDavDownload download,
  ) {
    final listed = c.remote[path];
    return WebDavResource(
      path: path,
      isCollection: false,
      etag: download.etag ?? listed?.etag,
      size: download.bytes,
      modified: download.modified ?? listed?.modified,
      fileId: listed?.fileId,
    );
  }
}

/// Thrown inside an action when a side no longer looks like the plan: the
/// path is skipped and the next run decides again.
final class _ChangedDuringSync implements Exception {
  const new();
}

/// The [algorithm] hash of each of [paths] under [root], streamed; a file
/// that vanished is left out.
///
/// Top-level so `Isolate.run` can take it.
Future<Map<String, String>> hashLocalFiles(
  String root,
  List<String> paths, {
  Hash algorithm = sha256,
}) async {
  final hashes = <String, String>{};
  for (final path in paths) {
    final file = File(p.join(root, path));
    if (!file.existsSync()) continue;
    hashes[path] = (await algorithm.bind(file.openRead()).first).toString();
  }
  return hashes;
}
