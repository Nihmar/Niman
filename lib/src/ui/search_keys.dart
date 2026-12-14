import 'dart:async';

import 'package:niman/src/search/search_repo.dart';

/// The frontmatter keys the library has, for the search box (#1502): a
/// `name:value` is a field filter only for one of them, so `error:404` is
/// text. Read from the index (`SearchSource.fieldKeys`, a skip scan of the
/// field index) when the screen opens, and again — at most once in
/// [throttle] — after the index changes, so a key the notes gain is a filter
/// as soon as it is in one.
final class SearchKeys {
  /// Keeps the keys of [source] up to date as [events] fire; [onChanged] is
  /// told when the set is not the one it had.
  new({
    required this.source,
    required this.events,
    required this.onChanged,
    this.throttle = const Duration(seconds: 2),
  });

  /// The search source, or null while there is none.
  final SearchSource? Function() source;

  /// The index's change events.
  final Stream<int> Function() events;

  /// Called with the new set when it changed.
  final void Function(Set<String> keys) onChanged;

  /// How long after a change the keys are read again.
  final Duration throttle;

  Set<String> _keys = const {};
  StreamSubscription<int>? _sub;
  Timer? _timer;
  bool _disposed = false;

  /// The keys read last.
  Set<String> get keys => _keys;

  /// Reads the keys now and after each change of the index.
  void start() {
    _sub ??= events().listen((_) {
      _timer ??= Timer(throttle, () {
        _timer = null;
        unawaited(refresh());
      });
    });
    unawaited(refresh());
  }

  /// Reads the keys; [onChanged] hears of them when they differ.
  Future<void> refresh() async {
    final found = await source()?.fieldKeys();
    if (found == null || _disposed) return;
    if (found.length == _keys.length && found.containsAll(_keys)) return;
    _keys = found;
    onChanged(found);
  }

  /// Stops reading.
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    unawaited(_sub?.cancel());
  }
}
