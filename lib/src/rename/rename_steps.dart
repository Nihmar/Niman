/// The order a plan's files are renamed in.
library;

import 'package:niman/src/rename/rename_file.dart';
import 'package:niman/src/rename/rename_plan.dart';

/// One rename: the file, and the name it takes, extension included.
typedef RenameStep = ({RenameFile file, String name});

/// The renames that take [rows] to their names, each onto a name that is free
/// by then: a file whose new name is another's old one waits for it, and of
/// files that swap their names one steps aside first.
///
/// What is inside a folder goes before the folder, so the path each file is
/// known by holds until its turn, and undone from the last to the first it
/// holds again.
List<RenameStep> renameSteps(List<RenameRow> rows) {
  final moving = [
    for (final row in rows)
      if (row.changes) row,
  ];
  int depth(RenameRow row) => '/'.allMatches(row.file.path).length;
  final byDepth = <int, List<RenameRow>>{};
  for (final row in moving) {
    (byDepth[depth(row)] ??= []).add(row);
  }
  final steps = <RenameStep>[];
  for (final level in byDepth.keys.toList()..sort((a, b) => b - a)) {
    _level(byDepth[level]!, steps);
  }
  return steps;
}

void _level(List<RenameRow> rows, List<RenameStep> steps) {
  String at(RenameFile file, String name) =>
      '${file.parent}/$name${file.extension}'.toLowerCase();
  final waiting = {for (final row in rows) at(row.file, row.file.name): row};
  for (final row in rows) {
    // The files in the way, one behind the other.
    final chain = <RenameRow>[];
    RenameRow? next = row;
    while (next != null) {
      if (waiting.remove(at(next.file, next.file.name)) == null) break;
      chain.add(next);
      next = waiting[at(next.file, next.name)];
    }
    if (chain.isEmpty) continue;
    final last = chain.last;
    final first = chain.first;
    // The last one is after the name the first still has. Its own name in
    // other letters is no such thing.
    final swaps =
        chain.length > 1 &&
        at(last.file, last.name) == at(first.file, first.file.name);
    if (swaps) {
      steps.add((
        file: first.file,
        name: '${first.file.name} ~${first.file.extension}',
      ));
    }
    for (final row in chain.reversed) {
      steps.add((file: row.file, name: '${row.name}${row.file.extension}'));
    }
  }
}
