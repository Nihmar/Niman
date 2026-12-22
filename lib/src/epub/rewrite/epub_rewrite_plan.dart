import 'dart:typed_data';

import 'package:niman/src/epub/edit/epub_edit_verify.dart';

/// The files of a book a change writes, by their paths in the zip.
base class EpubRewritePlan {
  /// The files [replaced] and [added], with what they hold, and those
  /// [removed]. [verify] opens the written book in place of the check that it
  /// reads as one (`verifyEpubReads`), which it is to make too.
  const new({
    required this.replaced,
    this.added = const {},
    this.removed = const {},
    this.verify,
  });

  /// The files written again.
  final Map<String, Uint8List> replaced;

  /// The files put in.
  final Map<String, Uint8List> added;

  /// The files taken out.
  final Set<String> removed;

  /// Whether it changes no file.
  bool get isEmpty => replaced.isEmpty && added.isEmpty && removed.isEmpty;

  /// What the written book has to pass besides being the old one with these
  /// files changed. It runs in an isolate.
  final EpubVerifier? verify;
}
