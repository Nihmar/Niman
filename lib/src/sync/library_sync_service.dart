import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/background_time.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/sync/conflict_texts.dart';
import 'package:niman/src/sync/local/local_destination.dart';
import 'package:niman/src/sync/local/local_folder_server.dart';
import 'package:niman/src/sync/network_monitor.dart';
import 'package:niman/src/sync/reconcile.dart';
import 'package:niman/src/sync/server/live_base.dart';
import 'package:niman/src/sync/server/server_sync.dart';
import 'package:niman/src/sync/server/server_url.dart';
import 'package:niman/src/sync/sync_engine.dart';
import 'package:niman/src/sync/sync_probe.dart';
import 'package:niman/src/sync/sync_report.dart';
import 'package:niman/src/sync/sync_scheduler.dart';
import 'package:niman/src/sync/sync_secrets.dart';
import 'package:niman/src/sync/sync_service.dart';
import 'package:niman/src/sync/sync_store.dart';
import 'package:niman/src/sync/webdav/webdav_client.dart';
import 'package:niman/src/sync/webdav/webdav_failure.dart';
import 'package:niman/src/sync/webdav/webdav_probe.dart';
import 'package:path/path.dart' as p;

/// [SyncService] over a real [SyncEngine], with its [SyncScheduler].
final class LibrarySyncService extends ChangeNotifier implements SyncService {
  /// The service for the library at [root].
  ///
  /// [network] and [phone] go to the scheduler; [start] starts it.
  new({
    required this.root,
    required this.engine,
    required this.store,
    required this.secrets,
    NetworkMonitor? network,
    this.phone = false,
    WebDavClient Function(
      Uri url,
      String username,
      String password,
      String? trustedFingerprint,
    )?
    testClientFactory,
    DateTime Function()? now,
    this.quickDelay = const Duration(seconds: 5),
    ExistenceProbe? probe,
  }) : _testClient = testClientFactory ?? _defaultTestClient,
       _probe = probe ?? probeExistence,
       _now = now ?? DateTime.now {
    scheduler = SyncScheduler(
      run: ({required quick}) => _runEngine(quick: quick, background: true),
      triggers: _triggers,
      hasDueHints: () async => (await store.dueOps(root)).isNotEmpty,
      retryNow: () => store.retryNow(root),
      network: network,
      phone: phone,
      onChanged: () => unawaited(_refreshQueue()),
      now: _now,
      quickDelay: quickDelay,
    );
    server = ServerSync(
      root: root,
      host: engine.servers,
      url: () => _status.destination?.url ?? '',
      onPaths: _changedOnServer,
      connectTo: (url, user) => save(url: url, username: user),
      settle: syncNow,
      agreed: (path) => agreedOn(store, engine.ops, root, path),
      automatic: () => _status.destination?.autoSync ?? false,
    )..addListener(notifyListeners);
  }

  /// How long edits settle before a quick sync; a sync server, which a sync
  /// costs little, waits [_serverQuickDelay].
  final Duration quickDelay;
  static const _serverQuickDelay = Duration(seconds: 1);

  @override
  late final ServerSync server;

  /// Brings what others changed on a sync server.
  void _changedOnServer(Iterable<String> paths) {
    if (_disposed) return;
    unawaited(
      Future.wait([
        for (final path in paths) store.enqueue(root, path, SyncOpKind.changed),
      ]).then(
        (_) => scheduler.hinted(delay: Duration.zero),
        onError: (Object e) => _log.warning('queue: from the server: $e'),
      ),
    );
  }

  /// Whether this is a phone (Wi-Fi only, background rules).
  final bool phone;

  /// Starts the automatic syncs.
  late final SyncScheduler scheduler;

  /// Absolute, normalized library root.
  final String root;

  /// The engine that runs and resolves.
  final SyncEngine engine;

  /// The sync state.
  final SyncStore store;

  /// Where the password is.
  final SyncSecretStore secrets;

  final WebDavClient Function(Uri, String, String, String?) _testClient;
  final DateTime Function() _now;

  /// Asks which watched paths still exist; a test replaces it to hold an
  /// answer back.
  final ExistenceProbe _probe;
  final StreamController<Set<String>> _changes =
      StreamController<Set<String>>.broadcast();
  bool _disposed = false;

  static const _log = AppLogger(name: 'sync');

  static WebDavClient _defaultTestClient(
    Uri url,
    String username,
    String password,
    String? trustedFingerprint,
  ) => WebDavClient(
    url: url,
    username: username,
    password: password,
    trustedCertificateFingerprint: trustedFingerprint,
  );

  SyncStatus _status = const SyncStatus();

  @override
  SyncStatus get status => _status;

  @override
  Stream<Set<String>> get localChanges => _changes.stream;

  final StreamController<String> _keptTwice =
      StreamController<String>.broadcast();

  @override
  Stream<String> get textsKeptTwice => _keptTwice.stream;

  void _set(SyncStatus next) {
    _status = next;
    if (!_disposed) notifyListeners();
  }

  @override
  Future<void> load() async {
    final destination = await store.destination(root);
    final capabilities = destination == null
        ? null
        : WebDavCapabilities.decode(destination.capabilities);
    if (server.active != isServerUrl(destination?.url ?? '')) {
      // The connection to a server the library left has nobody to serve.
      if (server.active) unawaited(engine.servers.drop());
    }
    _set(
      _status.copyWith(
        destination: destination,
        clearDestination: destination == null,
        capabilities: capabilities,
        clearCapabilities: capabilities == null,
      ),
    );
    if (quickDelay > _serverQuickDelay) {
      scheduler.quickDelay = server.active ? _serverQuickDelay : quickDelay;
    }
    await _refreshQueue();
  }

  /// Loads the status and starts the automatic syncs.
  Future<void> start() async {
    await load();
    if (_disposed) return;
    await scheduler.start();
  }

  Future<SyncTriggers?> _triggers() async {
    final row = await store.destination(root);
    if (row == null) return null;
    return SyncTriggers(
      enabled: row.enabled,
      autoSync: row.autoSync,
      intervalSeconds: row.intervalSeconds,
      wifiOnly: row.wifiOnly,
      everSynced: row.lastSyncAtMs != null,
    );
  }

  /// The read of the queue that goes on, and the one that waits for it.
  Future<void>? _queueRead;
  Future<void>? _queueReadNext;

  /// Re-reads the queue and the scheduler's state into [status]. Asked for
  /// while a read goes on, it is one read more after that one, however many
  /// ask: a hint for each of a thousand files does not read a queue of a
  /// thousand each time.
  Future<void> _refreshQueue() => _queueReadNext ??= _refreshAfter(_queueRead);

  Future<void> _refreshAfter(Future<void>? running) async {
    try {
      await running;
    } on Object {
      // Told to whoever asked for that one.
    }
    _queueReadNext = null;
    await (_queueRead = _readQueue());
  }

  Future<void> _readQueue() async {
    if (_disposed) return;
    final pending = await store.pendingOps(root);
    final queueRetry = await store.nextRetryAt(root);
    if (_disposed) return;
    final backoff = scheduler.backoffUntil;
    final retry = backoff != null && backoff.isAfter(_now())
        ? backoff
        : queueRetry;
    final destination = _status.destination;
    final waiting =
        destination != null &&
        destination.autoSync &&
        !scheduler.networkAllows(SyncTriggers(wifiOnly: destination.wifiOnly));
    _set(
      _status.copyWith(
        pendingHints: pending.length,
        nextRetryAt: retry,
        clearRetry: retry == null,
        autoPaused: scheduler.paused,
        clearPause: scheduler.paused == null,
        waitingForNetwork: waiting,
        network: scheduler.networkState,
      ),
    );
  }

  static const _pathSeparator = '/';

  /// Queues a hint from `NoteOps` and tells the scheduler.
  void hint(String path, SyncOpKind kind, {String? fromPath}) {
    if (_disposed || !_inScope(path)) return;
    unawaited(
      store.enqueue(root, path, kind, fromPath: fromPath).then(
        (_) {
          scheduler.hinted();
          return _refreshQueue();
        },
        onError: (Object e) =>
            _log.warning('queue: hint for "$path" not stored: $e'),
      ),
    );
  }

  /// Queues hints for what the file watcher saw: [paths] changed (or
  /// vanished), [folders] need a look as a whole. Echoes of the sync's
  /// own writes are dropped.
  ///
  /// Whether each is still there is asked on a background isolate, all of
  /// them at once: a watcher batch can name hundreds of files (a folder
  /// copied in, a checkout), and this asked each one twice on the UI
  /// isolate, a FUSE round trip apiece on Android (#1143).
  ///
  /// The answer is a snapshot, so the caller awaits this before it handles
  /// the next batch: two probes left to race could end in the wrong order,
  /// the older batch's "changed" queued after the newer one's "deleted" for
  /// a file that is gone.
  Future<void> watched(List<String> paths, List<String> folders) async {
    if (_disposed || _status.destination == null) return;
    final candidates = <(String, String)>[];
    for (final abs in {...paths, ...folders}) {
      final rel = _relative(abs);
      if (rel == null || rel.isEmpty || !_inScope(rel)) continue;
      if (engine.ops.changedBySync(rel)) continue;
      candidates.add((abs, rel));
    }
    if (candidates.isEmpty) return;
    final List<bool> exist;
    try {
      exist = await _probe([for (final (abs, _) in candidates) abs]);
    } on Object catch (error) {
      _log.warning('queue: the watcher batch was not probed ($error)');
      return;
    }
    if (_disposed) return;
    var queued = 0;
    for (var at = 0; at < candidates.length; at++) {
      final rel = candidates[at].$2;
      // The sync may have written the file while the probe ran: what the
      // probe saw is then its own work, and its echo is still an echo.
      if (engine.ops.changedBySync(rel)) continue;
      hint(rel, exist[at] ? SyncOpKind.changed : SyncOpKind.deleted);
      queued++;
    }
    _log.debug('queue: $queued hints from the watcher');
  }

  String? _relative(String abs) {
    final rel = p.relative(p.normalize(abs), from: root);
    if (rel == '.') return '';
    if (rel.startsWith('..') || p.isAbsolute(rel)) return null;
    return p.split(rel).join(_pathSeparator);
  }

  /// Whether [path] can concern the sync: a syncable file, or a folder
  /// outside the dot folders.
  static bool _inScope(String path) =>
      isSyncablePath(path) ||
      !path.split(_pathSeparator).any((s) => s.startsWith('.'));

  /// The URL in [text], or null with the reason for the log.
  static ({Uri? url, String reason}) parseUrl(String text) {
    final trimmed = text.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return (url: null, reason: 'not a URL');
    // A folder on this device, synced by another tool (#1493).
    if (uri.scheme == 'file') {
      return localFolderPath(trimmed) == null
          ? (url: null, reason: 'not a folder')
          : (url: uri, reason: '');
    }
    if (isServerUrl(trimmed)) return (url: uri, reason: '');
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      return (url: null, reason: 'needs http:// or https://');
    }
    if (uri.host.isEmpty) return (url: null, reason: 'no host');
    if (uri.userInfo.isNotEmpty) {
      return (url: null, reason: 'credentials in the address');
    }
    return (url: uri, reason: '');
  }

  @override
  Future<SyncTestResult> testConnection({
    required String url,
    required String username,
    String? password,
    String? trustedFingerprint,
  }) async {
    final parsed = parseUrl(url);
    final uri = parsed.url;
    if (uri == null) {
      _log.info('test: invalid address (${parsed.reason})');
      return SyncTestResult(
        outcome: SyncTestOutcome.invalidUrl,
        detail: parsed.reason,
      );
    }
    if (isServerUrl(url)) return await server.test();
    var secret = password ?? await secrets.read(root) ?? '';
    final clock = Stopwatch()..start();
    // A folder is tested through the server it is served by, as it is synced.
    LocalFolderServer? served;
    var target = uri;
    var user = username.trim();
    final folder = localFolderPath(uri.toString());
    if (folder != null) {
      try {
        served = await LocalFolderServer.start(folder);
      } on LocalFolderMissing catch (e) {
        _log.warning('test: $e');
        return SyncTestResult(
          outcome: SyncTestOutcome.notFound,
          elapsedMs: clock.elapsedMilliseconds,
          detail: '$e',
        );
      }
      target = served.url;
      user = localFolderUser;
      secret = served.password;
    }
    final trust = trustedFingerprint == null
        ? 'no trusted certificate'
        : 'a trusted certificate';
    _log.info(
      'test: ${uri.scheme}://${uri.host}${uri.hasPort ? ':${uri.port}' : ''}'
      '${uri.path}, ${username.isEmpty ? 'no user' : 'user set'}, '
      '${password == null ? 'stored password' : 'typed password'}, $trust',
    );
    final client = _testClient(target, user, secret, trustedFingerprint);
    try {
      final capabilities = await probeWebDav(client, now: _now);
      final result = SyncTestResult(
        outcome: SyncTestOutcome.ok,
        capabilities: capabilities,
        elapsedMs: clock.elapsedMilliseconds,
      );
      _log.info('test: ok in ${result.elapsedMs} ms');
      return result;
    } on WebDavFailure catch (e) {
      final outcome = switch (e) {
        WebDavAuthFailure() => SyncTestOutcome.authentication,
        WebDavNotFound() => SyncTestOutcome.notFound,
        WebDavUnsupported() => SyncTestOutcome.unsupported,
        WebDavRetryable() => SyncTestOutcome.offline,
        WebDavCertificateFailure() => SyncTestOutcome.certificate,
        WebDavPrecondition() ||
        WebDavProtocolFailure() => SyncTestOutcome.failed,
      };
      _log.warning('test: ${outcome.name}: ${e.message}');
      return SyncTestResult(
        outcome: outcome,
        elapsedMs: clock.elapsedMilliseconds,
        detail: e.message,
        host: switch (e) {
          WebDavCertificateFailure(:final host) => host,
          _ => '',
        },
        fingerprint: switch (e) {
          WebDavCertificateFailure(:final fingerprint) => fingerprint,
          _ => null,
        },
      );
    } finally {
      client.close();
      await served?.close();
    }
  }

  @override
  Future<void> save({
    required String url,
    required String username,
    String? password,
    WebDavCapabilities? capabilities,
    String? trustedFingerprint,
  }) async {
    final uri = parseUrl(url).url;
    if (uri == null) throw ArgumentError('Not a usable address');
    final previous = _status.destination;
    // The password first: the secure storage is the step that can refuse on
    // its own (a keyring that is locked, a build not signed for the
    // Keychain), and a destination stored without its password is a sync
    // paused on every trigger until it is typed again (#1244). Failing here
    // leaves the destination as it was.
    if (password != null) {
      if (password.isEmpty) {
        await secrets.delete(root);
      } else {
        await secrets.write(root, password);
      }
    }
    await store.saveDestination(
      libraryPath: root,
      url: uri,
      username: username.trim(),
      enabled: previous?.enabled ?? true,
      autoSync: previous?.autoSync ?? true,
      intervalSeconds: previous?.intervalSeconds ?? 60,
      wifiOnly: previous?.wifiOnly ?? false,
    );
    // After the URL and the user are settled: a save that retargeted the
    // destination has already dropped the old trust, and this writes the
    // certificate confirmed for the address being saved now (#454).
    if (trustedFingerprint != null) {
      await store.setTrustedFingerprint(root, trustedFingerprint);
    }
    if (capabilities != null) await store.setCapabilities(root, capabilities);
    scheduler.clearPause();
    await load();
    await scheduler.settingsChanged();
  }

  @override
  Future<void> forgetCertificate() async {
    _log.info('forget the trusted certificate of $root');
    await store.setTrustedFingerprint(root, null);
    await load();
  }

  @override
  Future<void> disconnect() async {
    _log.info('disconnect $root');
    await store.removeLibrary(root);
    try {
      await secrets.delete(root);
    } on Exception catch (e) {
      _log.warning('disconnect: password not deleted: $e');
    }
    _set(const SyncStatus());
    await scheduler.settingsChanged();
  }

  @override
  Future<SyncReport> syncNow({SyncConfirm? confirm}) async {
    await scheduler.manualRunStarting();
    final run = await _runEngine(
      quick: false,
      background: false,
      confirm: confirm,
    );
    // A run the scheduler started settles itself; settling it here too
    // would count its failure twice and double the backoff (#391).
    if (!run.joined) scheduler.runFinished(run.report);
    await _refreshQueue();
    return run.report;
  }

  /// Runs going, and how many of them the user started.
  int _runs = 0;
  int _manualRuns = 0;

  Future<SyncRun> _runEngine({
    required bool quick,
    required bool background,
    SyncConfirm? confirm,
  }) async {
    _runs++;
    if (!background) _manualRuns++;
    _set(
      _status.copyWith(
        running: true,
        background: _manualRuns == 0,
        stage: _status.running ? null : SyncStage.connecting,
      ),
    );
    try {
      // A run under way finishes once the app is left (iOS suspends it
      // otherwise), the one started as it goes to the background above all.
      final run = await withBackgroundTime(
        'sync',
        () => engine.run(
          quick: quick,
          confirm: confirm,
          onProgress: (stage, done, total) =>
              _set(_status.copyWith(stage: stage, done: done, total: total)),
        ),
      );
      final report = run.report;
      if (report.changedLocally.isNotEmpty && !_changes.isClosed) {
        _changes.add(Set.unmodifiable(report.changedLocally));
      }
      if (!run.joined && !_keptTwice.isClosed) {
        report.keptTwice.forEach(_keptTwice.add);
      }
      server.synced();
      final idle = _runs == 1;
      _set(
        _status.copyWith(
          running: !idle,
          done: idle ? 0 : null,
          total: idle ? 0 : null,
          lastReport: _reportToShow(report, background: background),
        ),
      );
      return run;
    } finally {
      _runs--;
      if (!background) _manualRuns--;
      if (_runs == 0 && _status.running) {
        _set(_status.copyWith(running: false));
      } else if (_runs > 0) {
        _set(_status.copyWith(background: _manualRuns == 0));
      }
      await load();
    }
  }

  /// What the panel shows after [report]: a quick sync that had nothing
  /// to do keeps the previous result, and one that ran keeps the earlier
  /// conflicts it did not look at. A text kept twice by a sync nobody asked
  /// for stays until the user syncs: the next one that runs by itself would
  /// take the notice away unseen.
  SyncReport? _reportToShow(SyncReport report, {required bool background}) {
    final previous = _status.lastReport;
    if (background && previous != null && !identical(previous, report)) {
      report.keptTwice.addAll(
        previous.keptTwice.where((path) => !report.keptTwice.contains(path)),
      );
    }
    if (!report.quick || previous == null) return report;
    if (report.plan == null && report.aborted == null) return previous;
    final looked = {
      for (final d in report.plan?.decisions ?? const <SyncDecision>[]) d.path,
      for (final c in report.conflicts) c.path,
    };
    report.conflicts.addAll(
      previous.conflicts.where((c) => !looked.contains(c.path)),
    );
    return report;
  }

  @override
  bool get offersWifiOnly => phone;

  @override
  Future<void> setTriggers({
    bool? autoSync,
    int? intervalSeconds,
    bool? wifiOnly,
  }) async {
    await store.setTriggers(
      root,
      autoSync: autoSync,
      intervalSeconds: intervalSeconds,
      wifiOnly: wifiOnly,
    );
    await load();
    await scheduler.settingsChanged();
  }

  @override
  void appResumed() => scheduler.resumed();

  @override
  void appBackgrounded() => scheduler.backgrounded();

  @override
  Future<ConflictTexts> conflictTexts(String path) =>
      engine.conflictTexts(path);

  @override
  Future<void> resolveConflict(
    String path, {
    required bool keepLocal,
    ConflictTexts? shown,
  }) async {
    await engine.resolveConflict(path, keepLocal: keepLocal, shown: shown);
    await _resolved(path, changedLocally: !keepLocal);
  }

  @override
  Future<void> resolveMerged(
    String path,
    String text, {
    required ConflictTexts shown,
  }) async {
    await engine.resolveMerged(path, text, shown: shown);
    await _resolved(path, changedLocally: true);
  }

  /// Drops the resolved [path] from the panel and, when the file on disk
  /// changed, tells the editor to re-read it.
  Future<void> _resolved(String path, {required bool changedLocally}) async {
    final report = _status.lastReport;
    report?.conflicts.removeWhere((c) => c.path == path);
    if (changedLocally && !_changes.isClosed) _changes.add({path});
    await load();
    _set(_status.copyWith());
  }

  /// Stops the triggers and waits, up to [wait], for a run that is going
  /// (the library's databases close next).
  Future<void> close({Duration wait = const Duration(seconds: 10)}) async {
    dispose();
    try {
      await engine.idle.timeout(wait);
    } on TimeoutException {
      _log.warning('close: a sync still runs after ${wait.inSeconds}s');
    }
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    scheduler.dispose();
    server.dispose();
    unawaited(engine.close());
    unawaited(_changes.close());
    unawaited(_keptTwice.close());
    super.dispose();
  }
}
