/// How far through each book, comic and PDF of a library the reader is
/// (#1473): what the tree's rows and the Home's *Continue reading* show
/// without opening the file.
///
/// It is read off `.niman/reading.json`, where the readers write it with the
/// place, and only the rows that are drawn ask for it; nothing is scanned
/// but that one small file, on an isolate.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/reading/reading_positions.dart';

/// The progress of the library at a root, kept up to date as the readers
/// write.
final class ReadingProgress extends ChangeNotifier {
  /// The progress read from [positions], and again after each reading
  /// position written anywhere ([written]).
  new(this.positions) {
    written.addListener(_onWritten);
    unawaited(reload());
  }

  /// Bumped when a reader has written a position down: whoever shows how far
  /// a file was read reads it again.
  static final ValueNotifier<int> written = ValueNotifier<int>(0);

  /// Where the positions are kept.
  final ReadingPositions positions;

  Map<String, double> _progress = const {};
  List<ReadingEntry> _latest = const [];
  int _reads = 0;
  bool _disposed = false;

  /// How far through the file at [path] (library-relative) the reader was,
  /// 0 to 1; null when it was not read, or the reader did not say.
  double? of(String path) => _progress[path];

  /// The files read, the latest first.
  List<ReadingEntry> get latest => _latest;

  void _onWritten() => unawaited(reload());

  /// Reads the positions again.
  Future<void> reload() async {
    final read = ++_reads;
    final entries = await positions.entries();
    if (_disposed || read != _reads) return;
    _latest = entries;
    _progress = {for (final entry in entries) entry.path: ?entry.progress};
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    written.removeListener(_onWritten);
    super.dispose();
  }
}
