// Timers a test fires by hand, so that nothing the Shelf's background work
// waits on is a clock.
import 'dart:async';

/// The timers the Shelf's queue and its library ask for, kept in the order
/// they were asked for; none runs until the test fires it.
final class FakeShelfTimers {
  final List<FakeShelfTimer> _timers = [];

  /// A `ShelfTimer`.
  Timer call(Duration delay, void Function() run) {
    final timer = FakeShelfTimer._(delay, run);
    _timers.add(timer);
    return timer;
  }

  /// The timers that were asked for and are neither fired nor cancelled.
  List<FakeShelfTimer> get pending => [
    for (final timer in _timers)
      if (timer.isActive) timer,
  ];

  /// The delays of [pending].
  List<Duration> get delays => [for (final timer in pending) timer.delay];

  /// Fires the oldest pending timer.
  void fireNext() => pending.first._fire();

  /// Fires every timer pending now.
  void fireAll() {
    for (final timer in pending) {
      timer._fire();
    }
  }
}

/// One timer of [FakeShelfTimers].
final class FakeShelfTimer implements Timer {
  new _(this.delay, this._run);

  /// How long it was asked to wait.
  final Duration delay;

  final void Function() _run;
  bool _active = true;
  int _ticks = 0;

  void _fire() {
    if (!_active) return;
    _active = false;
    _ticks++;
    _run();
  }

  @override
  bool get isActive => _active;

  @override
  int get tick => _ticks;

  @override
  void cancel() => _active = false;
}
