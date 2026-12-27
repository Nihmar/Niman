/// The conversion of the web pages of an imported folder (#1295): each page
/// read as a single one is (#1293) — the article Readability finds, else the
/// body — its pictures kept (`folder_pictures.dart`), and its links to the
/// other files of the folder written under a placeholder
/// (`folder_links.dart`) for the end of the import to resolve.
library;

import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/import/folder/folder_links.dart';
import 'package:niman/src/import/folder/folder_plan.dart';
import 'package:niman/src/import/html/html_convert_failures.dart';
import 'package:niman/src/import/html/html_convert_types.dart'
    show readHtmlSource;
import 'package:niman/src/import/html/html_note.dart';
import 'package:niman/src/import/html/html_page.dart';
import 'package:niman/src/import/html/html_picture_source.dart';
import 'package:path/path.dart' as p;

/// A page converted: its note's text, and the heading each of its `id`s is
/// under; `linked` when its text holds placeholders to resolve.
typedef FolderPageNote = ({
  String text,
  Map<String, String> headings,
  bool linked,
});

/// Keeps the pictures of a page; answers where each kept one is, by its
/// address.
typedef PictureKeeper = Future<Map<String, String>> Function(
  List<PictureSource> pictures,
);

/// Converts the pages of the folder at [source].
///
/// Holds nothing that cannot be handed to another isolate but [keep], so a
/// worker has one of its own (`folder_page_worker.dart`).
final class FolderPages {
  /// A converter for the pages of [plan].
  const new({
    required this.source,
    required this.plan,
    required this.linkType,
    required this.folderName,
    required this.imported,
    required this.keep,
  });

  /// The folder, absolute.
  final String source;

  /// The files and where they go.
  final FolderPlan plan;

  /// How the library embeds a picture.
  final LinkType linkType;

  /// The new folder's name, which a note's picture links are written from.
  final String folderName;

  /// The day the notes are imported.
  final DateTime imported;

  /// Where a page's pictures are kept (`FolderPictures.keep`).
  final PictureKeeper keep;

  /// The note of [entry]; null when the page could not be read or converted,
  /// which leaves it out. Throws [HtmlConvertStopped] when stopped.
  Future<FolderPageNote?> convert(FolderEntry entry) async {
    final file = p.joinAll([source, ...entry.source.split('/')]);
    final HtmlPage page;
    try {
      page = readHtmlPage(
        await readHtmlSource(file),
        fileName: p.basename(file),
      );
    } on HtmlConvertStopped {
      rethrow;
    } on Object {
      return null;
    }
    final base = page.baseUrl ?? Uri.file(file);
    // Each picture once, whichever `src`s name it.
    final addressOf = <String, String>{};
    final pictures = <String, PictureSource>{};
    for (final src in htmlPictureSrcs(page)) {
      final picture = PictureSource.parse(src, base);
      if (picture == null) continue;
      addressOf[src] = picture.address;
      pictures[picture.address] = picture;
    }
    final kept = pictures.isEmpty
        ? const <String, String>{}
        : await keep(pictures.values.toList());
    var linked = false;
    final HtmlNoteMade made;
    try {
      made = htmlNoteMade(
        page,
        imported: imported,
        file: Uri.file(file),
        pictures: {
          for (final entry in addressOf.entries) entry.key: ?kept[entry.value],
        },
        linkType: linkType,
        folder: entry.targetFolder.isEmpty
            ? folderName
            : '$folderName/${entry.targetFolder}',
        pageLink: (href) {
          final link = plan.resolve(entry, href);
          if (link == null) return null;
          linked = true;
          return pagePlaceholder(link.entry.index, link.fragment, href);
        },
      );
    } on Object {
      return null;
    }
    return (text: made.text, headings: made.headings, linked: linked);
  }
}
