import 'package:niman/src/sync/reconcile.dart';

/// A folder whose rename on the server stands for the moves of the
/// files in it, as many as `files`.
typedef RemoteFolderMove = ({String from, String to, int files});

/// The folders that `plan` moves whole on the server: one `MOVE` of the
/// folder does what one of each file in it would.
///
/// The planner pairs single files, so a folder renamed here is a move for
/// each file under it. They are the folder's when every file the server has
/// under it (`remote`, paths) goes to the same place under one other folder,
/// which the server does not have (`folders`). A folder holding anything else
/// — a file another device added, one edited here as well as moved — is moved
/// file by file, as it always was.
///
/// `listed` says whether the scan looked at the whole of a folder: a quick
/// one did not, outside its queued paths, and there a folder may hold more
/// than was seen.
List<RemoteFolderMove> remoteFolderMoves(
  SyncPlan plan, {
  required Iterable<String> remote,
  required Set<String> folders,
  required bool Function(String folder) listed,
}) {
  // How many files each folder above two moved ones would take along.
  final moves = <(String, String), int>{};
  for (final d in plan.decisions) {
    if (d.kind != SyncActionKind.moveRemote) continue;
    var (from, to) = (d.fromPath!, d.path);
    while (_name(from) == _name(to)) {
      (from, to) = (_folder(from), _folder(to));
      if (from.isEmpty || to.isEmpty) break;
      moves.update((from, to), (n) => n + 1, ifAbsent: () => 1);
    }
  }
  moves.removeWhere((_, files) => files < 2);
  if (moves.isEmpty) return const [];

  final sources = {for (final (from, _) in moves.keys) from};
  final held = <String, int>{};
  for (final path in remote) {
    for (var up = _folder(path); up.isNotEmpty; up = _folder(up)) {
      if (sources.contains(up)) held[up] = (held[up] ?? 0) + 1;
    }
  }

  final whole = <RemoteFolderMove>[];
  // The highest folders first: one that moves takes those under it.
  final candidates = moves.entries.toList()
    ..sort((a, b) => a.key.$1.length.compareTo(b.key.$1.length));
  for (final MapEntry(key: (from, to), value: files) in candidates) {
    if (held[from] != files || folders.contains(to)) continue;
    if (!listed(from) || !listed(to)) continue;
    if (_within(from, to) || _within(to, from)) continue;
    if (whole.any((move) => _within(from, move.from))) continue;
    whole.add((from: from, to: to, files: files));
  }
  return whole;
}

String _name(String path) => path.substring(path.lastIndexOf('/') + 1);

String _folder(String path) {
  final slash = path.lastIndexOf('/');
  return slash < 0 ? '' : path.substring(0, slash);
}

bool _within(String path, String folder) =>
    path == folder || path.startsWith('$folder/');
