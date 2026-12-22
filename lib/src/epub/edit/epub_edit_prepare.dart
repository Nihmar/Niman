/// The part of a save that runs off the UI isolate: check, write, verify.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:niman/src/core/disk_stamp.dart';
import 'package:niman/src/epub/edit/epub_edit_check.dart';
import 'package:niman/src/epub/edit/epub_edit_refusal.dart';
import 'package:niman/src/epub/edit/epub_edit_verify.dart';
import 'package:niman/src/epub/edit/epub_font_key_guard.dart';
import 'package:niman/src/epub/edit/epub_save_failure.dart';
import 'package:niman/src/epub/edit/partial_file_blocking.dart';
import 'package:niman/src/epub/edit/zip_patch.dart';
import 'package:niman/src/epub/edit/zip_unsupported.dart';

/// Writes the book at [path], with [replacements] in place, the files of
/// [added] put in and those of [removed] left out, to [temp], and checks what
/// was written. Synchronous: it runs in an isolate.
///
/// The book must still be the file [opened] stamped, and must be one that
/// may be edited. Throws an [EpubSaveFailure] (or a [ZipEntryNotReplaceable]
/// for a name that cannot be replaced), and leaves nothing at [temp] when it
/// does.
void prepareEpubEdit({
  required String path,
  required DiskStamp opened,
  required Map<String, Uint8List> replacements,
  required String temp,
  Map<String, Uint8List> added = const {},
  Set<String> removed = const {},
  EpubVerifier? verify,
}) {
  try {
    _mustBeUnchanged(path, opened);
    final check = checkEpubEdit(path);
    if (check.refusal case final reason?) {
      throw EpubEditRefused(reason, check.detail);
    }
    for (final name in [...replacements.keys, ...removed]) {
      if (check.obfuscated.contains(name)) {
        throw ZipEntryNotReplaceable(
          name,
          "it is listed in the book's encryption.xml",
        );
      }
    }
    if (check.obfuscated.isNotEmpty) guardFontKey(path, replacements);
    patchZip(path, replacements, temp, added: added, removed: removed);
    verifyPatchedZip(path, temp, replacements, added: added, removed: removed);
    (verify ?? verifyEpubReads)(temp, {...replacements, ...added});
    _mustBeUnchanged(path, opened);
  } on ZipUnsupported catch (error) {
    dropPartialFileBlocking(temp);
    throw EpubEditRefused(EpubEditRefusal.unsupportedZip, error.detail);
  } on Object {
    dropPartialFileBlocking(temp);
    rethrow;
  }
}

void _mustBeUnchanged(String path, DiskStamp opened) {
  final now = DiskStamp.of(path);
  if (!opened.sameAs(now) || !_vouched(opened, path)) {
    throw EpubChangedOnDisk(path);
  }
}

/// [DiskStamp.vouches], for a book: hashed a chunk at a time, never read
/// whole.
bool _vouched(DiskStamp stamp, String path) {
  if (!stamp.isAmbiguous) return true;
  final known = stamp.digest;
  if (known == null) return false;
  final sink = _DigestSink();
  final input = sha256.startChunkedConversion(sink);
  final file = File(path).openSync();
  try {
    final buffer = Uint8List(1 << 20);
    for (;;) {
      final got = file.readIntoSync(buffer);
      if (got <= 0) break;
      input.addSlice(buffer, 0, got, false);
    }
  } finally {
    file.closeSync();
  }
  input.close();
  return sink.value.toString() == known;
}

final class _DigestSink implements Sink<Digest> {
  late Digest value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}
