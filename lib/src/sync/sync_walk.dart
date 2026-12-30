import 'dart:async';

/// Visits [start] and whatever each visit answers, [limit] at a time at most,
/// in no order: the round trips of a walk whose steps do not depend on each
/// other overlap instead of adding up.
///
/// The first visit that throws ends the walk: no other starts, those going
/// are waited for, and the error is thrown. So a walk either reached
/// everything or failed, and nothing of it is still running.
Future<void> walkOverlapping<T>(
  Iterable<T> start,
  Future<Iterable<T>> Function(T step) visit, {
  required int limit,
}) async {
  assert(limit >= 1, 'a walk needs at least one step at a time');
  final queue = [...start];
  final running = <Future<void>>{};
  ({Object error, StackTrace stack})? failed;

  Future<void> step(T next) async {
    try {
      queue.addAll(await visit(next));
    } on Object catch (error, stack) {
      failed ??= (error: error, stack: stack);
    }
  }

  while (true) {
    while (failed == null && queue.isNotEmpty && running.length < limit) {
      final task = step(queue.removeLast());
      running.add(task);
      unawaited(task.whenComplete(() => running.remove(task)));
    }
    if (running.isEmpty) break;
    await Future.any(running.toList());
  }
  if (failed case final failure?) {
    Error.throwWithStackTrace(failure.error, failure.stack);
  }
}
