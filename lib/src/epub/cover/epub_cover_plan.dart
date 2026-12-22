/// What changes in a book for a picture to become its cover.
library;

import 'dart:typed_data';

import 'package:archive/archive.dart' show InputFileStream;
import 'package:niman/src/epub/cover/epub_cover_package.dart';
import 'package:niman/src/epub/cover/epub_cover_page.dart';
import 'package:niman/src/epub/cover/epub_cover_picture.dart';
import 'package:niman/src/epub/cover/epub_cover_uses.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:path/path.dart' as p;

/// The files of a book a new cover changes, by their paths in the zip.
final class EpubCoverPlan {
  /// The files [replaced] and [added], with what they hold, and those
  /// [removed]; the cover is at [cover].
  const new({
    required this.cover,
    required this.replaced,
    required this.added,
    required this.removed,
  });

  /// Where the cover is.
  final String cover;

  /// The files written again.
  final Map<String, Uint8List> replaced;

  /// The files put in.
  final Map<String, Uint8List> added;

  /// The files taken out.
  final Set<String> removed;
}

/// Plans [picture] as the cover of the book at [path] (absolute).
///
/// - The package names the picture as each version does: `cover-image` in
///   EPUB 3, `<meta name="cover">` in both.
/// - The page that shows the cover, when the book has one, shows the new
///   picture: the page the guide or the landmarks call the cover, and the
///   first of the spine. A book without one is given none.
/// - The old picture goes, unless something else of the book names it; the
///   new one then takes its item, so whatever names the item by its id
///   follows, and its very place when it is of the same type.
///
/// Synchronous, for an isolate. Throws an [EpubRefused] for a book that
/// cannot be read as one.
EpubCoverPlan planEpubCover(String path, EpubCoverPicture picture) {
  final input = InputFileStream(path);
  try {
    return _plan(EpubArchive.open(input), picture);
  } finally {
    input.closeSync();
  }
}

EpubCoverPlan _plan(EpubArchive archive, EpubCoverPicture picture) {
  final opf = archive.packagePath();
  final bytes = archive.bytes(opf, limit: epubMaxTextBytes);
  if (bytes == null) {
    throw EpubRefused(EpubRefusal.notABook, '"$opf" is not in the book');
  }
  final package = CoverPackage.read(opf, bytes);
  final shown = _coverPages(archive, package);
  final declared = package.cover?.path;
  final main = declared ?? shown.pictures.firstOrNull;
  final old = {?declared, ...shown.pictures};
  final used = old.isEmpty
      ? const <String>{}
      : picturesUsed(
          archive,
          package,
          old,
          read: {for (final page in shown.pages) page.path: page.without(old)},
        );
  final item = main == null ? null : package.itemAt(main);

  final replaced = <String, Uint8List>{};
  final added = <String, Uint8List>{};
  final removed = <String>{};
  final names = {for (final name in archive.names) name.toLowerCase()};
  for (final gone in old) {
    if (used.contains(gone)) continue;
    // The main picture's item becomes the new cover's.
    final other = gone == main ? null : package.itemAt(gone);
    if (other != null && !package.drop(other)) continue;
    if (archive.has(gone)) removed.add(gone);
  }
  final kept = main == null || used.contains(main);
  final String place;
  if (!kept && archive.has(main) && _sameType(main, picture.extension)) {
    place = main;
    removed.remove(main);
    replaced[main] = picture.bytes;
  } else {
    place = _freePlace(
      main == null ? _pictureFolder(package) : p.posix.dirname(main),
      picture.extension,
      {...names, for (final item in package.items) item.path.toLowerCase()},
    );
    added[place] = picture.bytes;
  }

  if (item == null || kept) {
    package.add(place, picture.mediaType);
  } else {
    package.retarget(item, place, picture.mediaType);
  }
  for (final picture in old) {
    if (picture != place) package.follow(picture, place);
  }
  if (package.written case final bytes?) replaced[opf] = bytes;
  for (final page in shown.pages) {
    final now = page.showing(old, place, picture);
    if (now != null) replaced[page.path] = now;
  }
  return EpubCoverPlan(
    cover: place,
    replaced: replaced,
    added: added,
    removed: removed,
  );
}

/// The pages of the book that show its cover, and the pictures they draw as
/// it: the package's own cover, or the one picture of a page that is the
/// cover without drawing that.
({List<CoverPage> pages, Set<String> pictures}) _coverPages(
  EpubArchive archive,
  CoverPackage package,
) {
  final declared = package.cover?.path;
  final navigation = package.navigation;
  final nav = navigation == null
      ? null
      : archive.bytes(navigation, limit: epubMaxTextBytes);
  final called = {
    ...package.guideCovers,
    if (navigation != null && nav != null) ...landmarkCovers(navigation, nav),
  };
  final pages = <CoverPage>[];
  final pictures = <String>{};
  for (final path in {...called, ?package.firstPage}) {
    // The guide may name the picture itself.
    if (package.itemAt(path)?.isPicture ?? false) continue;
    final bytes = archive.bytes(path, limit: epubMaxTextBytes);
    final page = bytes == null ? null : CoverPage.read(path, bytes);
    if (page == null) continue;
    if (declared != null && page.shows(declared)) {
      pages.add(page);
      continue;
    }
    final only = page.onlyPicture;
    if (only == null) continue;
    // A first page that nothing calls the cover is one when it is a picture
    // and nothing else, in a book that names no cover.
    if (called.contains(path) || (declared == null && !page.hasText)) {
      pages.add(page);
      pictures.add(only);
    }
  }
  return (pages: pages, pictures: pictures);
}

/// Whether the file at [path] is named as [extension] files are.
bool _sameType(String path, String extension) {
  final own = p.posix.extension(path).toLowerCase();
  return own == extension || (own == '.jpeg' && extension == '.jpg');
}

/// The folder the book keeps its pictures in, or its package's.
String _pictureFolder(CoverPackage package) {
  final picture = package.items.where((item) => item.isPicture).firstOrNull;
  return picture == null ? package.dir : p.posix.dirname(picture.path);
}

/// `cover` in [folder], numbered when the book has one: a name is taken
/// whatever its case, since the format says no two may differ by it alone.
String _freePlace(String folder, String extension, Set<String> taken) {
  String named(String name) => p.posix.normalize(p.posix.join(folder, name));
  var place = named('cover$extension');
  for (var n = 2; taken.contains(place.toLowerCase()); n++) {
    place = named('cover-$n$extension');
  }
  return place;
}
