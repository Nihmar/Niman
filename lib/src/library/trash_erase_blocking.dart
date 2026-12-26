/// The disk side of deleting many items for good: each call goes through all of
/// them in one isolate.
library;

import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;

/// An item to delete: its path under some folder, and whether it is a folder.
typedef TrashItemRef = ({String path, bool isDir});

/// Deletes [items] of [folder] for good; answers what stopped the ones still
/// there, by path.
Future<Map<String, Object>> eraseItems(
  String folder,
  List<TrashItemRef> items,
) => Isolate.run(() {
  final failed = <String, Object>{};
  for (final (:path, :isDir) in items) {
    final abs = p.join(folder, path);
    try {
      if (isDir) {
        Directory(abs).deleteSync(recursive: true);
      } else {
        File(abs).deleteSync();
      }
    } on PathNotFoundException {
      // Gone already.
    } on Object catch (error) {
      failed[path] = error;
    }
  }
  return failed;
});

/// The ones of [items] with nothing at their path in [folder].
Future<List<TrashItemRef>> absentItems(
  String folder,
  List<TrashItemRef> items,
) => Isolate.run(
  () => [
    for (final item in items)
      if (FileSystemEntity.typeSync(p.join(folder, item.path)) ==
          FileSystemEntityType.notFound)
        item,
  ],
);
