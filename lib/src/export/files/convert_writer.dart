/// Writing one converted file whole, under a hidden name, and renaming it in
/// (#1547).
///
/// A stop, a crash or a closed app leaves the files already finished and no
/// half of one: what is written is a dotfile in the target's own folder
/// ([atomicTempPath]), flushed, then renamed. A name taken meanwhile gets the
/// next free one, and nothing is overwritten.
library;

import 'dart:io';
import 'dart:isolate';

import 'package:niman/src/core/files.dart';
import 'package:niman/src/export/files/convert_messages.dart';
import 'package:path/path.dart' as p;

/// One run's writes.
final class ConvertWriter {
  /// A writer that tells [_events] what it makes and holds.
  new(this._events);

  final SendPort _events;

  /// The folders known to be there: asked of the disk once each.
  final Set<String> _known = <String>{};

  /// The folders this run made, in the order it made them.
  final List<String> made = <String>[];

  /// Writes the file [target], filling its hidden temp with [fill], and
  /// answers the path it finally got.
  ///
  /// The folder is made now, not before: a run that writes nothing leaves
  /// none. The temp is removed whatever happens, and [fill] throwing leaves
  /// no file.
  Future<String> write(
    String target,
    Future<void> Function(String temp) fill,
  ) async {
    await _ensureFolder(p.dirname(target));
    final temp = atomicTempPath(
      File(target),
      DateTime.now().microsecondsSinceEpoch,
    );
    _events.send(ConvertTemp(temp.path));
    try {
      await fill(temp.path);
      final path = await _free(target);
      await publishTempFile(temp, path);
      return path;
    } finally {
      try {
        if (await temp.exists()) await temp.delete();
      } on FileSystemException {
        // A temp that cannot be removed is a hidden file, and the run's
        // failure is the one worth reporting.
      }
      _events.send(const ConvertTemp(null));
    }
  }

  /// [target], or the first of `name 2`, `name 3` that no entry holds.
  Future<String> _free(String target) async {
    final stem = p.withoutExtension(target);
    final extension = p.extension(target);
    var path = target;
    for (var n = 2; await _taken(path); n++) {
      path = '$stem $n$extension';
    }
    return path;
  }

  /// Whether anything at all, a dangling link included, is at [path].
  Future<bool> _taken(String path) async =>
      await FileSystemEntity.type(path, followLinks: false) !=
      FileSystemEntityType.notFound;

  Future<void> _ensureFolder(String folder) async {
    if (_known.contains(folder)) return;
    final missing = <String>[];
    for (var at = folder; !await Directory(at).exists(); at = p.dirname(at)) {
      missing.add(at);
    }
    for (final each in missing.reversed) {
      await Directory(each).create();
      made.add(each);
      _events.send(ConvertMadeFolder(each));
    }
    _known.add(folder);
  }
}

/// Copies [from] to [to] a block at a time, so a note of any size takes the
/// same memory.
///
/// Not `Stream.pipe`: a file another process has locked never completes it.
Future<void> copyBytes(String from, String to) async {
  final source = await File(from).open();
  try {
    final sink = await File(to).open(mode: FileMode.write);
    try {
      while (true) {
        final block = await source.read(_block);
        if (block.isEmpty) break;
        await sink.writeFrom(block);
      }
    } finally {
      await sink.close();
    }
  } finally {
    await source.close();
  }
}

/// How much of a file is read at once.
const int _block = 256 * 1024;

/// Removes the [folders] that are empty, the deepest first: what a run made
/// and wrote nothing into does not stay behind. A folder with anything in it
/// is left.
Future<void> removeEmptyFolders(Iterable<String> folders) async {
  final deepest = folders.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  for (final folder in deepest) {
    try {
      await Directory(folder).delete();
    } on FileSystemException {
      // Not empty, or already gone.
    }
  }
}
