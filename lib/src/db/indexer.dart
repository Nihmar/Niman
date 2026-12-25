/// The notes index: mirroring the library on disk (T-M1-07).
library;

import 'dart:async';

import 'package:drift/drift.dart';
import 'package:meta/meta.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/isolate_gauge.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/db/dao.dart';
import 'package:niman/src/db/index_change.dart';
import 'package:niman/src/db/index_content_store.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/index_move.dart';
import 'package:niman/src/db/index_note_content.dart';
import 'package:niman/src/db/index_reconcile.dart';
import 'package:niman/src/db/index_restem.dart';
import 'package:niman/src/db/index_scan.dart';
import 'package:niman/src/db/index_tree.dart';
import 'package:niman/src/db/index_work.dart';
import 'package:niman/src/db/moved_rows.dart';
import 'package:niman/src/db/read_cancel.dart';
import 'package:niman/src/db/whiteboard_link_index.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:niman/src/search/tokens/stem_languages.dart';
import 'package:niman/src/whiteboard/whiteboard_path.dart';
import 'package:path/path.dart' as p;

/// Builds and maintains the notes index so it mirrors the library on disk.
///
/// Every mutation is serialized through an internal mutex, so
/// app-originated operations and disk-originated events converge identically
/// (T-M1-07).
///
/// The work itself lives in collaborators (#51): [IndexTree] mirrors the
/// disk tree into the notes rows, [IndexContentStore] writes the
/// content-derived rows (FTS, tags, links, fields, stems), and this class
/// orchestrates the public entry points around them.
final class Indexer {
  /// Creates the indexer over the given [IndexDatabase].
  new(this._db) : _dao = NoteDao(_db), _log = const AppLogger(name: 'indexer');

  final IndexDatabase _db;

  final NoteDao _dao;

  final AppLogger _log;

  /// The content store and the tree sync, sharing this indexer's database
  /// handle and DAO. Late so one DAO instance serves all three.
  late final IndexContentStore _store = IndexContentStore(_db, _dao);
  late final IndexTree _tree = IndexTree(_db, _dao, _store);

  /// The rewrite of a folder's rows to its new path (#1063).
  late final IndexMove _move = IndexMove(_db, _dao, _store, _tree);

  /// The links, words and tags of the library's whiteboards (#1612, #1614).
  late final WhiteboardLinkIndex _whiteboards = WhiteboardLinkIndex(
    _store,
    _dao,
    _work,
  );

  /// Reads the whiteboards that wait for it, those of an index file from
  /// before they were read too, in the library at [root].
  Future<void> refreshWhiteboards(String root) async {
    await _whiteboards.ensure();
    await _readWhiteboards(root);
  }

  /// Reads the whiteboards a write has left waiting, or those at [only], once
  /// it is out of the mutex, and tells of it: *Links to this note* and the
  /// search list them. The write stands whatever comes of this.
  Future<void> _readWhiteboards(String root, {Iterable<String>? only}) =>
      _work.pass(() async {
        try {
          if (await _whiteboards.refresh(root, only: only)) {
            _changedIn(IndexChange.contents, const {});
          }
        } on Object catch (error) {
          _log.warning('whiteboards not read: $error');
        }
      });

  /// The writes of this index and its long passes, ended by [close].
  final IndexWork _work = IndexWork();

  /// The directory-at-a-time full scan (#302).
  late final IndexReconciler _scan = IndexReconciler(
    _db,
    _dao,
    _tree,
    _store,
    _work,
  );

  /// The pass that makes the stems of the notes again (#1508).
  late final IndexRestem _restem = IndexRestem(
    _db,
    _tree,
    _store,
    _work,
    () async => await beforeRestemWrite?.call(),
  );

  /// The library's languages the notes are stemmed in: those of its spell
  /// checker that have a stemmer. A note that names its own language is
  /// stemmed in that one.
  Set<StemLanguage> get stemLanguages => _store.stemLanguages;

  /// Sets the languages the notes are read with from now on, and answers
  /// whether the stems already in the index were made with other stemmers,
  /// so that [restemNotes] owes a pass. Nothing is owed when the set of
  /// stemmers is the one the index was stemmed with, or when the index holds
  /// no note yet.
  Future<bool> setStemLanguages(Set<StemLanguage> languages) {
    return _synchronized(() async {
      _store.stemLanguages = languages;
      return await _store.stemState.arm(stemSignature(languages));
    });
  }

  /// Whether a pass that makes the stems again is owed: asked, it is
  /// [restemNotes] that runs it.
  Future<bool> get restemOwed async =>
      await _synchronized(() => _store.stemState.pending) != null;

  /// Awaited between a chunk of the stem pass being read and written: where a
  /// test changes the languages, as a settings change does while a pass runs.
  @visibleForTesting
  Future<void> Function()? beforeRestemWrite;

  /// Makes the stems of every note again when [setStemLanguages] said a pass
  /// is owed, or an earlier pass did not finish: the notes are read as the
  /// content pass reads them, with [onProgress], and only the stem table is
  /// written. The index answers searches meanwhile. [stopped] ends the pass
  /// between two chunks; it resumes where it stopped, at the next call. The
  /// whiteboards, few and small, are read whole after the notes (#1614).
  Future<void> restemNotes(String root, {bool Function()? stopped}) async {
    await _work.pass(() => _restem.run(root, stopped: stopped));
    await _readWhiteboards(root);
  }

  /// The DAO over the same database, exposed for read-side callers.
  NoteDao get dao => _dao;

  /// Callback invoked after each successful index mutation, with what the
  /// change did to the tree's rows (#751): a save reindexing a note is
  /// [IndexChange.contents], a rename, a create, a pin — or a save that
  /// changed the note's title, date or pin (#760) — [IndexChange.tree].
  void Function(IndexChange change)? onChanged;

  /// The folders whose rows the change [onChanged] is hearing of moved, by
  /// row id (0 = the root), read during that call — or null when it could
  /// have moved rows anywhere.
  ///
  /// Named only when no row left its place: a reindex ([rescanFiles]), a pin
  /// ([applyFrontmatter]), a file or a folder made ([applyEvents],
  /// [resync]). A rename, a removal and a scan answer null. A tree that
  /// re-reads the folders named rather than every one it shows spends one
  /// read on a note's new title, not one per open folder (#1132), and has no
  /// row to look for among those it holds.
  Set<int>? get changedFolders => _changedFolders;
  Set<int>? _changedFolders;

  /// Tells [onChanged] of [change], which moved rows in [folders] alone.
  void _changedIn(IndexChange change, Set<int>? folders) {
    final cb = onChanged;
    if (cb == null) return;
    _changedFolders = folders;
    try {
      cb(change);
    } finally {
      _changedFolders = null;
    }
  }

  /// The parent folders of the notes at [rels], or null for too many to ask
  /// at once: then any folder may have moved.
  Future<Set<int>?> _parentsOf(List<String> rels) async {
    if (rels.length > 500) return null;
    final parent = _db.notes.parent;
    final rows =
        await (_db.selectOnly(_db.notes)
              ..addColumns([parent])
              ..where(_db.notes.path.isIn(rels)))
            .get();
    return {for (final row in rows) row.read(parent)!};
  }

  /// Callback invoked with the library-relative paths a scan or a batch
  /// pruned from the tree — a note or a folder gone from disk. Renames are
  /// paired, not pruned, so they never arrive here. Lets a caller close
  /// what it holds open on a path that no longer exists.
  void Function(Set<String> removed)? onRemoved;

  /// Called with each note a content pass reads, while it is set.
  ///
  /// Every content read reports, not only a full scan. The session sets
  /// it around a first index and clears it after, because it costs a
  /// message per note and is worth paying only when someone is looking.
  /// Forwarded to the tree sync, which owns the reads.
  set onProgress(void Function(IndexProgress)? cb) => _tree.onProgress = cb;

  /// The forwarded progress callback.
  void Function(IndexProgress)? get onProgress => _tree.onProgress;

  /// Which notes their writer reads in a moment, by library-relative path
  /// (`NoteWriter.awaits`): every entry point but [rescanFiles] — the
  /// writer's own — leaves those notes' rows as they are
  /// (`IndexTree.awaited`).
  bool Function(String rel) get awaitedByWriter => _tree.awaited;

  set awaitedByWriter(bool Function(String rel) awaited) =>
      _tree.awaited = awaited;

  /// Runs [fn] serially with every other index mutation.
  Future<T> _synchronized<T>(Future<T> Function() fn) => _work.step(fn);

  /// Whether [close] was asked for: a pass that has ended may have stopped
  /// short.
  bool get closing => _work.stopping;

  /// Runs [build], which writes to this index outside the mutex, as one of
  /// the passes [close] waits for; it asks [closing] between its writes.
  Future<void> beside(Future<void> Function() build) => _work.pass(build);

  /// Ends this indexer's work, so the database can be closed: a scan or a
  /// stem pass stops between two of its steps, the writes already asked for
  /// are made, and one asked for later throws a [StateError].
  ///
  /// What a stopped pass leaves is what a killed app leaves: the next scan,
  /// or the next stem pass, goes on from it. A step that is long is waited
  /// for up to [IndexWork.close]'s bound.
  Future<void> close() => _work.close();

  /// Rebuilds the index from a full disk scan of `root`.
  ///
  /// The index is diffed against the walk a directory at a time (#302), so
  /// every row whose path survives keeps its id (the stable id space is
  /// what the M3 `frontmatter_fields`, `note_tags` and FTS indexes key
  /// off): gone paths are deleted, new paths inserted, surviving rows
  /// updated where they actually changed. Used on first open, on the
  /// periodic rescan fallback, and for explicit re-index. Skips the write
  /// (and does not fire [onChanged]) when the index already mirrors the
  /// disk tree.
  ///
  /// It holds the mutex a directory at a time, not for the whole walk: a
  /// note made, renamed or deleted meanwhile is written at once (#697), on
  /// a phone's first index as on a million notes' rescan. Two scans still
  /// run one after the other. [close] ends it between two directories.
  Future<void> fullScan(String root) async {
    await _work.pass(() {
      final next = _scans.then(
        (_) => _scan.fullScan(
          root,
          step: _scanStep,
          onChanged: onChanged,
          onRemoved: onRemoved,
        ),
      );
      _scans = next.then<void>((_) {}, onError: (Object _) {});
      return next;
    });
    await _readWhiteboards(root);
  }

  /// The scans, one after the other: each takes the mutex a step at a
  /// time, so the mutex alone no longer keeps two apart.
  Future<void> _scans = Future<void>.value();

  /// Runs before each of a scan's steps takes the mutex — after the walk
  /// listed the directory the step writes. Tests make their writes here,
  /// where a real one lands when a listing is older than it (#697).
  @visibleForTesting
  Future<void> Function()? beforeScanStep;

  Future<T> _scanStep<T>(Future<T> Function() fn) async {
    if (beforeScanStep case final hook?) await hook();
    return await _synchronized(fn);
  }

  /// The first index of a library, the tree alone: when the index is empty,
  /// the walk's rows — paths, sizes, times, the names links resolve by —
  /// written without reading a note. Answers whether it did, in which case
  /// the content (the search body, tags, links, frontmatter, digests) is
  /// owed, and a [fullScan] builds it: it finds every note without a
  /// content row and reads it.
  ///
  /// What makes a first open wait for the tree and not for the notes: a
  /// library holding the 247 MB stress note took some eleven seconds to
  /// read on a desktop before it opened at all (`docs/records/huge-notes.md`,
  /// item 8), for rows the tree does not need. On an index that has rows a
  /// scan writes digests it read, and a row written without one would lose
  /// the digest the rename pairing keys on — so this is the empty index's
  /// alone.
  ///
  /// Throws a [StateError] when [close] ends it before the tree is whole.
  Future<bool> indexTreeFirst(String root) {
    return _synchronized(() async {
      final wrote = await _scan.treeFirst(root, onChanged: onChanged);
      await _store.dangling.flush();
      return wrote;
    });
  }

  /// Carries the folder at [fromAbs] and everything indexed under it to
  /// [toAbs], after the app has moved it on disk (#1063).
  ///
  /// The rows are rewritten in place, in one transaction, so no note is read
  /// and every note keeps its id — with its full-text row, tags and link
  /// edges, which key on it; only the notes whose links read from their own
  /// folder are read again. Answers whether it did: false when the index
  /// does not hold the folder, already holds something at the destination,
  /// or the disk does not show the move, in which case the caller hands both
  /// paths to [applyEvents], which indexes whatever it finds.
  /// [onChanged] fires once, as a tree change.
  Future<bool> relocateFolder(String root, String fromAbs, String toAbs) async {
    final carried = await _synchronized(() async {
      final from = _tree.safeRel(fromAbs, root);
      final to = _tree.safeRel(toAbs, root);
      if (from == null || to == null) return false;
      _scan.touches.add([from, to]);
      final moved = await _move.moveFolder(root, from, to);
      if (!moved) return false;
      await _store.dangling.flush();
      final cb = onChanged;
      if (cb != null) cb(IndexChange.tree);
      return true;
    });
    if (carried) await _readWhiteboards(root);
    return carried;
  }

  /// Applies a batch of changed absolute paths incrementally.
  ///
  /// The batch is reconciled in one pass: probes batched on a background
  /// isolate, changed-and-new notes read once (digest + text) in batches of
  /// a few hundred, renames-with-unchanged-content paired so the note id
  /// and its FTS/tags/links rows survive, and only then deletes applied —
  /// so a link inside the batch can resolve against notes written earlier
  /// in it. Dot components (`.trash/`, `.history/`, dotfiles) are ignored.
  /// [onChanged] fires once per call, after the writes, and only when the
  /// batch actually changed the index.
  Future<void> applyEvents(String root, List<String> paths) async {
    await _synchronized(() async {
      var wrote = false;
      final moved = MovedRows();
      final seen = <String>{};
      final absList = <String>[];
      final rels = <String>[];
      for (final abs in paths) {
        if (!seen.add(abs)) continue;
        final rel = _tree.safeRel(abs, root);
        if (rel == null) {
          _log.debug(
            'applyEvents: skip "$abs" (outside root, root itself, or hidden)',
          );
          continue;
        }
        absList.add(abs);
        rels.add(rel);
      }
      if (absList.isEmpty) return;
      // A scan between two of its directories leaves these to this write.
      _scan.touches.add(rels);

      // One probe batch for the whole event set (each stat is a FUSE round
      // trip on Android, so they must be off the UI isolate and together).
      final probes = await _tree.probeAll(absList);
      final live = <String, DiskProbe>{};
      final gone = <String>{};
      for (var i = 0; i < rels.length; i++) {
        if (probes[i].exists) {
          if (!probes[i].isDir && _tree.awaited(rels[i])) {
            _log.debug('applyEvents: "${rels[i]}" -> its writer reads it');
            continue;
          }
          live[rels[i]] = probes[i];
        } else {
          gone.add(rels[i]);
        }
      }

      // New and changed notes read once: digest + text, batched. New notes
      // are candidates for a rename pair; changed existing notes recompute
      // their content rows.
      final contents = await _tree.readBatchContents(root, live);

      // Pair renames with unchanged content: the old row keeps its id (and
      // with it its FTS/tags/links rows) and is repointed at the new path.
      final paired = await _tree.pairRenames(root, live, gone, contents);
      if (paired.isNotEmpty) moved.left();
      final pairedOld = <String>{for (final o in paired.values) o};
      // A paired note keeps its content rows only when it has a frontmatter
      // title: without one its search title is its filename, which the
      // rename just changed, and a contentless FTS row can be rewritten
      // only from the note's text. Such a pair goes through the content
      // pass below instead, from the text the pairing already read (#352).
      final pairedKeep = <String>{};
      final retitled = <NoteContent>[];
      for (final pair in paired.entries) {
        final oldRow = await _dao.find(pair.value);
        if (oldRow == null) continue;
        final probe = live[pair.key]!;
        final newParentRel = parentOf(pair.key);
        final parentId = newParentRel.isEmpty
            ? 0
            : await _tree.ensureDirChain(root, newParentRel, moved);
        await (_db.update(
          _db.notes,
        )..where((t) => t.id.equals(oldRow.id))).write(
          NotesCompanion(
            path: Value(pair.key),
            parent: Value(parentId),
            name: Value(p.basename(pair.key)),
            nameKey: Value(nameSortKey(p.basename(pair.key))),
            isDir: const Value(false),
            size: Value(probe.size),
            modified: Value(probe.modified),
            created: Value(probe.created),
          ),
        );
        await _store.replaceFileStems(oldRow.id, p.basename(pair.key));
        final content = contents[pair.key];
        if (oldRow.title != null || content == null) {
          pairedKeep.add(pair.key);
        } else {
          retitled.add(content);
        }
        wrote = true;
      }

      // Dirs resync their subtrees; files are upserted with the precomputed
      // content; vanished paths are pruned (pairs applied above count as
      // pruned and are left alone).
      final changed = <NoteContent>[];
      final removed = <String>{};
      for (final entry in live.entries) {
        if (paired.containsKey(entry.key)) continue;
        if (entry.value.isDir) {
          // A folder the index holds reports its own entries changing, and
          // each entry its own events: one level. One it does not hold is
          // new, and nothing under it is indexed. This is also what the
          // watcher's echo of the app's own folder move comes to, which
          // would otherwise walk the whole moved subtree (#1063).
          final known = await _dao.find(entry.key) != null;
          _log.debug(
            'applyEvents: "$root/${entry.key}" -> resync dir'
            '${known ? ' (one level)' : ''}',
          );
          final abs = p.join(root, entry.key);
          final synced = known
              ? await _tree.syncDirLevel(root, abs, moved)
              : await _tree.syncDirSubtree(root, abs, moved);
          wrote |= synced.wrote;
          removed.addAll(synced.removed);
        } else {
          _log.debug('applyEvents: "${entry.key}" -> upsert file');
          final result = await _tree.upsertFile(
            root,
            p.join(root, entry.key),
            entry.key,
            entry.value,
            expected: contents[entry.key],
            moved: moved,
          );
          wrote |= result.wrote;
          if (result.content != null) changed.add(result.content!);
        }
      }
      for (final rel in gone) {
        if (gone.contains(parentOf(rel))) continue;
        if (pairedOld.contains(rel)) continue;
        final deleted = await _store.prune(rel);
        if (deleted > 0) {
          _log.debug('applyEvents: pruned "$rel" ($deleted row(s))');
          removed.add(rel);
          moved.left();
        }
        wrote |= deleted > 0;
      }
      // Content rows for everything whose digest actually changed — after
      // the row writes, so links resolve against the whole batch. A rename
      // pair from above rides with them when its title is the filename
      // (see [retitled]); [pairedKeep], not every pair, is what keeps its
      // rows.
      changed.addAll(retitled);
      for (final c in changed) {
        // A new title, date or pin is drawn by the tree (#760).
        if (await _store.applyContent({c.rel: c}, paired: pairedKeep)) {
          wrote = true;
          moved.drawn();
        }
      }
      // A pair that keeps its rows still reads its links from a new folder,
      // maybe: the edges of the ones that depend on it are written again
      // (#491), from the text the pairing already read.
      final movedKept = <String, NoteContent>{
        for (final rel in pairedKeep) rel: ?contents[rel],
      };
      if (movedKept.isNotEmpty) {
        await _store.applyContent(movedKept, paired: pairedKeep);
      }
      // The notes this batch made answer the links that were waiting for
      // them (#974).
      await _store.dangling.flush();
      if (wrote) _changedIn(moved.change, moved.folders);
      if (removed.isNotEmpty) {
        final cb = onRemoved;
        if (cb != null) cb(removed);
      }
    });
    // A whiteboard made or changed, or one whose cards name what came or went
    // (#1612).
    await _readWhiteboards(root);
  }

  /// Re-indexes [paths] (absolute, files) even when their `(size, mtime)`
  /// look unchanged against the stored row: an atomic rewrite of equal
  /// size within the same second is invisible to the (size, mtime, sha)
  /// shortcut the event and full-scan paths trust. The replace runner
  /// calls this for every note it rewrote — it knows the content changed
  /// because it wrote it. [onChanged] fires after the writes, when any row
  /// changed.
  ///
  /// [known] is what the writer knows of notes it wrote, by
  /// library-relative path ([KnownContent]): taken where the file is still
  /// the one it wrote.
  ///
  /// [cancel] drops the rescan, before it starts or while it reads, and it
  /// writes nothing: a save of the note made the read obsolete, and the
  /// writer reads the note again once it is quiet. Once the rows are being
  /// written it finishes. Answers false when it was dropped.
  Future<bool> rescanFiles(
    String root,
    List<String> paths, {
    Map<String, KnownContent> known = const {},
    ReadCancel? cancel,
  }) async {
    final whiteboards = <String>[];
    final done = await _synchronized(() async {
      if (cancel?.isCancelled ?? false) return false;
      final seen = <String>{};
      final absList = <String>[];
      final rels = <String>[];
      for (final abs in paths) {
        if (!seen.add(abs)) continue;
        final rel = _tree.safeRel(abs, root);
        if (rel == null) continue;
        absList.add(abs);
        rels.add(rel);
      }
      if (absList.isEmpty) return true;
      _scan.touches.add(rels);

      final probes = await _tree.probeAll(absList);
      final live = <String, DiskProbe>{};
      for (var i = 0; i < rels.length; i++) {
        if (probes[i].exists) live[rels[i]] = probes[i];
      }
      if (live.isEmpty) return true;

      // Forced content read: the (size, mtime) shortcut must not apply.
      // Notes only, as on every other content path — this one took the
      // caller's word for it, and a `todo.txt` handed to it by the pin
      // flow was read and indexed as if it were a note.
      final readClock = Stopwatch()..start();
      final contents = await _tree.readRelContents(
        root,
        <String>[
          for (final rel in live.keys)
            if (isNoteFile(p.basename(rel))) rel,
        ],
        known: known,
        cancel: cancel,
      );
      final readMs = readClock.elapsedMilliseconds;
      if (cancel?.isCancelled ?? false) {
        _log.debug('rescan: dropped after $readMs ms of reading, saved again');
        return false;
      }
      final writeClock = Stopwatch()..start();
      var wrote = false;
      final changed = <NoteContent>[];
      for (final entry in live.entries) {
        final content = contents[entry.key];
        final probe = entry.value;
        if (content == null) {
          if (!isWhiteboardPath(entry.key)) continue;
          whiteboards.add(entry.key);
          final updated =
              await (_db.update(
                _db.notes,
              )..where((t) => t.path.equals(entry.key))).write(
                NotesCompanion(
                  size: Value(probe.size),
                  modified: Value(probe.modified),
                  created: Value(probe.created),
                  sha256: const Value(null),
                ),
              );
          wrote |= updated > 0;
          continue;
        }
        final updated =
            await (_db.update(
              _db.notes,
            )..where((t) => t.path.equals(entry.key))).write(
              NotesCompanion(
                size: Value(probe.size),
                modified: Value(probe.modified),
                created: Value(probe.created),
                sha256: Value(content.sha256),
              ),
            );
        wrote |= updated > 0;
        changed.add(content);
      }
      if (changed.isEmpty) {
        if (wrote) {
          _changedIn(IndexChange.contents, await _parentsOf(whiteboards));
        }
        return true;
      }
      // Content rows (FTS, tags, stems, links) follow the forced read; a
      // new title, date or pin among them is drawn by the tree (#760).
      final drawn = await _store.applyContent({
        for (final c in changed) c.rel: c,
      }, paired: const {});
      // A new alias answers the links waiting for it (#974).
      await _store.dangling.flush();
      // Which half of a reindex is the cost — the note's read and parse
      // on an isolate, or the rows — is what the device log of 2026-10-20
      // could not say of its 894 ms.
      _log.debug(
        'rescan: ${changed.length} note(s), read $readMs ms, '
        'rows ${writeClock.elapsedMilliseconds} ms',
      );
      if ((wrote || drawn) && onChanged != null) {
        _changedIn(
          drawn ? IndexChange.tree : IndexChange.contents,
          await _parentsOf([for (final c in changed) c.rel, ...whiteboards]),
        );
      }
      return true;
    });
    // Only those written: a save waits for no other whiteboard (#1612).
    if (whiteboards.isNotEmpty) {
      await _readWhiteboards(root, only: whiteboards);
    }
    return done;
  }

  /// Records the frontmatter [head] of the note at [rel] (library-relative)
  /// — the fields, and the title, date and pin the tree shows — without
  /// reading the note.
  ///
  /// For an edit that changed only the note's frontmatter and knows what
  /// the block now says: a pin. The rest of what the index holds of the
  /// note — its digest, its full-text row, its tags and links, its size
  /// and time — is left as it was, so the note still reads as changed to
  /// every scan, and the next reindex of it brings those up to date. On the
  /// 247 MB stress note that reindex is 15 to 34 s on a phone; the pin is
  /// on screen at once.
  Future<void> applyFrontmatter(String rel, Frontmatter? head) {
    return _synchronized(() async {
      final row = await _dao.find(rel);
      if (row == null || row.isDir || !isNoteFile(row.name)) return;
      await _db.transaction(
        () => _store.writeFields(
          row.id,
          fields: head?.fields ?? const {},
          date: head?.date,
          pinned: head?.pinned ?? false,
        ),
      );
      _changedIn(IndexChange.tree, {row.parent});
    });
  }

  /// Reconciles [abs] with disk: if it exists as a directory its own
  /// entries are compared with the index, one level and not the subtree
  /// (the watcher asks for this after a move whose destination it was not
  /// told, #1062); if it is a file it is upserted, and if it is gone its
  /// index rows are pruned. A directory the index has no row for is synced
  /// whole, as is a subfolder it has none for. Dot components are ignored.
  /// [onChanged] fires after the writes, and only when the index actually
  /// changed; [onRemoved] fires with the paths the reconcile pruned.
  Future<void> resync(String root, String abs) async {
    await _synchronized(() async {
      final rel = _tree.safeRel(abs, root);
      if (rel == null) {
        _log.debug(
          'resync: skip "$abs" (outside root, root itself, or hidden)',
        );
        return;
      }
      _scan.touches.add([rel]);
      final moved = MovedRows();
      final result = await _reconcile(root, abs, rel, 'resync', moved);
      await _store.dangling.flush();
      if (result.wrote) _changedIn(moved.change, moved.folders);
      if (result.removed.isNotEmpty) {
        final cb = onRemoved;
        if (cb != null) cb(result.removed);
      }
    });
    await _readWhiteboards(root);
  }

  /// Reconciles one absolute path against disk and the index, returning
  /// whether the index changed and the top-level paths it pruned. [tag] is
  /// the public entry point, kept in the log lines; [moved] is told what
  /// the writes did to the tree's rows.
  Future<({bool wrote, Set<String> removed})> _reconcile(
    String root,
    String abs,
    String rel,
    String tag,
    MovedRows moved,
  ) async {
    // One background-isolate probe (a FUSE stat on Android is a round trip
    // that can take seconds cold, so it must not run on the UI isolate).
    final probe = await IsolateGauge.run(
      () => probePaths(<String>[abs]).single,
      '$tag probe "$rel"',
    );
    if (probe.isDir) {
      _log.debug('$tag: "$abs" -> resync dir "$rel"');
      return await _tree.syncDirLevel(root, abs, moved);
    }
    if (probe.exists && _tree.awaited(rel)) {
      _log.debug('$tag: "$rel" -> its writer reads it');
      return (wrote: false, removed: const <String>{});
    }
    if (probe.exists) {
      _log.debug('$tag: "$abs" -> upsert file "$rel"');
      final result = await _tree.upsertFile(
        root,
        abs,
        rel,
        probe,
        moved: moved,
      );
      if (result.content case final content?
          when await _store.applyContent({rel: content}, paired: const {})) {
        moved.drawn();
      }
      return (wrote: result.wrote, removed: const <String>{});
    }
    _log.debug('$tag: "$abs" -> prune "$rel"');
    final deleted = await _store.prune(rel);
    if (deleted > 0) {
      _log.debug('$tag: pruned "$rel" ($deleted row(s))');
      moved.left();
      return (wrote: true, removed: <String>{rel});
    }
    return (wrote: false, removed: const <String>{});
  }
}
