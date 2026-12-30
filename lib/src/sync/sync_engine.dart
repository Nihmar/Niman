import 'dart:async';
import 'dart:io';

import 'package:meta/meta.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/sync/conflict_texts.dart';
import 'package:niman/src/sync/local/local_destination.dart';
import 'package:niman/src/sync/local/local_folder_host.dart';
import 'package:niman/src/sync/local/local_folder_server.dart';
import 'package:niman/src/sync/reconcile.dart';
import 'package:niman/src/sync/server/server_connection.dart';
import 'package:niman/src/sync/server/server_dav.dart';
import 'package:niman/src/sync/server/server_failure.dart';
import 'package:niman/src/sync/server/server_host.dart';
import 'package:niman/src/sync/server/server_url.dart';
import 'package:niman/src/sync/survey/survey_worker.dart';
import 'package:niman/src/sync/survey/sync_survey.dart';
import 'package:niman/src/sync/survey/sync_surveyor.dart';
import 'package:niman/src/sync/sync_applier.dart';
import 'package:niman/src/sync/sync_conflict_merge.dart';
import 'package:niman/src/sync/sync_download_recovery.dart';
import 'package:niman/src/sync/sync_failure.dart';
import 'package:niman/src/sync/sync_report.dart';
import 'package:niman/src/sync/sync_resolver.dart';
import 'package:niman/src/sync/sync_run_context.dart';
import 'package:niman/src/sync/sync_scanner.dart';
import 'package:niman/src/sync/sync_secrets.dart';
import 'package:niman/src/sync/sync_sides.dart';
import 'package:niman/src/sync/sync_step_pool.dart';
import 'package:niman/src/sync/sync_steps.dart';
import 'package:niman/src/sync/sync_store.dart';
import 'package:niman/src/sync/sync_transfer_line.dart';
import 'package:niman/src/sync/transfers/direct_write.dart';
import 'package:niman/src/sync/transfers/inline_sync_transfers.dart';
import 'package:niman/src/sync/transfers/isolate_sync_transfers.dart';
import 'package:niman/src/sync/transfers/sync_transfers.dart';
import 'package:niman/src/sync/webdav/webdav_client.dart';
import 'package:niman/src/sync/webdav/webdav_failure.dart';

/// Asked before a plan runs when it is a first sync or looks like a mass
/// deletion; true carries it out.
typedef SyncConfirm = Future<bool> Function(
  SyncPlan plan, {
  required bool firstSync,
});

/// Where a run is, for a progress indicator.
enum SyncStage {
  /// Reading the destination, probing the server when needed.
  connecting,

  /// Listing both sides.
  scanning,

  /// Hashing and planning.
  comparing,

  /// Carrying out the plan; comes with done / total.
  applying,
}

/// Reports a run's [stage] and, while applying, [done] of [total].
typedef SyncProgress = void Function(SyncStage stage, int done, int total);

/// What a call to `SyncEngine.run` got: the run's `report`, and `joined` —
/// true when the call joined a run that was already going, which is settled
/// by the caller that started it (#391).
typedef SyncRun = ({SyncReport report, bool joined});

/// Carries out sync runs for one library (docs/records/sync.md): scans both
/// sides, plans with `reconcile.dart`, and applies the plan through
/// [NoteOps] locally and a [WebDavClient] remotely, recording what both
/// sides agreed on in [SyncStore].
///
/// One run at a time per engine; a second call while one is going gets
/// the same run. Every step is logged under `sync`.
final class SyncEngine {
  /// An engine for the library at [root].
  ///
  /// [clientFactory] builds the client for the destination (tests point it
  /// at a fake server or shorten timeouts); [now] is the device clock for
  /// history snapshots and rows. [transfersFactory] builds the run's bulk
  /// transfers over the run's client, and [transferConcurrency] is how many
  /// of them go on at once: a test's switches between the ways to move a
  /// file's bytes (one at a time, over the client, is how a run went before
  /// #1107).
  new({
    required this.root,
    required this.ops,
    required this.store,
    required this.secrets,
    WebDavClient Function(SyncDestination destination, String password)?
    clientFactory,
    @visibleForTesting
    SyncTransfers Function(WebDavClient client)? transfersFactory,
    @visibleForTesting this.transferConcurrency = kSyncTransferConcurrency,
    @visibleForTesting this.directWriteLimit = kSyncDirectWriteMaxBytes,
    DateTime Function()? now,
  }) : _clientFactory = clientFactory ?? _defaultClient,
       _transfersFactory = transfersFactory ?? _defaultTransfers,
       _now = now ?? DateTime.now;

  /// Absolute path of the library root (as stored: normalized).
  final String root;

  /// The library's operations: downloads, trash and moves go through them.
  final NoteOps ops;

  /// The sync state.
  final SyncStore store;

  /// Where the password is.
  final SyncSecretStore secrets;

  /// How many transfers go on at once.
  final int transferConcurrency;

  /// The largest new file a download holds in memory before writing it.
  final int directWriteLimit;

  final WebDavClient Function(SyncDestination, String) _clientFactory;
  final SyncTransfers Function(WebDavClient) _transfersFactory;
  final DateTime Function() _now;

  /// Reads, checks and records both sides of a path.
  late final _sides = SyncSides(
    root: root,
    ops: ops,
    store: store,
    now: _now,
    directWriteLimit: directWriteLimit,
  );

  /// Settles the downloads an earlier run left half written.
  late final _recovery = SyncDownloadRecovery(
    root: root,
    ops: ops,
    store: store,
    sides: _sides,
  );

  /// Settles the paths both sides changed.
  late final _merger = SyncConflictMerger(
    root: root,
    ops: ops,
    store: store,
    sides: _sides,
  );

  /// Carries out the plan's decisions.
  late final _steps = SyncStepRunner(
    root: root,
    ops: ops,
    store: store,
    sides: _sides,
    merger: _merger,
    hashPasses: _hashPasses,
  );

  /// Carries out the plan, its transfers a few at a time.
  late final _applier = SyncApplier(
    steps: _steps,
    concurrency: transferConcurrency,
  );

  /// Looks at both sides before a run plans.
  late final _scanner = SyncScanner(root: root, store: store, now: _now);

  /// Resolves conflicts one file at a time, in the run's turn.
  late final _resolver = SyncResolver(
    root: root,
    ops: ops,
    store: store,
    sides: _sides,
    exclusively: _exclusively,
    connect: _connect,
    capabilities: _scanner.capabilities,
  );

  static const _log = AppLogger(name: 'sync');

  /// How many hashing passes a run makes before giving up on the paths
  /// still waiting for one.
  static const _hashPasses = 3;

  Future<SyncRun>? _running;
  bool _runningQuick = false;

  /// Runs and conflict resolutions go one at a time.
  Future<void> _lock = Future<void>.value();

  /// Completes when the run or resolution going now (if any) and those
  /// already waiting have finished.
  Future<void> get idle => _lock;

  Future<T> _exclusively<T>(Future<T> Function() body) {
    final next = _lock.then((_) => body());
    _lock = next.then<void>((_) {}, onError: (Object _) {});
    return next;
  }

  /// The destination and a client for it; throws [SyncFailure] when the
  /// library has none or its password is missing.
  Future<SyncConnection> _connect() async {
    final destination = await store.destination(root);
    if (destination == null) {
      throw const SyncFailure(SyncAbort.notConfigured, 'no destination');
    }
    final password = await secrets.read(root) ?? '';
    if (destination.username.isNotEmpty &&
        password.isEmpty &&
        !isServerUrl(destination.url)) {
      throw const SyncFailure(SyncAbort.missingPassword, 'no password stored');
    }
    // A destination that is a folder on this device (#1493) is served to the
    // engine as the WebDAV server it already speaks to.
    final folder = localFolderPath(destination.url);
    if (folder != null) {
      final LocalFolderServer server;
      try {
        server = await _localFolders.serve(folder);
      } on LocalFolderMissing catch (e) {
        // Like a server that cannot be reached: a drive that is not
        // connected comes back, and the run is retried.
        throw SyncFailure(SyncAbort.offline, '$e');
      }
      return (
        destination: destination,
        client: _clientFactory(
          destination.copyWith(
            url: server.url.toString(),
            username: localFolderUser,
          ),
          server.password,
        ),
      );
    }
    // So is a library on a sync server (docs/records/shared-sync-server.md).
    if (isServerUrl(destination.url)) {
      final ServerConnection server;
      try {
        server = await servers.serve(destination);
      } on ServerFailure catch (e) {
        throw SyncFailure(
          e.offline ? SyncAbort.offline : SyncAbort.missingPassword,
          '$e',
        );
      }
      return (
        destination: destination,
        client: _clientFactory(
          destination.copyWith(
            url: server.url.toString(),
            username: serverDavUser,
          ),
          server.password,
        ),
      );
    }
    return (
      destination: destination,
      client: _clientFactory(destination, password),
    );
  }

  final LocalFolderHost _localFolders = LocalFolderHost();

  /// The connection to the sync server the library is on, when it is on one.
  late final ServerHost servers = ServerHost(
    secrets,
    forget: () => store.forgetItems(root),
  );

  /// Ends what the engine keeps between runs: the server of a folder
  /// destination, the connection to a sync server.
  Future<void> close() async {
    await _localFolders.close();
    await servers.close();
  }

  /// The run's bulk transfers: on a worker isolate of their own, unless the
  /// client is over an injected transport, which cannot cross an isolate
  /// (#1107).
  static SyncTransfers _defaultTransfers(WebDavClient client) {
    final config = client.config;
    return config == null
        ? InlineSyncTransfers(client)
        : IsolateSyncTransfers(config);
  }

  static WebDavClient _defaultClient(
    SyncDestination destination,
    String password,
  ) => WebDavClient(
    url: Uri.parse(destination.url),
    username: destination.username,
    password: password,
    // The certificate the user confirmed for this destination, if any:
    // the device state that makes a self-signed server usable (#454).
    trustedCertificateFingerprint: destination.trustedCertFingerprint,
  );

  /// Runs a sync. [confirm] is asked before a first sync and before a plan
  /// that looks like a mass deletion; without it a first sync goes ahead
  /// (it never deletes) and a mass deletion is refused. [onProgress] hears
  /// the stages and, while applying, the count.
  ///
  /// A full sync walks both trees; a [quick] one reconciles only the
  /// paths of the queued hints that are due (docs/records/sync.md, "Queue and
  /// triggers"), refuses to be a first sync, and leaves local trashing
  /// and moves to the next full sync. Either settles the hints it read:
  /// done when their paths reconciled, backing off when not.
  ///
  /// A call while a full run goes joins it, as does a quick call while a
  /// quick run goes; a full call while a quick run goes waits for it and
  /// then runs. The result says whether this call joined a run already
  /// going: one run is settled once, by the caller that started it, and a
  /// joined call only reads the report.
  Future<SyncRun> run({
    SyncConfirm? confirm,
    SyncProgress? onProgress,
    bool quick = false,
  }) {
    final running = _running;
    if (running != null && (!_runningQuick || quick)) {
      _log.info(
        'run: a ${_runningQuick ? 'quick' : 'full'} run is going for $root, '
        'joining it',
      );
      return running.then((run) => (report: run.report, joined: true));
    }
    late final Future<SyncRun> next;
    next = _exclusively(() => _run(confirm, onProgress, quick: quick))
        .then((report) => (report: report, joined: false))
        .whenComplete(() {
          if (identical(_running, next)) _running = null;
        });
    _running = next;
    _runningQuick = quick;
    return next;
  }

  Future<SyncReport> _run(
    SyncConfirm? confirm,
    SyncProgress? onProgress, {
    required bool quick,
  }) async {
    final clock = Stopwatch()..start();
    final report = SyncReport()..quick = quick;
    final pending = quick
        ? await store.dueOps(root)
        : await store.pendingOps(root);
    // A full run settles only the hints that are due; the others keep
    // their backoff, and their paths wait with them (#163).
    final nowMs = _now().millisecondsSinceEpoch;
    final hints = [
      for (final hint in pending)
        if (hint.nextAttemptAtMs <= nowMs) hint,
    ];
    final held = [
      for (final hint in pending)
        if (hint.nextAttemptAtMs > nowMs) hint,
    ];
    if (held.isNotEmpty) {
      _log.info('run: ${held.length} queued hints still backing off');
    }
    final kind = quick ? 'quick' : 'full';
    _log.info('run: $kind start for $root (${hints.length} queued hints)');
    if (quick && hints.isEmpty) {
      _log.info('run: quick, nothing due in the queue');
      return report;
    }
    onProgress?.call(SyncStage.connecting, 0, 0);
    final SyncConnection connection;
    try {
      connection = await _connect();
    } on SyncFailure catch (e) {
      return await _finish(report, hints, e.reason, e.detail, clock);
    }
    final client = connection.client;
    final transfers = _transfersFactory(client);
    try {
      await _runWith(
        client,
        transfers,
        connection.destination,
        report,
        hints,
        confirm,
        onProgress,
        held: held,
      );
    } on WebDavAuthFailure catch (e) {
      _abort(report, SyncAbort.authentication, e.message);
    } on WebDavNotFound catch (e) {
      // A folder that went missing mid-run is a drive that is not there,
      // not a server that lost the folder: it comes back (#1493).
      _abort(
        report,
        isLocalFolderUrl(connection.destination.url)
            ? SyncAbort.offline
            : SyncAbort.remoteMissing,
        e.message,
      );
    } on WebDavUnsupported catch (e) {
      _abort(report, SyncAbort.unsupported, e.message);
    } on WebDavRetryable catch (e) {
      report.noteRetryAfter(e.retryAfter);
      _abort(report, SyncAbort.offline, e.message);
    } on WebDavFailure catch (e) {
      _abort(report, SyncAbort.failed, e.message);
    } on FileSystemException catch (e) {
      _abort(report, SyncAbort.failed, 'local: ${e.message} (${e.path})');
    } finally {
      // Where the bytes moved is the client, or the transfers' own
      // connections: whatever the run did with them, including what a failed
      // transfer sent or received before it broke. The transfers end first,
      // so their counts are final.
      await transfers.close();
      report
        ..bytesUp = client.bytesSent + transfers.bytesSent
        ..bytesDown = client.bytesReceived + transfers.bytesReceived
        // What the survey's worker hashed is in the report already.
        ..bytesHashed += client.bytesHashed + transfers.bytesHashed;
      client.close();
    }
    return await _finish(
      report,
      hints,
      report.aborted,
      report.abortDetail,
      clock,
    );
  }

  void _abort(SyncReport report, SyncAbort why, String detail) {
    report
      ..aborted = why
      ..abortDetail = detail;
  }

  /// Settles the [hints] a run read: none when the run did not get to
  /// look (no destination, no password, not confirmed); all backing off
  /// when it stopped; otherwise each done unless a path it covers failed
  /// or changed during the run. A conflict settles its hint: the report
  /// carries it, and the next full sync finds it again.
  Future<void> _settleHints(SyncReport report, List<SyncOp> hints) async {
    if (hints.isEmpty) return;
    final why = report.aborted;
    if (why == SyncAbort.notConfigured ||
        why == SyncAbort.missingPassword ||
        why == SyncAbort.notConfirmed) {
      _log.info('queue: ${hints.length} hints left as they are (${why!.name})');
      return;
    }
    if (why != null) {
      for (final hint in hints) {
        if (await store.failOp(hint, '${why.name}: ${report.abortDetail}') !=
            null) {
          report.hintsFailed++;
        }
      }
      return;
    }
    final troubles = <String, String>{
      for (final path in report.skipped) path: 'changed during the sync',
      for (final failure in report.failures) failure.path: failure.error,
    };
    final failed = {for (final failure in report.failures) failure.path};
    for (final hint in hints) {
      final error = _troubleFor(troubles, hint);
      if (error == null) {
        if (await store.completeOp(hint)) report.hintsDone++;
        continue;
      }
      final updated = await store.failOp(hint, error);
      if (updated == null) continue;
      report.hintsFailed++;
      // A path skipped run after run is not a passing hiccup: it is
      // failing, and the run says so instead of calling itself a success
      // (#163). A real failure is in the report already.
      if (updated.attempts >= stuckAfter && !failed.contains(hint.path)) {
        report.failures.add((
          path: hint.path,
          error: '$error (${updated.attempts} runs in a row)',
        ));
        _log.warning(
          'queue: ${hint.path} skipped ${updated.attempts} runs in a row, '
          'reported as failing',
        );
      }
    }
  }

  /// How many runs in a row a path may be skipped before the run reports
  /// it as failing (#163).
  static const int stuckAfter = 3;

  /// Whether [decision] touches a path one of the [held] hints covers:
  /// its path or its move source, the hint's own or anything under it.
  static bool _heldBy(List<SyncOp> held, SyncDecision decision) {
    final touched = [decision.path, ?decision.fromPath];
    for (final hint in held) {
      for (final covered in [hint.path, ?hint.fromPath]) {
        for (final path in touched) {
          if (path == covered || path.startsWith('$covered/')) return true;
        }
      }
    }
    return false;
  }

  /// The error of the first troubled path [hint] covers (its path, its
  /// move source, or anything under either), or null.
  static String? _troubleFor(Map<String, String> troubles, SyncOp hint) {
    final covered = [hint.path, ?hint.fromPath];
    for (final entry in troubles.entries) {
      for (final path in covered) {
        if (entry.key == path || entry.key.startsWith('$path/')) {
          return entry.value;
        }
      }
    }
    return null;
  }

  Future<SyncReport> _finish(
    SyncReport report,
    List<SyncOp> hints,
    SyncAbort? why,
    String? detail,
    Stopwatch clock,
  ) async {
    if (why != null) _abort(report, why, detail ?? why.name);
    await _settleHints(report, hints);
    final error = report.aborted != null
        ? '${report.aborted!.name}: ${report.abortDetail}'
        : report.failures.isNotEmpty
        ? '${report.failures.length} files failed, '
              'first: ${report.failures.first.path}: '
              '${report.failures.first.error}'
        : null;
    if (report.aborted != SyncAbort.notConfigured) {
      await store.recordSyncResult(root, error: error);
    }
    final line =
        'run: ${report.quick ? 'quick' : 'full'} done for $root in '
        '${clock.elapsedMilliseconds} ms: ${report.summary()}'
        '${hints.isEmpty ? '' : '; hints ${report.hintsDone} done, '
                  '${report.hintsFailed} backing off'}'
        '${report.retryAfter == null ? '' : '; server asked to wait '
                  '${report.retryAfter!.inSeconds}s'}; ${transferLine(report)}';
    if (report.clean) {
      _log.info(line);
    } else {
      _log.warning(line);
    }
    return report;
  }

  Future<void> _runWith(
    WebDavClient client,
    SyncTransfers transfers,
    SyncDestination destination,
    SyncReport report,
    List<SyncOp> hints,
    SyncConfirm? confirm,
    SyncProgress? onProgress, {
    List<SyncOp> held = const [],
  }) async {
    final firstSync =
        destination.lastSyncAtMs == null && !await store.hasItems(root);
    if (report.quick && firstSync) {
      _abort(report, SyncAbort.notConfirmed, 'no quick sync before the first');
      return;
    }
    final capabilities = await _scanner.capabilities(client, destination);

    // Before anything looks at the files: a partial download an earlier run
    // left under its real name would be taken for a new local file.
    await _recovery.recover(client, transfers);

    onProgress?.call(SyncStage.scanning, 0, 0);
    final survey = await _survey(
      SyncSurveyRequest(
        root: root,
        destinationUrl: destination.url,
        capabilities: capabilities,
        quick: report.quick,
        hints: hints,
        hashPasses: _hashPasses,
        concurrency: transferConcurrency,
      ),
      client,
      transfers,
      report,
      onComparing: () => onProgress?.call(SyncStage.comparing, 0, 0),
    );
    client.heardServerDate(survey.serverDate);
    var plan = survey.plan;
    if (report.quick) {
      final kept = <SyncDecision>[];
      for (final decision in plan.decisions) {
        if (decision.kind == SyncActionKind.trashLocal ||
            decision.kind == SyncActionKind.moveLocal) {
          report.deferred.add(decision);
        } else {
          kept.add(decision);
        }
      }
      if (report.deferred.isNotEmpty) {
        _log.info(
          'plan: quick sync leaves ${report.deferred.length} for a full '
          'sync (${report.deferred.take(3).join('; ')}'
          '${report.deferred.length > 3 ? '; …' : ''})',
        );
        plan = SyncPlan(kept, rowCount: plan.rowCount);
      }
    }
    if (held.isNotEmpty) {
      final kept = <SyncDecision>[];
      for (final decision in plan.decisions) {
        if (_heldBy(held, decision)) {
          report.waiting.add(decision);
        } else {
          kept.add(decision);
        }
      }
      if (report.waiting.isNotEmpty) {
        _log.info(
          'plan: ${report.waiting.length} wait out their backoff '
          '(${report.waiting.take(3).join('; ')}'
          '${report.waiting.length > 3 ? '; …' : ''})',
        );
        plan = SyncPlan(kept, rowCount: plan.rowCount);
      }
    }
    report.plan = plan;
    _log.info(
      'plan: ${plan.summary()} (${plan.destructiveCount} destructive of '
      '${plan.rowCount} rows)',
    );
    for (final decision in plan.decisions) {
      _log.debug('plan: $decision');
    }

    if (plan.looksLikeMassDeletion ||
        (firstSync && plan.decisions.isNotEmpty)) {
      final approved = confirm == null
          ? !plan.looksLikeMassDeletion
          : await confirm(plan, firstSync: firstSync);
      _log.info(
        'plan: ${plan.looksLikeMassDeletion ? 'mass deletion' : 'first sync'}'
        ' ${approved ? 'confirmed' : 'not confirmed'}',
      );
      if (!approved) {
        _abort(
          report,
          SyncAbort.notConfirmed,
          plan.looksLikeMassDeletion
              ? 'would remove ${plan.destructiveCount} files'
              : 'first sync not confirmed',
        );
        return;
      }
    }

    final context = SyncRunContext(
      client: client,
      transfers: transfers,
      capabilities: capabilities,
      local: survey.local,
      remote: survey.remote,
      rows: survey.rows,
      localSha: survey.localSha,
      remoteSha: survey.remoteSha,
      folders: survey.folders,
      movedFolders: survey.movedFolders,
      remoteFolderMoves: survey.remoteFolderMoves,
      report: report,
    );
    final applyClock = Stopwatch()..start();
    try {
      await _applier.apply(
        context,
        plan,
        onStep: (started, total) =>
            onProgress?.call(SyncStage.applying, started, total),
      );
    } finally {
      report.applyMs = applyClock.elapsedMilliseconds;
    }
  }

  /// Looks at both sides and plans: on a worker isolate, unless the client is
  /// over an injected transport, which cannot cross one. [report] is given
  /// what it cost, however it ends.
  Future<SyncSurvey> _survey(
    SyncSurveyRequest request,
    WebDavClient client,
    SyncTransfers transfers,
    SyncReport report, {
    required void Function() onComparing,
  }) async {
    final config = client.config;
    if (config != null) {
      return await surveyOnWorker(
        request,
        config: config,
        database: await store.shareConnection(),
        onComparing: onComparing,
        onCost: (cost) => report
          ..scanMs = cost.scanMs
          ..hashMs = cost.hashMs
          ..bytesHashed = cost.bytesHashed,
      );
    }
    final surveyor = SyncSurveyor(
      request: request,
      store: store,
      client: client,
      transfers: transfers,
    );
    try {
      return await surveyor.run(onComparing: onComparing);
    } finally {
      final cost = surveyor.cost;
      report
        ..scanMs = cost.scanMs
        ..hashMs = cost.hashMs;
    }
  }

  // --- conflicts, one file at a time ---------------------------------

  /// The texts of a conflicted [path], for the merge view
  /// ([SyncResolver.conflictTexts]). Throws [SyncFailure].
  Future<ConflictTexts> conflictTexts(String path) =>
      _resolver.conflictTexts(path);

  /// Resolves a conflicted [path] with the merged [text] the user put
  /// together from the versions [shown] ([SyncResolver.resolveMerged]).
  /// Throws [SyncFailure], a `moved` one when either side is no longer
  /// what [shown] holds.
  Future<void> resolveMerged(
    String path,
    String text, {
    required ConflictTexts shown,
  }) => _resolver.resolveMerged(path, text, shown: shown);

  /// Resolves a conflict at [path] by keeping one whole side, the local
  /// one with [keepLocal] ([SyncResolver.resolveConflict]). With [shown],
  /// a side that moved since fails as a `moved` [SyncFailure] and nothing
  /// is written. Throws [SyncFailure].
  Future<void> resolveConflict(
    String path, {
    required bool keepLocal,
    ConflictTexts? shown,
  }) => _resolver.resolveConflict(path, keepLocal: keepLocal, shown: shown);
}
