/// What a run leaves out of its plan, or does another way, before it touches
/// anything.
library;

import 'package:niman/src/core/logging.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/sync/reconcile.dart';
import 'package:niman/src/sync/server/live_files.dart';
import 'package:niman/src/sync/sync_report.dart';

const _log = AppLogger(name: 'sync');

/// [plan] without what a quick sync leaves to the next full one: local
/// trashing and moves, noted in [report].
SyncPlan withoutFullWork(SyncPlan plan, SyncReport report) {
  final kept = <SyncDecision>[];
  for (final decision in plan.decisions) {
    if (decision.kind == SyncActionKind.trashLocal ||
        decision.kind == SyncActionKind.moveLocal) {
      report.deferred.add(decision);
    } else {
      kept.add(decision);
    }
  }
  if (report.deferred.isEmpty) return plan;
  _log.info(
    'plan: quick sync leaves ${report.deferred.length} for a full '
    'sync (${report.deferred.take(3).join('; ')}'
    '${report.deferred.length > 3 ? '; …' : ''})',
  );
  return SyncPlan(kept, rowCount: plan.rowCount);
}

/// [plan] without the decisions on paths whose hints, [held], wait out their
/// backoff, noted in [report].
SyncPlan withoutHeld(SyncPlan plan, List<SyncOp> held, SyncReport report) {
  if (held.isEmpty) return plan;
  final kept = <SyncDecision>[];
  for (final decision in plan.decisions) {
    if (_heldBy(held, decision)) {
      report.waiting.add(decision);
    } else {
      kept.add(decision);
    }
  }
  if (report.waiting.isEmpty) return plan;
  _log.info(
    'plan: ${report.waiting.length} wait out their backoff '
    '(${report.waiting.take(3).join('; ')}'
    '${report.waiting.length > 3 ? '; …' : ''})',
  );
  return SyncPlan(kept, rowCount: plan.rowCount);
}

/// Whether [decision] concerns a path one of the [held] hints covers (its
/// path, its move source, or anything under either).
bool _heldBy(List<SyncOp> held, SyncDecision decision) {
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

/// [plan] with the notes open together with others left to their session
/// ([LiveFiles.decide]). [hashOf] is the SHA-256 of a file here, and [remote]
/// what the server has at a path: its mark and its ETag, null without a file.
Future<SyncPlan> withinSessions(
  SyncPlan plan,
  LiveFiles live, {
  required String? Function(String path) hashOf,
  required Future<({LiveMark? mark, String? etag})> Function(String path)
  remote,
}) async {
  final kept = <SyncDecision>[];
  var touched = false;
  for (final decision in plan.decisions) {
    final path = decision.path;
    final kind = decision.kind;
    if (!live.concerns(path) ||
        !(kind == SyncActionKind.upload ||
            kind == SyncActionKind.download ||
            kind == SyncActionKind.conflict)) {
      kept.add(decision);
      continue;
    }
    final (:mark, :etag) = await remote(path);
    final next = live.decide(path, kind, local: hashOf(path), remote: mark);
    if (next == kind) {
      kept.add(decision);
      continue;
    }
    touched = true;
    _log.debug('plan: $path is open with others: ${next?.name ?? 'waits'}');
    if (next == null) continue;
    kept.add(
      SyncDecision(
        path: path,
        kind: next,
        why: 'both are points of one live session',
        ifMatch: next == SyncActionKind.upload ? etag : null,
      ),
    );
  }
  return touched ? SyncPlan(kept, rowCount: plan.rowCount) : plan;
}

/// [plan] as it is where [readOnly] says this member may only read: what they
/// changed or deleted comes back from the server ([remoteHas]), their text
/// staying in the history, and what they added stays only here.
SyncPlan withinRights(
  SyncPlan plan, {
  required bool Function(String path) readOnly,
  required bool Function(String path) remoteHas,
}) {
  var touched = false;
  final kept = <SyncDecision>[];
  void bringBack(String path) {
    if (!remoteHas(path)) return;
    kept.add(
      SyncDecision(
        path: path,
        kind: SyncActionKind.download,
        why: 'changed here, where this member may only read',
      ),
    );
  }

  for (final decision in plan.decisions) {
    final from = decision.fromPath;
    if (!readOnly(decision.path) && (from == null || !readOnly(from))) {
      kept.add(decision);
      continue;
    }
    switch (decision.kind) {
      case SyncActionKind.upload ||
          SyncActionKind.deleteRemote ||
          SyncActionKind.conflict:
        touched = true;
        bringBack(decision.path);
      case SyncActionKind.moveRemote:
        touched = true;
        if (readOnly(from!)) bringBack(from);
      case SyncActionKind.nothing ||
          SyncActionKind.record ||
          SyncActionKind.download ||
          SyncActionKind.trashLocal ||
          SyncActionKind.dropRow ||
          SyncActionKind.hashLocal ||
          SyncActionKind.hashRemote ||
          SyncActionKind.moveLocal:
        kept.add(decision);
    }
  }
  return touched ? SyncPlan(kept, rowCount: plan.rowCount) : plan;
}
