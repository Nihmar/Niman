/// The merges of this run of the app that kept a text twice (#1616): what the
/// screen that settles it lists beside the texts.
library;

import 'package:niman/src/whiteboard/whiteboard_merge.dart';
import 'package:path/path.dart' as p;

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

  /// This device's version.
  final String ours;

  /// The other one.
  final String theirs;

  /// The texts kept twice.
  final List<WhiteboardTextConflict> twice;
}

/// The last such merge of each whiteboard.
///
/// ponytail: in memory, so the list of what was merged goes with the app; the
/// texts to choose between are in the file and stay. Read the versions from
/// the history if the list is missed after a restart.
abstract final class WhiteboardMerges {
  static final Map<String, WhiteboardMerged> _last = {};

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
    _last[p.canonicalize(path)] = WhiteboardMerged(
      base: base,
      ours: ours,
      theirs: theirs,
      twice: result.duplicated,
    );
  }

  /// The merge of the whiteboard at [path], or null.
  static WhiteboardMerged? of(String path) => _last[p.canonicalize(path)];

  /// The texts of the whiteboard at [path] are settled.
  static void forget(String path) => _last.remove(p.canonicalize(path));
}
