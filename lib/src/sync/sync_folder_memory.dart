/// What a full sync remembers of the server's folders between runs
/// (#1492), so a folder the server says has not changed is not listed
/// again.
///
/// A server whose collection ETags change with the whole subtree — the probe
/// checks it (`WebDavCapabilities.collectionEtags`) — says a folder, and
/// everything under it, is as it was when its ETag is the one seen before.
/// Then the entries listed then are the entries now, and the walk takes them
/// from here instead of asking.
///
/// What makes that safe, in the order it matters:
///
/// - The ETag is the one the **parent's** listing gave, read before the
///   folder itself was listed, so the entries kept are at least as new as the
///   ETag kept with them. A change in between shows as an ETag that differs
///   at the next run, never as a change that goes unseen.
/// - What is kept is the **listing**, not the agreed rows: a file the last
///   run could not download is still on the server, and a skipped folder
///   must still show it, or its retry would stop.
/// - A run writes its own changes to the server, which move the ETags of the
///   folders it wrote in; the next run lists those and remembers them again.
/// - The ETag is stamped with the destination's URL and the scan rules
///   ([kSyncScanRules]): another server, or a walk that now keeps other
///   paths, never matches.
/// - Nothing is kept unless the whole walk finished, and a folder the walk
///   did not reach is forgotten.
/// - A server with no usable collection ETags, or a folder with no ETag,
///   walks as before.
library;

import 'package:niman/src/sync/sync_folder_listing.dart';
import 'package:niman/src/sync/sync_folder_store.dart';

/// The version of what a walk keeps: raise it when `isSyncablePath` or
/// `syncDescends` change, so the listings made under the old rules are not
/// taken for the new.
const int kSyncScanRules = 1;

/// A walk's memory of the server's folders: what it knew coming in and what
/// it learned.
final class SyncFolderMemory {
  /// A memory over [store] for the library at [root], whose destination is
  /// [url].
  new({required this.store, required this.root, required this.url});

  /// Where the listings are kept.
  final SyncFolderStore store;

  /// The library's absolute root.
  final String root;

  /// The destination's URL, which the ETags are stamped with.
  final String url;

  Map<String, String> _known = const {};
  final Map<String, ({String etag, String listing})> _fresh = {};

  /// How many folders the walk skipped.
  int skipped = 0;

  /// How many folders the walk listed.
  int listed = 0;

  /// Reads the ETags kept before.
  Future<void> load() async => _known = await store.etags(root);

  /// [etag] as it is kept, or null for a folder the server gave none.
  String? stamp(String? etag) =>
      etag == null || etag.isEmpty ? null : '$kSyncScanRules|$url|$etag';

  /// Whether the folder at [path] is the one kept under [stamp].
  bool unchanged(String path, String? stamp) =>
      stamp != null && _known[path] == stamp;

  /// What was listed under [path] when it was last walked, or null when it
  /// cannot be read.
  Future<FolderListing?> reuse(String path) async {
    final text = await store.listing(root, path);
    return text == null ? null : decodeFolderListing(text);
  }

  /// Remembers the folder at [path], listed now as [listing] under [stamp].
  void record(String path, String stamp, FolderListing listing) {
    _fresh[path] = (etag: stamp, listing: encodeFolderListing(listing));
  }

  /// Keeps what the walk learned and forgets the folders it did not reach
  /// ([reached] is every folder it knows). Called once, when the walk
  /// finished.
  Future<void> save(Set<String> reached) =>
      store.replace(root, upserts: _fresh, keep: reached);
}
