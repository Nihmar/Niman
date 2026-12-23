/// Where a comic read online is left, on this device (#1526).
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:niman/src/comic/comic_choice.dart';
import 'package:niman/src/comic/comic_choice_store.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/outside_books.dart';
import 'package:niman/src/reading/position_store.dart';
import 'package:niman/src/reading/reading_chapter.dart';
import 'package:niman/src/reading/reading_positions.dart';

/// The key a comic of a catalog is kept under in `OutsideBooks`: the
/// catalog's id and a hash of the entry's, as `opds:<catalog>:<hash>`.
///
/// Never the same as the key of a book opened from a file (`id:…`,
/// `sha256:…`), which no `opds:` begins. An entry's id is a URL or a UUID of
/// any length, so it is hashed, and the catalog's goes in the clear, so that
/// one catalog's comics can be told from another's.
String onlineComicKey(String catalogId, String entryId) =>
    'opds:$catalogId:'
    '${sha256.convert(utf8.encode(entryId)).toString().substring(0, 32)}';

/// The place and the choices of a comic read online: the device's, in
/// [OutsideBooks] under its [onlineComicKey]; and, once the comic is a file of
/// the library as well (it was downloaded), the library's, which are written
/// beside them so that the file opens where the reader is.
///
/// Where no place is kept on the device, the comic starts where the server
/// says it was last read, when it says ([serverPage], counted from 1).
final class OnlineComicPlaces implements PositionStore, ComicChoiceStore {
  /// The places of the comic under [key], kept in [device].
  ///
  /// [inLibrary] answers the library-relative path of the comic's file when
  /// it has one, with the [positions] of that library.
  new({
    required this.device,
    required this.key,
    this.serverPage,
    this.positions,
    this.inLibrary,
  });

  /// What the device keeps of the books read outside a library.
  final OutsideBooks device;

  /// The comic's key in [device].
  final String key;

  /// The page the server last saw read, counted from 1.
  final int? serverPage;

  /// The reading positions of the library the comic may be downloaded into.
  final ReadingPositions? positions;

  /// The library-relative path of the comic's file, or null while it has none.
  final String? Function()? inLibrary;

  /// The path in the library to mirror to, when there is one.
  String? get _mirror => inLibrary?.call();

  @override
  Future<BookLocation?> read(String key) async {
    final kept = await device.read(key);
    if (kept != null) return kept;
    final page = serverPage;
    return page == null ? null : PdfLocation(page: page);
  }

  @override
  Future<void> write(
    String key,
    BookLocation location, {
    double? progress,
    ReadingChapter? chapter,
  }) async {
    await device.write(key, location, progress: progress);
    final path = _mirror;
    if (path != null) {
      await positions?.write(path, location, progress: progress);
    }
  }

  @override
  Future<ComicChoice> comicChoice(String key) => device.comicChoice(key);

  @override
  Future<void> setComicChoice(String key, ComicChoice choice) async {
    await device.setComicChoice(key, choice);
    final path = _mirror;
    if (path != null) await positions?.setComicChoice(path, choice);
  }
}
