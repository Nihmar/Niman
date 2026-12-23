/// A page read and written as the text of one note (#1293), its pictures
/// kept: what the note of a library and the note a file is built from
/// (#1548) are both made by. Nothing is written here but through the store.
library;

import 'package:niman/src/core/files.dart';
import 'package:niman/src/import/html/html_convert_types.dart';
import 'package:niman/src/import/html/html_job_steps.dart';
import 'package:niman/src/import/html/html_note.dart';
import 'package:niman/src/import/html/html_page.dart';
import 'package:niman/src/import/html/html_picture_pool.dart';
import 'package:niman/src/import/html/html_picture_source.dart';
import 'package:niman/src/import/html/html_picture_store.dart';

/// The note of the page [request] names, its pictures kept in [store].
///
/// Throws `HtmlRefused` for a file it cannot convert, and
/// `HtmlConvertStopped` when [steps] are stopped.
Future<HtmlPageNote> makePageNote(
  HtmlPageRequest request,
  HtmlPictureStore store,
  HtmlJobSteps steps,
) async {
  await steps.step();
  final bytes = await readHtmlSource(request.source);
  await steps.step();
  final page = readHtmlPage(
    bytes,
    fileName: htmlDisplayName(request.source, request.name),
    extent: request.extent,
  );
  final file = Uri.file(request.source);
  final base = page.baseUrl ?? file;
  // Each picture once, whichever `src`s name it.
  final sources = <String, PictureSource>{};
  final addressOf = <String, String>{};
  for (final src in htmlPictureSrcs(page)) {
    final source = PictureSource.parse(src, base);
    if (source == null) continue;
    addressOf[src] = source.address;
    sources.putIfAbsent(source.address, () => source);
  }
  final total = sources.length + 1;
  final kept = await keepPictures(
    store,
    sources.values.toList(),
    step: steps.step,
    stopped: steps.stopped,
    progress: (done, what) => steps.report(done, total, what),
  );
  await steps.step();
  steps.report(sources.length, total, page.title);
  final text = htmlNote(
    page,
    imported: request.importedOn ?? DateTime.now(),
    file: file,
    pictures: {
      for (final entry in addressOf.entries) entry.key: ?kept[entry.value],
    },
    linkType: request.linkType,
    folder: request.parent,
  );
  return (
    stem: sanitizeName(page.title, fallback: defaultNoteName),
    text: text,
  );
}
