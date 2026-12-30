import 'dart:convert';
import 'dart:io';

import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/db/app_database.dart' show SyncItem;
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/sync/reconcile.dart';
import 'package:niman/src/sync/sync_conflict_merge.dart';
import 'package:niman/src/sync/sync_new_file_download.dart';
import 'package:niman/src/sync/sync_run_context.dart';
import 'package:niman/src/sync/sync_scanner.dart';
import 'package:niman/src/sync/sync_sides.dart';
import 'package:niman/src/sync/sync_step_failure.dart';
import 'package:niman/src/sync/sync_step_outcome.dart';
import 'package:niman/src/sync/sync_store.dart';
import 'package:niman/src/sync/webdav/webdav_failure.dart';
import 'package:niman/src/sync/webdav/webdav_multistatus.dart';
import 'package:niman/src/sync/webdav/webdav_probe.dart';
import 'package:path/path.dart' as p;

/// Carries out one decision of a run's plan at a time: uploads,
/// downloads, deletions, trashing, moves and recorded agreements, each
/// skipped when a side is no longer what the plan saw; conflicts go to
/// the [merger].
final class SyncStepRunner {
  /// A runner for the library at [root]; [hashPasses] is how many
  /// hashing passes the run makes before a path still waiting for a hash
  /// fails.
  new({
    required this.root,
    required this.ops,
    required this.store,
    required this.sides,
    required this.merger,
    required this.hashPasses,
  });

  static const _log = AppLogger(name: 'sync');

  /// Absolute path of the library root.
  final String root;

  /// The library's operations: downloads, trash and moves go through them.
  final NoteOps ops;

  /// The sync state, where the agreed rows go.
  final SyncStore store;

  /// Reads, checks and records both sides of a path.
  final SyncSides sides;

  /// Settles the paths both sides changed.
  final SyncConflictMerger merger;

  /// How many hashing passes a run makes.
  final int hashPasses;

  /// Downloads the files that have no local copy, straight to their names.
  late final SyncNewFileDownload _newFiles = SyncNewFileDownload(
    root: root,
    ops: ops,
    store: store,
    sides: sides,
  );

  /// The kinds whose decisions are carried out many at once ([applyGroup]).
  static const Set<SyncActionKind> grouped = {
    SyncActionKind.record,
    SyncActionKind.trashLocal,
    SyncActionKind.dropRow,
  };

  /// Carries out [d] within the run [c].
  Future<SyncStepOutcome> apply(SyncRunContext c, SyncDecision d) async {
    switch (d.kind) {
      case SyncActionKind.nothing:
        return SyncStepOutcome.done;
      case SyncActionKind.hashLocal:
      case SyncActionKind.hashRemote:
        throw SyncStepFailure(
          'still waiting for a hash after $hashPasses passes',
        );
      case SyncActionKind.upload:
        return await _upload(c, d);
      case SyncActionKind.download:
        return await _download(c, d);
      case SyncActionKind.deleteRemote:
        return await _deleteRemote(c, d);
      case SyncActionKind.trashLocal:
      case SyncActionKind.dropRow:
      case SyncActionKind.record:
        final outcome = (await applyGroup(c, [d]))[d.path]!;
        if (outcome is SyncStepOutcome) return outcome;
        Error.throwWithStackTrace(outcome, StackTrace.current);
      case SyncActionKind.conflict:
        return await merger.conflict(c, d);
      case SyncActionKind.moveRemote:
        return await _moveRemote(c, d);
      case SyncActionKind.moveLocal:
        return await _moveLocal(c, d);
    }
  }

  /// The remote still is what the scan saw, checked with a PROPFIND when
  /// the write has no precondition to guard it.
  Future<void> _remoteStillAsPlanned(
    SyncRunContext c,
    SyncDecision d, {
    String? expectedSha,
  }) async {
    if (!d.checkRemoteFirst) return;
    await sides.remoteUnchangedSince(
      c,
      d.fromPath ?? d.path,
      expectedSha: expectedSha,
    );
  }

  /// Whether [file] holds a JSON object — what a [jsonStateFiles] side has to
  /// be before the sync may replace the other with it (#336).
  static Future<bool> _isJsonObject(File file) {
    final path = file.path;
    return runApart(() {
      try {
        final bytes = File(path).readAsBytesSync();
        return jsonDecode(utf8.decode(bytes, allowMalformed: true)) is Map;
      } on Object {
        return false;
      }
    });
  }

  Future<SyncStepOutcome> _upload(
    SyncRunContext c,
    SyncDecision d,
  ) => sides.guarded(() async {
    final local = (await sides.localStillAsPlanned(c, d.path))!;
    await _remoteStillAsPlanned(c, d);
    final sha = sides.localShaOf(c, d.path);
    // The #336 rule holds both ways: a JSON state file that does not parse
    // here — a hand edit with a syntax error — is not a newer version of the
    // remote copy either, and `.niman/*` has no history to bring that one
    // back. Both sides stay, and the path is reported for the merge.
    if (jsonStateFiles.contains(d.path) &&
        c.remote[d.path] != null &&
        !await _isJsonObject(File(p.join(root, d.path)))) {
      return sides.reportConflict(
        c,
        d,
        localSha: sha,
        remoteSha: c.rows[d.path]?.localSha256 ?? '',
        why: 'the local copy is not a JSON object',
      );
    }
    await sides.uploadAndRecord(
      c,
      d.path,
      sha: sha,
      local: local,
      notListed: const SyncStepFailure('uploaded but not listed'),
      ifMatch: d.ifMatch,
      ifNoneMatch: d.ifNoneMatch,
      modified: DateTime.fromMillisecondsSinceEpoch(local.mtimeMs),
    );
    return SyncStepOutcome.done;
  });

  Future<SyncStepOutcome> _download(SyncRunContext c, SyncDecision d) =>
      sides.guarded(() async {
        // No file here yet: nothing for a temp to protect, so the copy goes
        // straight to its name. Only a file that exists is replaced by a
        // temp renamed over it.
        if (c.local[d.path] == null) return await _newFiles.run(c, d);
        final fetched = await sides.fetch(c, d.path);
        try {
          await sides.localStillAsPlanned(c, d.path);
        } on Object {
          if (await fetched.temp.exists()) await fetched.temp.delete();
          rethrow;
        }
        // A JSON state file whose remote copy does not parse is not a newer
        // version of this device's: replacing a good local copy with it —
        // there is no history for `.niman/*` — is how a half-written settings
        // file wiped every setting on the run after (#336). Both sides stay,
        // and the path is reported for the merge.
        if (jsonStateFiles.contains(d.path) &&
            // The async stat is on purpose: a blocking one on the UI isolate
            // is the FUSE round trip this engine keeps off its frames.
            await File(p.join(root, d.path)).exists() &&
            !await _isJsonObject(fetched.temp)) {
          await fetched.temp.delete();
          return sides.reportConflict(
            c,
            d,
            localSha: c.rows[d.path]?.localSha256 ?? '',
            remoteSha: fetched.download.sha256,
            why: 'the remote copy is not a JSON object',
          );
        }
        await ops.syncReplace(d.path, fetched.temp.path);
        final local = await sides.stat(d.path);
        if (local == null) {
          throw const SyncStepFailure('downloaded but not on disk');
        }
        await store.putItems([
          await sides.row(
            c,
            d.path,
            sha: fetched.download.sha256,
            local: local,
            remote: sides.remoteFrom(c, d.path, fetched.download),
          ),
        ]);
        return SyncStepOutcome.done;
      });

  Future<SyncStepOutcome> _deleteRemote(SyncRunContext c, SyncDecision d) =>
      sides.guarded(() async {
        await sides.localStillAsPlanned(c, d.path);
        await _remoteStillAsPlanned(c, d);
        await c.client.delete(d.path, ifMatch: d.ifMatch);
        await store.removeItems(root, [d.path]);
        return SyncStepOutcome.done;
      });

  /// Carries out [group], decisions of one kind of [grouped], together: the
  /// trash, the index and the store are written once for all of them, not once
  /// each. Answers the outcome of each path, or the [FileSystemException] or
  /// [SyncStepFailure] that stopped it.
  Future<Map<String, Object>> applyGroup(
    SyncRunContext c,
    List<SyncDecision> group,
  ) async {
    final kind = group.first.kind;
    final outcomes = <String, Object>{};
    final agreed = <SyncItem>[];
    for (final d in group) {
      try {
        outcomes[d.path] = await sides.guarded(() async {
          if (kind == SyncActionKind.record) {
            agreed.add(await _agreed(c, d));
          } else if (kind == SyncActionKind.trashLocal) {
            await sides.localStillAsPlanned(c, d.path);
          }
          return SyncStepOutcome.done;
        });
      } on SyncStepFailure catch (failure) {
        outcomes[d.path] = failure;
      }
    }
    if (kind == SyncActionKind.record) {
      await store.putItems(agreed);
      return outcomes;
    }
    List<String> done() => [
      for (final MapEntry(key: path, value: outcome) in outcomes.entries)
        if (outcome == SyncStepOutcome.done) path,
    ];
    if (kind == SyncActionKind.trashLocal) {
      outcomes.addAll(await ops.syncTrashAll(done()));
    }
    await store.removeItems(root, done());
    return outcomes;
  }

  /// The row of a file both sides hold alike.
  Future<SyncItem> _agreed(SyncRunContext c, SyncDecision d) async {
    final local = (await sides.localStillAsPlanned(c, d.path))!;
    final sha = sides.localShaOf(c, d.path);
    final row = c.rows[d.path];
    return await sides.row(
      c,
      d.path,
      sha: sha,
      local: local,
      remote: c.remote[d.path]!,
      baseVersion: row?.baseVersion,
      pinBase: row == null || row.localSha256 != sha,
    );
  }

  Future<SyncStepOutcome> _moveRemote(SyncRunContext c, SyncDecision d) =>
      sides.guarded(() async {
        final from = d.fromPath!;
        final local = (await sides.localStillAsPlanned(c, d.path))!;
        await sides.localStillAsPlanned(c, from);
        await _remoteStillAsPlanned(c, d);
        await sides.ensureRemoteParent(c, d.path);
        try {
          await c.client.move(from, d.path);
        } on WebDavUnsupported {
          // The next run plans DELETE + PUT.
          await _without(c, 'move');
          rethrow;
        }
        await store.moveItems(root, from, d.path);
        final remote = await c.client.stat(d.path);
        if (remote == null) throw const SyncStepFailure('moved but not listed');
        final row = c.rows[from]!;
        await store.putItems([
          await sides.row(
            c,
            d.path,
            sha: row.localSha256,
            local: local,
            remote: remote,
            baseVersion: row.baseVersion,
            pinBase: false,
          ),
        ]);
        return SyncStepOutcome.done;
      });

  /// Carries out [group], the moves of all the files of a folder the plan moves
  /// whole ([SyncRunContext.remoteFolderMoves]), with one `MOVE` of the folder.
  /// Answers the outcome of each path; null when it was not moved and the files
  /// are to be moved one at a time: a side changed since the plan, or the
  /// server refused.
  ///
  /// What the server has in the folder is listed again right before, in place
  /// of a look at each file, and where it went right after, for the rows. A
  /// run that ends between the two leaves the old rows: the next one drops
  /// them and finds both sides alike in the new place.
  Future<Map<String, Object>?> moveRemoteFolder(
    SyncRunContext c,
    List<SyncDecision> group,
  ) async {
    final move = c.remoteFolderMoves.firstWhere(
      (move) => group.first.fromPath!.startsWith('${move.from}/'),
    );
    final scanner = SyncScanner(root: root, store: store);
    final local = <String, LocalFileState>{};
    final unchanged = await sides.guarded(() async {
      for (final d in group) {
        local[d.path] = (await sides.localStillAsPlanned(c, d.path))!;
        await sides.localStillAsPlanned(c, d.fromPath!);
      }
      return SyncStepOutcome.done;
    });
    if (unchanged != SyncStepOutcome.done) return null;
    try {
      final now = await scanner.scanRemote(c.client, from: move.from);
      if (now.files.length != group.length ||
          !group.every((d) => _asPlanned(c, now.files[d.fromPath], d))) {
        return null;
      }
      await sides.ensureRemoteParent(c, move.to);
      await c.client.move(move.from, move.to, collection: true);
    } on WebDavFailure catch (e) {
      if (saysNothingOfSupport(e)) rethrow;
      _log.info(
        'move: "${move.from}" not moved whole (${e.message}), moving its '
        'files one at a time',
      );
      // A lock, or a folder gone or in the way now, is of this one alone.
      if (e is! WebDavPrecondition && e is! WebDavNotFound && e.status != 423) {
        await _without(c, 'folderMove');
      }
      return null;
    }
    for (final folder in [...c.folders]) {
      if (folder == move.from || folder.startsWith('${move.from}/')) {
        c.folders
          ..remove(folder)
          ..add('${move.to}${folder.substring(move.from.length)}');
      }
    }

    var there = const <String, WebDavResource>{};
    try {
      there = (await scanner.scanRemote(c.client, from: move.to)).files;
    } on WebDavNotFound {
      _log.warning('move: "${move.to}" is not listed after the move');
    }
    final outcomes = <String, Object>{};
    final agreed = <SyncItem>[];
    for (final d in group) {
      final planned = c.remote[d.fromPath]!;
      final remote = there[d.path];
      if (remote == null) {
        // No row either way: it is found again, or sent.
        outcomes[d.path] = const SyncStepFailure('moved but not listed');
        continue;
      }
      final row = c.rows[d.fromPath]!;
      agreed.add(
        await sides.row(
          c,
          d.path,
          sha: row.localSha256,
          local: local[d.path]!,
          // One written meanwhile is not what was agreed on: with what was,
          // the next run sees it changed.
          remote:
              remote.size == planned.size && remote.modified == planned.modified
              ? remote
              : planned,
          baseVersion: row.baseVersion,
          pinBase: false,
        ),
      );
      outcomes[d.path] = SyncStepOutcome.done;
    }
    await store.putItems(agreed);
    await store.removeItems(root, [for (final d in group) d.fromPath!]);
    return outcomes;
  }

  /// Whether [now], a listing, shows the source of the move [d] as the plan saw
  /// it, with no doubt a rewrite in the same second could leave.
  bool _asPlanned(SyncRunContext c, WebDavResource? now, SyncDecision d) {
    final planned = c.remote[d.fromPath];
    return now != null &&
        planned != null &&
        now.etag == planned.etag &&
        now.size == planned.size &&
        now.modified == planned.modified &&
        !sides.unverified(c, now.modified);
  }

  /// The probe said the server has [capability]; it does not any more. The
  /// next run plans without it, until it is probed again.
  Future<void> _without(SyncRunContext c, String capability) =>
      store.setCapabilities(
        root,
        WebDavCapabilities.fromJson({
              ...c.capabilities.toJson(),
              capability: false,
            }) ??
            c.capabilities,
      );

  Future<SyncStepOutcome> _moveLocal(SyncRunContext c, SyncDecision d) =>
      sides.guarded(() async {
        final from = d.fromPath!;
        await sides.localStillAsPlanned(c, from);
        await sides.localStillAsPlanned(c, d.path);
        await ops.syncMove(from, d.path, folder: c.movedFolders[d.path]);
        await store.moveItems(root, from, d.path);
        final local = await sides.stat(d.path);
        if (local == null) throw const SyncStepFailure('moved but not on disk');
        final row = c.rows[from]!;
        await store.putItems([
          await sides.row(
            c,
            d.path,
            sha: row.localSha256,
            local: local,
            remote: c.remote[d.path]!,
            baseVersion: row.baseVersion,
            pinBase: false,
          ),
        ]);
        return SyncStepOutcome.done;
      });
}
