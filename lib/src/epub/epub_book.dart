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
/// ([readEpubChapter]); a picture it shows is written `epub-picture:<n>` and a
/// link into the book `epub-link:<n>`, numbers into [EpubBook.pictures] and
/// [EpubBook.links], for whoever reads the parts to resolve.
library;

import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:niman/src/core/percent.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/contents/contents_lists.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/epub_chapter_read.dart';
import 'package:niman/src/epub/epub_info.dart';
import 'package:niman/src/epub/epub_path.dart';
import 'package:niman/src/epub/epub_spine.dart';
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
  final package = _Package.of(archive);
  return package.book([
    for (final file in package.spine) readEpubChapter(archive, file),
  ]);
}

/// [parseEpub] that gives the event loop a turn, and [between] a call,
/// before each of the spine's chapters.
///
/// Converting a chapter is the parse's expensive part, so on a big book it
/// is what a stop would otherwise wait for: [between] is where a cancel
/// throws. Whatever it throws ends the read there.
Future<EpubBook> parseEpubStepped(
  EpubArchive archive, {
  Future<void> Function()? between,
}) async {
  final package = _Package.of(archive);
  final chapters = <EpubChapterRead?>[];
  for (final file in package.spine) {
    await Future<void>.delayed(Duration.zero);
    await between?.call();
    chapters.add(readEpubChapter(archive, file));
  }
  return package.book(chapters);
}

/// [parseEpub] of the EPUB at [path], open as [archive], with the chapters
/// of a long book converted on up to [workers] isolates, each opening the
/// file itself: what a reader waits for the first time a book is opened.
///
/// The book is the same one [parseEpub] reads. A book under [alone] bytes of
/// chapters is read here: the isolates would cost more than they save.
Future<EpubBook> parseEpubParallel(
  String path,
  EpubArchive archive, {
  int? workers,
  int alone = 1 << 20,
}) async {
  final package = _Package.of(archive);
  final parts = _shares(
    package.spine,
    archive.sizeOf,
    workers ?? min(4, Platform.numberOfProcessors),
    alone,
  );
  if (parts.length < 2) {
    return package.book([
      for (final file in package.spine) readEpubChapter(archive, file),
    ]);
  }
  final read = await Future.wait([
    for (final files in parts) _readShare(path, files),
  ]);
  return package.book([for (final share in read) ...share]);
}

/// The chapters [files] of the EPUB at [path], on an isolate of their own.
Future<List<EpubChapterRead?>> _readShare(String path, List<String> files) =>
    runApart(() {
      final input = InputFileStream(path);
      try {
        final archive = EpubArchive.open(input);
        return [for (final file in files) readEpubChapter(archive, file)];
      } finally {
        input.closeSync();
      }
    });

/// [spine] cut into at most [workers] runs of about as many bytes each, in
/// order; one when they are under [alone] together.
List<List<String>> _shares(
  List<String> spine,
  int Function(String file) sizeOf,
  int workers,
  int alone,
) {
  final sizes = [for (final file in spine) sizeOf(file)];
  final total = sizes.fold(0, (sum, size) => sum + size);
  if (workers < 2 || total < alone) return [spine];
  final out = <List<String>>[];
  var before = 0;
  for (final (index, file) in spine.indexed) {
    // The share the chapter's middle falls in.
    final share = (before + sizes[index] / 2) * workers ~/ total;
    if (out.isEmpty || share > out.length - 1 && out.length < workers) {
      out.add([]);
    }
    out.last.add(file);
    before += sizes[index];
  }
  return out;
}

/// What a book's package document says, read before any chapter is.
final class _Package {
  const new _(this._archive, this._opf, this._manifest, this.spine);

  /// Reads the package document of [archive].
  ///
  /// Throws [EpubRefused].
  factory of(EpubArchive archive) {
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
    final spine = epubSpineOf(opf, opfPath);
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
    return _Package._(archive, opf, manifest, spine);
  }

  final EpubArchive _archive;
  final XmlDocument _opf;
  final Map<String, _Item> _manifest;

  /// The files of the book, in reading order.
  final List<String> spine;

  /// The book whose [spine] read as [read], file by file: the pictures and
  /// the links of its chapters numbered through the whole of it.
  EpubBook book(List<EpubChapterRead?> read) {
    final pictures = <String>[];
    final pictureIndex = <String, int>{};
    final links = <EpubTarget>[];
    final chapters = <EpubChapterText>[];
    for (final chapter in read.nonNulls) {
      final numbers = [
        for (final picture in chapter.pictures)
          pictureIndex.putIfAbsent(picture, () {
            pictures.add(picture);
            return pictures.length - 1;
          }),
      ];
      final firstLink = links.length;
      links.addAll(chapter.links);
      chapters.add((
        file: chapter.file,
        markdown: numberedIn(
          chapter,
          picture: (index) => '$epubPictureScheme:${numbers[index]}',
          link: (index) => '$epubLinkScheme:${firstLink + index}',
        ),
        anchors: chapter.anchors,
      ));
    }
    // A spine that resolved to no readable text is as unreadable as an
    // empty one: the reader is told rather than shown a blank pane (#377).
    if (chapters.isEmpty) {
      throw const EpubRefused(EpubRefusal.notABook, 'the book has no chapters');
    }
    return EpubBook(
      info: epubInfoOf(_opf, (id) => _manifest[id]?.path),
      spine: spine,
      chapters: chapters,
      contents: _contents(_archive, _opf, _manifest),
      pictures: pictures,
      links: links,
      archive: _archive,
    );
  }
}

/// A file of the book's manifest.
typedef _Item = ({String path, String type, String properties});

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
