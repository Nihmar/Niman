import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/epub/cover/epub_cover_prepare.dart';
import 'package:niman/src/ui/shelf/cover/cover_picture_source.dart';
import 'package:niman/src/ui/strings.dart';

/// A picture of the device, chosen with the system's picker.
final class CoverPictureFromFile implements CoverPictureSource {
  /// Asks for a file with [pickFile], and reads it with [read].
  const new({this.pickFile = _systemPicker, this.read = readCoverFile});

  static Future<String?> _systemPicker() async =>
      (await FilePicker.pickFile(type: FileType.image))?.path;

  /// The system's picker: the file's path, or null.
  final Future<String?> Function() pickFile;

  /// Reads the file.
  final Future<Uint8List> Function(String path) read;

  @override
  Key get key => const Key('set-cover-choose');

  @override
  IconData get icon => Icons.image_outlined;

  @override
  String get label => AppStrings.epubCoverChoose;

  @override
  Future<Uint8List?> pick(BuildContext context) async {
    final path = await pickFile();
    return path == null ? null : await read(path);
  }
}
