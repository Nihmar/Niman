/// Where this device keeps the drafts of the books it edits (#1535), in
/// `<application support>/epub-drafts/`: one file a book, named by the book's
/// library and path. Device state, like the dictionary packs: never in the
/// library's folder, never synced.
///
/// A file is two lines of JSON: a header that says which book it is the
/// draft of, and the changed chapters. Every read and write runs on an
/// isolate, and a write is atomic: a temp file renamed over the old one. A
/// file that does not read — torn, or of another version — reads as no
/// draft, and is set aside under a name of its own, never deleted.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/epub/draft/epub_draft.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<String> _supportDirectory() async =>
    (await getApplicationSupportDirectory()).path;

/// The drafts of the books of this device.
final class EpubDrafts {
  /// The drafts kept in the folder [rootDir] gives: a test's own.
  const new(this.rootDir);

  /// The drafts kept in the application support folder.
  const new device() : this(_supportDirectory);

  /// The folder the drafts folder is in.
  final Future<String> Function() rootDir;

  /// The drafts folder's name.
  static const String folderName = 'epub-drafts';

  /// What a file set aside is named after.
  static const String asideMarker = '.unread-';

  static const AppLogger _log = AppLogger(name: 'epub-draft');

  /// The writes and removals of one folder, one after the other.
  static final Map<String, Future<void>> _queues = {};

  Future<String?> _folder() async {
    try {
      return p.join(await rootDir(), folderName);
    } on Object catch (error) {
      _log.warning('no folder to keep drafts in: $error');
      return null;
    }
  }

  /// The file of the draft of [path] in [root].
  static String fileNameOf(String root, String path) {
    final key = sha1.convert(utf8.encode('$root\n$path')).toString();
    return '$key.json';
  }

  /// The draft of the book [path] of the library [root]; null when there is
  /// none, or the file does not read. It waits for the writes queued before
  /// it, so a draft just written is the one read.
  Future<EpubDraft?> read(String root, String path) async {
    final folder = await _folder();
    if (folder == null) return null;
    final file = p.join(folder, fileNameOf(root, path));
    EpubDraft? found;
    await _queued(folder, () async {
      try {
        found = await Isolate.run(() => readDraftFile(file));
      } on Object catch (error) {
        _log.warning('could not read a draft: $error');
      }
    });
    return found;
  }

  /// Keeps [draft]; one with nothing in it takes the book's draft away.
  Future<void> write(EpubDraft draft) async {
    final folder = await _folder();
    if (folder == null) return;
    final file = p.join(folder, fileNameOf(draft.root, draft.path));
    await _queued(folder, () async {
      try {
        if (draft.isEmpty) {
          await Isolate.run(() => deleteDraftFile(file));
        } else {
          await Isolate.run(() => writeDraftFile(file, draft));
        }
      } on Object catch (error) {
        _log.warning('could not keep a draft: $error');
      }
    });
  }

  /// Takes the draft of the book [path] of [root] away.
  Future<void> delete(String root, String path) async {
    final folder = await _folder();
    if (folder == null) return;
    final file = p.join(folder, fileNameOf(root, path));
    await _queued(folder, () async {
      try {
        await Isolate.run(() => deleteDraftFile(file));
      } on Object catch (error) {
        _log.warning('could not drop a draft: $error');
      }
    });
  }

  /// Carries the drafts of what moved from [from] to [to] — both paths of the
  /// library [root] — a book, or a folder and the books under it.
  Future<void> moved(String root, String from, String to) async {
    final folder = await _folder();
    if (folder == null || !Directory(folder).existsSync()) return;
    await _queued(folder, () async {
      try {
        await Isolate.run(() => moveDraftFiles(folder, root, from, to));
      } on Object catch (error) {
        _log.warning('could not carry the drafts: $error');
      }
    });
  }

  /// How long a draft whose book is missing is kept: from the day it was
  /// first found missing.
  static const Duration missingFor = Duration(days: 30);

  static bool _cleaned = false;

  /// [clean], once in this run of the app.
  Future<void> cleanOnce() {
    if (_cleaned) return Future<void>.value();
    _cleaned = true;
    return clean();
  }

  /// Looks at every draft's book: a book that is not at its path is noted as
  /// missing from now, a book that is back is noted as there, and a draft
  /// whose book has been missing for [missingFor] is dropped. A library that
  /// cannot be reached — an external drive away — is no missing book, and
  /// its drafts are left as they are. A draft is never dropped for the book
  /// having left the library: a sync that replaces a file by deleting and
  /// creating it, or a book trashed and restored, must not cost what was
  /// written.
  Future<void> clean({DateTime? now}) async {
    final folder = await _folder();
    if (folder == null || !Directory(folder).existsSync()) return;
    final at = now ?? DateTime.now();
    await _queued(folder, () async {
      try {
        await Isolate.run(() => cleanDraftFiles(folder, at));
      } on Object catch (error) {
        _log.warning('could not clean the drafts: $error');
      }
    });
  }

  static Future<void> _queued(String folder, Future<void> Function() job) {
    final run = (_queues[folder] ?? Future<void>.value()).then((_) => job());
    _queues[folder] = run;
    return run;
  }
}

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
