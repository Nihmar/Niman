/// The entries of an HTML page's conversion isolate (#1293, #1548): its
/// progress and its end sent to the port it is handed, heard by
/// `HtmlConversion`.
library;

import 'dart:isolate';

import 'package:niman/src/import/html/book/html_book_job.dart';
import 'package:niman/src/import/html/html_convert_failures.dart';
import 'package:niman/src/import/html/html_convert_job.dart';
import 'package:niman/src/import/html/html_memory_job.dart';

/// Converts a page into notes of the library: [convertHtml], or
/// [convertHtmlBook] for one that is a book.
Future<void> convertHtmlEntry(
  (HtmlConvertRequest request, SendPort events) message,
) {
  final (request, events) = message;
  final convert = request.page.book == null ? convertHtml : convertHtmlBook;
  return _run(
    events,
    (stopped, progress) => convert(
      request,
      stopped: stopped,
      progress: progress,
      // The main isolate says whether the moving in may start: a cancel it
      // took first says no, and one after the answer is refused there.
      mayFinish: () async {
        final reply = ReceivePort();
        events.send(('finishing', reply.sendPort));
        final go = await reply.first;
        reply.close();
        return go == true;
      },
    ),
  );
}

/// Converts a page into a note in memory: [convertHtmlInMemory].
Future<void> convertHtmlInMemoryEntry(
  (HtmlPageRequest request, SendPort events) message,
) {
  final (request, events) = message;
  return _run(
    events,
    (stopped, progress) =>
        convertHtmlInMemory(request, stopped: stopped, progress: progress),
  );
}

/// Runs [convert], its progress and its end sent to [events].
///
/// The first message hands the main isolate a port to stop it by: a `'stop'`
/// sent there is seen at the next step of the job.
Future<void> _run<T>(
  SendPort events,
  Future<T> Function(
    bool Function() stopped,
    void Function(HtmlConvertProgress progress) progress,
  )
  convert,
) async {
  var stop = false;
  final control = ReceivePort()
    ..listen((message) {
      if (message == 'stop') stop = true;
    });
  events.send(('ready', control.sendPort));
  try {
    final made = await convert(
      () => stop,
      (progress) => events.send((
        'progress',
        progress.done,
        progress.total,
        progress.what,
      )),
    );
    events.send(('done', made));
  } on HtmlConvertStopped {
    events.send(('stopped',));
  } on HtmlRefused catch (refused) {
    events.send(('refused', refused.reason.name, refused.detail));
  } on Object catch (error) {
    events.send(('failed', '$error'));
  } finally {
    control.close();
  }
}
