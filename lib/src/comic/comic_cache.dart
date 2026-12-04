/// The folder of the app's cache a comic's manifest and its pages are kept
/// in (#1420): one folder a comic, kept within a size.
///
/// The folder is named by the comic's path, size and modification time, so a
/// comic changed on disk gets a new one, as the EPUB's pictures do
/// (`epub_picture_cache.dart`, whose marking, whole writes and pruning this
/// reuses). It holds `manifest.json` once every page is measured, and for a
/// costly archive the pages themselves, one file each, flat so that pruning
/// counts them.
///
/// For the isolate that reads the comic (`comic_worker.dart`): the writes
/// and the pruning it calls are synchronous file work.
library;

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:niman/src/comic/comic_manifest.dart';
import 'package:niman/src/epub/epub_picture_cache.dart';
import 'package:path/path.dart' as p;

/// The most bytes the folders of all the comics may take.
const int comicCacheMaxBytes = 1 << 30;

/// The most folders (comics) the cache keeps.
const int comicCacheMaxFolders = 100;

const String _manifestName = 'manifest.json';
const String _pagePrefix = 'page-';

/// The folder of [cacheDir] for the comic at [path], of [size] bytes and
/// last changed at [modified].
String comicFolderOf(
  String cacheDir,
  String path,
  int size,
  DateTime modified,
) {
  final key = '$path\n$size\n${modified.microsecondsSinceEpoch}';
  return p.join(cacheDir, sha1.convert(utf8.encode(key)).toString());
}

/// The file page [index] is kept in under [folder].
File cachedPageFile(String folder, int index) =>
    File(p.join(folder, '$_pagePrefix$index'));

/// Makes [folder] if it is not there, marks it used now and keeps the
/// cache within its bounds, [folder] never among the ones taken.
Future<void> keepComicFolder(String cacheDir, String folder) async {
  await Directory(folder).create(recursive: true);
  markEpubFolderUsed(folder);
  dropStaleTemps(folder);
  pruneEpubCache(
    cacheDir,
    keep: folder,
    maxBytes: comicCacheMaxBytes,
    maxFolders: comicCacheMaxFolders,
  );
}

/// Keeps the cache within its bounds after [folder] has grown.
void pruneComicCache(String cacheDir, String folder) => pruneEpubCache(
  cacheDir,
  keep: folder,
  maxBytes: comicCacheMaxBytes,
  maxFolders: comicCacheMaxFolders,
);

/// Writes page [index]'s [bytes] under [folder], whole or not at all.
void writeCachedPage(String folder, int index, List<int> bytes) =>
    writePictureWhole(cachedPageFile(folder, index), bytes);

/// The indexes of the pages [folder] holds.
Future<Set<int>> cachedPages(String folder) async {
  final held = <int>{};
  try {
    await for (final entry in Directory(folder).list(followLinks: false)) {
      final name = p.basename(entry.path);
      if (entry is File && name.startsWith(_pagePrefix)) {
        final index = int.tryParse(name.substring(_pagePrefix.length));
        if (index != null) held.add(index);
      }
    }
  } on FileSystemException {
    // No folder yet: no page.
  }
  return held;
}

/// The manifest [folder] holds; null when it holds none, or one that is not
/// readable.
Future<ComicManifest?> readManifest(String folder) async {
  try {
    final text = await File(p.join(folder, _manifestName)).readAsString();
    return ComicManifest.fromJson(jsonDecode(text));
  } on FileSystemException {
    return null;
  } on FormatException {
    return null;
  }
}

/// Writes [manifest] under [folder], whole or not at all.
void writeManifest(String folder, ComicManifest manifest) => writePictureWhole(
  File(p.join(folder, _manifestName)),
  utf8.encode(jsonEncode(manifest.toJson())),
);
