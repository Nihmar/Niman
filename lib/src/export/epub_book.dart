/// An EPUB 3 book being written (#303): chapters and pictures streamed into
/// the container, the package and the nav written when the last one is in.
///
/// The container is a zip with one rule that matters — `mimetype` is its
/// first entry and is not compressed — and one more the OPF carries: every
/// chapter is well-formed XHTML, so a book opens in Calibre, Apple Books,
/// KOReader and Niman's own pane alike.
///
/// A book is written one chapter at a time for the same reason the folder
/// export streams: a library can be a novel, and the book must not be held
/// whole. Pictures are copied in once, whatever a chapter's own path is,
/// and the OPF and nav are written last, when the manifest is complete.
///
/// The strings it writes are `epub_package.dart`'s and the zip is
/// `epub_container.dart`'s; this file is the book.
library;

import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:niman/src/export/epub_container.dart';
import 'package:niman/src/export/epub_identifier.dart';
import 'package:niman/src/export/epub_nav.dart';
import 'package:niman/src/export/epub_package.dart';
import 'package:niman/src/export/html_page.dart';
import 'package:niman/src/export/kanban_style.dart';
import 'package:niman/src/export/picture_mime.dart';
import 'package:path/path.dart' as p;

// A caller that built a book's metadata reads it back from the same import
// (`EpubBook` and `EpubMetadata` are one feature), whatever file each lives
// in.
export 'package:niman/src/export/epub_package.dart'
    show EpubMetadata, epubMetadataOf;

/// The container's entry point, the same file for every EPUB.
const String _containerXml =
    '<?xml version="1.0" encoding="utf-8"?>\n'
    '<container version="1.0" '
    'xmlns="urn:oasis:names:tc:opendocument:xmlns:container">\n'
    '  <rootfiles>\n'
    '    <rootfile full-path="$epubOpfDir/content.opf" '
    'media-type="application/oebps-package+xml" />\n'
    '  </rootfiles>\n'
    '</container>\n';

/// An EPUB 3 book taking shape.
final class EpubBook {
  new _(
    this._container,
    this._title,
    this._language,
    this._metadata,
    this._identifier,
  );

  final EpubContainer _container;
  final String _title;
  final String _language;
  final EpubMetadata _metadata;
  final String _identifier;

  final List<EpubChapterEntry> _chapters = <EpubChapterEntry>[];
  final Map<String, EpubPictureEntry> _pictures = <String, EpubPictureEntry>{};
  final List<EpubPictureEntry> _picturesInOrder = <EpubPictureEntry>[];
  String? _fonts;
  bool _closed = false;
  bool _hasBoard = false;
  EpubPictureEntry? _cover;

  /// Starts a book in [container], titled [title], in [language] (a BCP 47
  /// code).
  ///
  /// [metadata] is the frontmatter's own metadata (#303): its title and
  /// language override [title] and [language] when they name one. [cover]
  /// is the picture the metadata's `cover:` resolved to, or null: a file, or
  /// only the name of one when [coverBytes] are what it holds.
  /// [libraryPath] is where the exported note or folder is in its library,
  /// relative to the library's root: it names the book when the metadata
  /// gives no identifier, so the same note exported twice is one book
  /// (#1307). The `mimetype` entry and the container are written here,
  /// first; every other entry follows in whatever order the chapters are
  /// ready.
  static Future<EpubBook> start({
    required EpubContainer container,
    required String title,
    required String language,
    required String libraryPath,
    EpubMetadata metadata = const EpubMetadata(),
    String? cover,
    Uint8List? coverBytes,
  }) async {
    final book = EpubBook._(
      container,
      metadata.title ?? title,
      metadata.language ?? language,
      metadata,
      epubIdentifierOf(metadata, libraryPath),
    );
    final mimetype = ArchiveFile.string('mimetype', 'application/epub+zip')
      ..compression = CompressionType.none;
    container
      ..add(mimetype)
      ..add(ArchiveFile.string('META-INF/container.xml', _containerXml));
    if (cover != null) await book._addCover(cover, coverBytes);
    return book;
  }

  /// Copies the cover in and names it in the package.
  ///
  /// A type an EPUB cannot carry is no cover, not a failed book.
  Future<void> _addCover(String path, Uint8List? bytes) async {
    final extension = p.extension(path).toLowerCase();
    if (epubPictureMime(extension) == null) return;
    final href = '$epubImageDir/cover$extension';
    if (bytes == null) {
      await _container.addStored(href, path);
    } else {
      _storeBytes(bytes, href);
    }
    _cover = (id: 'cover-image', href: href, path: path);
  }

  /// Copies [absolutePath] into the book once, and answers the URL to use
  /// for it from a chapter in [fromDir] (both container-relative).
  ///
  /// Answers null — the picture stays out — when its type is not one an
  /// EPUB carries.
  Future<String?> imageHref(String fromDir, String absolutePath) async {
    final existing = hrefOf(fromDir, absolutePath);
    if (existing != null) return existing;
    final href = _numbered(absolutePath);
    if (href == null) return null;
    await _container.addStored(href, absolutePath);
    return p.posix.relative(href, from: fromDir);
  }

  /// [imageHref] for a picture that is no file: [bytes], named [name], which
  /// the book knows it by.
  String? imageBytesHref(String fromDir, String name, Uint8List bytes) {
    final existing = hrefOf(fromDir, name);
    if (existing != null) return existing;
    final href = _numbered(name);
    if (href == null) return null;
    _storeBytes(bytes, href);
    return p.posix.relative(href, from: fromDir);
  }

  /// The URL, from a chapter in [fromDir], of the picture at [path] — or
  /// named so — when the book has it already.
  String? hrefOf(String fromDir, String path) {
    final existing = _pictures[path];
    return existing == null
        ? null
        : p.posix.relative(existing.href, from: fromDir);
  }

  /// The place of the next picture, the one at [path], entered in the
  /// manifest; null when its type is not one an EPUB carries.
  String? _numbered(String path) {
    final extension = p.extension(path).toLowerCase();
    if (epubPictureMime(extension) == null) return null;
    final at = _picturesInOrder.length + 1;
    final href = '$epubImageDir/img-$at$extension';
    final picture = (id: 'img-$at', href: href, path: path);
    _pictures[path] = picture;
    _picturesInOrder.add(picture);
    return href;
  }

  /// Writes the picture [bytes] into the container as [href], stored, not
  /// deflated (#1305), as one on the disk is: a PNG, a JPEG, a GIF or a WebP
  /// is compressed already, and deflating it again costs the time it takes and
  /// saves nothing. Text entries stay deflated.
  void _storeBytes(Uint8List bytes, String href) => _container.add(
    ArchiveFile.bytes(href, bytes)..compression = CompressionType.none,
  );

  /// Adds one chapter, in spine order. [href] is container-relative (its
  /// folder, normally `text/`, mirrors the tree, so the links between
  /// chapters resolve as they do in the HTML zip).
  ///
  /// [fontFaces] are the maths fonts the chapter's formulas need, declared
  /// once for the whole book; [hasSvg] says the chapter embeds inline SVG
  /// (a formula), which the package must declare; [hasBoard] says it is a
  /// kanban board, whose style the book then carries (#1170).
  ///
  /// [folder] is the folder of the tree the chapter was in, `/`-separated
  /// and empty at the top: the nav nests a folder's chapters under its entry
  /// (#1308). [opensFolder] says the chapter is the folder's own page, which
  /// the nav then makes the folder's entry.
  void addChapter({
    required String href,
    required String title,
    required String body,
    String? fontFaces,
    bool hasSvg = false,
    bool hasBoard = false,
    String folder = '',
    bool opensFolder = false,
  }) {
    _fonts ??= fontFaces;
    _hasBoard = _hasBoard || hasBoard;
    final id = 'ch${_chapters.length + 1}';
    final xhtml = epubChapterXhtml(
      href: href,
      title: title,
      body: body,
      language: _language,
    );
    _container.add(ArchiveFile.string(href, xhtml));
    _chapters.add((
      id: id,
      href: href,
      title: title,
      svg: hasSvg,
      folder: folder,
      opensFolder: opensFolder,
    ));
  }

  /// Writes the styles, the nav, the package, and closes the container.
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _container.add(
      ArchiveFile.string(
        '$epubOpfDir/style.css',
        _hasBoard ? '$pageStyle$kanbanEpubStyle' : pageStyle,
      ),
    );
    _container.add(ArchiveFile.string('$epubOpfDir/fonts.css', _fonts ?? ''));
    if (_cover != null) {
      _container.add(
        ArchiveFile.string(
          '$epubOpfDir/cover.xhtml',
          epubCoverXhtml(
            coverHref: _cover!.href,
            title: _title,
            language: _language,
          ),
        ),
      );
    }
    _container.add(
      ArchiveFile.string(
        '$epubOpfDir/nav.xhtml',
        epubNavXhtml(chapters: _chapters, title: _title, language: _language),
      ),
    );
    _container.add(
      ArchiveFile.string(
        '$epubOpfDir/content.opf',
        epubContentOpf(
          title: _title,
          language: _language,
          metadata: _metadata,
          chapters: _chapters,
          pictures: _picturesInOrder,
          cover: _cover,
          identifier: _identifier,
        ),
      ),
    );
    await _container.close();
  }
}
