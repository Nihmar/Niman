import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:niman/src/core/files.dart';
import 'package:path/path.dart' as p;

/// Where the items of a library's `.trash/` came from, by the name they have
/// there: the file beside them that restores read.
///
/// The file is rewritten whole and its folder listed at every delete, which
/// in a trash nobody empties is the whole of what was ever deleted, so each
/// call does it in one isolate.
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
    return Isolate.run(() => (manifest: _read(dir), held: _held(dir)));
  }

  /// Writes that [name] was at [originalPath] until now.
  Future<void> add(String name, String originalPath) => _change(
    _dir,
    (manifest) => manifest[name] = (
      originalPath: originalPath,
      deletedAt: DateTime.now(),
    ),
  );

  /// Forgets [names].
  Future<void> remove(Iterable<String> names) {
    final gone = names.toList();
    return _change(_dir, (manifest) => gone.forEach(manifest.remove));
  }

  String get _dir => p.join(root, '.trash');

  /// Writes the manifest after [change], dropping entries whose item is no
  /// longer on disk so the file converges with `.trash/` even when something
  /// removed an item without going through the ops.
  static Future<void> _change(
    String dir,
    void Function(Map<String, TrashEntry> manifest) change,
  ) => Isolate.run(() async {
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
  });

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
