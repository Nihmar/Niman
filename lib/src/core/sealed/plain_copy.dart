import 'dart:io';

import 'package:niman/src/core/sealed/sealed_files.dart';
import 'package:niman/src/core/sealed/sealed_format.dart';
import 'package:path/path.dart' as p;

/// Where the copies for others are kept.
Directory get _folder =>
    Directory(p.join(Directory.systemTemp.path, 'niman-plain'));

/// The file at [path] for something that reads the disk by itself: another
/// program, the system's player. An encrypted one is copied as it was before
/// into the temporary folder, where it stays until [forgetPlainCopies]; any
/// other is itself.
Future<String> plainCopy(String path) async {
  if (await SealedFiles.findPlaceOf(path) == path) return path;
  final name = sealedRandom(8).map((b) => b.toRadixString(16)).join();
  final folder = await Directory(p.join(_folder.path, name))
      .create(recursive: true);
  return (await File(path).copy(p.join(folder.path, p.basename(path)))).path;
}

/// Runs [work] on [plainCopy], and takes the copy away after it.
Future<T> withPlainCopy<T>(
  String path,
  Future<T> Function(String path) work,
) async {
  final copy = await plainCopy(path);
  try {
    return await work(copy);
  } finally {
    if (copy != path) await File(copy).parent.delete(recursive: true);
  }
}

/// Deletes the copies made, those of a run before this one too.
Future<void> forgetPlainCopies() async {
  try {
    if (await _folder.exists()) await _folder.delete(recursive: true);
  } on FileSystemException {
    // One is open in another program: the next start takes it away.
  }
}
