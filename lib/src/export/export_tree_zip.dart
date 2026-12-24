/// The entries of a zip export (#24), one at a time, each made whole before
/// the archive is touched (#1547).
///
/// An entry is read, built, printed or opened first; only then is it handed
/// to the encoder. A failure up to that point leaves the entry out and is
/// reported on the export's port, so the archive never holds half of one and
/// a run goes on past a note it cannot make.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:niman/src/core/process_run.dart';
import 'package:niman/src/export/export_tree_pages.dart';
import 'package:niman/src/export/export_tree_printer.dart';
import 'package:niman/src/export/export_tree_whiteboards.dart';
import 'package:niman/src/export/files/convert_hold.dart';
import 'package:niman/src/export/files/convert_stop.dart';
import 'package:niman/src/export/files/export_failure.dart';
import 'package:niman/src/export/paper_size.dart';
import 'package:path/path.dart' as p;

/// What the zip's pages are built and printed with.
typedef ExportTreeZipPages = ({
  ExportTreeWalk tree,
  String language,
  bool pdf,
  bool kanban,
  PaperSize paper,
  Directory? scratch,
  String? engine,
  ProcessRunner? runner,
});

/// One entry made and added at a time.
abstract final class ExportTreeZip {
  /// Adds the file of [entry] to [encoder] as it is; false when it could not
  /// be opened, which is reported on [events] and leaves it out.
  static Future<bool> addFile(
    ZipFileEncoder encoder,
    ExportTreeEntry entry,
    SendPort events,
  ) async {
    try {
      // The first byte read here: a file whose read fails would otherwise
      // fail inside the encoder, with half an entry in the archive.
      final handle = await File(entry.abs).open();
      try {
        await handle.read(1);
      } finally {
        await handle.close();
      }
    } on FileSystemException catch (error) {
      events.send(ExportFailure.of(entry.rel, error));
      return false;
    }
    await encoder.addFile(File(entry.abs), entry.rel);
    return true;
  }

  /// Adds the note [entry] to [encoder] as its page, or as its PDF; false
  /// when it could not be read, built or printed, which is reported on
  /// [events]. A missing print engine ends the export instead.
  static Future<bool> addPage(
    ZipFileEncoder encoder,
    ExportTreeEntry entry,
    ExportTreeZipPages pages,
    SendPort events, {
    ConvertStop? stop,
  }) async {
    final pauses = stop?.pauses;
    final stem = pages.tree.names[entry.rel]!;
    String? html;
    String? pdf;
    try {
      final text = ExportTreePages.readNote(entry.abs);
      final drawn = await drawnWhiteboards(
        text,
        p.dirname(entry.rel),
        pages.tree,
        events,
      );
      final built = ExportTreePages.built(
        text,
        entry.rel,
        pages.tree,
        pages.language,
        // A PDF zip holds PDFs: its links point at them, not at pages the
        // zip does not have.
        pages.pdf ? '.pdf' : '.html',
        // A PDF page is printed from the scratch directory: a picture beside
        // it in the zip has nothing to resolve against, so it is a `file:`
        // URL the engine fetches.
        embedPictures: pages.pdf,
        kanban: pages.kanban,
        paper: pages.paper,
        // In the zip a page carries its whiteboards inside it: they are no
        // file of the folder.
        drawn: {
          for (final MapEntry(key: target, value: picture) in drawn.entries)
            target: pages.pdf
                ? Uri.file(picture).toString()
                : 'data:image/png;base64,'
                      '${base64Encode(await File(picture).readAsBytes())}',
        },
      );
      if (pages.pdf) {
        pdf = await ExportTreePrinter.printTo(
          pages.scratch!,
          pages.engine,
          pages.runner,
          built.html,
          stem,
          parent: events,
          // Each note on the sheet of its own (#1170).
          paper: built.paper,
        );
      } else {
        html = built.html;
      }
    } on TreeExportNoEngine {
      rethrow;
    } on Object catch (error) {
      // A print the pause cut short — the system takes the app's work away —
      // is tried again once the run goes on, not left out.
      if (stop != null && !stop.requested && stop.pauses != pauses) {
        await holdWhilePaused(stop, events);
        if (!stop.requested) {
          return await addPage(encoder, entry, pages, events, stop: stop);
        }
      }
      events.send(ExportFailure.of(entry.rel, error));
      return false;
    }
    if (pdf != null) {
      await encoder.addFile(File(pdf), '$stem.pdf');
    } else {
      encoder.addArchiveFile(ArchiveFile.string('$stem.html', html!));
    }
    return true;
  }
}
