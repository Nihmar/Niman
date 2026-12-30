/// The files named by what a library keeps of itself: its Home, its settings
/// (#1581).
library;

import 'dart:convert';
import 'dart:io';

import 'package:niman/src/attachments/unused/names_in_text.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/home/home_file.dart';
import 'package:niman/src/markdown/note_bytes.dart';
import 'package:path/path.dart' as p;

/// The names in the Home of the library at [root], none when it has no file.
/// Every string of it is looked at, so that a kind of tile this version does
/// not know keeps its file too. Throws when the file is there and cannot be
/// read.
Future<Set<String>> namesInHome(String root) async {
  // It waits for a write still running.
  await HomeFile(root).read();
  return await runApart(() => _homeNames(p.join(root, HomeFile.filePath)));
}

Future<Set<String>> _homeNames(String path) async {
  final file = File(path);
  final List<int> bytes;
  try {
    bytes = await file.readAsBytes();
  } on PathNotFoundException {
    return const {};
  }
  final text = decodeNoteText(bytes);
  try {
    return namesInJson(jsonDecode(text));
  } on FormatException {
    // A hand edit with a stray comma still says what it names.
    return namesWrittenIn(text);
  }
}

/// The names in the settings [json] of a library, the Home of this device
/// among them. What was searched for is no use.
Set<String> namesInSettings(Map<String, Object?> json) => namesInJson({
  for (final MapEntry(:key, :value) in json.entries)
    if (key != 'recentSearches' && key != 'savedSearches') key: value,
});
