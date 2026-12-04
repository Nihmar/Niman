/// A comic's archive, read within bounds (#1420).
///
/// A comic is a `.cbz` (zip), `.cbr` (RAR), `.cb7` (7z) or `.cbt` (tar): an
/// archive of pictures, from the internet, and it can be hostile. It is read
/// from its file by `package:koni_archive` — never held whole, a page at a
/// time — and its page count and the sizes its entries declare are checked
/// before anything is unpacked, every page is unpacked against its own
/// bound.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:koni_archive/io.dart';
import 'package:niman/src/comic/comic_costly.dart';
import 'package:niman/src/comic/comic_info.dart';
import 'package:niman/src/comic/comic_page.dart';
import 'package:niman/src/comic/comic_refused.dart';
import 'package:niman/src/comic/natural_order.dart';
import 'package:path/path.dart' as p;

/// The most pages a comic may hold.
const int comicMaxPages = 20000;

/// The most one page may unpack to, in bytes.
const int comicMaxPageBytes = 64 << 20;

/// The most a costly archive's pages may unpack to together, in bytes.
///
/// Its reader holds what it decodes while it reads, and the pages are kept
/// on disk besides; a phone has neither for a comic past this.
const int comicMaxCostlyBytes = 1 << 30;

/// The most entries an archive may declare, pages or not.
const int _maxEntries = 100000;

/// The most a `ComicInfo.xml` may unpack to.
const int _maxInfoBytes = 1 << 20;

/// What Flutter decodes on every platform it runs on.
const Set<String> _pictureExtensions = {
  '.jpg',
  '.jpeg',
  '.png',
  '.gif',
  '.webp',
  '.bmp',
};

/// The archive of a comic: its pages in reading order, and what it says of
/// itself.
final class ComicArchive {
  new _(
    this._archive,
    this._entries,
    this._positions,
    this.pages,
    this.info,
    this.costly,
  );

  /// Opens the comic at [path].
  ///
  /// Throws [ComicRefused] for a file that is not a comic it can read, and
  /// a [FileSystemException] for one that cannot be opened.
  static Future<ComicArchive> open(String path) async {
    final Archive archive;
    try {
      archive = await openArchiveFile(
        path,
        options: const ArchiveReadOptions(
          maxEntrySize: comicMaxPageBytes,
          maxEntryCount: _maxEntries,
          maxContainerDecodeSize: comicMaxCostlyBytes,
        ),
      );
    } on FileSystemException {
      rethrow;
    } on EncryptedArchiveException catch (error) {
      throw ComicRefused(ComicRefusal.protected, '$error');
    } on SizeLimitExceededException catch (error) {
      throw ComicRefused(ComicRefusal.tooLarge, '$error');
    } on Object catch (error) {
      throw ComicRefused(ComicRefusal.notAComic, '$error');
    }
    try {
      final costly = await _isCostly(archive, path);
      return await _read(archive, costly);
    } on Object {
      await archive.close();
      rethrow;
    }
  }

  final Archive _archive;
  final List<ArchiveEntry> _entries;
  final List<int> _positions;

  /// The pages, in reading order: the natural order of their paths.
  final List<ComicPage> pages;

  /// The first `ComicInfo.xml` of the archive; null when it has none or it
  /// is not one.
  final ComicInfo? info;

  /// Whether a page is costly to reach: 7z, and RAR packed as one solid
  /// stream. Such an archive is read once, in [storageOrder], into the page
  /// cache (see `comic_costly.dart`).
  final bool costly;

  /// The indexes of the pages in the order the archive stores them, the
  /// order that is cheapest to read them all in.
  List<int> get storageOrder =>
      List<int>.generate(pages.length, (i) => i)
        ..sort((a, b) => _positions[a].compareTo(_positions[b]));

  /// Page [index] unpacked. Throws what the reader throws for a page that is
  /// corrupt, and [ComicRefused] ([ComicRefusal.tooLarge]) for one that
  /// unpacks past its bound.
  Future<Uint8List> pageBytes(int index) async {
    try {
      return await _archive.readBytes(
        _entries[index],
        maxSize: comicMaxPageBytes,
      );
    } on SizeLimitExceededException catch (error) {
      throw ComicRefused(ComicRefusal.tooLarge, '$error');
    }
  }

  /// The first [length] bytes of page [index], or all of it when it is
  /// shorter: the reader stops where they end, so a page's size is read
  /// without unpacking the rest of it.
  Future<Uint8List> pageHead(int index, int length) async {
    final head = BytesBuilder(copy: false);
    // Leaving the loop cancels the entry's stream.
    await for (final chunk in _archive.openRead(_entries[index])) {
      head.add(chunk);
      if (head.length >= length) break;
    }
    final bytes = head.takeBytes();
    return bytes.length <= length
        ? bytes
        : Uint8List.sublistView(bytes, 0, length);
  }

  /// Closes the file. A reader still going gets an error.
  Future<void> close() => _archive.close();
}

Future<bool> _isCostly(Archive archive, String path) async {
  switch (archive.format.name) {
    case '7z':
      return true;
    case 'rar':
      final solid = rarIsSolid(await _head(path, rarHeadLength));
      // A header it cannot read is taken as the worse case.
      return solid ?? true;
    default:
      return false;
  }
}

Future<Uint8List> _head(String path, int length) async {
  final file = await File(path).open();
  try {
    return await file.read(length);
  } finally {
    await file.close();
  }
}

Future<ComicArchive> _read(Archive archive, bool costly) async {
  final found = <({ArchiveEntry entry, int position})>[];
  ArchiveEntry? info;
  var infoDepth = 0;
  var encrypted = 0;
  final entries = archive.entries;
  for (var position = 0; position < entries.length; position++) {
    final entry = entries[position];
    if (!entry.isFile || entry.pathEscapedRoot) continue;
    final path = entry.path;
    if (_isHidden(path)) continue;
    final name = p.posix.basename(path);
    if (name.toLowerCase() == 'comicinfo.xml') {
      final depth = '/'.allMatches(path).length;
      if (!entry.isEncrypted && (info == null || depth < infoDepth)) {
        info = entry;
        infoDepth = depth;
      }
      continue;
    }
    if (!_pictureExtensions.contains(p.posix.extension(path).toLowerCase())) {
      continue;
    }
    if (entry.isEncrypted) {
      encrypted++;
      continue;
    }
    if (entry.uncompressedSize > comicMaxPageBytes) {
      throw ComicRefused(
        ComicRefusal.tooLarge,
        '"$path" unpacks to ${entry.uncompressedSize} bytes, over '
        '$comicMaxPageBytes',
      );
    }
    found.add((entry: entry, position: position));
  }
  if (found.isEmpty) {
    throw encrypted > 0
        ? ComicRefused(ComicRefusal.protected, '$encrypted encrypted pages')
        : const ComicRefused(ComicRefusal.noPages, 'no pictures in it');
  }
  if (found.length > comicMaxPages) {
    throw ComicRefused(
      ComicRefusal.tooLarge,
      '${found.length} pages, over $comicMaxPages',
    );
  }
  found.sort((a, b) => compareNatural(a.entry.path, b.entry.path));
  final declared = found.fold<int>(
    0,
    (sum, page) => sum + page.entry.uncompressedSize,
  );
  if (costly && declared > comicMaxCostlyBytes) {
    throw ComicRefused(
      ComicRefusal.tooLarge,
      'its pages unpack to $declared bytes, over $comicMaxCostlyBytes',
    );
  }
  return ComicArchive._(
    archive,
    [for (final page in found) page.entry],
    [for (final page in found) page.position],
    [
      for (final page in found)
        ComicPage(
          name: page.entry.path,
          size: page.entry.uncompressedSize,
          crc32: page.entry.crc32,
        ),
    ],
    info == null ? null : await _infoOf(archive, info),
    costly,
  );
}

/// Whether a segment of [path] hides it: a folder macOS adds
/// (`__MACOSX/`), or a name that starts with a dot (its `._` resource
/// forks, `.DS_Store`).
bool _isHidden(String path) =>
    path.split('/').any((s) => s.startsWith('.') || s == '__MACOSX');

Future<ComicInfo?> _infoOf(Archive archive, ArchiveEntry entry) async {
  try {
    final bytes = await archive.readBytes(entry, maxSize: _maxInfoBytes);
    return ComicInfo.parse(
      utf8.decode(bytes, allowMalformed: true).replaceFirst('\uFEFF', ''),
    );
  } on Object {
    // A comic is no less readable for a damaged description of it.
    return null;
  }
}
