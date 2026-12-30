import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/markdown/note_bytes.dart';
import 'package:niman/src/markdown/note_load.dart';
import 'package:niman/src/sync/sync_store.dart';
import 'package:path/path.dart' as p;

/// The version of a note this device last agreed on with the server, which
/// its text has grown from.
typedef LiveBase = ({String text, String hash});

/// The note at [file] as its editor has it, with the hashes of its bytes; null
/// when it cannot be read.
Future<({String text, String sha1, String sha256})?> readLiveFile(
  String file,
) => runApart(() {
  try {
    final bytes = File(file).readAsBytesSync();
    return (
      text: normalizedLineEndings(decodeNoteText(bytes)),
      sha1: '${sha1.convert(bytes)}',
      sha256: '${sha256.convert(bytes)}',
    );
  } on FileSystemException {
    return null;
  }
});

/// What this device and the server last agreed the note at [path] of the
/// library at [root] is, or null when they never did, or its text is gone.
Future<LiveBase?> agreedOn(
  SyncStore store,
  NoteOps ops,
  String root,
  String path,
) async {
  final row = await store.item(root, path);
  final etag = row?.remoteEtag;
  if (row == null || etag == null) return null;
  final hash = etag.replaceAll('"', '');
  final file = p.joinAll([root, ...p.posix.split(path)]);
  final agreed = row.localSha256;
  final disk = await readLiveFile(file);
  if (disk?.sha256 == agreed) return (text: disk!.text, hash: hash);
  final version = row.baseVersion;
  if (version == null) return null;
  return (
    text: normalizedLineEndings(await ops.readNoteVersion(path, version)),
    hash: hash,
  );
}
