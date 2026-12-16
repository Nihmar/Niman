/// Where a converted file is written (#1548): the system's save dialog, a
/// folder of the library, a folder made for the run; and the zip or book the
/// tree export writes.
library;

import 'dart:io';
import 'dart:isolate';

import 'package:niman/src/convert/convert_env.dart';
import 'package:niman/src/convert/convert_report.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/export/export_note.dart';
import 'package:niman/src/library/markdown_import.dart' show freeFolderName;
import 'package:niman/src/ui/export_zip_name.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// A folder made once for the several files of a run: its name is the first
/// free one in [parent], decided when the first file is written, and every
/// later file goes into the same.
final class ConvertSharedFolder {
  /// A folder called [name] in [parent], absolute.
  new({required this.parent, required this.name});

  /// Where it is made.
  final String parent;

  /// The name it is wanted under.
  final String name;

  Future<String>? _path;

  /// The folder, made on first use.
  Future<String> get path => _path ??= _make().onError<Object>((error, trace) {
    // A folder that could not be made is asked for again, not failed for
    // ever.
    _path = null;
    Error.throwWithStackTrace(error, trace);
  });

  Future<String> _make() async {
    final free = await Isolate.run(() => freeFolderName(parent, name));
    final folder = p.join(parent, free);
    await Directory(folder).create(recursive: true);
    return folder;
  }
}

/// Writes the files of a run.
final class ConvertDelivery {
  /// Writes for [env].
  const new(this.env);

  /// The run's library and dialogs.
  final ConvertEnv env;

  /// Saves [payload] where the user picks, with the system's dialog; null
  /// when it is dismissed. A file the dialog put in the library is told to
  /// the index.
  Future<ConvertLanding?> saveOutside(ExportPayload payload) async {
    final place = await env.saveFile(
      name: payload.name,
      bytes: payload.bytes,
      mimeType: payload.mimeType,
      dialogTitle: AppStrings.convertStart,
      initialDirectory: env.startFolder,
    );
    if (place == null) return null;
    await _tell(place);
    return ConvertLanding(place);
  }

  /// Writes [payload] into [directory] (absolute) under a name no file there
  /// holds, whole under a hidden name and renamed in.
  Future<ConvertLanding> into(String directory, ExportPayload payload) async {
    final dir = Directory(directory);
    final name = await uniqueFileName(
      dir,
      p.basenameWithoutExtension(payload.name),
      p.extension(payload.name),
    );
    final path = p.join(directory, name);
    await writeFileAtomically(File(path), payload.bytes);
    await _tell(path);
    return ConvertLanding(path);
  }

  /// A free path for a zip or book called [name] in [folder] outside the app.
  Future<String> freeOutside(String folder, String name, String extension) =>
      freeZipPath(folder, name, extension);

  /// The hidden file a zip or book for the library folder [directory] is
  /// written as, until [publishStaged] gives it its name.
  String staging(String directory, String name, String extension) =>
      atomicTempPath(
        File(p.join(directory, zipFileName(name, extension))),
        DateTime.now().microsecondsSinceEpoch,
      ).path;

  /// Gives the staged zip its name in [directory].
  Future<ConvertLanding> publishStaged(
    String stagedPath,
    String directory,
    String name,
    String extension,
  ) async {
    try {
      final wanted = zipFileName(name, extension);
      final free = await uniqueFileName(
        Directory(directory),
        p.basenameWithoutExtension(wanted),
        p.extension(wanted),
      );
      final path = p.join(directory, free);
      await File(stagedPath).rename(path);
      await _tell(path);
      return ConvertLanding(path);
    } on Object {
      try {
        await File(stagedPath).delete();
      } on FileSystemException {
        // Already gone, or held: the failure is what is reported.
      }
      rethrow;
    }
  }

  /// Tells the index of [path] when it is in the library.
  Future<void> tell(String path) => _tell(path);

  Future<void> _tell(String path) async {
    if (!p.isWithin(env.root, path)) return;
    try {
      await env.wrote([path]);
    } on Object {
      // The watcher, or the next walk, is still there to find it.
    }
  }
}
