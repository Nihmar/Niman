/// The steps of an HTML page's conversion: where it can be stopped, and what
/// it says of how far it has got.
library;

import 'package:niman/src/import/html/html_convert_failures.dart';
import 'package:niman/src/import/html/html_convert_types.dart';

/// One conversion's steps, whatever it makes of the page.
///
/// A stop is cooperative, as the book's is (`convertEpub`): between its steps
/// — the file's reading, each picture, each note, the moving in — a job
/// awaits [step], which gives the event loop a turn and ends the job when it
/// was asked to stop.
final class HtmlJobSteps {
  /// Steps stopped when [stopped] says so, telling [progress].
  const new({this.stopped, this.progress});

  /// Whether the job was asked to stop.
  final bool Function()? stopped;

  /// Hears how far it has got.
  final void Function(HtmlConvertProgress progress)? progress;

  /// Gives the event loop a turn; throws [HtmlConvertStopped] when the job
  /// was asked to stop.
  Future<void> step() async {
    await Future<void>.delayed(Duration.zero);
    if (stopped?.call() ?? false) throw const HtmlConvertStopped();
  }

  /// Says that [done] of [total] steps are done, and what is being written.
  void report(int done, int total, String what) =>
      progress?.call((done: done, total: total, what: what));
}
