/// An HTML page's conversion to a note (#1293), from the main isolate's
/// side: the isolate that makes it (`html_convert_isolate.dart`), its
/// progress, and a cancel that leaves the library as it was: the isolate is
/// asked to stop and ends through its own `finally` blocks — its hidden
/// folder deleted, when it has one — and is never killed mid-write.
library;

import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/isolate_gauge.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/import/book/book_plan.dart' show BookWords;
import 'package:niman/src/import/html/book/html_book_preview.dart';
import 'package:niman/src/import/html/html_convert_failures.dart';
import 'package:niman/src/import/html/html_convert_isolate.dart';
import 'package:niman/src/import/html/html_convert_types.dart';
import 'package:niman/src/import/html/html_memory_job.dart';
import 'package:niman/src/import/html/html_page.dart';
import 'package:path/path.dart' as p;

export 'package:niman/src/import/html/book/html_book_preview.dart'
    show HtmlBookPreview;
export 'package:niman/src/import/html/html_convert_failures.dart';
export 'package:niman/src/import/html/html_convert_types.dart'
    show
        HtmlBookSplit,
        HtmlConvertProgress,
        HtmlConverted,
        defaultBookWords,
        htmlDisplayName,
        htmlMaxBytes;
export 'package:niman/src/import/html/html_memory_job.dart'
    show HtmlNoteInMemory;
export 'package:niman/src/import/html/html_page.dart' show HtmlExtent;

/// One conversion running; [T] is what it answers.
final class HtmlConversion<T> {
  new _(this._staging, this._events, this._exits);

  /// Starts converting the page [source] (an `.html`, `.htm` or `.xhtml`)
  /// into a note of the folder [parent] (library-relative) of
  /// [libraryRoot]. [name] is what the page is called when its file is not
  /// called that (a share's copy); [extent] says how much of the page
  /// becomes the note. A page that is a book (#1294) is converted as one
  /// when [book] says how it is cut, written with [words].
  static Future<HtmlConversion<HtmlConverted>> start({
    required String source,
    required String libraryRoot,
    required String parent,
    required String attachments,
    required LinkType linkType,
    HtmlExtent extent = HtmlExtent.article,
    HtmlBookSplit? book,
    BookWords words = defaultBookWords,
    String? name,
    DateTime? importedOn,
  }) async {
    final parentAbs = p.joinAll([libraryRoot, ...parent.split('/')]);
    final staging = p.join(
      parentAbs,
      '.html.niman-tmp-${DateTime.now().microsecondsSinceEpoch}',
    );
    final request = (
      page: (
        source: source,
        name: name,
        parent: parent,
        attachments: attachments,
        linkType: linkType,
        extent: extent,
        importedOn: importedOn,
        book: book,
        words: words,
      ),
      libraryRoot: libraryRoot,
      staging: staging,
    );
    return await _spawn(convertHtmlEntry, request, source, staging: staging);
  }

  /// Starts converting the page [source] into one note in memory, for a file
  /// to be built from (#1548): nothing is written to a disk. The rest is as
  /// in [start]; [asBook] reads the page as a book, which is one note too.
  static Future<HtmlConversion<HtmlNoteInMemory>> inMemory({
    required String source,
    required String attachments,
    required LinkType linkType,
    bool asBook = false,
    BookWords words = defaultBookWords,
    String? name,
    DateTime? importedOn,
  }) => _spawn(convertHtmlInMemoryEntry, (
    source: source,
    name: name,
    parent: '',
    attachments: attachments,
    linkType: linkType,
    extent: HtmlExtent.article,
    importedOn: importedOn,
    book: asBook ? HtmlBookSplit.oneNote : null,
    words: words,
  ), source);

  static Future<HtmlConversion<T>> _spawn<T, R>(
    Future<void> Function((R request, SendPort events) message) entry,
    R request,
    String source, {
    String? staging,
  }) async {
    final events = ReceivePort();
    final exits = ReceivePort();
    await Isolate.spawn(inApart(entry), (
      request,
      events.sendPort,
    ), onExit: exits.sendPort);
    return HtmlConversion<T>._(staging, events, exits).._listen(source);
  }

  /// The hidden folder the isolate writes in; null when it writes nothing.
  final String? _staging;
  final ReceivePort _events;
  final ReceivePort _exits;
  final Completer<T> _done = Completer<T>();
  final Completer<void> _exited = Completer<void>();
  bool _finishing = false;
  bool _cancelling = false;
  int? _gauge;

  /// Where the isolate is told to stop; null until it says it is ready.
  SendPort? _control;

  /// How far it has got; null before the first step.
  final ValueNotifier<HtmlConvertProgress?> progress = ValueNotifier(null);

  /// Answers what was made, or throws [HtmlRefused],
  /// [HtmlConvertCancelled] or [HtmlConvertFailed].
  Future<T> get done => _done.future;

  /// Whether a cancel can still stop it: not once it moves its notes in, nor
  /// once it has answered.
  bool get cancellable => !_finishing && !_cancelling && !_done.isCompleted;

  void _listen(String source) {
    final gauge = _gauge = IsolateGauge.begin(
      'convert "${p.basename(source)}"',
    );
    _events.listen((message) {
      switch (message) {
        case ('ready', final SendPort control):
          _control = control;
          // A cancel that came before the isolate was ready asks now.
          if (_cancelling) control.send('stop');
        case ('progress', final int done, final int total, final String what):
          progress.value = (done: done, total: total, what: what);
        case ('finishing', final SendPort reply):
          // Answered in turn with a cancel: whichever comes first wins, and
          // there is no moment when both could.
          if (_cancelling) {
            reply.send(false);
          } else {
            _finishing = true;
            reply.send(true);
          }
        case ('done', final T made):
          _settle(gauge, value: made);
        case ('refused', final String reason, final String detail):
          _settle(
            gauge,
            error: HtmlRefused(HtmlRefusal.values.byName(reason), detail),
          );
        case ('failed', final String error):
          _settle(gauge, error: HtmlConvertFailed(error));
      }
    });
    // An isolate gone without its last word died: nothing it wrote stays.
    _exits.listen((_) {
      // A cancel waits for the exit: the answer is the cancel's.
      if (_cancelling) {
        if (!_exited.isCompleted) _exited.complete();
      } else if (!_done.isCompleted) {
        unawaited(_discard());
        _settle(gauge, error: const HtmlConvertFailed('the isolate died'));
      }
    });
  }

  void _settle(int gauge, {T? value, Object? error}) {
    // A cancel answers for itself: a refusal or a failure the isolate had
    // sent before the stop reached it, delivered while the cancel waits for
    // its end, is not the answer any more.
    if (_done.isCompleted || _cancelling) return;
    IsolateGauge.finishJob(gauge, error: error);
    _events.close();
    _exits.close();
    if (error != null) {
      _done.completeError(error);
    } else {
      _done.complete(value);
    }
  }

  /// Stops it, when it still can: the isolate is asked to stop, ends
  /// between two of its steps with its book closed and what it wrote
  /// deleted, and only then does this answer — whether it stopped.
  ///
  /// It is never killed: a kill skips the `finally` that closes the book
  /// (a file Windows will not let be deleted) and leaves the isolate free
  /// to write into the folder deleted under it. The wait is the length of
  /// the step it is in: one chapter's reading, the planning (a fraction of
  /// a second for a book of thousands of chapters), one picture, one note.
  Future<bool> cancel() async {
    if (!cancellable) return false;
    _cancelling = true;
    // Counted out now: a cancelled job left in would read in an exported
    // log as one still running, warned about, for the rest of the session.
    if (_gauge case final gauge?) {
      IsolateGauge.finishJob(gauge, error: const HtmlConvertCancelled());
    }
    _control?.send('stop');
    await _exited.future;
    _events.close();
    _exits.close();
    // The backstop, for an isolate that died before its own cleanup: it has
    // exited, so nothing writes any more.
    await _discard();
    if (!_done.isCompleted) _done.completeError(const HtmlConvertCancelled());
    return true;
  }

  Future<void> _discard() async {
    final staging = _staging;
    if (staging == null) return;
    try {
      await Directory(staging).delete(recursive: true);
    } on FileSystemException {
      // Not made yet, or already gone; the sweep takes what a crash left.
    }
  }
}

/// What the page at [source] would make if it is a book, read on an
/// isolate; null when it is not one (or cannot be read: the conversion says
/// why).
Future<HtmlBookPreview?> previewHtmlOnIsolate(
  String source,
  BookWords words, {
  String? name,
}) => IsolateGauge.run(
  () => previewHtmlBook(source, words, name: name),
  'preview "${p.basename(source)}"',
);
