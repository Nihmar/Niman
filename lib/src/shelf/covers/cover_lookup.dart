/// Looking for a cover among those kept (#1522).
library;

import 'dart:typed_data';

import 'package:niman/src/core/bounded_folder_cache.dart';
import 'package:niman/src/shelf/covers/cover_key.dart';

/// What the cache has of a book: the `key` its cover is kept under, and the
/// cover `kept`, if any (empty for a book kept as having none).
typedef CoverLookup = ({String key, Uint8List? kept});

/// Looks in [cache] for the cover of the file at [path] (absolute), whose
/// content [fingerprint] tells apart; null when it has no key, its file
/// being gone.
///
/// A fingerprinted book is looked for under its fingerprint first. A cover
/// made before the fingerprint was known is kept under the key of the file
/// (path, size and time): when that is there it is taken, and kept under the
/// fingerprint too, so the book is not opened again.
Future<CoverLookup?> lookUpCover(
  BoundedFolderCache cache,
  String path,
  String? fingerprint,
) async {
  if (fingerprint == null) {
    final key = await coverKeyOfFile(path);
    return key == null ? null : (key: key, kept: await cache.read(key));
  }
  final key = coverKeyOfFingerprint(fingerprint);
  final kept = await cache.read(key);
  if (kept != null) return (key: key, kept: kept);
  final byFile = await coverKeyOfFile(path);
  final older = byFile == null ? null : await cache.read(byFile);
  if (older != null) await cache.write(key, older);
  return (key: key, kept: older);
}
