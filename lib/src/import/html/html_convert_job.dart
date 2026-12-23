/// The writing of an HTML page converted to a note (#1293), on its own
/// isolate.
///
/// The page's pictures and its note are written into a hidden folder beside
/// where the note goes — the folder the main isolate names,
/// `.html.niman-tmp-<micros>` — and moved in at the end: the pictures into
/// the library's attachments folder, each named by its content (one already
/// there is the same one), then the note, under a name free in its folder.
/// Until then the library holds nothing of the page, and a cancel or a
/// failure deletes the hidden folder and leaves it as it was. A crash leaves
/// the hidden folder to the temp sweep (`sweepStaleTempFiles`).
library;

import 'dart:io';

import 'package:niman/src/core/files.dart';
import 'package:niman/src/import/html/html_convert_failures.dart';
import 'package:niman/src/import/html/html_convert_types.dart';
import 'package:niman/src/import/html/html_job_steps.dart';
import 'package:niman/src/import/html/html_page_note.dart';
import 'package:niman/src/import/html/html_picture_sink.dart';
import 'package:niman/src/import/html/html_picture_store.dart';
import 'package:niman/src/library/note_writer.dart' show swapFileIn;
import 'package:path/path.dart' as p;

export 'package:niman/src/import/html/html_convert_types.dart';

/// Converts the page [request] names, telling [progress] how far it has
/// got. [fetch] brings the web pictures; null downloads them as a capture
/// does.
///
/// A stop is cooperative ([HtmlJobSteps]): [stopped] true ends it at its next
/// step with [HtmlConvertStopped], its hidden folder deleted. Before it moves
/// anything into the library it asks [mayFinish]: a conversion cancelled by
/// then answers false and stops with nothing moved in; one that goes on
/// cannot be cancelled any more.
///
/// Throws [HtmlRefused] for a file it cannot convert.
Future<HtmlConverted> convertHtml(
  HtmlConvertRequest request, {
  PictureFetcher? fetch,
  void Function(HtmlConvertProgress progress)? progress,
  Future<bool> Function()? mayFinish,
  bool Function()? stopped,
}) async {
  final staging = Directory(request.staging);
  final steps = HtmlJobSteps(stopped: stopped, progress: progress);
  try {
    return await withHtmlPictures(
      (store) async {
        final made = await makePageNote(request.page, store, steps);
        staging.createSync(recursive: true);
        final note = File(p.join(request.staging, '${made.stem}.md'))
          ..writeAsStringSync(made.text);
        await steps.step();
        if (!(await mayFinish?.call() ?? true)) {
          throw const HtmlConvertStopped();
        }
        return await _moveIn(request, note, made.stem, store.length);
      },
      sink: StagedPictures(
        staging: request.staging,
        attachments: request.page.attachments,
      ),
      attachments: request.page.attachments,
      fetch: fetch,
    );
  } finally {
    if (staging.existsSync()) staging.deleteSync(recursive: true);
  }
}

/// The staged pictures moved into the library's attachments folder, then
/// [note] into its folder under a name free there; answers what was made.
Future<HtmlConverted> _moveIn(
  HtmlConvertRequest request,
  File note,
  String stem,
  int pictures,
) async {
  var inAttachments = false;
  final assets = Directory(p.join(request.staging, request.page.attachments));
  if (assets.existsSync()) {
    final into = Directory(
      p.join(request.libraryRoot, request.page.attachments),
    )..createSync(recursive: true);
    for (final picture in assets.listSync().whereType<File>()) {
      final target = File(p.join(into.path, p.basename(picture.path)));
      // Named by its content: one already there is this one.
      if (!target.existsSync()) {
        await swapFileIn(target.path, picture.path);
        inAttachments = true;
      }
    }
  }
  final parent = Directory(
    p.joinAll([request.libraryRoot, ...request.page.parent.split('/')]),
  )..createSync(recursive: true);
  final name = await uniqueFileName(parent, stem, '.md');
  await swapFileIn(p.join(parent.path, name), note.path);
  final made = request.page.parent.isEmpty
      ? name
      : '${request.page.parent}/$name';
  return (
    made: made,
    open: made,
    notes: 1,
    pictures: pictures,
    inAttachments: inAttachments,
  );
}
