/// The file formats an acquisition link can carry, and which of them
/// Niman opens.
library;

import 'package:niman/src/comic/comic_files.dart';
import 'package:path/path.dart' as p;

/// What an acquisition delivers.
///
/// Niman opens EPUB, PDF and the comic archives; the others are listed, so
/// the shelf can say what a book is, but not offered for download.
enum OpdsFormat {
  /// An EPUB.
  epub(isOpenable: true),

  /// A PDF.
  pdf(isOpenable: true),

  /// A comic in a zip.
  cbz(isOpenable: true),

  /// A comic in a RAR.
  cbr(isOpenable: true),

  /// A comic in a 7z.
  cb7(isOpenable: true),

  /// A comic in a tar.
  cbt(isOpenable: true),

  /// A Mobipocket book.
  mobi(isOpenable: false),

  /// A Kindle KF8 book.
  azw3(isOpenable: false),

  /// A FictionBook.
  fb2(isOpenable: false),

  /// A DjVu document.
  djvu(isOpenable: false),

  /// Anything else: an XHTML page, a plain archive, a format nobody named.
  other(isOpenable: false);

  new({required this.isOpenable});

  /// Whether Niman opens this format.
  final bool isOpenable;

  /// The extension a file of this format is given in the library, with its
  /// dot; empty for [other], which has none to say.
  String get extension => switch (this) {
    other => '',
    _ => '.$name',
  };

  /// The format a link of [type] delivers, or null when the type is too
  /// general to say (a zip, a RAR, an octet stream): the file's name then
  /// does ([fromName]).
  static OpdsFormat? fromType(String? type) {
    final media = _mediaType(type);
    if (media == null || media.isEmpty) return null;
    return _byType[media] ?? (_generic.contains(media) ? null : other);
  }

  /// The format a file called [name] has, by its extension, or null when
  /// the extension says nothing: [name] may be a URL's path or a link's
  /// title.
  static OpdsFormat? fromName(String? name) {
    if (name == null || name.isEmpty) return null;
    final extension = p.url.extension(name).toLowerCase();
    if (comicExtensions.contains(extension)) {
      return switch (extension) {
        '.cbz' => cbz,
        '.cbr' => cbr,
        '.cb7' => cb7,
        _ => cbt,
      };
    }
    return _byExtension[extension];
  }

  /// A title that is only a format's name (`EPUB`, `CBZ`), as Calibre-Web
  /// writes it on its acquisition links, or null.
  static OpdsFormat? fromLabel(String? title) {
    if (title == null) return null;
    final label = title.trim().toLowerCase();
    return _byExtension['.$label'] ?? fromName('x.$label');
  }

  /// The media type of [type] without its parameters, lowercased.
  static String? _mediaType(String? type) {
    if (type == null) return null;
    final end = type.indexOf(';');
    return (end < 0 ? type : type.substring(0, end)).trim().toLowerCase();
  }

  static const Map<String, OpdsFormat> _byType = {
    'application/epub+zip': epub,
    'application/pdf': pdf,
    'application/x-cbz': cbz,
    'application/vnd.comicbook+zip': cbz,
    'application/comicbook+zip': cbz,
    'application/x-cbr': cbr,
    'application/vnd.comicbook-rar': cbr,
    'application/x-cb7': cb7,
    'application/x-cbt': cbt,
    'application/x-mobipocket-ebook': mobi,
    'application/x-mobi8-ebook': azw3,
    'application/vnd.amazon.ebook': azw3,
    'application/vnd.amazon.mobi8-ebook': azw3,
    'application/x-fictionbook+xml': fb2,
    'application/fb2+zip': fb2,
    'application/x-zip-compressed-fb2': fb2,
    'image/vnd.djvu': djvu,
    'image/x-djvu': djvu,
  };

  static const Set<String> _generic = {
    'application/zip',
    'application/x-zip-compressed',
    'application/octet-stream',
    'application/x-rar-compressed',
    'application/vnd.rar',
    'application/x-rar',
    'application/x-7z-compressed',
    'application/x-tar',
    'application/gzip',
  };

  static const Map<String, OpdsFormat> _byExtension = {
    '.epub': epub,
    '.pdf': pdf,
    '.mobi': mobi,
    '.prc': mobi,
    '.azw': mobi,
    '.azw3': azw3,
    '.fb2': fb2,
    '.djvu': djvu,
    '.djv': djvu,
  };
}
