import 'dart:async';

/// The longest time [body] kept its isolate from anything else, in
/// microseconds: what a frame of the app would have waited while it ran.
///
/// A timer asks for a turn every millisecond, and the longest wait between two
/// of them is the answer. It is the measure of an operation that hands its
/// work to an isolate: the operation's own time says nothing of the screen.
Future<int> longestStallOf(Future<void> Function() body) async {
  final clock = Stopwatch()..start();
  var last = 0;
  var worst = 0;
  void turn() {
    final now = clock.elapsedMicroseconds;
    if (now - last > worst) worst = now - last;
    last = now;
  }

  final timer = Timer.periodic(const Duration(milliseconds: 1), (_) => turn());
  // A turn before it, so that the timer runs, and one after it, so that work
  // at the very end counts.
  await Future<void>.delayed(const Duration(milliseconds: 5));
  worst = 0;
  await body();
  await Future<void>.delayed(const Duration(milliseconds: 5));
  timer.cancel();
  return worst;
}
