import 'package:niman/src/core/logging.dart';
import 'package:niman/src/sync/moved_folder.dart';
import 'package:niman/src/sync/reconcile.dart';
import 'package:niman/src/sync/remote_folder_moves.dart';
import 'package:niman/src/sync/survey/sync_survey.dart';
import 'package:niman/src/sync/sync_folder_memory.dart';
import 'package:niman/src/sync/sync_scanner.dart';
import 'package:niman/src/sync/sync_store.dart';
import 'package:niman/src/sync/transfers/sync_transfers.dart';
import 'package:niman/src/sync/webdav/webdav_client.dart';

/// Looks at both sides of a library and decides what a run does: the agreed
/// rows, the local tree, the server's listings, the plan and the hashes it
/// waits for.
///
/// All of it costs time with the size of the library, not with what changed,
/// so a run does it on a worker isolate (`surveyOnWorker`). It uses nothing
/// but the store and the connection it is given, wherever it runs.
final class SyncSurveyor {
  /// A surveyor for [request] over [store] and [client]; [transfers] hash
  /// the remote files whose listing cannot say whether they changed.
  new({
    required this.request,
    required this.store,
    required this.client,
    required this.transfers,
  });

  /// What to look at.
  final SyncSurveyRequest request;

  /// The sync state: the agreed rows and the remembered folders.
  final SyncStore store;

  /// The client the listings are asked through.
  final WebDavClient client;

  /// Hashes remote files.
  final SyncTransfers transfers;

  static const _log = AppLogger(name: 'sync');

  final Stopwatch _scanning = Stopwatch();
  final Stopwatch _hashing = Stopwatch();

  /// What the survey spent so far.
  SyncSurveyCost get cost => (
    scanMs: _scanning.elapsedMilliseconds,
    hashMs: _hashing.elapsedMilliseconds,
    bytesHashed: client.bytesHashed,
  );

  /// Runs the survey; [onComparing] is called when both sides are listed.
  Future<SyncSurvey> run({void Function()? onComparing}) async {
    final root = request.root;
    final scanner = SyncScanner(
      root: root,
      store: store,
      transferConcurrency: request.concurrency,
    );
    _scanning.start();
    final SyncScan scan;
    // A phase left by an exception still took its time (#1107).
    try {
      scan = request.quick
          ? await scanner.scanQuick(client, request.hints)
          : await _scanFull(scanner, await store.items(root));
    } finally {
      _scanning.stop();
    }
    // A quick run read the rows it looks at; the guard against a mass deletion
    // measures against all there are.
    final rowCount = request.quick
        ? await store.countItems(root)
        : scan.rows.keys.where(isSyncablePath).length;
    _log.info(
      'scan: ${request.quick ? 'quick, ' : ''}${scan.local.length} local '
      'files, ${scan.remote.length} remote files, ${scan.folders.length} '
      'remote folders known, ${scan.rows.length} of $rowCount agreed '
      'rows (${_scanning.elapsedMilliseconds} ms)',
    );
    onComparing?.call();

    final localSha = <String, String>{};
    final remoteSha = <String, String>{};
    var same = const <String>{};
    SyncPlan decide() => planSync(
      local: scan.local,
      remote: scan.remote,
      rows: scan.rows,
      capabilities: request.capabilities,
      localSha256: localSha,
      remoteSha256: remoteSha,
      sameContent: same,
      rowCount: rowCount,
    );
    var plan = decide();
    _hashing.start();
    try {
      for (
        var pass = 1;
        plan.needsHashes && pass <= request.hashPasses;
        pass++
      ) {
        await scanner.hash(transfers, plan, localSha, remoteSha);
        plan = decide();
      }
      if (request.capabilities.checksums) {
        same = await scanner.sameByChecksum(plan, scan);
        if (same.isNotEmpty) plan = decide();
      }
    } finally {
      _hashing.stop();
    }
    return _outcome(plan, scan, localSha, remoteSha);
  }

  Future<SyncScan> _scanFull(SyncScanner scanner, SyncRows rows) async {
    final local = await scanner.scanLocal();
    // A server whose collection ETags change with the subtree lets the walk
    // skip the folders that have not changed (#1492).
    final memory = request.capabilities.collectionEtags
        ? SyncFolderMemory(
            store: store.folders,
            root: request.root,
            url: request.destinationUrl,
          )
        : null;
    final remote = await scanner.scanRemote(client, memory: memory);
    if (memory != null) {
      _log.info(
        'scan: ${memory.listed} remote folders listed, '
        '${memory.skipped} skipped (collection ETag unchanged)',
      );
    }
    return (
      local: local,
      remote: remote.files,
      folders: remote.folders,
      rows: rows,
    );
  }

  /// Whether the scan looked at the whole of [folder]: a quick one did for its
  /// queued paths and what is under them.
  bool _wasListed(String folder) =>
      !request.quick ||
      request.hints.any(
        (hint) => [
          hint.path,
          ?hint.fromPath,
        ].any((path) => folder == path || folder.startsWith('$path/')),
      );

  /// [plan] with what its steps read of the [scan], and nothing else of it.
  SyncSurvey _outcome(
    SyncPlan plan,
    SyncScan scan,
    Map<String, String> localSha,
    Map<String, String> remoteSha,
  ) {
    final paths = {
      for (final decision in plan.decisions) ...[
        decision.path,
        ?decision.fromPath,
      ],
    };
    return SyncSurvey(
      plan: plan,
      local: {for (final path in paths) path: ?scan.local[path]},
      remote: {for (final path in paths) path: ?scan.remote[path]},
      rows: {for (final path in paths) path: ?scan.rows[path]},
      localSha: localSha,
      remoteSha: remoteSha,
      folders: scan.folders,
      movedFolders: {
        for (final decision in plan.decisions)
          if (decision.kind == SyncActionKind.moveLocal)
            decision.path: ?movedFolder(
              scan,
              decision.fromPath!,
              decision.path,
              localSha: localSha,
            ),
      },
      remoteFolderMoves: request.capabilities.folderMove
          ? remoteFolderMoves(
              plan,
              remote: scan.remote.keys,
              folders: scan.folders,
              listed: _wasListed,
            )
          : const [],
      serverDate: client.serverDate,
    );
  }
}
