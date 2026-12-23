import 'package:flutter/foundation.dart';
import 'package:niman/src/core/logging.dart';

/// What is still owed to the disk when the app ends, beside the unsaved
/// notes: written on its own time otherwise, and before the window closes or
/// the session ends when it does (`CloseGuard`, `SessionEnd`). Nothing is
/// asked for it.
abstract final class ExitWork {
  static const AppLogger _log = AppLogger(name: 'exit');
  static final Map<Object, Future<void> Function()> _works = {};

  /// Whether something is owed.
  static ValueListenable<bool> get owed => _owed;
  static final ValueNotifier<bool> _owed = ValueNotifier(false);

  /// [owner] owes [work] until it says it is [settled].
  static void owe(Object owner, Future<void> Function() work) {
    _works[owner] = work;
    _owed.value = true;
  }

  /// [owner] owes nothing more.
  static void settled(Object owner) {
    _works.remove(owner);
    _owed.value = _works.isNotEmpty;
  }

  /// Does everything that is owed; a work that fails is logged, and does not
  /// hold the app open.
  static Future<void> run() async {
    await Future.wait([
      for (final work in [..._works.values])
        work().catchError(
          (Object error) => _log.warning('exit work failed ($error)'),
        ),
    ]);
  }
}
