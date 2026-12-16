/// The conversion's isolate (#1547): walk, plan, then one note at a time.
///
/// Everything is said to the UI isolate as it happens ([ConvertWrote],
/// [ExportFailure], the plan first of all), so that whatever kills this
/// isolate loses nothing the caller needs. The stop is cooperative, looked for
/// between the notes; a print that cannot be interrupted is the handle's to
/// kill.
library;

import 'dart:async';
import 'dart:isolate';

import 'package:niman/src/export/epub_note_writer.dart';
import 'package:niman/src/export/epub_web_pictures.dart';
import 'package:niman/src/export/export_tree.dart';
import 'package:niman/src/export/export_tree_pages.dart';
import 'package:niman/src/export/files/convert_links.dart';
import 'package:niman/src/export/files/convert_messages.dart';
import 'package:niman/src/export/files/convert_note.dart';
import 'package:niman/src/export/files/convert_plan.dart';
import 'package:niman/src/export/files/convert_request.dart';
import 'package:niman/src/export/files/convert_result.dart';
import 'package:niman/src/export/files/convert_stop.dart';
import 'package:niman/src/export/files/convert_taken.dart';
import 'package:niman/src/export/files/convert_writer.dart';
import 'package:niman/src/export/files/export_failure.dart';
import 'package:niman/src/library/markdown_import.dart' show freeFolderName;
import 'package:path/path.dart' as p;

/// What the isolate is spawned with.
typedef ConvertJobMessage = ({ConvertRequest request, SendPort events});

/// The isolate's entry.
Future<void> convertJob(ConvertJobMessage message) async {
  final request = message.request;
  final events = message.events;
  // The mailbox: the parent asks, and the run stops between two notes, with
  // nothing half-written. `true` holds the run before the next note, `false`
  // lets it go on; anything else is the stop.
  final cancel = ReceivePort();
  final stop = ConvertStop();
  cancel.listen((message) {
    switch (message) {
      case true:
        stop.pause();
        events.send(const ConvertHoldNotice(ConvertHold.heard));
      case false:
        stop.resume();
        events.send(const ConvertHoldNotice(ConvertHold.released));
      default:
        stop.request();
    }
  });
  events.send(cancel.sendPort);
  final writer = ConvertWriter(events);
  ConvertNote? notes;
  try {
    final plan = request.plan ?? await _plan(request);
    if (plan.entries.isEmpty) {
      events.send(const ConvertNoNotes());
      return;
    }
    final only = request.only;
    final todo = [
      for (final entry in plan.entries)
        if (only == null || only.contains(entry.note)) entry,
    ];
    events.send(ConvertPlanned(plan));
    notes = ConvertNote(
      (
        root: request.root,
        format: request.format,
        language: request.language,
        engine: request.engine,
        runner: request.runner,
        kanban: request.kanban,
        paper: request.paper,
      ),
      ConvertLinks(plan, request.root, request.format.extension),
      writer,
      events,
      stop,
    );
    final end = await _run(todo, notes, events, stop);
    await notes.close();
    await removeEmptyFolders(writer.made);
    events.send(ConvertEnded(end));
  } on TreeExportNoEngine catch (error) {
    // The engine is gone after all: what was written stays, and the caller
    // is told with the type it knows.
    await notes?.close();
    await removeEmptyFolders(writer.made);
    events.send(error);
  } finally {
    stop.close();
    cancel.close();
  }
}

/// Converts [todo], and answers how the run ended. A missing engine is not
/// an end: it is thrown, and [convertJob] says so.
Future<ConvertEnd> _run(
  List<ConvertPlanEntry> todo,
  ConvertNote notes,
  SendPort events,
  ConvertStop stop,
) async {
  var done = 0;
  for (final entry in todo) {
    // Between notes, where nothing is half-written: a pause holds the run
    // here, and a stop ends it.
    await _hold(stop, events);
    if (stop.requested) return ConvertEnd.cancelled;
    // The note in hand, and how many are done before it.
    events.send(
      ExportProgress(done: done, total: todo.length, current: entry.note),
    );
    var again = true;
    while (again) {
      again = false;
      final pauses = stop.pauses;
      try {
        final path = await notes.convert(entry);
        events.send(ConvertWrote(entry.note, path));
      } on EpubExportCancelled {
        return ConvertEnd.cancelled;
      } on EpubPicturesStopped {
        return ConvertEnd.cancelled;
      } on TreeExportNoEngine {
        rethrow;
      } on Object catch (error) {
        // A note the user's stop interrupted did not fail.
        if (stop.requested) return ConvertEnd.cancelled;
        if (stop.pauses != pauses) {
          // A print the pause cut short — the system takes the app's work
          // away — is tried again once the run goes on, not counted failed.
          await _hold(stop, events);
          if (stop.requested) return ConvertEnd.cancelled;
          again = true;
          continue;
        }
        events.send(ExportFailure(entry.note, failureReason(error)));
        // Every later file would fail the same way.
        if (isDiskFull(error)) return ConvertEnd.diskFull;
      }
    }
    done++;
  }
  events.send(
    ExportProgress(done: done, total: todo.length, current: todo.last.note),
  );
  return ConvertEnd.finished;
}

/// Waits while the run is paused, saying so once the note in hand is done and
/// nothing is being written.
Future<void> _hold(ConvertStop stop, SendPort events) async {
  if (stop.paused) events.send(const ConvertHoldNotice(ConvertHold.waiting));
  await stop.whileHeld();
}

/// The notes of the request and where each goes.
Future<ConvertPlan> _plan(ConvertRequest request) async {
  final selection = request.paths;
  final tree = selection == null
      ? ExportTreePages.walk(request.dir)
      : ExportTreePages.walkSelection(request.dir, selection);
  final destination = request.destination;
  final String? folder;
  switch (destination) {
    case ConvertNewFolder():
      // Its name is the first free one, found once.
      folder = p.join(
        destination.parent,
        freeFolderName(destination.parent, destination.name),
      );
    case ConvertBeside():
      folder = null;
  }
  return ConvertPlanner.plan(
    tree: tree,
    root: request.root,
    format: request.format,
    folder: folder,
    taken: folder == null
        ? await listTaken(ConvertPlanner.directoriesOf(tree))
        : const <String, Set<String>>{},
  );
}
