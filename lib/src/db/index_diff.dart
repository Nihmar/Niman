/// The difference between a listing of the disk and the index's rows,
/// written to the rows: what `IndexTree` does with every listing it reads.
library;

import 'package:drift/drift.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/db/index_content_store.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/index_note_content.dart';
import 'package:niman/src/db/index_scan.dart';
import 'package:niman/src/db/moved_rows.dart';

/// Writes the differences of a listing to the index's rows.
final class IndexDiff {
  /// Writes to the given database, the stems through the content store;
  /// [awaited] is `IndexTree.awaited`: a note its writer reads in a moment.
  new(this._db, this._store, {required this.awaited});

  final IndexDatabase _db;

  final IndexContentStore _store;

  /// Whether the note at a library-relative path is left to its writer.
  final bool Function(String rel) awaited;

  /// Applies the difference between the desired tree [entries] (a walk of
  /// [scope], keyed root-relative) and the current index rows [old] (scoped
  /// to [scope]), returning whether anything was written and which rels
  /// came in as content-preserving rename pairs.
  ///
  /// New paths are inserted, rows whose name, size, mtime, parent link or
  /// digest changed are updated, and gone paths are deleted through their
  /// highest gone ancestor so a removed directory takes its descendants with
  /// it. Every surviving path keeps its id, so parent links pointing into
  /// the index stay valid and only genuinely re-parented rows are updated.
  ///
  /// A vanished note whose content reappears unchanged under a new path
  /// (rename: same size, same mtime, same digest — [shas] holds the fresh
  /// digest because the path is new) is paired: the old row is repointed
  /// at the new path in place, keeping its id — and with the id its FTS,
  /// tags and links rows, which key on it.
  ///
  /// `removed` is the top-level paths actually pruned: a gone note, or a
  /// gone folder (its rows pruned whole). Renames are paired, not removed.
  ///
  /// [deferDeletes] leaves the gone rows alone and reports them through
  /// `goneLeft` instead — what a directory-at-a-time scan wants, so a note
  /// that vanished from this folder is still around to pair when a later
  /// folder turns out to be its new home (#302). [orphanLookup] is the
  /// other half: a candidate from a directory the scan has already passed,
  /// asked only when this listing has none, and expected to consume the
  /// candidate it answers with.
  ///
  /// [moved], when given, is told what each write did to the tree's rows.
  Future<
    ({
      bool wrote,
      Set<String> pairedRels,
      Set<String> removed,
      Set<String> goneLeft,
    })
  >
  applyDiff({
    required List<DiskEntry> entries,
    required Map<String, Note> old,
    required Map<String, String> shas,
    required Map<String, NoteContent> contents,
    String scope = '',
    int scopeParentId = 0,
    bool deferDeletes = false,
    Future<Note?> Function(DiskEntry entry, String sha)? orphanLookup,
    MovedRows? moved,
  }) async {
    final scopeParentRel = parentOf(scope);
    final entryRels = <String>{for (final e in entries) e.rel};
    final gone = <String>{
      for (final rel in old.keys)
        if (!entryRels.contains(rel)) rel,
    };
    final newIds = <String, int>{};
    final pairedRels = <String>{};
    final pairedOld = <String>{};
    final added = <({int id, String name})>[];
    var wrote = false;
    for (final e in entries) {
      final prev = old[e.rel];
      // A note its writer reads in a moment keeps the row it has: updated
      // here, its size and time would say the row is current while its
      // content is the text before.
      if (prev != null && !e.isDir && awaited(e.rel)) continue;
      if (prev != null) {
        final parentId = _resolveParent(
          parentOf(e.rel),
          scopeParentRel,
          scopeParentId,
          old,
          newIds,
          e.rel,
        );
        final reshaped =
            prev.parent != parentId ||
            prev.name != e.name ||
            prev.isDir != e.isDir;
        final changed =
            reshaped ||
            prev.size != e.size ||
            prev.modified != toStoredSecond(e.modified) ||
            prev.sha256 != shas[e.rel];
        if (!changed) continue;
        await (_db.update(_db.notes)..where((t) => t.path.equals(e.rel))).write(
          NotesCompanion(
            parent: Value(parentId),
            name: Value(e.name),
            nameKey: Value(nameSortKey(e.name)),
            isDir: Value(e.isDir),
            size: Value(e.size),
            modified: Value(e.modified),
            created: Value(e.created),
            sha256: Value(shas[e.rel]),
          ),
        );
        reshaped ? moved?.left() : moved?.timed(parentId);
        wrote = true;
        continue;
      }
      final parentId = _resolveParent(
        parentOf(e.rel),
        scopeParentRel,
        scopeParentId,
        old,
        newIds,
        e.rel,
      );
      final pairOld = _pairCandidate(e, shas[e.rel], old, gone, pairedOld);
      final sha = shas[e.rel];
      var pairRow = pairOld == null ? null : old[pairOld];
      // A rename whose old home a previous directory of the same scan
      // found gone (#302): the candidate lives in the scan's orphan table,
      // not in this listing's rows. It is consumed by the lookup, so two
      // entries can never pair with one row.
      if (pairRow == null && !e.isDir && sha != null && orphanLookup != null) {
        pairRow = await orphanLookup(e, sha);
      }
      if (pairRow != null) {
        // Rename with unchanged content: the old row keeps its id. A
        // non-null local, because the query builder's closure below cannot
        // see the promotion of a variable the lookup may have written.
        final pairing = pairRow;
        await (_db.update(
          _db.notes,
        )..where((t) => t.id.equals(pairing.id))).write(
          NotesCompanion(
            path: Value(e.rel),
            parent: Value(parentId),
            name: Value(e.name),
            nameKey: Value(nameSortKey(e.name)),
            isDir: const Value(false),
            size: Value(e.size),
            modified: Value(e.modified),
            created: Value(e.created),
            sha256: Value(sha),
          ),
        );
        newIds[e.rel] = pairing.id;
        pairedOld.add(pairing.path);
        await _store.replaceFileStems(pairing.id, e.name);
        // A note without a frontmatter title is searched under its filename,
        // which the rename just changed — and the contentless FTS row can
        // only be rewritten from the note's text. Leave such a pairing out
        // of [pairedRels] so the caller's content pass re-derives the row;
        // the pairing already read that text. A titled note keeps its rows:
        // its title did not move (#352).
        if (pairing.title != null) pairedRels.add(e.rel);
        moved?.left();
        wrote = true;
        continue;
      }

      final id = await _db
          .into(_db.notes)
          .insert(
            NotesCompanion.insert(
              path: e.rel,
              parent: parentId,
              name: e.name,
              nameKey: nameSortKey(e.name),
              isDir: e.isDir,
              size: e.size,
              modified: e.modified,
              created: e.created,
              sha256: Value(shas[e.rel]),
            ),
          );
      newIds[e.rel] = id;
      if (!e.isDir) added.add((id: id, name: e.name));
      moved?.added(parentId);
      wrote = true;
    }
    await _store.addFileStems(added);
    final removed = <String>{};
    final goneLeft = <String>{};
    for (final rel in gone) {
      if (gone.contains(parentOf(rel))) continue;
      if (pairedOld.contains(rel)) continue;
      // The caller prunes later: a directory-at-a-time scan keeps every
      // vanished note of this listing in its orphan table until the walk
      // has seen the whole tree, so a move into a directory it has already
      // passed can still pair (#302).
      goneLeft.add(rel);
      if (deferDeletes) continue;
      await _store.prune(rel);
      removed.add(rel);
      moved?.left();
      wrote = true;
    }
    return (
      wrote: wrote,
      pairedRels: pairedRels,
      removed: removed,
      goneLeft: goneLeft,
    );
  }

  /// The gone-path candidate for a content-preserving rename of [e]: a
  /// vanished note — not yet paired — with the same size, the same mtime
  /// and the same fresh digest as the new entry. Unique match only.
  String? _pairCandidate(
    DiskEntry e,
    String? sha,
    Map<String, Note> old,
    Set<String> gone,
    Set<String> alreadyPaired,
  ) {
    if (sha == null || e.isDir) return null;
    String? found;
    for (final goneRel in gone) {
      if (alreadyPaired.contains(goneRel)) continue;
      final row = old[goneRel];
      if (row == null || row.isDir || row.sha256 != sha) continue;
      if (row.size != e.size || row.modified != toStoredSecond(e.modified)) {
        continue;
      }
      if (found != null) return null; // ambiguous
      found = goneRel;
    }
    return found;
  }

  /// The parent id for the entry at [rel]: 0 for the walk root's parent,
  /// [scopeParentId] for the scope's parent, and the stored — or freshly
  /// inserted — id of the parent row otherwise.
  ///
  /// A parent that is neither stored nor in this batch is an index
  /// invariant violation, surfaced instead of silently re-parenting the row
  /// to the library root.
  int _resolveParent(
    String parentRel,
    String scopeParentRel,
    int scopeParentId,
    Map<String, Note> old,
    Map<String, int> newIds,
    String rel,
  ) {
    if (parentRel == scopeParentRel) return scopeParentId;
    final id = old[parentRel]?.id ?? newIds[parentRel];
    if (id == null) {
      throw StateError(
        'Index is missing the parent row "$parentRel" of "$rel"',
      );
    }
    return id;
  }
}
