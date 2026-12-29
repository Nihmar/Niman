/// The merges of this device that kept a text twice (#1616): what the screen
/// that settles it lists beside the texts.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:meta/meta.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/whiteboard/whiteboard_merge.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// The three files of a merge, and the texts it kept twice.
final class WhiteboardMerged {
  /// A merge of [ours] and [theirs] over [base].
  const new({
    required this.base,
    required this.ours,
    required this.theirs,
    required this.twice,
  });

  /// The version both sides started from.
  final String base;

  /// The merge [json] writes; null for one it does not.
  static WhiteboardMerged? _read(String json) => switch (jsonDecode(json)) {
    {
      'base': final String base,
      'ours': final String ours,
      'theirs': final String theirs,
      'twice': final List<Object?> twice,
    } =>
      WhiteboardMerged(
        base: base,
        ours: ours,
        theirs: theirs,
        twice: [
          for (final it in twice)
            if (it case {
              'node': final String node,
              'copy': final String copy,
              'text': final String text,
              'ours': final bool ours,
            })
              WhiteboardTextConflict(
                nodeId: node,
                copyId: copy,
                text: text,
                copyIsOurs: ours,
              ),
        ],
      ),
    _ => null,
  };

  String _json(String path) => jsonEncode({
    'path': path,
    'base': base,
    'ours': ours,
    'theirs': theirs,
    'twice': [
      for (final it in twice)
        {
          'node': it.nodeId,
          'copy': it.copyId,
          'text': it.text,
          'ours': it.copyIsOurs,
        },
    ],
  });

  /// This device's version.
  final String ours;

  /// The other one.
  final String theirs;

  /// The texts kept twice.
  final List<WhiteboardTextConflict> twice;
}

/// The last such merge of each whiteboard, in memory and in
/// `<application support>/whiteboard-merges/`: device state, like the drafts of
/// the books, and only a list to read. The texts to choose between are in the
/// whiteboard, and need none of it.
abstract final class WhiteboardMerges {
  static final Map<String, WhiteboardMerged> _last = {};
  static const AppLogger _log = AppLogger(name: 'whiteboard');

  /// The folder the device's state lives in; a test gives its own.
  @visibleForTesting
  static Future<String> Function() rootDir = _supportDirectory;

  static Future<String> _supportDirectory() async =>
      (await getApplicationSupportDirectory()).path;

  /// The writes, one after the other.
  static Future<void> _queue = Future.value();

  /// Completes when what was kept or forgotten so far is on disk.
  @visibleForTesting
  static Future<void> written() => _queue;

  static void _queued(Future<void> Function(String folder) job) {
    _queue = _queue.then((_) async {
      try {
        await job(p.join(await rootDir(), 'whiteboard-merges'));
      } on Object catch (error) {
        _log.warning('the list of what was merged is not on disk: $error');
      }
    });
  }

  static String _nameOf(String key) => '${sha1.convert(utf8.encode(key))}.json';

  /// Keeps what [result] made of the whiteboard at the absolute [path], when
  /// it kept a text twice.
  static void keep(
    String path,
    WhiteboardMergeResult result, {
    required String? base,
    required String ours,
    required String theirs,
  }) {
    if (base == null || result.duplicated.isEmpty) return;
    final key = p.canonicalize(path);
    final merged = _last[key] = WhiteboardMerged(
      base: base,
      ours: ours,
      theirs: theirs,
      twice: result.duplicated,
    );
    clean();
    _queued((folder) => _write(folder, key, merged));
  }

  static Future<void> _write(
    String folder,
    String key,
    WhiteboardMerged merged,
  ) => Isolate.run(() async {
    await Directory(folder).create(recursive: true);
    await writeFileAtomically(
      File(p.join(folder, _nameOf(key))),
      utf8.encode(merged._json(key)),
    );
  });

  /// Carries the lists of what moved from [from] to [to], absolute paths: a
  /// whiteboard, or a folder that may hold some.
  static void moved(String from, String to) {
    final (old, now) = (p.canonicalize(from), p.canonicalize(to));
    if (old == now) return;
    for (final key in [..._last.keys]) {
      if (_movedKey(key, old, now) case final at?) {
        _last[at] = _last.remove(key)!;
      }
    }
    _queued((folder) => _move(folder, old, now));
  }

  /// Where [key] is once [old] is [now]; null when it did not move.
  static String? _movedKey(String key, String old, String now) => key == old
      ? now
      : p.isWithin(old, key)
      ? p.join(now, p.relative(key, from: old))
      : null;

  static Future<void> _move(String folder, String old, String now) =>
      Isolate.run(() async {
        await for (final (file, json) in _files(folder)) {
          final path = json['path'];
          if (path is! String) continue;
          final at = _movedKey(path, old, now);
          if (at == null) continue;
          await writeFileAtomically(
            File(p.join(folder, _nameOf(at))),
            utf8.encode(jsonEncode({...json, 'path': at})),
          );
          await file.delete();
        }
      });

  /// Forgets the lists of the whiteboards that are no longer there.
  static void clean() => _queued((folder) async {
    final gone = await _cleanApart(folder);
    _last.removeWhere((key, _) => gone.contains(key));
  });

  static Future<Set<String>> _cleanApart(String folder) =>
      Isolate.run(() async {
        final gone = <String>{};
        await for (final (file, json) in _files(folder)) {
          final path = json['path'];
          if (path is String) {
            if (await File(path).exists()) continue;
            gone.add(path);
          }
          await file.delete();
        }
        return gone;
      });

  /// The lists in [folder] with what they hold; nothing for one that does not
  /// read.
  static Stream<(File, Map<String, Object?>)> _files(String folder) async* {
    final all = Directory(folder);
    if (!await all.exists()) return;
    for (final file in await all.list().toList()) {
      if (file is! File || p.extension(file.path) != '.json') continue;
      Object? json;
      try {
        json = jsonDecode(await file.readAsString());
      } on FormatException {
        json = null;
      }
      yield (file, json is Map<String, Object?> ? json : const {});
    }
  }

  /// The merge of the whiteboard at [path], or null.
  static Future<WhiteboardMerged?> of(String path) async {
    final key = p.canonicalize(path);
    if (_last[key] case final merged?) return merged;
    try {
      return await _readFile(
        p.join(await rootDir(), 'whiteboard-merges', _nameOf(key)),
      );
    } on Object catch (error) {
      _log.warning('the list of what was merged does not read: $error');
      return null;
    }
  }

  static Future<WhiteboardMerged?> _readFile(String path) =>
      Isolate.run(() async {
        try {
          return WhiteboardMerged._read(await File(path).readAsString());
        } on PathNotFoundException {
          return null;
        }
      });

  /// The whiteboard at [path] has no text twice any more.
  static void forget(String path) {
    final key = p.canonicalize(path);
    _last.remove(key);
    _queued((folder) async {
      try {
        await File(p.join(folder, _nameOf(key))).delete();
      } on PathNotFoundException {
        // It was never written.
      }
    });
  }

  /// Forgets what is in memory, as the app closed does.
  @visibleForTesting
  static void restart() => _last.clear();
}
