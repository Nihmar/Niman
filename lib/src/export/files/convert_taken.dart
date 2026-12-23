/// The names already on disk where loose files are to go: beside their notes,
/// or into a folder that is there (#1547).
library;

import 'dart:io';

import 'package:path/path.dart' as p;

/// What each of [folders] (absolute) holds, by lower-case name.
///
/// A folder is listed once, however many notes it holds: a name is looked up
/// in the set, not asked of the disk per candidate per file — a library of a
/// million notes has few folders. A folder that cannot be listed holds
/// nothing, and a name that turns out taken is found when the file is
/// published.
Future<Map<String, Set<String>>> listTaken(Iterable<String> folders) async {
  final taken = <String, Set<String>>{};
  for (final folder in folders) {
    final names = <String>{};
    try {
      await for (final entry in Directory(folder).list(followLinks: false)) {
        names.add(p.basename(entry.path).toLowerCase());
      }
    } on FileSystemException {
      // Gone, or not readable: it holds nothing the plan can see.
    }
    taken[folder] = names;
  }
  return taken;
}
