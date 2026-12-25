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

  String get _json => jsonEncode({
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

  static void _queued(String key, Future<void> Function(File file) write) {
    _queue = _queue.then((_) async {
      try {
        await write(await _fileOf(key));
      } on Object catch (error) {
        _log.warning('the list of what was merged is not on disk: $error');
      }
    });
  }

  static Future<File> _fileOf(String key) async => File(
    p.join(
      await rootDir(),
      'whiteboard-merges',
      '${sha1.convert(utf8.encode(key))}.json',
    ),
  );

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
    _queued(key, (file) => _write(file.path, merged));
  }

  static Future<void> _write(String path, WhiteboardMerged merged) =>
      Isolate.run(() async {
        final file = File(path);
        await file.parent.create(recursive: true);
        await writeFileAtomically(file, utf8.encode(merged._json));
      });

  /// The merge of the whiteboard at [path], or null.
  static Future<WhiteboardMerged?> of(String path) async {
    final key = p.canonicalize(path);
    if (_last[key] case final merged?) return merged;
    try {
      final file = (await _fileOf(key)).path;
      return await _readFile(file);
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

  /// The texts of the whiteboard at [path] are settled.
  static void forget(String path) {
    final key = p.canonicalize(path);
    _last.remove(key);
    _queued(key, (file) async {
      try {
        await file.delete();
      } on PathNotFoundException {
        // It was never written.
      }
    });
  }

  /// Forgets what is in memory, as the app closed does.
  @visibleForTesting
  static void restart() => _last.clear();
}
