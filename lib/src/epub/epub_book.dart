/// An EPUB read into its parts (#1138): its metadata, its chapters as
/// Markdown in reading order, its table of contents, and the pictures and
/// links its chapters name. The reader joins the chapters into one text
/// (`epub_document.dart`); the conversion writes them as notes
/// (`epub_convert_job.dart`). One parse for both, so the notes say what the
/// reader shows.
///
/// An EPUB is a zip: `META-INF/container.xml` names the package document
/// (the OPF), whose manifest lists the book's files and whose spine says
/// the order its chapters are read in; the table of contents is the EPUB 3
/// navigation document or the EPUB 2 NCX. Every chapter is converted
/// ([HtmlMarkdown]); a picture it shows is written `epub-picture:<n>` and a
/// link into the book `epub-link:<n>`, numbers into [EpubBook.pictures] and
/// [EpubBook.links], for whoever reads the parts to resolve.
library;

import 'dart:typed_data';

import 'package:niman/src/core/percent.dart';
import 'package:niman/src/epub/contents/contents_lists.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/epub_info.dart';
import 'package:niman/src/epub/epub_path.dart';
import 'package:niman/src/markdown/from_html/html_markdown.dart';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

export 'package:niman/src/epub/contents/contents_lists.dart'
    show EpubTarget, EpubTocEntry;

/// How a chapter's text names a picture: `epub-picture:3`.
const String epubPictureScheme = 'epub-picture';

/// How a chapter's text names a link into the book: `epub-link:3`.
const String epubLinkScheme = 'epub-link';

/// One chapter with text: its file in the zip, its Markdown, and the line of
/// that Markdown each of its anchors (`id`s) is on.
typedef EpubChapterText = ({
  String file,
  String markdown,
  Map<String, int> anchors,
});

/// The line of [fragment] among a chapter's [anchors] (its `id`s), or null
/// when it names none.
///
/// A fragment is a URL's: `Cap%C3%ADtulo` names the `id="Capítulo"`. It is
/// read decoded; the text as written still answers where an `id` really
/// spells a `%`.
int? epubAnchorLine(Map<String, int>? anchors, String fragment) {
  if (anchors == null || fragment.isEmpty) return null;
  return anchors[percentDecoded(fragment)] ?? anchors[fragment];
}

/// A book, read into its parts.
final class EpubBook {
  /// The parts of a read book.
  const new({
    required this.info,
    required this.spine,
    required this.chapters,
    required this.contents,
    required this.pictures,
    required this.links,
    required this._archive,
  });

  /// What the book says about itself.
  final EpubInfo info;

  /// Every file of the spine, in reading order, with text or not: where a
  /// contents entry pointing at a page with none (a part's title page)
  /// opens — the next chapter that has some.
  final List<String> spine;

  /// Its chapters with any text, in reading order.
  final List<EpubChapterText> chapters;

  /// Its table of contents, in the book's order.
  final List<EpubTocEntry> contents;

  /// The pictures the chapters show, by the number their text names them
  /// by: their paths in the zip.
  final List<String> pictures;

  /// The book's own links, by the number their text names them by.
  final List<EpubTarget> links;

  final EpubArchive _archive;

  /// The bytes of picture [index], or null when the zip does not hold it.
  Uint8List? pictureBytes(int index) => _archive.bytes(pictures[index]);
}

/// Reads [archive] into a book.
///
/// Throws [EpubRefused]: not a book, or one whose chapters are encrypted.
EpubBook parseEpub(EpubArchive archive) {
  EpubBook? book;
  for (final step in _readSteps(archive)) {
    book = step;
  }
  return book!;
}

/// [parseEpub] that gives the event loop a turn, and [between] a call,
/// before each of the spine's chapters.
///
/// Converting a chapter is the parse's expensive part, so on a big book it
/// is what a stop would otherwise wait for: [between] is where a cancel
/// throws. Whatever it throws ends the read there. It is the same read as
/// [parseEpub] — one parser, driven a chapter at a time.
Future<EpubBook> parseEpubStepped(
  EpubArchive archive, {
  Future<void> Function()? between,
}) async {
  final steps = _readSteps(archive).iterator;
  while (steps.moveNext()) {
    if (steps.current case final book?) return book;
    await Future<void>.delayed(Duration.zero);
    await between?.call();
  }
  throw StateError('the read ended without a book');
}

/// The read of [archive], one step at a time: null before each chapter of
/// the spine, then the book, last. Lazy — nothing is read until the
/// iteration asks.
Iterable<EpubBook?> _readSteps(EpubArchive archive) sync* {
  final opfPath = archive.packagePath();
  final opf = archive.xml(opfPath);
  final opfDir = p.posix.dirname(opfPath);

  final manifest = <String, _Item>{};
  for (final item in _named(opf, 'item')) {
    final id = item.getAttribute('id');
    final href = item.getAttribute('href');
    if (id == null || href == null) continue;
    manifest[id] = (
      path: epubPathOf(opfDir, href),
      type: item.getAttribute('media-type') ?? '',
      properties: item.getAttribute('properties') ?? '',
    );
  }
  final spine = [
    for (final ref in _named(opf, 'itemref'))
      if (manifest[ref.getAttribute('idref')] case final item?) item.path,
  ];
  if (spine.isEmpty) {
    throw const EpubRefused(EpubRefusal.notABook, 'the book has no chapters');
  }
  // DRM encrypts the chapters; a font obfuscated against copying is listed
  // in the same file and leaves the text alone.
  final encrypted = archive.encrypted();
  if (spine.any(encrypted.contains)) {
    throw const EpubRefused(
      EpubRefusal.protected,
      'the chapters are encrypted',
    );
  }

  final pictures = <String>[];
  final pictureIndex = <String, int>{};
  final links = <EpubTarget>[];
  final chapters = <EpubChapterText>[];
  for (final chapter in spine) {
    yield null;
    final text = archive.text(chapter);
    if (text == null) continue;
    final dir = p.posix.dirname(chapter);
    final converted = HtmlMarkdown(
      picture: (src) {
        final resolved = epubPathOf(dir, src);
        if (!archive.has(resolved)) return null;
        final index = pictureIndex.putIfAbsent(resolved, () {
          pictures.add(resolved);
          return pictures.length - 1;
        });
        return '$epubPictureScheme:$index';
      },
      link: (href) {
        if (_scheme.hasMatch(href)) return href;
        final hash = href.indexOf('#');
        final target = hash < 0 ? href : href.substring(0, hash);
        final fragment = hash < 0 ? '' : href.substring(hash + 1);
        links.add((
          file: target.isEmpty ? chapter : epubPathOf(dir, target),
          fragment: fragment,
        ));
        return '$epubLinkScheme:${links.length - 1}';
      },
    ).convert(text, xhtml: true);
    if (converted.markdown.trim().isEmpty) continue;
    chapters.add((
      file: chapter,
      markdown: converted.markdown,
      anchors: converted.anchors,
    ));
  }
  // A spine that resolved to no readable text is as unreadable as an
  // empty one: the reader is told rather than shown a blank pane (#377).
  if (chapters.isEmpty) {
    throw const EpubRefused(EpubRefusal.notABook, 'the book has no chapters');
  }
  yield EpubBook(
    info: epubInfoOf(opf, (id) => manifest[id]?.path),
    spine: spine,
    chapters: chapters,
    contents: _contents(archive, opf, manifest),
    pictures: pictures,
    links: links,
    archive: archive,
  );
}

/// A file of the book's manifest.
typedef _Item = ({String path, String type, String properties});

/// An `http:`, `mailto:`… href, which leaves the book.
final RegExp _scheme = RegExp('^[A-Za-z][A-Za-z0-9+.-]*:');

/// The elements under [node] named [local], whatever their prefix: an OPF
/// may write `<item>` or `<opf:item>`.
Iterable<XmlElement> _named(XmlNode node, String local) =>
    node.descendantElements.where((element) => element.localName == local);

/// The table of contents: the EPUB 3 navigation document when there is
/// one, the EPUB 2 NCX otherwise.
List<EpubTocEntry> _contents(
  EpubArchive archive,
  XmlDocument opf,
  Map<String, _Item> manifest,
) {
  final nav = manifest.values
      .where((item) => item.properties.split(' ').contains('nav'))
      .firstOrNull;
  if (nav != null) {
    final text = archive.text(nav.path);
    final entries = text == null
        ? const <EpubTocEntry>[]
        : navContents(text, nav.path);
    if (entries.isNotEmpty) return entries;
  }
  final spine = _named(opf, 'spine').firstOrNull;
  final ncx =
      manifest[spine?.getAttribute('toc')] ??
      manifest.values
          .where((item) => item.type == 'application/x-dtbncx+xml')
          .firstOrNull;
  final text = ncx == null ? null : archive.text(ncx.path);
  return text == null ? const [] : ncxContents(text, ncx!.path);
}
