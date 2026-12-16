/// The files of the drafts, read and written here: for the isolates of
/// `EpubDrafts`, never for the UI's.
library;

import 'dart:convert';
import 'dart:io';

import 'package:niman/src/epub/draft/epub_draft.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:path/path.dart' as p;

/// Reads the draft file at [path], here. A file that does not read is set
/// aside.
EpubDraft? readDraftFile(String path) {
  final file = File(path);
  if (!file.existsSync()) return null;
  try {
    final lines = const LineSplitter().convert(file.readAsStringSync());
    if (lines.length >= 2) {
      final draft = EpubDraft.fromJson(
        jsonDecode(lines[0]),
        jsonDecode(lines[1]),
      );
      if (draft != null) return draft;
    }
  } on Object {
    // Set aside below.
  }
  _setAside(file);
  return null;
}

void _setAside(File file) {
  try {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    file.renameSync('${file.path}${EpubDrafts.asideMarker}$stamp');
  } on Object {
    // Left where it is: it is not deleted either way.
  }
}

/// Writes [draft] to [path], whole or not at all.
void writeDraftFile(String path, EpubDraft draft) {
  final file = File(path)..parent.createSync(recursive: true);
  final temp = File('$path.tmp-${DateTime.now().microsecondsSinceEpoch}');
  try {
    temp
      ..writeAsStringSync(
        '${jsonEncode(draft.headerJson())}\n${jsonEncode(draft.bodyJson())}\n',
        flush: true,
      )
      ..renameSync(file.path);
  } finally {
    if (temp.existsSync()) temp.deleteSync();
  }
}

/// Deletes the draft file at [path].
void deleteDraftFile(String path) {
  final file = File(path);
  if (file.existsSync()) file.deleteSync();
}

/// The header of the draft file [file], without its chapters; null when it
/// does not read.
Map<String, Object?>? _headerOf(File file) {
  RandomAccessFile? input;
  try {
    input = file.openSync();
    final bytes = <int>[];
    for (var b = input.readByteSync(); b >= 0 && b != 10;) {
      bytes.add(b);
      b = input.readByteSync();
    }
    final json = jsonDecode(utf8.decode(bytes));
    return json is Map ? json.cast<String, Object?>() : null;
  } on Object {
    return null;
  } finally {
    input?.closeSync();
  }
}

bool _within(String parent, String path) =>
    path == parent || p.posix.isWithin(parent, path);

/// Moves the draft files of what moved from [from] to [to], here.
void moveDraftFiles(String folder, String root, String from, String to) {
  for (final entry in Directory(folder).listSync()) {
    if (entry is! File || !entry.path.endsWith('.json')) continue;
    final header = _headerOf(entry);
    if (header == null || header['root'] != root) continue;
    final path = header['path'];
    if (path is! String || !_within(from, path)) continue;
    final draft = readDraftFile(entry.path);
    if (draft == null) continue;
    final now = path == from
        ? to
        : p.posix.join(to, p.posix.relative(path, from: from));
    writeDraftFile(
      p.join(folder, EpubDrafts.fileNameOf(root, now)),
      draft.movedTo(root, now),
    );
    entry.deleteSync();
  }
}

/// Looks at the books of the draft files of [folder] as [now]: see
/// [EpubDrafts.clean]. Here, so an isolate can run it.
void cleanDraftFiles(String folder, DateTime now) {
  for (final entry in Directory(folder).listSync()) {
    if (entry is! File || !entry.path.endsWith('.json')) continue;
    final header = _headerOf(entry);
    final root = header?['root'];
    final path = header?['path'];
    if (header == null || root is! String || path is! String) continue;
    if (!Directory(root).existsSync()) continue;
    final there = File(p.join(root, path)).existsSync();
    final since = DateTime.tryParse('${header['missingSince']}');
    if (there) {
      if (since != null) _setMissing(entry, header, null);
    } else if (since == null) {
      _setMissing(entry, header, now);
    } else if (now.difference(since) >= EpubDrafts.missingFor) {
      entry.deleteSync();
    }
  }
}

/// Rewrites the header line of the draft file [file] with `missingSince`
/// [since], or without it.
void _setMissing(File file, Map<String, Object?> header, DateTime? since) {
  final text = file.readAsStringSync();
  final line = text.indexOf('\n');
  if (line < 0) return;
  final next = {
    ...header,
    if (since != null) 'missingSince': since.toUtc().toIso8601String(),
  };
  if (since == null) next.remove('missingSince');
  final temp = File(
    '${file.path}.tmp-${DateTime.now().microsecondsSinceEpoch}',
  );
  try {
    temp
      ..writeAsStringSync(
        '${jsonEncode(next)}${text.substring(line)}',
        flush: true,
      )
      ..renameSync(file.path);
  } finally {
    if (temp.existsSync()) temp.deleteSync();
  }
}
