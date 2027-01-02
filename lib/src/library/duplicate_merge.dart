/// *Keep one* of the duplicates (#1582): every use of a copy pointed at the
/// file kept, and only then the copy to the trash. Of a book's other copies
/// too, which are the same book in another file.
library;

import 'dart:async';
import 'dart:io';

import 'package:niman/src/attachments/duplicates/duplicate_group.dart';
import 'package:niman/src/attachments/duplicates/duplicate_stop.dart';
import 'package:niman/src/attachments/duplicates/file_reads.dart';
import 'package:niman/src/attachments/duplicates/held_reads.dart';
import 'package:niman/src/attachments/duplicates/kept_instead.dart';
import 'package:niman/src/attachments/duplicates/merge_report.dart';
import 'package:niman/src/attachments/duplicates/merged_lines.dart';
import 'package:niman/src/attachments/duplicates/merged_notes.dart';
import 'package:niman/src/attachments/duplicates/merged_places.dart';
import 'package:niman/src/attachments/duplicates/merged_records.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/dao.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/library/note_op_seams.dart';
import 'package:niman/src/library/note_relocation.dart'
    show FlushOpenNotes, LinkRewriteProgress;
import 'package:niman/src/library/note_trash.dart';
import 'package:niman/src/library/note_writer.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/sync/sync_store.dart';
import 'package:path/path.dart' as p;

/// Whether something names the file at a library-relative path that is no link
/// of the index: a `<video>`, a path in a sentence. Asked once the links are
/// rewritten, before the file goes.
typedef StillNamed = Future<bool> Function(String path);

/// The merges of the duplicates of one library.
final class DuplicateMerges {
  /// The merges of the library at [root], over its operations' own parts.
  const new({
    required this.root,
    required this.dao,
    required this.resolver,
    required this.indexer,
    required this.config,
    required this.writer,
    required this.trash,
    required this.holds,
    required this.serialize,
    required this.hint,
    required this.readNote,
  });

  /// The library's absolute path.
  final String root;

  /// The library's index.
  final NoteDao dao;

  /// Resolves links against the index.
  final LinkResolver resolver;

  /// The shared indexer.
  final Indexer indexer;

  /// The library's settings.
  final LibraryConfigRepo config;

  /// The note-text write path.
  final NoteWriter writer;

  /// The library's trash.
  final NoteTrash trash;

  /// The views holding files open.
  final FileHolds holds;

  /// The op chain.
  final Serializer serialize;

  /// Where the paths changed are reported.
  final SyncHintSink hint;

  /// The text of the note at a path.
  final Future<String> Function(String path) readNote;

  /// Keeps [kept], one of [group], in the place of the others
  /// (`NoteOperations.mergeDuplicates`).
  Future<MergeReport> keep(
    DuplicateGroup group,
    String kept, {
    FlushOpenNotes? flushOpen,
    StillNamed? stillNamed,
    LinkRewriteProgress? onProgress,
    bool forGood = false,
    bool evenIfDifferent = false,
  }) async {
    final paths = {for (final file in group.files) file.path};
    if (!paths.remove(kept)) {
      throw ArgumentError.value(kept, 'kept', 'is not of the group');
    }
    final toTrash = (await config.config).trashEnabled;
    if (!toTrash && !forGood) {
      return MergeReport(
        stayed: {for (final path in paths) path: MergeStay.trashOff},
      );
    }
    // A note that will not save stops the merge with nothing done.
    await flushOpen?.call();
    return await _Merge(
      this,
      kept,
      toTrash: toTrash,
      flushOpen: flushOpen,
      stillNamed: stillNamed,
      evenIfDifferent: evenIfDifferent,
    ).run(paths, onProgress);
  }
}

/// One merge, and what is needed to take it back.
final class _Merge {
  new(
    this._of,
    this._kept, {
    required this._toTrash,
    required this._flushOpen,
    required this._stillNamed,
    required this._evenIfDifferent,
  });

  final DuplicateMerges _of;
  final String _kept;
  final bool _toTrash;
  final FlushOpenNotes? _flushOpen;
  final StillNamed? _stillNamed;

  /// Whether a copy whose content is another gives way too.
  final bool _evenIfDifferent;

  static const AppLogger _log = AppLogger(name: 'duplicates');

  /// The copies gone, by their old path: their name in the trash, null when
  /// they were deleted, and the records they left.
  final Map<String, ({String? name, CarriedRecords records})> _gone = {};
  final Map<String, MergeStay> _stayed = {};

  /// How long the texts took to be looked in for the names of the copies.
  int _lookedForMs = 0;

  late final MergedNotes _notes = MergedNotes(
    root: _of.root,
    writer: _of.writer,
    readNote: _of.readNote,
    resolver: _of.resolver,
    serialize: _of.serialize,
    hint: _of.hint,
  );
  late final MergedLines _lines = MergedLines(
    root: _of.root,
    onWritten: (path) async {
      _of.hint(path, SyncOpKind.changed);
      await _tellIndex([path]);
    },
  );
  late final MergedPlaces _places = MergedPlaces(
    root: _of.root,
    config: _of.config,
    hint: _of.hint,
  );
  late final MergedRecords _records = MergedRecords(root: _of.root);

  String _abs(String path) => p.join(_of.root, path);

  Future<MergeReport> run(
    Iterable<String> paths,
    LinkRewriteProgress? onProgress,
  ) async {
    final clock = Stopwatch()..start();
    await _of.writer.indexed;
    final rows = await _of.dao.byPaths([_kept, ...paths]);
    final copies = await _replaceable(paths, rows);
    final comparedMs = clock.elapsedMilliseconds;
    var rewrittenMs = comparedMs;
    if (copies.isNotEmpty) {
      final keptRow = rows[_kept]!;
      final instead = KeptInstead(
        kept: _kept,
        copies: copies.keys,
        resolver: _of.resolver,
        byName: !await _of.dao.stemsHeldBeyond(
          {noteStem(keptRow.name)},
          {keptRow.id},
        ),
      );
      try {
        await _rewrite(instead, rows, onProgress);
      } on Object catch (error) {
        // What was not rewritten is found below, copy by copy.
        _log.warning('the links were not all gone through: $error');
      }
      rewrittenMs = clock.elapsedMilliseconds;
      for (final MapEntry(key: copy, value: check) in copies.entries) {
        final stay = await _remove(copy, check, instead);
        if (stay != null) _stayed[copy] = stay;
      }
    }
    for (final MapEntry(key: path, value: why) in _stayed.entries) {
      _log.info('the copy "$path" stays: ${why.name}');
    }
    final rewritten = [..._notes.rewritten, ..._lines.rewritten];
    _log.info(
      'kept one of ${paths.length + 1}: compared in $comparedMs ms, links in '
      '${rewrittenMs - comparedMs} ms, ${_gone.length} taken away in '
      '${clock.elapsedMilliseconds - rewrittenMs} ms (looked for in the texts '
      'in $_lookedForMs ms)',
    );
    return MergeReport(
      trashed: _gone.keys.toList(),
      stayed: Map.unmodifiable(_stayed),
      rewritten: rewritten,
      undo: _toTrash && (_gone.isNotEmpty || rewritten.isNotEmpty)
          ? _undo
          : null,
    );
  }

  /// The copies among [paths] the file kept can stand for, and what the two
  /// were when they were compared; the others stay. They are the same as it,
  /// or, where the user asked for it, the same book in another file.
  Future<Map<String, ContentCheck>> _replaceable(
    Iterable<String> paths,
    Map<String, Note> rows,
  ) async {
    final same = <String, ContentCheck>{};
    for (final path in paths) {
      final check = rows[_kept] == null || rows[path] == null
          ? null
          : await _compared(path);
      if (check != null && check.kept != null) {
        same[path] = check;
      } else {
        _stayed[path] = MergeStay.changed;
      }
    }
    return same;
  }

  Future<ContentCheck?> _compared(String copy) async {
    try {
      final check = await readHeld<ContentCheck>(
        [_abs(_kept), _abs(copy)],
        holds: _of.holds,
        stop: DuplicateStop(),
        read: (attempt) => compareFiles(_abs(_kept), _abs(copy), stop: attempt),
      );
      if (!_evenIfDifferent || check == null || check.same) return check;
      // One file under two names: with the other gone it could be nowhere.
      if (await FileSystemEntity.identical(_abs(_kept), _abs(copy))) {
        return null;
      }
      final kept = await fileMarkOf(_abs(_kept));
      final other = await fileMarkOf(_abs(copy));
      return kept == null || other == null
          ? null
          : (same: false, kept: kept, copy: other);
    } on Object catch (error) {
      _log.warning('could not compare "$copy" with "$_kept": $error');
      return null;
    }
  }

  Future<void> _rewrite(
    KeptInstead instead,
    Map<String, Note> rows,
    LinkRewriteProgress? onProgress,
  ) async {
    // The whiteboards written since are read first: they name files too.
    await _of.indexer.refreshWhiteboards(_of.root);
    final notes = await _of.dao.referrers.pathsOf([
      for (final copy in instead.copies) rows[copy]!.id,
    ]);
    await _notes.rewrite(
      notes,
      instead,
      flushOpen: _flushOpen,
      onProgress: onProgress,
    );
    await _of.serialize<void>(() async {
      await _lines.rewrite(instead);
      await _places.rewrite(instead.copies, _kept);
    });
    // The index can have an edge its note no longer has the link of, the note
    // having been written behind it: it is read again before it is believed.
    final unchanged = notes.toSet().difference(_notes.rewritten.toSet());
    if (unchanged.isEmpty) return;
    try {
      await _of.indexer.rescanFiles(_of.root, [
        for (final path in unchanged) _abs(path),
      ]);
    } on Object catch (error) {
      _log.warning('could not read the notes left again: $error');
    }
  }

  /// Takes the copy at [path] away once nothing names it; why it stays, null
  /// when it is gone. [check] is what it and the file kept were when compared.
  Future<MergeStay?> _remove(
    String path,
    ContentCheck check,
    KeptInstead instead,
  ) async {
    if (await _isStillNamed(path)) return MergeStay.stillNamed;
    try {
      return await _of.holds.around([
        _abs(path),
      ], () => _of.serialize(() => _proveAndTake(path, check, instead)));
    } on Object catch (error) {
      _log.warning('could not take "$path" away: $error');
      return MergeStay.notTrashed;
    }
  }

  /// The proof and the move, one turn of the op chain: nothing can come to
  /// name the copy in between.
  Future<MergeStay?> _proveAndTake(
    String path,
    ContentCheck check,
    KeptInstead instead,
  ) async {
    try {
      if (await _isLinked(path, instead)) return MergeStay.linkNotRewritten;
    } on Object catch (error) {
      _log.warning('could not tell what names "$path": $error');
      return MergeStay.linkNotRewritten;
    }
    if (await fileMarkOf(_abs(_kept)) != check.kept ||
        await fileMarkOf(_abs(path)) != check.copy) {
      return MergeStay.changed;
    }
    // Changes to one file are none to another.
    if (!check.same && await _records.hasDraft(path)) return MergeStay.unsaved;
    return await _takeAway(path, same: check.same)
        ? null
        : MergeStay.notTrashed;
  }

  Future<bool> _isStillNamed(String path) async {
    final clock = Stopwatch()..start();
    try {
      return await _stillNamed?.call(path) ?? false;
    } on Object catch (error) {
      _log.warning('could not look for "$path" in the text: $error');
      return true;
    } finally {
      _lookedForMs += clock.elapsedMilliseconds;
    }
  }

  /// Whether the index, caught up with every save, has a link to [path], or
  /// a task, the Home or a setting names it.
  Future<bool> _isLinked(String path, KeptInstead instead) async {
    await _flushOpen?.call();
    await _of.writer.indexed;
    await _of.indexer.refreshWhiteboards(_of.root);
    final row = await _of.dao.find(path);
    // Without its row the index says nothing of who names it.
    if (row == null) return true;
    return (await _of.dao.referrers.pathsOf([row.id])).isNotEmpty ||
        await _places.names(path) ||
        (await _lines.named(instead)).contains(path);
  }

  Future<bool> _takeAway(String path, {required bool same}) async {
    final records = await _records.carry(path, _kept, same: same);
    String? name;
    try {
      if (_toTrash) {
        name = p.basename(await _of.trash.moveIntoTrash(path));
      } else {
        await File(_abs(path)).delete();
      }
    } on Object catch (error) {
      _log.warning('could not take "$path" away: $error');
      if (await fileMarkOf(_abs(path)) != null) {
        await _records.giveBack(records, _kept);
        return false;
      }
      // It went all the same: the trash could not write its list.
    }
    _gone[path] = (name: name, records: records);
    _of.hint(path, SyncOpKind.deleted);
    await _tellIndex([path, if (name != null) '.trash/$name']);
    return true;
  }

  /// Has the index read [paths] again. The files are as they are by then: a
  /// failure is made up for by the next scan.
  Future<void> _tellIndex(List<String> paths) async {
    try {
      await _of.indexer.applyEvents(_of.root, [...paths.map(_abs)]);
    } on Object catch (error) {
      _log.warning('could not tell the index of $paths: $error');
    }
  }

  Future<MergeUndone> _undo() async {
    final restored = <String>[];
    final lost = <String>[];
    for (final MapEntry(key: path, value: gone) in _gone.entries) {
      final name = gone.name;
      if (name == null) {
        lost.add(path);
        continue;
      }
      try {
        final row = await _of.trash.restore(name);
        restored.add(row.path);
        if (row.path == path) await _records.giveBack(gone.records, _kept);
      } on Object catch (error) {
        _log.warning('could not bring "$path" back: $error');
        lost.add(path);
      }
    }
    final copies = {..._gone.keys, ..._stayed.keys};
    final there = (await _of.dao.byPaths(copies)).keys.toSet();
    final left = await _notes.undo(there, flushOpen: _flushOpen);
    await _of.serialize<void>(() async {
      left.addAll(await _lines.undo(there));
      if (!await _places.undo(copies.difference(there), _kept)) {
        left.add(MergedPlaces.homePath);
      }
    });
    await _of.writer.indexed;
    return MergeUndone(restored: restored, lost: lost, left: left);
  }
}
