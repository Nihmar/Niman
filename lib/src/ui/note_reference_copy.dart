/// Copying where a note is to the clipboard (#1451): its path, and the
/// wikilink that names it.
///
/// The tree row's menu, the tab's and the search hit's all end here, so the
/// three copy the same thing.
library;

import 'package:flutter/services.dart';
import 'package:niman/src/links/suggester.dart';

/// Puts the library-relative [path] on the clipboard.
Future<void> copyNotePath(String path) =>
    Clipboard.setData(ClipboardData(text: path));

/// The wikilink that names the note at [path]: the target the suggester
/// would write, the shortest one that names it alone (#704).
///
/// Without a [suggester] — an index not open yet — the path of the note in
/// the library, `.md` dropped: it names the note whatever else is called the
/// same, which the bare file name might not.
Future<String> noteWikilink(
  String path, {
  required WikilinkSuggester? suggester,
}) async {
  final target = await suggester?.targetOf(path) ?? _withoutMd(path);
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

String _withoutMd(String path) => path.toLowerCase().endsWith('.md')
    ? path.substring(0, path.length - 3)
    : path;
