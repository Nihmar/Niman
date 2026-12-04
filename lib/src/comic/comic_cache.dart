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
/// A comic is read by an isolate of its own, and an app may run twice, so a
/// folder in use is told by a heartbeat file the reader keeps fresh while
/// it runs, not by anything in memory: pruning spares a folder whose
/// heartbeat is recent, and one a crashed reader left becomes prunable
/// again.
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

/// How often a reader refreshes its folder's heartbeat.
const Duration comicHeartbeatEvery = Duration(minutes: 1);

/// How old a heartbeat may be for its folder to count as in use.
const Duration comicHeartbeatMaxAge = Duration(minutes: 3);

const String _manifestName = 'manifest.json';
const String _heartbeatName = '.open';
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

/// Makes [folder] if it is not there, marks it used and open now, and keeps
/// the cache within its bounds, [folder] never among the ones taken.
Future<void> keepComicFolder(String cacheDir, String folder) async {
  await Directory(folder).create(recursive: true);
  markEpubFolderUsed(folder);
  beatComicFolder(folder);
  dropStaleTemps(folder);
  pruneComicCache(cacheDir, folder);
}

/// Keeps the cache within its bounds after [folder] has grown; the folders
/// of other comics that are open are spared.
void pruneComicCache(String cacheDir, String folder) => pruneEpubCache(
  cacheDir,
  keep: folder,
  maxBytes: comicCacheMaxBytes,
  maxFolders: comicCacheMaxFolders,
  isInUse: comicFolderInUse,
);

/// Tells that a reader has [folder] open, as of now.
void beatComicFolder(String folder) {
  try {
    final beat = File(p.join(folder, _heartbeatName));
    if (beat.existsSync()) {
      beat.setLastModifiedSync(DateTime.now());
    } else {
      beat.writeAsBytesSync(const []);
    }
  } on FileSystemException {
    // No folder, or no room: the folder is only the more prunable.
  }
}

/// Tells that the reader of [folder] is done with it.
void endComicFolderBeat(String folder) {
  try {
    File(p.join(folder, _heartbeatName)).deleteSync();
  } on FileSystemException {
    // Already gone.
  }
}

/// Whether a reader had [folder] open within [comicHeartbeatMaxAge].
bool comicFolderInUse(String folder) {
  try {
    final modified = File(p.join(folder, _heartbeatName)).statSync().modified;
    return DateTime.now().difference(modified) < comicHeartbeatMaxAge;
  } on FileSystemException {
    return false;
  }
}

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
