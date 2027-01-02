/// Reads the texts the word index does not hold, on a background isolate
/// (#1581).
library;

import 'dart:io';
import 'dart:isolate';

import 'package:niman/src/attachments/unused/name_needle.dart';
import 'package:niman/src/attachments/unused/names_in_text.dart';
import 'package:niman/src/attachments/unused/read_text.dart';
import 'package:niman/src/attachments/unused/text_names.dart';
import 'package:niman/src/attachments/unused/texts_that_name.dart';
import 'package:niman/src/library/note_trash.dart';
import 'package:niman/src/markdown/note_bytes.dart';
import 'package:niman/src/markdown/note_encoding.dart';
import 'package:path/path.dart' as p;

/// What became of the texts asked for, by library-relative path.
typedef TextsReading = ({
  /// The ones read now.
  Map<String, ReadText> read,

  /// The ones that are what they were.
  Set<String> same,

  /// The ones that could not be read, and why.
  Map<String, String> failed,
});

/// The size and the time of a file, in microseconds, when it was read.
typedef TextStamp = ({int size, int modified});

/// Reads the texts of the library at [root] in [known], each unless it still
/// is what its stamp says; one that is not there any more is left out, and so
/// is one that has not the [needle] asked for (`name_needle.dart`). Of one that
/// has it only the names around it are read.
Future<TextsReading> readTexts(
  String root,
  Map<String, TextStamp?> known, {
  NameNeedle? needle,
}) => Isolate.run(() => _read(root, known, needle));

/// Reads the texts in the trash of the library at [root], but those that
/// still are what [known] says and those without the [needle] asked for.
Future<TextsReading> readTrashedTexts(
  String root,
  Map<String, TextStamp> known, {
  NameNeedle? needle,
}) => Isolate.run(() async {
  final paths = <String>[];
  try {
    final trash = Directory(p.join(root, '.trash'));
    if (FileSystemEntityType.notFound !=
        await FileSystemEntity.type(trash.path)) {
      await for (final entry in trash.list(
        recursive: true,
        followLinks: false,
      )) {
        final name = p.basename(entry.path);
        if (entry is! File || name == NoteTrash.manifestFileName) continue;
        if (!mayNameFiles(name) && !isNoteName(name)) continue;
        paths.add(p.split(p.relative(entry.path, from: root)).join('/'));
      }
    }
  } on FileSystemException catch (e) {
    return (
      read: const <String, ReadText>{},
      same: const <String>{},
      failed: {'.trash': '$e'},
    );
  }
  return await _read(root, {
    for (final path in paths) path: known[path],
  }, needle);
});

/// Whether a change after [opened] would show in the time of a file last
/// changed at [modified]: Windows tells the second alone.
bool isSettled(DateTime modified, DateTime opened) =>
    opened.difference(modified) > const Duration(seconds: 2);

Future<TextsReading> _read(
  String root,
  Map<String, TextStamp?> known,
  NameNeedle? needle,
) async {
  final read = <String, ReadText>{};
  final same = <String>{};
  final failed = <String, String>{};
  for (final MapEntry(key: path, value: stamp) in known.entries) {
    final file = File(p.joinAll([root, ...path.split('/')]));
    try {
      final stat = await file.stat();
      if (stat.type == FileSystemEntityType.notFound) {
        // The stat says so of a file it was refused, too.
        if (await _isThere(file)) failed[path] = 'its state cannot be read';
        continue;
      }
      final modified = stat.modified.microsecondsSinceEpoch;
      if (stamp?.size == stat.size && stamp?.modified == modified) {
        same.add(path);
      } else if (needle == null || await hasNeedle(file, needle)) {
        read[path] = await _readOne(file, path, stat.size, modified, needle);
      }
    } on FileSystemException catch (e) {
      failed[path] = '$e';
    }
  }
  return (read: read, same: same, failed: failed);
}

/// Whether [file] is listed in its folder; a folder that is not there has no
/// file.
Future<bool> _isThere(File file) async {
  final folder = file.parent;
  if (!await folder.exists()) return false;
  final name = p.basename(file.path);
  return await folder
      .list(followLinks: false)
      .any((entry) => p.basename(entry.path) == name);
}

/// How much of a text is looked at together: a frontmatter, a line of data.
const int _piece = 1 << 20;

/// How much of a piece is looked at again with the next, for the links.
const int _overlap = 4096;

Future<ReadText> _readOne(
  File file,
  String path,
  int size,
  int modified,
  NameNeedle? needle,
) async {
  final opened = DateTime.now();
  final reader = TextNamesReader(needle);
  final linked = <String>{};
  final written = <String>{};
  final isTasks = keptAtTheRoot.contains(path.toLowerCase());
  final isTrashedNote = path.startsWith('.trash/') && isNoteName(path);
  var before = '';
  void add(String piece) {
    reader.add(piece);
    if (!isTasks && !isTrashedNote) return;
    final whole = before + piece;
    linked.addAll(namesUsedIn(whole));
    if (isTasks) written.addAll(namesWrittenIn(whole));
    before = whole.length <= _overlap
        ? whole
        : whole.substring(whole.length - _overlap);
  }

  if (await _isText(file, path)) {
    final piece = StringBuffer();
    await for (final part in decodeNoteTextStream(file.openRead())) {
      piece.write(part);
      if (piece.length < _piece) continue;
      add('$piece');
      piece.clear();
    }
    if (piece.isNotEmpty) add('$piece');
  }
  return ReadText(
    size: size,
    modified: modified,
    settled: isSettled(DateTime.fromMicrosecondsSinceEpoch(modified), opened),
    names: reader.names,
    linked: linked,
    written: written,
  );
}

/// Whether [file] is a text: known by its extension, or with no NUL where it
/// begins.
Future<bool> _isText(File file, String path) async {
  if (isNoteName(path) || isKnownText(path)) return true;
  final opened = await file.open();
  try {
    final start = await opened.read(8192);
    return NoteEncoding.hasWideMark(start) || !start.contains(0);
  } finally {
    await opened.close();
  }
}
