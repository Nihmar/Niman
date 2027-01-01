/// What the last upkeep left settled, kept in `.history/.upkeep-done`.
///
/// Packing a note opens every object its log names, each a round trip on
/// Android, and finds nothing to do on a note unchanged since the last pass:
/// 226 notes took a phone 9 to 27 s at every open (2027-01-01). Everything
/// that changes a note's versions writes its log, so a log of the same size
/// and time is a note already done.
///
/// A cache like the index: a file that is gone or cannot be read only makes
/// the next pass go through every note.
library;

import 'dart:convert';
import 'dart:io';

import 'package:niman/src/history/history_folders.dart';
import 'package:niman/src/history/history_log.dart';
import 'package:path/path.dart' as p;

/// The notes the upkeep is done with, and when it last collected.
final class UpkeepDone {
  new _(this._before, this.collectedAt);

  /// What the last pass over the library at [root] left.
  factory read(String root) {
    try {
      final json = jsonDecode(_fileOf(root).readAsStringSync());
      if (json case {
        'collected': final int? collected,
        'notes': final Map<String, Object?> notes,
      }) {
        return UpkeepDone._(
          notes,
          collected == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(collected),
        );
      }
    } on FileSystemException {
      // None yet.
    } on FormatException {
      // Cut short by a crash.
    }
    return UpkeepDone._(const {}, null);
  }

  final Map<String, Object?> _before;
  final Map<String, String> _now = {};

  /// When the objects no log names were last collected; null when never.
  DateTime? collectedAt;

  /// Whether the note at [rel], whose log is [stamp], was done before; it
  /// then stays so.
  bool holds(String rel, String stamp) {
    if (_before[rel] != stamp) return false;
    _now[rel] = stamp;
    return true;
  }

  /// Records that nothing is left to do on [rel] while its log is [stamp].
  void add(String rel, String stamp) => _now[rel] = stamp;

  /// Writes what this pass settled for the next one. Best effort: without it
  /// the next pass does the work again.
  void write(String root) {
    try {
      _fileOf(root).writeAsStringSync(
        jsonEncode({
          'collected': collectedAt?.millisecondsSinceEpoch,
          'notes': _now,
        }),
      );
    } on FileSystemException {
      // The next pass goes through every note.
    }
  }

  static File _fileOf(String root) =>
      File(p.join(root, historyFolderName, historyUpkeepDoneFileName));
}

/// What tells one state of the log of [rel] from another: its size and time.
String logStamp(String root, String rel) {
  final stat = File(historyLogPath(root, rel)).statSync();
  return '${stat.size} ${stat.modified.millisecondsSinceEpoch}';
}
