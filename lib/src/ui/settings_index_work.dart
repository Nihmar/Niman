import 'package:flutter/widgets.dart';
import 'package:niman/src/library/session.dart';

/// The readings of the notes into the index that are running, by library and
/// row (#493). They outlive the page that started them: back on it, its row
/// still says so and cannot be tapped.
final class SettingsIndexWork extends ChangeNotifier {
  new _();

  /// The app's own.
  static final SettingsIndexWork shared = SettingsIndexWork._();

  final Set<(LibrarySession, Key)> _running = {};

  /// Whether the [row] of [library] is at work.
  bool runs(LibrarySession library, Key row) =>
      _running.contains((library, row));

  /// Runs [work] as that of the [row] of [library].
  Future<void> run(
    LibrarySession library,
    Key row,
    Future<void> Function() work,
  ) async {
    if (!_running.add((library, row))) return;
    notifyListeners();
    try {
      await work();
    } finally {
      _running.remove((library, row));
      notifyListeners();
    }
  }
}
