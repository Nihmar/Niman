/// The files of the system a whiteboard takes in (#1610): each copied into the
/// library's attachments, as a note's are, unless it is in the library
/// already.
library;

import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/capture/paste/platform_clipboard_files.dart';
import 'package:niman/src/core/files.dart' show pathInLibrary;
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/library/attachment_store.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// Brings files into the library of one whiteboard.
final class WhiteboardFiles {
  /// Files for the library at [root], stored in [attachmentsFolder].
  const new({
    required this.root,
    required this.services,
    required this.attachmentsFolder,
    required this.messenger,
  });

  /// The library's folder, or null outside one: nothing can be brought in.
  final String? Function() root;

  /// What the library lends.
  final NoteServices Function() services;

  /// The library's attachments folder.
  final String Function() attachmentsFolder;

  /// Where a file that could not be copied is named.
  final ScaffoldMessengerState? Function() messenger;

  static const _log = AppLogger(name: 'whiteboard');

  /// The library-relative paths of [paths], copied in when they were outside.
  /// A folder, or a file gone meanwhile, is passed over.
  Future<List<String>> bring(List<String> paths) async {
    final root = this.root();
    if (root == null) return const [];
    final held = <String>[];
    for (final path in paths) {
      if (!await FileSystemEntity.isFile(path)) continue;
      try {
        held.add(pathInLibrary(root, path) ?? await _import(root, path));
      } on Object catch (error) {
        final name = p.basename(path);
        _log.warning('not added: $name ($error)');
        messenger()
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              key: const Key('attach-failed'),
              content: Text(AppStrings.attachFailed(name)),
            ),
          );
      }
    }
    return held;
  }

  Future<String> _import(String root, String path) =>
      services().importImage?.call(root, path) ??
      importImageToLibrary(
        libraryRoot: root,
        sourcePath: path,
        attachmentsFolder: attachmentsFolder(),
      );

  /// The files on the clipboard.
  Future<List<String>> copied() async {
    try {
      return await (services().readClipboardFiles?.call() ??
          platformClipboardFiles().read());
    } on Object catch (error) {
      _log.warning('clipboard files not read: $error');
      return const [];
    }
  }

  /// The files chosen in the system's own dialog.
  Future<List<String>> chosen() async {
    if (services().pickImagePath case final pick?) return [?await pick()];
    final picked = await FilePicker.pickFiles();
    return [for (final file in picked) ?file.path];
  }
}
