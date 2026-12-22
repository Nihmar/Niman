/// What changing a book's details changes in its zip: its package document,
/// and in it only the fields that were changed.
library;

import 'dart:typed_data';

import 'package:archive/archive_io.dart' show InputFileStream;
import 'package:niman/src/epub/details/details_writer.dart';
import 'package:niman/src/epub/details/epub_details.dart';
import 'package:niman/src/epub/details/epub_details_field.dart';
import 'package:niman/src/epub/details/epub_details_read.dart';
import 'package:niman/src/epub/details/metadata_editor.dart';
import 'package:niman/src/epub/edit/epub_edit_verify.dart';
import 'package:niman/src/epub/edit/epub_save_failure.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/epub_text_bytes.dart';
import 'package:niman/src/epub/package/package_document.dart';
import 'package:niman/src/epub/package/package_metadata.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_plan.dart';
import 'package:xml/xml.dart';

/// Plans the book at [path], which said [was] when it was read, saying
/// [now], as changed [at]. Synchronous, for an isolate.
///
/// Throws an [EpubRefused] when the book is damaged, an [EpubChangedOnDisk]
/// when what is changed is not what the book says any more, and an
/// [EpubSaveUnverified] when it would not read back as asked.
EpubRewritePlan planEpubDetails(
  String path,
  EpubDetails was,
  EpubDetails now,
  DateTime at,
) {
  final String package;
  final Uint8List bytes;
  final input = InputFileStream(path);
  try {
    final archive = EpubArchive.open(input);
    package = archive.packagePath();
    bytes = archive.bytes(package)!;
  } finally {
    input.closeSync();
  }
  final asked = now.tidied;
  if (asked.title.isEmpty) throw ArgumentError.value(now, 'now', 'no title');
  final changed = asked.changedFrom(was.tidied);
  final current = epubDetailsOf(XmlDocument.parse(decodeEpubText(bytes)));
  if (changed.any((field) => !was.same(field, current))) {
    throw EpubChangedOnDisk(path);
  }
  final written = writtenEpubDetails(package, bytes, asked, changed, at);
  return EpubRewritePlan(
    replaced: {package: ?written},
    verify: _verifier(current, asked, changed),
  );
}

/// The package document at [path] of the zip, whose file is [bytes], with
/// the fields [changed] as [now] has them; null when that changes nothing.
Uint8List? writtenEpubDetails(
  String path,
  Uint8List bytes,
  EpubDetails now,
  Set<EpubDetailsField> changed,
  DateTime at,
) {
  final package = PackageDocument.read(path, bytes);
  final opf = XmlDocument.parse(package.document.source);
  final metadata = PackageMetadata.of(opf)!;
  final was = epubDetailsOf(opf);
  final editor = MetadataEditor.of(package, opf, metadata);
  writeDetails(editor, was, was.taking(now, changed), at);
  final written = editor.written;
  if (written == null) return null;
  _mustSay(
    epubDetailsOf(XmlDocument.parse(decodeEpubText(written))),
    was,
    now,
    changed,
  );
  return written;
}

/// The check of the written book: that it reads as one, and says what was
/// asked. A function of its own: the closure goes to an isolate.
EpubVerifier _verifier(
  EpubDetails was,
  EpubDetails now,
  Set<EpubDetailsField> changed,
) => (patched, replaced) {
  verifyEpubReads(patched, replaced);
  _mustSay(readEpubDetailsNow(patched), was, now, changed);
};

/// Throws an [EpubSaveUnverified] unless [read], off the new book, says [now]
/// in the fields [changed] and [was] in the others.
///
/// A field that was cleared may say something still: a book in two series
/// is in the other once it is out of the first.
void _mustSay(
  EpubDetails read,
  EpubDetails was,
  EpubDetails now,
  Set<EpubDetailsField> changed,
) {
  for (final field in EpubDetailsField.values) {
    final asked = changed.contains(field) ? now : was;
    if (read.says(field, asked)) continue;
    if (changed.contains(field) && now.says(field, const EpubDetails())) {
      continue;
    }
    throw EpubSaveUnverified('the ${field.name} does not read back as asked');
  }
}
