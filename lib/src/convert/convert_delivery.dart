/// Where a converted file is written (#1548): the system's save dialog, a
/// folder of the library, the folder picked for a run's several files; and the
/// zip or book the tree export writes.
library;

import 'dart:io';

import 'package:niman/src/convert/convert_env.dart';
import 'package:niman/src/convert/convert_report.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/export/export_note.dart';
import 'package:niman/src/ui/export_zip_name.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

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

  /// The write that goes on, which the next one waits for.
  static Future<void> _writing = Future.value();

  /// Writes [payload] into [directory] (absolute) under a name no file there
  /// holds, whole under a hidden name and renamed in. One file at a time: two
  /// of one name made at once would both find it free.
  Future<ConvertLanding> into(String directory, ExportPayload payload) {
    final written = _writing.then((_) => _into(directory, payload));
    _writing = written.then((_) {}, onError: (Object _) {});
    return written;
  }

  Future<ConvertLanding> _into(String directory, ExportPayload payload) async {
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
