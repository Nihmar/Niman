/// Where the results of a run are, said in as few places as will do (#1548):
/// forty books are not forty rows, and the tree does not jump to forty
/// folders.
library;

import 'package:niman/src/convert/convert_report.dart';
import 'package:path/path.dart' as p;

/// How many places a report names one by one.
const int convertPlacesShown = 3;

/// The folder [landing] is in: itself when it is a folder of results.
String convertFolderOf(ConvertLanding landing) =>
    landing.isFolder ? landing.path : p.dirname(landing.path);

/// The places to name for [landings]: each, up to [convertPlacesShown]; past
/// that the folders they are in, and past that the folder they share, if they
/// share one.
List<ConvertLanding> convertPlaces(List<ConvertLanding> landings) {
  if (landings.length <= convertPlacesShown) return landings;
  final parents = <String>{
    // Where each result sits: five PDFs in `Out/Pages` are in `Out/Pages`,
    // not in `Out`.
    for (final landing in landings) p.dirname(landing.path),
  };
  final folders = parents.length <= convertPlacesShown
      ? parents.toList()
      : [_common(parents)].nonNulls.toList();
  return [for (final folder in folders) ConvertLanding(folder, isFolder: true)];
}

/// The one folder of the library at [root] the tree shows: the folder of a
/// single result, else the one all of them share; null when it is not in the
/// library.
String? convertRevealFolder(List<ConvertLanding> landings, String root) {
  final inside = [
    for (final landing in landings)
      if (p.equals(root, landing.path) || p.isWithin(root, landing.path))
        convertFolderOf(landing),
  ];
  if (inside.isEmpty) return null;
  final folder = inside.length == 1 ? inside.single : _common(inside);
  if (folder == null || !(folder == root || p.isWithin(root, folder))) {
    return null;
  }
  final relative = p.relative(folder, from: root);
  return relative == '.' ? '' : p.posix.joinAll(p.split(relative));
}

String? _common(Iterable<String> folders) {
  List<String>? shared;
  for (final folder in folders) {
    final parts = p.split(p.normalize(folder));
    if (shared == null) {
      shared = parts;
      continue;
    }
    var at = 0;
    while (at < shared.length && at < parts.length && shared[at] == parts[at]) {
      at++;
    }
    shared = shared.sublist(0, at);
  }
  if (shared == null || shared.isEmpty) return null;
  return p.joinAll(shared);
}
