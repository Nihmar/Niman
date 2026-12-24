/// Reads what the texts of a library write before the name of a file, on a
/// background isolate (#1582).
library;

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:niman/src/attachments/unused/text_reading.dart';
import 'package:niman/src/attachments/unused/written_paths.dart';
import 'package:niman/src/library/note_trash.dart';
import 'package:niman/src/markdown/note_bytes.dart';
import 'package:path/path.dart' as p;

/// What a text writes before a name (`writtenBefore`), and the file it was;
/// no `stamp` for one that may change again without it showing.
typedef ReadPaths = ({Set<String> before, TextStamp? stamp});

/// A longer text is not read whole: it counts as one that could not be.
const int _longest = 64 << 20;

/// The paths before [name] in the texts of the library at [root] in [known],
/// each read again unless its file still is what was read; one that is gone is
/// left out. A text that cannot be read is an error.
Future<Map<String, ReadPaths>> readPaths(
  String root,
  String name,
  Map<String, ReadPaths?> known,
) {
  final stamps = {
    for (final MapEntry(:key, :value) in known.entries) key: value?.stamp,
  };
  return _merged(known, _reading(root, name, stamps));
}

Future<Map<String, ReadPaths>> _merged(
  Map<String, ReadPaths?> known,
  Future<Map<String, ReadPaths?>> reading,
) async => {
  // Null is a text that is what it was.
  for (final MapEntry(:key, :value) in (await reading).entries)
    key: ?value ?? known[key],
};

Future<Map<String, ReadPaths?>> _reading(
  String root,
  String name,
  Map<String, TextStamp?> stamps,
) => Isolate.run(() async {
  final dot = name.lastIndexOf('.');
  final stem = dot <= 0 ? null : name.substring(0, dot);
  final read = <String, ReadPaths?>{};
  for (final MapEntry(key: path, value: stamp) in stamps.entries) {
    final file = File(p.joinAll([root, ...path.split('/')]));
    final opened = DateTime.now();
    final stat = await file.stat();
    final now = (
      size: stat.size,
      modified: stat.modified.microsecondsSinceEpoch,
    );
    if (stat.type != FileSystemEntityType.notFound && now == stamp) {
      read[path] = null;
      continue;
    }
    if (stat.size > _longest) {
      throw FileSystemException('Too long to look for a path in', path);
    }
    final List<int> bytes;
    try {
      bytes = await file.readAsBytes();
    } on PathNotFoundException {
      continue;
    }
    read[path] = (
      before: writtenBefore(decodeNoteText(bytes), name: name, stem: stem),
      stamp: isSettled(stat.modified, opened) ? now : null,
    );
  }
  return read;
});

/// Where each entry of the trash of the library at [root] was, by its name
/// there; an entry of which that is not known is left out.
Future<Map<String, String>> pathsOfTrashed(String root) =>
    Isolate.run(() async {
      final file = File(p.join(root, '.trash', NoteTrash.manifestFileName));
      try {
        final json = jsonDecode(await file.readAsString());
        return {
          if (json is Map)
            for (final MapEntry(:key, :value) in json.entries)
              if (key is String && value is Map)
                if (value['originalPath'] case final String path) key: path,
        };
      } on PathNotFoundException {
        return const {};
      } on FormatException {
        return const {};
      }
    });
