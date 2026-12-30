/// An isolate that converts pages of an imported folder, one at a time, for
/// the one that writes the import (`folder_job.dart`).
///
/// Reading a page and writing it as Markdown is nearly all an import's work,
/// and no page waits on another. The worker writes nothing: the notes come
/// back as text and the pictures are asked for, so that stopping it leaves
/// nothing half done.
library;

import 'dart:async';
import 'dart:isolate';

import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/import/folder/folder_pages.dart';
import 'package:niman/src/import/folder/folder_plan.dart';
import 'package:niman/src/import/html/html_picture_source.dart';

/// What a worker is told of the import, once.
typedef FolderPagesJob = ({
  String source,
  FolderPlan plan,
  LinkType linkType,
  String folderName,
  DateTime imported,
});

/// Converts pages on an isolate of its own.
///
/// The two talk in turns: a page's number goes, and what comes back is
/// either its pictures, answered with where they are kept, or its note.
final class FolderPageWorker {
  new _(this._isolate, this._port, this._inbox, this._out, this._keep);

  /// Starts a worker of [job] whose pages' pictures go to [keep].
  static Future<FolderPageWorker> spawn(
    FolderPagesJob job,
    PictureKeeper keep,
  ) async {
    final port = ReceivePort();
    final inbox = StreamIterator<Object?>(port);
    final isolate = await Isolate.spawn(
      inApart(_work),
      (job, port.sendPort),
      // An end nobody asked for: said, or the page would be waited for ever.
      onExit: port.sendPort,
    );
    await inbox.moveNext();
    final out = inbox.current;
    if (out is! SendPort) {
      port.close();
      throw StateError('the page worker did not start');
    }
    return FolderPageWorker._(isolate, port, inbox, out, keep);
  }

  final Isolate _isolate;
  final ReceivePort _port;
  final StreamIterator<Object?> _inbox;
  final SendPort _out;
  final PictureKeeper _keep;

  /// The note of [entry], as [FolderPages.convert] answers.
  Future<FolderPageNote?> convert(FolderEntry entry) async {
    _out.send(entry.index);
    while (await _inbox.moveNext()) {
      switch (_inbox.current) {
        case final List<PictureSource> pictures:
          _out.send(await _keep(pictures));
        case (final FolderPageNote? note,):
          return note;
        default:
          throw StateError('the page worker ended');
      }
    }
    throw StateError('the page worker ended');
  }

  /// Ends the worker, in the middle of a page if it is in one.
  void kill() {
    _isolate.kill(priority: Isolate.immediate);
    _port.close();
  }

  static Future<void> _work((FolderPagesJob, SendPort) message) async {
    final (job, out) = message;
    final port = ReceivePort();
    final inbox = StreamIterator<Object?>(port);
    out.send(port.sendPort);
    final pages = FolderPages(
      source: job.source,
      plan: job.plan,
      linkType: job.linkType,
      folderName: job.folderName,
      imported: job.imported,
      keep: (pictures) async {
        out.send(pictures);
        await inbox.moveNext();
        return inbox.current! as Map<String, String>;
      },
    );
    while (await inbox.moveNext()) {
      out.send((await pages.convert(job.plan.entries[inbox.current! as int]),));
    }
  }
}
