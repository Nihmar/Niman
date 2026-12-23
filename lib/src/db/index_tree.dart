/// Disk-to-rows mirroring for the index: walks, probes and reads on one
/// side, diff/pair/upsert writes on the other. Owned by the indexer
/// facade, which orchestrates the public entry points around these calls.
library;

import 'dart:async';
import 'dart:isolate';

import 'package:drift/drift.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/isolate_gauge.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/db/dao.dart';
import 'package:niman/src/db/index_content_store.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/index_diff.dart';
import 'package:niman/src/db/index_note_content.dart';
import 'package:niman/src/db/index_scan.dart';
import 'package:niman/src/db/moved_rows.dart';
import 'package:niman/src/db/read_cancel.dart';
import 'package:path/path.dart' as p;

/// Mirrors the library tree on disk into the index rows (#51).
final class IndexTree {
  /// Creates the tree sync over the given [IndexDatabase], sharing a
  /// content store for completeness checks, stem writes and content
  /// passes.
  new(this._db, this._dao, this._store)
    : _log = const AppLogger(name: 'indexer');

  final IndexDatabase _db;

  final NoteDao _dao;

  final IndexContentStore _store;

  final AppLogger _log;

  /// The writes of a listing's differences.
  late final IndexDiff diff = IndexDiff(
    _db,
    _store,
    awaited: (rel) => awaited(rel),
  );

  /// Called with each note a content pass reads, while it is set. Kept
  /// here (not on the facade) because the reads live here; the facade
  /// forwards its own setter to this field.
  void Function(IndexProgress)? onProgress;

  /// Whether the note at a library-relative path is one whose reindex its
  /// writer has scheduled (`NoteWriter.awaits`): a note the app itself
  /// just wrote, that the writer reads into the index once it is left
  /// alone.
  ///
  /// The scans that are not the writer's leave such a note be. The watcher
  /// reports every write — the app's own too — and a note's size changes
  /// with nearly every save, so the event path read it at once: 13.5 s of
  /// the 247 MB stress note after a pin, and again 30 s later when the
  /// writer's own reindex ran (log, 2026-09-24) — the wait that reindex
  /// keeps for a note being written, undone by the watcher at every save.
  /// Should the app go before the writer reads it, the next open's scan
  /// finds the row older than the file and reads it then.
  bool Function(String rel) awaited = _none;

  static bool _none(String rel) => false;

  /// How many changed notes are read per isolate call (T-M3-03: a few
  /// hundred).
  static const _contentBatch = 200;

  /// Library-relative path of [abs], or `null` when the path is outside the
  /// library, is the library root itself, or is hidden.
  ///
  /// Slash-separated, through the same [relPath] the scan walk uses. A
  /// bare `p.relative` gives the platform separator, which on Windows had
  /// this function answering `Docs\One.md` for a note the walk had
  /// indexed as `Docs/One.md`: the same note under two paths, one row per
  /// spelling, and every lookup by the path the rest of the app builds
  /// missing the row the incremental pass had just written.
  String? safeRel(String abs, String root) {
    final rootN = p.normalize(root);
    final absN = p.normalize(abs);
    if (absN.length <= rootN.length ||
        !absN.startsWith('$rootN${p.separator}')) {
      return null;
    }
    final rel = relPath(absN, rootN);
    if (rel.isEmpty || _isHidden(rel)) return null;
    return rel;
  }

  bool _isHidden(String rel) {
    for (final part in rel.split('/')) {
      if (part.startsWith('.')) return true;
    }
    return false;
  }

  /// Walks [start] on a background isolate and replays its log lines.
  Future<List<DiskEntry>> walk(String root, String start) async {
    final scan = await IsolateGauge.run(
      () => scanTree(root, start),
      'walk "$start"',
    );
    scan.logs.forEach(_log.debug);
    return scan.entries;
  }

  /// Probes a batch of absolute paths on a background isolate.
  ///
  /// Kept as its own method (no instance members referenced) so the
  /// [Isolate.run] closure captures only the sendable path list — the
  /// indexer itself holds an unsendable future chain.
  Future<List<DiskProbe>> probeAll(List<String> absPaths) {
    final paths = List<String>.of(absPaths);
    return IsolateGauge.run(
      () => probePaths(paths),
      'probe ${paths.length} path(s)',
    );
  }

  /// Reads [rels] in batches of [_contentBatch] on the index isolate.
  ///
  /// While [onProgress] is set, the read isolate reports each note as it
  /// reaches it. The port is opened only then: a scan nobody is watching
  /// should not pay for a message per note.
  ///
  /// [known] holds what the app knows of notes it wrote itself
  /// ([KnownContent]), taken when the file is still the one written.
  ///
  /// [cancel] stops the read where it is: what was read before it stays in
  /// the answer, and the caller that cancelled knows it is not all.
  Future<Map<String, NoteContent>> readRelContents(
    String root,
    List<String> rels, {
    Map<String, KnownContent> known = const {},
    int total = 0,
    int doneBase = 0,
    ReadCancel? cancel,
  }) async {
    if (rels.isEmpty) return const {};
    final contents = <String, NoteContent>{};
    _log.debug('contents: reading ${rels.length} note(s)');
    final report = onProgress;
    // The denominator of a progress report: a directory-at-a-time scan
    // knows the library's note count once and passes it down, so the bar
    // does not reset at every folder; a one-off read reports its own size.
    final of = total > 0 ? total : rels.length;
    ReceivePort? port;
    if (report != null) {
      var done = 0;
      port = ReceivePort()
        ..listen((message) {
          done++;
          report(
            IndexProgress(
              file: message! as String,
              done: doneBase + done,
              of: of,
            ),
          );
        });
    }
    final send = port?.sendPort;
    try {
      for (var i = 0; i < rels.length; i += _contentBatch) {
        if (cancel?.isCancelled ?? false) break;
        final end = i + _contentBatch < rels.length
            ? i + _contentBatch
            : rels.length;
        final batch = rels.sublist(i, end);
        final read = await readBatchOnIsolate(
          root,
          batch,
          send,
          {for (final rel in batch) rel: ?known[rel]},
          cancel,
          _store.stemLanguages,
        );
        for (final c in read) {
          contents[c.rel] = c;
        }
      }
    } finally {
      port?.close();
    }
    return contents;
  }

  /// Reads the notes of an event batch that need content: new note files
  /// and existing notes whose `(size, mtime)` no longer proves the content
  /// unchanged — one read per note, parsed off the UI isolate.
  Future<Map<String, NoteContent>> readBatchContents(
    String root,
    Map<String, DiskProbe> live,
  ) async {
    final todo = <String>[];
    for (final entry in live.entries) {
      if (entry.value.isDir || !isNoteFile(p.basename(entry.key))) continue;
      final row = await _dao.find(entry.key);
      if (row == null ||
          row.size != entry.value.size ||
          row.modified != toStoredSecond(entry.value.modified)) {
        todo.add(entry.key);
      }
    }
    return await readRelContents(root, todo);
  }

  /// The digests for the note files in [entries].
  ///
  /// A stored digest is reused whenever the `(size, mtime)` shortcut
  /// proves the content unchanged; the rest are hashed in one batch on a
  /// background isolate. Only notes are digested — an attachment folder
  /// full of images and e-books would otherwise be read end to end on
  /// every first scan, which is what made the app freeze for seconds.
  ///
  /// [old] holds the current index rows keyed root-relative, which serves
  /// both a full scan and a subtree walk.
  /// Reads the content of the notes in [entries] whose digest cannot be
  /// reused: new notes and notes whose `(size, mtime)` differs from the
  /// stored row. One read per changed note (digest + text, parsed on the
  /// index isolate), batched a few hundred per isolate call; unchanged
  /// notes reuse their stored digest and are never read (the incremental
  /// AC). Only notes are read — an attachment folder full of images and
  /// e-books would otherwise be read end to end on every first scan,
  /// which is what made the app freeze for seconds.
  ///
  /// Returns the parsed contents and the digest map for every entry
  /// [old] is keyed root-relative, which serves both a full scan and a
  /// subtree walk. [cancel] cuts the read short ([readRelContents]).
  Future<({Map<String, NoteContent> contents, Map<String, String> shas})>
  readContents(
    String root,
    List<DiskEntry> entries,
    Map<String, Note> old, {
    bool? contentOwed,
    int progressTotal = 0,
    int doneBase = 0,
    ReadCancel? cancel,
  }) async {
    final shas = <String, String>{};
    final todo = <String>[];
    final pending = <String>{};
    final noteRels = <String>[];
    for (final e in entries) {
      if (e.isDir || !isNoteFile(e.name)) continue;
      noteRels.add(e.rel);
      final prev = old[e.rel];
      if (prev != null && awaited(e.rel)) {
        // Its writer reads it in a moment: its row stays as it is.
        final sha = prev.sha256;
        if (sha != null) shas[e.rel] = sha;
        continue;
      }
      if (prev != null &&
          prev.size == e.size &&
          prev.modified == toStoredSecond(e.modified) &&
          prev.sha256 != null) {
        shas[e.rel] = prev.sha256!;
      } else {
        todo.add(e.rel);
        pending.add(e.rel);
      }
    }
    // Notes without a content row (the v7-era index or a half-rebuilt db)
    // are read once here, so the content pass can build their rows — even
    // when their (size, mtime) did not change. Scoped to the notes of this
    // listing: a directory-at-a-time scan checks folder by folder, so a
    // million missing rows never become a list in memory (#302).
    if (contentOwed ?? !await _store.contentIndexComplete()) {
      for (final rel in await _store.missingFtsAmong(noteRels)) {
        if (pending.add(rel) && !awaited(rel)) todo.add(rel);
      }
    }
    final contents = await readRelContents(
      root,
      todo,
      total: progressTotal,
      doneBase: doneBase,
      cancel: cancel,
    );
    for (final c in contents.values) {
      shas[c.rel] = c.sha256;
    }
    return (contents: contents, shas: shas);
  }

  /// Pairs newly-appeared note files with vanished ones from the same
  /// batch when the content is provably unchanged: same size, same mtime
  /// (a rename keeps both) and — verified by the read — the same digest.
  ///
  /// Returns `newRel → oldRel`; pairs are one-to-one and unique, so a
  /// scan that moved two files onto each other's paths pairs nothing.
  ///
  /// The batch's vanished rows are read once, in chunks, and indexed by
  /// digest here. The pairing used to ask the index for one gone row per
  /// (live × gone) pair — `SELECT … WHERE path = ?` inside both loops —
  /// so a 1000-note folder move, one `applyEvents` batch, cost in the
  /// order of 10⁶ statements (#360).
  Future<Map<String, String>> pairRenames(
    String root,
    Map<String, DiskProbe> live,
    Set<String> gone,
    Map<String, NoteContent> contents,
  ) async {
    final goneRows = await _dao.byPaths(gone);
    // Candidates by digest: the digest is what proves the note is the same
    // one, so only the rows sharing a new note's digest can pair with it
    // (the size and mtime test then narrows those, as it always has).
    final byDigest = <String, List<Note>>{};
    for (final goneRel in gone) {
      final row = goneRows[goneRel];
      final digest = row?.sha256;
      if (row == null || row.isDir || digest == null) continue;
      (byDigest[digest] ??= []).add(row);
    }
    final paired = <String, String>{};
    for (final entry in live.entries) {
      final content = contents[entry.key];
      if (content == null) continue;
      final candidates = byDigest[content.sha256];
      if (candidates == null) continue;
      String? candidate;
      for (final row in candidates) {
        if (row.size != entry.value.size ||
            row.modified != toStoredSecond(entry.value.modified)) {
          continue;
        }
        if (candidate != null) {
          candidate = null; // ambiguous — pair nothing
          break;
        }
        candidate = row.path;
      }
      if (candidate != null) {
        paired[entry.key] = candidate;
        _log.debug('pair: "$candidate" -> "${entry.key}" (content unchanged)');
      }
    }
    return paired;
  }

  /// Resyncs the subtree rooted at [abs] (which exists as a directory on
  /// disk) against the index: walks the subtree, reuses unchanged digests,
  /// and applies the diff — inserts, updates and deletes — so every row
  /// whose path survives keeps its id. `removed` is the top-level paths
  /// the resync pruned.
  ///
  /// The subtree's rows and its walk are held whole, which is what a folder
  /// new to the index costs anyway. Not the library's (#1201): the library
  /// itself is synced a level at a time ([syncDirLevel]) like any folder the
  /// index holds, and resynced whole only by the full scan, a directory at a
  /// time with bounded memory (`docs/records/index-reconcile.md`).
  Future<({bool wrote, Set<String> removed})> syncDirSubtree(
    String root,
    String abs,
    MovedRows moved,
  ) async {
    final rel = relPath(abs, root);
    if (rel.isEmpty) return await syncDirLevel(root, abs, moved);
    final entries = await walk(root, abs);
    _log.debug('syncDirSubtree "$rel": ${entries.length} entr(ies)');
    final old = <String, Note>{
      for (final row in await _dao.subtreeRows(rel)) row.path: row,
    };
    return await _applyScope(root, rel, entries, old, moved);
  }

  /// Reconciles the one directory at [abs] with its rows, without
  /// descending (#1062): its entries are listed on a background isolate and
  /// compared with the rows whose parent it is. What is new is inserted,
  /// what changed is updated, what is gone is pruned (a folder with
  /// everything under it).
  ///
  /// The cost is the directory's own entries — not the library's, not the
  /// subtree's. A subfolder the index has no row for is new to it, nothing
  /// is indexed under it, and it is synced whole ([syncDirSubtree]); one it
  /// holds is left to its own events and to the full scan. A directory the
  /// index does not hold at all is synced whole too. [moved] is told what
  /// the writes did to the tree's rows.
  Future<({bool wrote, Set<String> removed})> syncDirLevel(
    String root,
    String abs,
    MovedRows moved,
  ) async {
    final rel = relPath(abs, root);
    final dirRow = rel.isEmpty ? null : await _dao.find(rel);
    if (rel.isNotEmpty && dirRow == null) {
      return await syncDirSubtree(root, abs, moved);
    }
    final listing = await IsolateGauge.run(
      () => listDirectory(root, abs),
      'list "$rel"',
    );
    listing.logs.forEach(_log.debug);
    if (listing.failed) return (wrote: false, removed: const <String>{});
    final entries = <DiskEntry>[
      if (dirRow != null)
        DiskEntry(
          rel: rel,
          name: listing.name,
          isDir: true,
          size: 0,
          modified: listing.modified,
          created: listing.created,
        ),
      ...listing.entries,
    ];
    _log.debug('syncDirLevel "$rel": ${listing.entries.length} entr(ies)');
    final old = <String, Note>{
      rel: ?dirRow,
      for (final row in await _dao.children(dirRow?.id ?? 0)) row.path: row,
    };
    var result = await _applyScope(root, rel, entries, old, moved);
    for (final entry in listing.entries) {
      if (!entry.isDir || old.containsKey(entry.rel)) continue;
      final inside = await syncDirSubtree(root, p.join(root, entry.rel), moved);
      result = (
        wrote: result.wrote || inside.wrote,
        removed: {...result.removed, ...inside.removed},
      );
    }
    return result;
  }

  /// Reads what changed among [entries], applies the diff against [old] in
  /// one transaction and writes the content rows of what was read: the part
  /// [syncDirSubtree] and [syncDirLevel] share, over [rel]'s scope.
  Future<({bool wrote, Set<String> removed})> _applyScope(
    String root,
    String rel,
    List<DiskEntry> entries,
    Map<String, Note> old,
    MovedRows moved,
  ) async {
    final read = await readContents(root, entries, old);
    var wrote = false;
    var pairedRels = const <String>{};
    var removed = const <String>{};
    await _db.transaction(() async {
      // The scope root's parent lives outside the walk, so it is resolved
      // from the index — the directory chain is ensured when the rows are
      // still missing — instead of from the batch.
      final scopeParentId = rel.isEmpty
          ? 0
          : await ensureDirChain(root, parentOf(rel), moved);
      final result = await diff.applyDiff(
        entries: entries,
        old: old,
        shas: read.shas,
        contents: read.contents,
        scope: rel,
        scopeParentId: scopeParentId,
        moved: moved,
      );
      wrote = result.wrote;
      pairedRels = result.pairedRels;
      removed = result.removed;
    });
    if (await _store.applyContent(read.contents, paired: pairedRels)) {
      moved.drawn([for (final rel in read.contents.keys) ?old[rel]?.parent]);
      wrote = true;
    }
    return (wrote: wrote, removed: removed);
  }

  /// Ensures directory rows exist for every ancestor of [dirRel] (and
  /// [dirRel] itself), returning the id of the [dirRel] row.
  Future<int> ensureDirChain(
    String root,
    String dirRel, [
    MovedRows? moved,
  ]) async {
    final segs = dirRel.isEmpty ? <String>[] : dirRel.split('/');
    // The missing rows first (index only, no disk), so the on-disk probe
    // (one FUSE round trip per path) batches into a single background
    // isolate call instead of one per ancestor on the UI isolate.
    final missing = <String>[];
    var prefix = '';
    for (final seg in segs) {
      prefix = prefix.isEmpty ? seg : '$prefix/$seg';
      if (await _dao.find(prefix) == null) missing.add(prefix);
    }
    final probes = missing.isEmpty
        ? const <DiskProbe>[]
        : await IsolateGauge.run(
            () => probePaths([for (final m in missing) p.join(root, m)]),
            'probe ${missing.length} missing parent(s)',
          );
    var probeIndex = 0;
    var currentId = 0;
    prefix = '';
    for (final seg in segs) {
      prefix = prefix.isEmpty ? seg : '$prefix/$seg';
      final row = await _dao.find(prefix);
      if (row == null) {
        final probe = probes[probeIndex++];
        moved?.added(currentId);
        currentId = await _db
            .into(_db.notes)
            .insert(
              NotesCompanion.insert(
                path: prefix,
                parent: currentId,
                name: seg,
                nameKey: nameSortKey(seg),
                isDir: true,
                size: 0,
                modified: probe.modified,
                created: probe.created,
              ),
            );
      } else {
        currentId = row.id;
      }
    }
    return currentId;
  }

  /// Inserts or updates the row for the file at [abs] (root-relative path
  /// [rel], on-disk state [probe]) and returns whether the index changed,
  /// plus the parsed content when the note's content changed (insert or
  /// digest change — the caller writes FTS/tags/links from it). The
  /// directory chain is ensured first, so a file appearing outside the
  /// app comes in with its parents.
  ///
  /// [expected] is the content already read for this rel (an event batch
  /// reads before it writes); without it a changed note is read once here
  /// (digest + text on the index isolate). Notes only, as everywhere in
  /// the content pipeline; the stored digest is reused when `(size,
  /// mtime)` prove the content unchanged, so our own save of a large note
  /// is not re-read end to end on every watcher event.
  Future<({bool wrote, NoteContent? content})> upsertFile(
    String root,
    String abs,
    String rel,
    DiskProbe probe, {
    required MovedRows moved,
    NoteContent? expected,
  }) async {
    final parentRel = parentOf(rel);
    final parentId = parentRel.isEmpty
        ? 0
        : await ensureDirChain(root, parentRel, moved);
    final existing = await _dao.find(rel);
    String? sha;
    NoteContent? content;
    if (isNoteFile(p.basename(abs))) {
      final expectedContent = expected;
      if (existing != null &&
          existing.sha256 != null &&
          existing.size == probe.size &&
          existing.modified == toStoredSecond(probe.modified)) {
        sha = existing.sha256;
      } else if (expectedContent != null) {
        sha = expectedContent.sha256;
        content = expectedContent;
      } else {
        final read = await readRelContents(root, <String>[rel]);
        content = read[rel];
        sha = content?.sha256;
      }
    }
    if (existing == null) {
      _log.debug('upsert "$rel": insert (parent "$parentRel")');
      final id = await _db
          .into(_db.notes)
          .insert(
            NotesCompanion.insert(
              path: rel,
              parent: parentId,
              name: p.basename(abs),
              nameKey: nameSortKey(p.basename(abs)),
              isDir: false,
              size: probe.size,
              modified: probe.modified,
              created: probe.created,
              sha256: Value(sha),
            ),
          );
      await _store.replaceFileStems(id, p.basename(abs));
      moved.added(parentId);
      return (wrote: true, content: content);
    }
    final reshaped =
        existing.parent != parentId ||
        existing.name != p.basename(abs) ||
        existing.isDir; // a stale directory row at a file path
    final changed =
        reshaped ||
        existing.size != probe.size ||
        existing.modified != toStoredSecond(probe.modified) ||
        existing.sha256 != sha;
    if (!changed) {
      _log.debug('upsert "$rel": unchanged');
      return (wrote: false, content: null);
    }
    _log.debug('upsert "$rel": update (parent "$parentRel")');
    await (_db.update(_db.notes)..where((t) => t.path.equals(rel))).write(
      NotesCompanion(
        parent: Value(parentId),
        name: Value(p.basename(abs)),
        nameKey: Value(nameSortKey(p.basename(abs))),
        isDir: const Value(false),
        size: Value(probe.size),
        modified: Value(probe.modified),
        created: Value(probe.created),
        sha256: Value(sha),
      ),
    );
    reshaped ? moved.left() : moved.timed(parentId);
    return (wrote: true, content: content);
  }
}
