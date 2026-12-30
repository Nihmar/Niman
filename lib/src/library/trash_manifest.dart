import 'dart:convert';
import 'dart:io';

import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:path/path.dart' as p;

/// Where the items of a library's `.trash/` came from, by the name they have
/// there: the file beside them that restores read.
///
/// The file is rewritten whole and its folder listed at every call, which in a
/// trash nobody empties is the whole of what was ever deleted: each call does
/// it in one isolate, and many files are one call.
final class TrashManifest {
  /// The manifest of the library at [root].
  const new(this.root);

  /// The library folder.
  final String root;

  /// Its file, in `.trash/`.
  static const fileName = '.niman-trash.json';

  /// What the manifest says, and the items that are in `.trash/`, each with
  /// whether it is a folder: one listing for all of them, rather than a stat
  /// for each.
  Future<({Map<String, TrashEntry> manifest, Map<String, bool> held})> state() {
    final dir = _dir;
    return runApart(() => (manifest: _read(dir), held: _held(dir)));
  }

  /// Moves what is at [paths] (library-relative) into `.trash/`, each under a
  /// name free there, and writes where it was; a [copy] leaves the files where
  /// they are. All of it in one isolate, with the manifest written once.
  Future<TrashTaken> take(List<String> paths, {bool copy = false}) {
    final root = this.root;
    return runApart(() => _take(root, paths, copy: copy));
  }

  /// Forgets [names].
  Future<void> remove(Iterable<String> names) {
    final gone = names.toList();
    final dir = _dir;
    return runApart(
      () => _change(dir, (manifest) => gone.forEach(manifest.remove)),
    );
  }

  /// Moves the items [names] back where they were: into the folder they were
  /// in, or the library's root when it is gone, under their own name or the
  /// first free one like it. All of it in one isolate, with the manifest
  /// written once.
  Future<TrashPutBack> putBack(List<String> names) {
    final root = this.root;
    return runApart(() => _putBack(root, names));
  }

  String get _dir => p.join(root, '.trash');

  static Future<TrashPutBack> _putBack(String root, List<String> names) async {
    final trash = p.join(root, '.trash');
    final manifest = _read(trash);
    final back = <String, ({String from, String to, bool isDir})>{};
    final failed = <String, Object>{};
    for (final name in names) {
      try {
        final entry = manifest[name];
        if (entry == null) {
          throw StateError('Not a managed trash item: "$name"');
        }
        final from = p.join(trash, name);
        final isDir = FileSystemEntity.isDirectorySync(from);
        final original = p.basename(entry.originalPath);
        var parent = parentOf(entry.originalPath);
        if (!Directory(p.join(root, parent)).existsSync()) parent = '';
        final folder = Directory(p.join(root, parent));
        final parts = splitFileName(original);
        final to = resolvePath(
          parent,
          isDir
              ? await uniqueFolderName(folder, original)
              : await uniqueFileName(folder, parts.base, parts.ext),
        );
        if (isDir) {
          Directory(from).renameSync(p.join(root, to));
        } else {
          File(from).renameSync(p.join(root, to));
        }
        back[name] = (from: entry.originalPath, to: to, isDir: isDir);
      } on Object catch (error) {
        failed[name] = error;
      }
    }
    if (back.isNotEmpty) {
      await _change(trash, (manifest) => back.keys.forEach(manifest.remove));
    }
    return (back: back, failed: failed);
  }

  static Future<TrashTaken> _take(
    String root,
    List<String> paths, {
    required bool copy,
  }) async {
    final trash = Directory(p.join(root, '.trash'))
      ..createSync(recursive: true);
    final names = <String, String>{};
    final failed = <String, Object>{};
    for (final path in paths) {
      try {
        final abs = p.join(root, path);
        final isDir = FileSystemEntity.isDirectorySync(abs);
        final parts = splitFileName(p.basename(path));
        final name = isDir
            ? await trashDirName(trash, p.basename(path))
            : await trashFileName(trash, parts.base, parts.ext);
        final to = p.join(trash.path, name);
        if (isDir) {
          Directory(abs).renameSync(to);
        } else if (copy) {
          File(abs).copySync(to);
        } else {
          File(abs).renameSync(to);
        }
        names[path] = name;
      } on Object catch (error) {
        failed[path] = error;
      }
    }
    final now = DateTime.now();
    if (names.isNotEmpty) {
      await _change(trash.path, (manifest) {
        for (final MapEntry(key: path, value: name) in names.entries) {
          manifest[name] = (originalPath: path, deletedAt: now);
        }
      });
    }
    return (names: names, failed: failed);
  }

  /// Writes the manifest after [change], dropping entries whose item is no
  /// longer on disk so the file converges with `.trash/` even when something
  /// removed an item without going through the ops.
  static Future<void> _change(
    String dir,
    void Function(Map<String, TrashEntry> manifest) change,
  ) async {
    final manifest = _read(dir);
    change(manifest);
    Directory(dir).createSync(recursive: true);
    final held = _held(dir);
    final payload = jsonEncode({
      for (final MapEntry(key: name, :value) in manifest.entries)
        if (held.containsKey(name))
          name: {
            'originalPath': value.originalPath,
            'deletedAt': value.deletedAt.millisecondsSinceEpoch,
          },
    });
    await writeFileAtomically(
      File(p.join(dir, fileName)),
      utf8.encode(payload),
    );
  }

  static Map<String, bool> _held(String dir) {
    try {
      return {
        for (final entry in Directory(dir).listSync())
          p.basename(entry.path): entry is Directory,
      };
    } on PathNotFoundException {
      return const {};
    }
  }

  /// Reads the manifest, surviving a torn or partially corrupt file: a whole
  /// file that is not a JSON object yields an empty manifest, and individual
  /// entries that do not decode are skipped, so one bad entry can never take
  /// the trash screen down.
  static Map<String, TrashEntry> _read(String dir) {
    Object? decoded;
    try {
      decoded = jsonDecode(File(p.join(dir, fileName)).readAsStringSync());
    } on PathNotFoundException {
      return {};
    } on FormatException {
      return {};
    }
    return {
      if (decoded is Map)
        for (final MapEntry(key: name, :value) in decoded.entries)
          if ((name, value) case (
            final String name,
            {
              'originalPath': final String originalPath,
              'deletedAt': final int deletedAt,
            },
          ))
            name: (
              originalPath: originalPath,
              deletedAt: DateTime.fromMillisecondsSinceEpoch(deletedAt),
            ),
    };
  }
}

/// Where an item of the trash was, library-relative, and when it was deleted.
typedef TrashEntry = ({String originalPath, DateTime deletedAt});

/// What [TrashManifest.take] did with each path: the name it has in the trash,
/// or what stopped it.
typedef TrashTaken = ({Map<String, String> names, Map<String, Object> failed});

/// What [TrashManifest.putBack] did with each item, by its name in the trash:
/// where it was, where it is now and whether it is a folder; or what stopped
/// it.
typedef TrashPutBack = ({
  Map<String, ({String from, String to, bool isDir})> back,
  Map<String, Object> failed,
});
