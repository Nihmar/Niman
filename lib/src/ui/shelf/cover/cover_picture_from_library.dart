import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:niman/src/epub/cover/epub_cover_prepare.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/note_picker.dart';
import 'package:niman/src/ui/shelf/cover/cover_picture_source.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// A picture of the library, chosen in its tree.
///
/// The system's picker does not stand for it: on iOS it shows the photos of
/// the device, and no file of the library.
final class CoverPictureFromLibrary implements CoverPictureSource {
  /// Asks for a file of the library [session] has open, and reads it with
  /// [read].
  const new(this.session, {this.read = readCoverFile});

  /// The library.
  final LibrarySession session;

  /// Reads the file.
  final Future<Uint8List> Function(String path) read;

  @override
  Key get key => const Key('set-cover-library');

  @override
  IconData get icon => Icons.photo_library_outlined;

  @override
  String get label => AppStrings.epubCoverFromLibrary;

  @override
  Future<Uint8List?> pick(BuildContext context) async {
    final root = session.root;
    if (root == null) return null;
    // Any file can be tapped: the dialog says when it is no picture.
    final path = await showNotePicker(
      context,
      controller: session,
      title: AppStrings.epubCoverTitle,
    );
    return path == null
        ? null
        : await read(p.joinAll([root, ...p.url.split(path)]));
  }
}
