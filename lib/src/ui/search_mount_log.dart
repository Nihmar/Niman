import 'package:niman/src/core/logging.dart';

/// What the Search screen logs about its own mount: entering the tab is
/// reported as stuttering, and the two suspects leave different traces.
/// Acquiring the source (the background isolate and a second SQLite
/// connection) shows up as milliseconds here, while the cost of building and
/// painting the screen shows up as slow frames after a mount that took no
/// time at all.
final class SearchMountLog {
  /// Starts the clock: the screen is mounting.
  new() : _since = DateTime.now();

  static const AppLogger _log = AppLogger(name: 'search.ui');

  final DateTime _since;

  int get _ms => DateTime.now().difference(_since).inMilliseconds;

  /// The mount is done.
  void mounted() => _log.debug('mount: ${_ms}ms');

  /// The source is in. Near zero means the session had it already (the shell
  /// warms it after a library opens); anything larger is this tab paying for
  /// the background connection on the frame that animates it in.
  void sourceReady() => _log.info('source ready ${_ms}ms after mount');

  /// The source is applied.
  void sourceApplied() => _log.debug('source applied ${_ms}ms after mount');
}
