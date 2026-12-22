import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:niman/src/capture/paste/clipboard_files.dart';
import 'package:niman/src/epub/cover/epub_cover_prepare.dart';
import 'package:niman/src/ui/shelf/cover/cover_picture_source.dart';
import 'package:niman/src/ui/strings.dart';

/// The picture on the clipboard: one copied, a screenshot, or a picture file.
final class CoverPictureFromClipboard implements CoverPictureSource {
  /// Reads [clipboard], and the file it answers with [read].
  const new(this.clipboard, {this.read = readCoverFile});

  /// The clipboard, made when it is asked.
  final ClipboardFilesReader Function() clipboard;

  /// Reads the file.
  final Future<Uint8List> Function(String path) read;

  @override
  Key get key => const Key('set-cover-paste');

  @override
  IconData get icon => Icons.content_paste;

  @override
  String get label => AppStrings.epubCoverPaste;

  @override
  Future<Uint8List?> pick(BuildContext context) async {
    final paths = await clipboard().read();
    if (paths.isEmpty) {
      throw CoverSourceFailure(AppStrings.epubCoverClipboardEmpty);
    }
    return await read(paths.first);
  }
}
