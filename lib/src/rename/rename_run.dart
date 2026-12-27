/// Many files renamed one after the other, and given back their names.
library;

import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/rename/rename_file.dart';
import 'package:niman/src/rename/rename_steps.dart';
import 'package:path/path.dart' as p;

/// Renames the entry at [path] to [name], extension included, and answers
/// where it is now. [asIs] says it is a name the entry had, not to be made
/// better.
typedef RenameEntry = Future<String> Function(
  String path,
  String name, {
  required bool asIs,
});

/// A rename of many files, and what it takes to undo it.
final class RenameRun {
  /// Renames through [_rename], which answers once the links that named the
  /// file follow it.
  new(this._rename);

  final RenameEntry _rename;

  static const AppLogger _log = AppLogger(name: 'rename');

  /// What was renamed, in order.
  final List<({String from, String to})> _done = [];

  /// Whether there is anything to undo.
  bool get canUndo => _done.isNotEmpty;

  /// How many renames [undo] has to make.
  int get undoable => _done.length;

  /// Renames [steps], telling [progress] how many files are done. [stopped]
  /// is asked between two files. Answers how many have their new name and how
  /// many could not.
  ///
  /// One that cannot be renamed does not stop the others, except the one that
  /// was to take its name.
  Future<({int renamed, int failed})> carryOut(
    List<RenameStep> steps, {
    void Function(int done)? progress,
    bool Function()? stopped,
  }) async {
    final at = <RenameFile, String>{};
    final left = <RenameFile, int>{};
    for (final step in steps) {
      left.update(step.file, (count) => count + 1, ifAbsent: () => 1);
    }
    final failed = <RenameFile>{};
    // Where a file that was to go still is.
    final held = <String>{};
    // Files that stepped aside for another: they do not stay so.
    final aside = <RenameFile>{};
    var renamed = 0;
    for (final (:file, :name) in steps) {
      if (aside.isEmpty && (stopped?.call() ?? false)) break;
      if (failed.contains(file)) continue;
      final from = at[file] ?? file.path;
      final to = resolvePath(file.parent, name);
      try {
        if (held.contains(to.toLowerCase())) {
          throw StateError('its new name is still taken');
        }
        final now = await _rename(from, name, asIs: false);
        _done.add((from: from, to: now));
        at[file] = now;
        final more = left.update(file, (count) => count - 1);
        if (more > 0) {
          aside.add(file);
        } else {
          aside.remove(file);
          renamed++;
          progress?.call(renamed);
        }
      } on Object catch (error) {
        _log.error('could not rename "$from": $error');
        failed.add(file);
        held.add(from.toLowerCase());
        if (aside.remove(file)) await _back(file, from);
      }
    }
    return (renamed: renamed, failed: failed.length);
  }

  /// Gives [file], which stepped aside to [now] for nothing, its name back.
  Future<void> _back(RenameFile file, String now) async {
    try {
      await _rename(now, p.posix.basename(file.path), asIs: true);
      _done.removeWhere((step) => step.to == now);
    } on Object catch (error) {
      _log.error('could not give "$now" its name back: $error');
    }
  }

  /// Gives the files back the names they had, from the last renamed to the
  /// first. Answers how many could not: a second call tries those again.
  Future<int> undo({void Function(int done)? progress}) async {
    final stuck = <({String from, String to})>[];
    var undone = 0;
    for (final step in _done.reversed) {
      try {
        await _rename(step.to, p.posix.basename(step.from), asIs: true);
        undone++;
        progress?.call(undone);
      } on Object catch (error) {
        _log.error('could not give "${step.to}" its name back: $error');
        stuck.insert(0, step);
      }
    }
    _done
      ..clear()
      ..addAll(stuck);
    return stuck.length;
  }
}
