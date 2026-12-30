import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/sync/server/server_format.dart';
import 'package:niman/src/sync/server/server_host.dart';
import 'package:path/path.dart' as p;

/// Copies the library at [root] to a zip beside the app's own data, in place
/// of the copy made the time before; answers where it is. An empty library
/// has none, and one that cannot be copied (a full disk) is no reason not to
/// go on: a first sync deletes nothing.
Future<String?> copyLibrary(String root, {DateTime Function()? now}) async {
  final folder = await ServerHost.folder();
  if (folder == null) return null;
  final day = (now ?? DateTime.now)().toIso8601String().substring(0, 10);
  // Two libraries may have one name.
  final name = '${p.basename(root)} ${hashHex(root.codeUnits).substring(0, 6)}';
  final at = p.join(folder, 'copies', '$name $day.zip');
  try {
    return await runApart(() => _copy(root, at, name));
  } on Object catch (e) {
    const AppLogger(name: 'sync')
        .warning('server: the library was not copied first: $e');
    return null;
  }
}

Future<String?> _copy(String root, String at, String name) async {
  final files = [
    for (final entry in Directory(root).listSync(recursive: true))
      if (entry is File) entry,
  ];
  if (files.isEmpty) return null;
  final target = File(at)..parent.createSync(recursive: true);
  final part = File('$at.part');
  final zip = ZipFileEncoder()..create(part.path);
  try {
    for (final file in files) {
      await zip.addFile(
        file,
        p.split(p.relative(file.path, from: root)).join('/'),
      );
    }
  } on Object {
    await zip.close();
    part.deleteSync();
    rethrow;
  }
  await zip.close();
  for (final old in target.parent.listSync()) {
    final other = p.basename(old.path);
    if (old is File && other.startsWith('$name 2') && other.endsWith('.zip')) {
      old.deleteSync();
    }
  }
  part.renameSync(target.path);
  return target.path;
}
