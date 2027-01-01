import 'dart:async';
import 'dart:isolate';

import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/isolate_gauge.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/history/history_manifest.dart';
import 'package:niman/src/history/history_store.dart';
import 'package:niman/src/history/history_upkeep.dart';
import 'package:niman/src/history/snapshot_policy.dart';
import 'package:niman/src/markdown/note_bytes.dart';

/// The library's note history, from the main isolate's side.
///
/// Holds what only the running app knows — which editing session last
/// saved each note — reads the library's settings, logs every decision
/// under `history`, and hands the disk work to `history_store.dart` on a
/// short-lived isolate.
final class NoteHistory {
  /// The history of the library at [root], configured by [config].
  /// [now] is a test seam for the clock.
  new({required this.root, required this.config, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  /// Absolute path of the library root.
  final String root;

  /// The library's settings (`historyVersions`, `historyIntervalMinutes`).
  final LibraryConfigRepo config;

  final DateTime Function() _now;

  static const _log = AppLogger(name: 'history');

  /// The editing session that last saved each note, by library-relative
  /// path.
  final Map<String, int> _sessions = {};

  /// How long after a note's last kept version its history is packed: an
  /// editing session's versions pack once, and never on a save's path.
  static const Duration packDelay = Duration(seconds: 30);

  /// The packs waiting for [packDelay], by library-relative path.
  final Map<String, Timer> _packs = {};

  /// What a save of [path] asks of history: from the library settings,
  /// the clock, and whether [editSession] is new for this note.
  ///
  /// [forced] takes a version whatever the interval (a restore, a sync
  /// download, a replace). Saves without a session (not from the editor)
  /// follow the interval alone.
  Future<SnapshotRequest> requestFor(
    String path, {
    int? editSession,
    HistoryReason? forced,
    DiskStamp? expected,
    DiskStamp? lastWritten,
    String? lastWrittenSha256,
  }) async {
    final settings = await config.config;
    final sessionStart = editSession != null && _sessions[path] != editSession;
    if (editSession != null) _sessions[path] = editSession;
    return SnapshotRequest(
      limit: settings.historyVersions,
      interval: Duration(minutes: settings.historyIntervalMinutes),
      now: _now(),
      sessionStart: sessionStart,
      forced: forced,
      expected: expected,
      lastWritten: lastWritten,
      lastWrittenSha256: lastWrittenSha256,
    );
  }

  /// Logs what a snapshot did for [path].
  void report(String path, SnapshotOutcome? outcome, Object? error) {
    if (error != null) {
      _log.error('snapshot "$path" failed, note saved anyway: $error');
      return;
    }
    if (outcome == null) return;
    // A check the stamps could not settle is what a report of a wrong
    // "Another program changed this note" needs to read (#1055).
    if (outcome.decision.take || outcome.external != null) {
      _log.info(outcome.describe(path));
    } else {
      _log.debug(outcome.describe(path));
    }
    if (outcome.version != null) _schedulePack(path);
  }

  void _schedulePack(String path) {
    _packs.remove(path)?.cancel();
    _packs[path] = Timer(packDelay, () {
      _packs.remove(path);
      unawaited(_pack(path));
    });
  }

  /// Packs the history of [path] (#1148): its older versions stored as
  /// deltas, its newest compressed hard.
  Future<void> _pack(String path) async {
    final clock = Stopwatch()..start();
    try {
      final root = this.root;
      final outcome = await IsolateGauge.run(
        () => packNoteHistory(root, path),
        'pack history "$path"',
      );
      _log.debug(
        'pack "$path": ${outcome.packed} delta(s), '
        '${(outcome.saved / 1024).round()} KB saved '
        '(${clock.elapsedMilliseconds} ms)',
      );
    } on Object catch (e) {
      _log.warning('pack "$path" failed: $e');
    }
  }

  /// The upkeep of the whole library's history (#1148): an old history
  /// moved in, every note's packed, the objects no log names collected.
  /// Once an open, behind the library's ready state.
  Future<void> maintain() async {
    final clock = Stopwatch()..start();
    try {
      final root = this.root;
      final outcome = await IsolateGauge.run(
        () => maintainHistory(root, collectEvery: historyCollectEvery),
        'history upkeep "$root"',
      );
      _log.info(
        'upkeep: ${outcome.notes} note(s), ${outcome.migrated} old '
        'version(s) moved in, ${outcome.packed} packed '
        '(${(outcome.savedBytes / 1024).round()} KB saved), '
        '${outcome.collected} object(s) collected '
        '(${(outcome.collectedBytes / 1024).round()} KB) '
        'in ${clock.elapsedMilliseconds} ms',
      );
      if (outcome.failed > 0) {
        _log.warning(
          'upkeep left ${outcome.failed} item(s) undone, the first: '
          '${outcome.failure}',
        );
      }
    } on Object catch (e) {
      _log.warning('upkeep failed: $e');
    }
  }

  /// Drops the packs still waiting: the library is closing.
  void dispose() {
    for (final timer in _packs.values) {
      timer.cancel();
    }
    _packs.clear();
  }

  /// The versions kept for [path] (oldest first) and its pins.
  Future<HistoryManifest> manifestOf(String path) async {
    final clock = Stopwatch()..start();
    final manifest = await _readManifest(root, path);
    _log.debug(
      'list "$path": ${manifest.versions.length} version(s), '
      'pins ${manifest.pins} (${clock.elapsedMilliseconds} ms)',
    );
    return manifest;
  }

  /// The text of version [number] of [path]; throws [StateError] when it
  /// is gone.
  Future<String> readVersion(String path, int number) async {
    final clock = Stopwatch()..start();
    final bytes = await _readVersion(root, path, number);
    if (bytes == null) {
      _log.warning('read "$path" v$number: gone');
      throw StateError('"$path" has no version $number');
    }
    final text = decodeNoteText(bytes);
    _log.debug(
      'read "$path" v$number: ${bytes.length} b '
      '(${clock.elapsedMilliseconds} ms)',
    );
    return text.isNotEmpty && text.codeUnitAt(0) == 0xFEFF
        ? text.substring(1)
        : text;
  }

  /// Pins version [number] of [path] under [pin] (null unpins).
  Future<void> pin(String path, String pin, int? number) async {
    final settings = await config.config;
    final rotated = await _pin(
      root,
      path,
      pin,
      number,
      settings.historyVersions,
    );
    _log.info(
      'pin "$path" $pin -> ${number == null ? 'none' : 'v$number'}'
      '${rotated.isEmpty ? '' : ', rotated out ${rotated.map((n) => 'v$n')}'}',
    );
  }

  /// Keeps the text [path] has on disk now as a version of its own under
  /// [name] (#1467), which rotation never drops until it is released
  /// ([release]); the number it took and the name it is kept under (made
  /// unique when [name] is in use). The caller saves the open note first.
  Future<({int number, String name})> keep(String path, String name) async {
    final kept = await _keep(root, path, name, _now());
    _log.info('keep "$path" as "${kept.name}": v${kept.number}');
    return kept;
  }

  /// Releases the version kept under [name] (#1467): it rotates like any
  /// other from here, and goes if it no longer fits the library's limit.
  Future<void> release(String path, String name) =>
      pin(path, '$keptPinPrefix$name', null);

  /// Pins as [path]'s sync base the version holding the content that
  /// hashes to [sha], keeping the note's current text as a `sync` version
  /// first when no version holds it (docs/records/sync.md). Returns the pinned
  /// version, or null when the content is gone from both the note and its
  /// history.
  Future<int?> pinSyncBase(String path, String sha) async {
    final clock = Stopwatch()..start();
    final settings = await config.config;
    final now = _now();
    final result = await _pinSyncBase(
      root,
      path,
      sha,
      settings.historyVersions,
      now,
    );
    final pinned = result.pinned;
    final shortSha = sha.length > 8 ? sha.substring(0, 8) : sha;
    final rotated = result.rotated.map((n) => 'v$n').join(', ');
    if (pinned == null) {
      _log.warning(
        'sync base "$path": no version holds $shortSha any more, '
        'no base pinned (${clock.elapsedMilliseconds} ms)',
      );
    } else {
      _log.info(
        'sync base "$path" -> v$pinned ($shortSha'
        '${result.wrote ? ', kept as a new sync version' : ''}'
        '${rotated.isEmpty ? '' : ', rotated out $rotated'}'
        ', ${clock.elapsedMilliseconds} ms)',
      );
    }
    return pinned;
  }

  /// Carries the history of [from] to [to] after a rename or a move;
  /// [isDir] for a folder (every note under it follows).
  Future<void> moved(String from, String to, {required bool isDir}) async {
    if (from == to) return;
    final clock = Stopwatch()..start();
    try {
      final count = await _move(root, from, to, isDir);
      final unit = isDir ? 'note histories' : 'versions';
      _log.info(
        'move "$from" -> "$to": $count $unit '
        '(${clock.elapsedMilliseconds} ms)',
      );
    } on Object catch (e) {
      _log.error('move "$from" -> "$to" failed: $e');
    }
    // A session keyed on the old path means nothing at the new one.
    _sessions.remove(from);
  }

  /// Removes the history of [path] (a note gone for good); [isDir] for a
  /// folder.
  Future<void> deleted(String path, {required bool isDir}) =>
      deletedAll([(path: path, isDir: isDir)]);

  /// [deleted] for each of [items], in one isolate.
  Future<void> deletedAll(List<({String path, bool isDir})> items) async {
    if (items.isEmpty) return;
    final clock = Stopwatch()..start();
    final failed = await _delete(root, items);
    for (final MapEntry(key: path, value: error) in failed.entries) {
      _log.error('delete "$path" failed: $error');
    }
    _log.info(
      'delete: the history of ${items.length - failed.length} item(s), '
      '"${items.first.path}" first (${clock.elapsedMilliseconds} ms)',
    );
    for (final item in items) {
      _sessions.remove(item.path);
    }
  }

  // Isolate entries: static, so each closure carries only plain values.

  static Future<HistoryManifest> _readManifest(String root, String path) =>
      Isolate.run(() => readHistoryManifest(root, path));

  static Future<List<int>?> _readVersion(
    String root,
    String path,
    int number,
  ) => Isolate.run(() => readHistoryVersion(root, path, number));

  static Future<({int number, String name})> _keep(
    String root,
    String path,
    String name,
    DateTime now,
  ) => Isolate.run(() => keepHistoryVersion(root, path, name, now: now));

  static Future<List<int>> _pin(
    String root,
    String path,
    String pin,
    int? number,
    int limit,
  ) => Isolate.run(
    () => pinHistoryVersion(root, path, pin, number, limit: limit),
  );

  static Future<({int? pinned, bool wrote, List<int> rotated})> _pinSyncBase(
    String root,
    String path,
    String sha,
    int limit,
    DateTime now,
  ) => Isolate.run(
    () => pinSyncBaseVersion(root, path, sha, limit: limit, now: now),
  );

  static Future<int> _move(String root, String from, String to, bool isDir) =>
      Isolate.run(
        () => isDir
            ? moveFolderHistory(root, from, to)
            : moveNoteHistory(root, from, to),
      );

  static Future<Map<String, String>> _delete(
    String root,
    List<({String path, bool isDir})> items,
  ) => Isolate.run(() {
    final failed = <String, String>{};
    for (final (:path, :isDir) in items) {
      try {
        isDir ? deleteFolderHistory(root, path) : deleteNoteHistory(root, path);
      } on Object catch (error) {
        failed[path] = '$error';
      }
    }
    return failed;
  });
}
