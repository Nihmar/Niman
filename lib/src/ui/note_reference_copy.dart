/// Copying where a note is to the clipboard (#1451): its path, and the
/// wikilink that names it.
///
/// The tree row's menu, the tab's and the search hit's all end here, so the
/// three copy the same thing.
library;

import 'package:flutter/services.dart';
import 'package:niman/src/links/suggester.dart';
import 'package:path/path.dart' as p;

/// Puts the library-relative [path] on the clipboard.
Future<void> copyNotePath(String path) =>
    Clipboard.setData(ClipboardData(text: path));

/// The wikilink that names the note at [path]: the target the suggester
/// would write, the shortest one that names it alone (#704).
///
/// Without a [suggester] — an index not open yet — the file's name, `.md`
/// dropped, which is what the suggester writes for a name no other note
/// shares.
Future<String> noteWikilink(
  String path, {
  required WikilinkSuggester? suggester,
}) async {
  final target =
      await suggester?.targetOf(path) ?? p.basenameWithoutExtension(path);
  return '[[$target]]';
}

/// Puts [noteWikilink] of the note at [path] on the clipboard.
Future<void> copyNoteWikilink(
  String path, {
  required WikilinkSuggester? suggester,
}) async {
  final link = await noteWikilink(path, suggester: suggester);
  await Clipboard.setData(ClipboardData(text: link));
}
