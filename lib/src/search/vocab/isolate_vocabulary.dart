/// Vocabulary questions answered on an isolate of their own (#1503, #1504).
library;

import 'dart:async';
import 'dart:isolate';

import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/core/sealed/device_folders.dart';
import 'package:niman/src/search/vocab/vocabulary_cancelled.dart';
import 'package:niman/src/search/vocab/vocabulary_job.dart';
import 'package:niman/src/search/vocab/vocabulary_request.dart';
import 'package:niman/src/search/vocab/vocabulary_runner.dart';
import 'package:sqlite3/sqlite3.dart' show OpenMode, sqlite3;

/// Answers on an isolate per question, each with its own read-only
/// connection to the index file at [indexPath].
///
/// A question the typist has moved on from is cancelled: the answer is
/// dropped at once, and the walk, which goes by slices of the term range,
/// stops at the end of its slice. The isolate is not killed: a killed
/// isolate leaves its connection open until the process ends.
final class IsolateVocabulary implements VocabularyRunner {
  /// Questions about the index at [indexPath].
  const new(this.indexPath);

  /// The library's index file.
  final String indexPath;

  @override
  VocabularyJob<T> start<T>(VocabularyRequest<T> request) {
    final messages = ReceivePort();
    final done = Completer<T>();
    // Dropped answers are not errors nobody handled.
    unawaited(done.future.then<void>((_) {}, onError: (_) {}));
    SendPort? worker;
    var cancelled = false;

    void drop() {
      messages.close();
      if (!done.isCompleted) done.completeError(const VocabularyCancelled());
    }

    messages.listen((message) {
      if (message is SendPort) {
        // The worker's way in: the first thing it says.
        worker = message;
        if (cancelled) message.send(_cancel);
      } else if (message is List && message.length == 2) {
        messages.close();
        if (done.isCompleted) return;
        if (message[0] == _ok) {
          done.complete(message[1] as T);
        } else if (message[0] == _stopped) {
          done.completeError(const VocabularyCancelled());
        } else {
          done.completeError(StateError('${message[1]}'));
        }
      } else {
        // The isolate ended with nothing to say.
        drop();
      }
    });
    unawaited(
      Isolate.spawn<(SendPort, String, VocabularyRequest<Object?>)>(
        inApart(_answer),
        (messages.sendPort, indexPath, request),
        onExit: messages.sendPort,
      ).then<void>(
        (_) {},
        onError: (Object e) {
          messages.close();
          if (!done.isCompleted) done.completeError(StateError('$e'));
        },
      ),
    );
    return VocabularyJob<T>(
      done.future,
      onCancel: () {
        cancelled = true;
        worker?.send(_cancel);
        drop();
      },
    );
  }
}

const String _ok = 'ok';
const String _failed = 'failed';
const String _stopped = 'stopped';
const String _cancel = 'cancel';

Future<void> _answer(
  (SendPort, String, VocabularyRequest<Object?>) start,
) async {
  final (port, path, request) = start;
  final control = ReceivePort();
  var cancelled = false;
  control.listen((message) {
    if (message == _cancel) cancelled = true;
  });
  port.send(control.sendPort);
  try {
    final db = sqlite3.open(path, mode: OpenMode.readOnly);
    databaseSetup(path, (_) {})(db);
    try {
      port.send(<Object?>[_ok, await request.run(db, () => cancelled)]);
    } finally {
      db.close();
    }
  } on VocabularyCancelled {
    port.send(<Object?>[_stopped, null]);
  } on Object catch (e) {
    port.send(<Object?>[_failed, '$e']);
  } finally {
    control.close();
  }
}
