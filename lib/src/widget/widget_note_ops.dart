/// Background note-row ops for the list widget (issue 6).
///
/// The list widget's row taps fire `home_widget` background intents
/// carrying `niman://note-row-toggle` URIs, and its "+" fires a
/// `niman://note-row-add` URI (typed from the home-screen dialog); these
/// ops edit the note file off the UI isolate and re-push the widget
/// payload — no activity comes to the foreground, and it works with the
/// app closed. No Drift, no UI: the background isolate owns plain file
/// I/O, like the todo toggle.
///
/// Known limitation: an edit here is an external file edit — a note open
/// in the editor converges like any other disk change.
library;

import 'dart:convert';
import 'dart:io';

import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/markdown/note_bytes.dart';
import 'package:niman/src/ui/kinds/list_parser.dart';
import 'package:niman/src/widget/note_excerpt.dart';
import 'package:niman/src/widget/widget_configs.dart';
import 'package:niman/src/widget/widget_off.dart';
import 'package:niman/src/widget/widget_payload.dart';
import 'package:niman/src/widget/widget_theme.dart';
import 'package:niman/src/widget/widget_updater.dart';
import 'package:path/path.dart' as p;

/// Whether [notePath] may name a note inside a library: a relative path
/// with no `..` segment. The configure activity's picker applies the same
/// rule to the file the user chooses (`WidgetConfigActivity.notePathIn`);
/// the row ops apply it again here because their URIs arrive from outside
/// the app (issue #332), where a crafted one could otherwise name a file
/// outside the library.
bool widgetNotePathInLibrary(String notePath) {
  if (notePath.isEmpty || p.isAbsolute(notePath)) return false;
  return !p.split(notePath).contains('..');
}

/// The text of the note file at [notePath] in [root], read off the UI
/// isolate (the Android FUSE rule), BOM stripped and decoded leniently;
/// null when the file is missing or unreadable, or when [notePath] names
/// a file outside the library.
Future<String?> readNoteText(String root, String notePath) async {
  if (!widgetNotePathInLibrary(notePath)) {
    const AppLogger(name: 'widgets')
        .warning('note path refused, outside the library: $notePath');
    return null;
  }
  try {
    final bytes = await runApart(() {
      final file = File(p.join(root, notePath));
      if (!file.existsSync()) return null;
      return file.readAsBytesSync();
    });
    if (bytes == null) return null;
    final text = decodeNoteText(bytes);
    return text.isNotEmpty && text.codeUnitAt(0) == 0xFEFF
        ? text.substring(1)
        : text;
  } on Object {
    return null;
  }
}

/// Writes [content] to the note file at [notePath] in [root] atomically.
///
/// Throws [ArgumentError] when [notePath] escapes the library — the same
/// rule [readNoteText] applies (issue #332).
Future<void> writeNoteText(String root, String notePath, String content) async {
  if (!widgetNotePathInLibrary(notePath)) {
    throw ArgumentError.value(notePath, 'notePath', 'outside the library');
  }
  await writeFileAtomically(File(p.join(root, notePath)), utf8.encode(content));
}

/// How many times [_changeNote] starts over on a note that keeps changing.
const int _changeTries = 3;

/// Writes what [change] makes of the note at [notePath] in [root], and answers
/// the text written; null when [change] refuses it, or the note is missing.
///
/// A widget's tap runs in an isolate of its own, away from the app's
/// `NoteWriter`: the note is read again right before the write, and [change]
/// asked anew when it is another (#1653). An app save that lands during the
/// write itself is not seen.
Future<String?> _changeNote(
  String root,
  String notePath,
  Future<String?> Function(String content) change, {
  required String op,
  Future<String?> Function(String root, String notePath)? readNote,
  Future<void> Function(String root, String notePath, String content)?
  writeNote,
}) async {
  const log = AppLogger(name: 'widgets');
  final read = readNote ?? readNoteText;
  for (var tried = 0; tried < _changeTries; tried++) {
    final content = await read(root, notePath);
    if (content == null) {
      log.warning('$op: note missing');
      return null;
    }
    final updated = await change(content);
    if (updated == null) return null;
    if (await read(root, notePath) != content) continue;
    await (writeNote ?? writeNoteText)(root, notePath, updated);
    return updated;
  }
  log.warning('$op: the note kept changing');
  return null;
}

/// The payload for the note at [notePath] in [root] from [content]
/// (excerpt, checklist rows or `missing` when the file is gone).
/// [theme] wears the app theme (absent in old callers: the widget
/// renders its defaults). A list note whose kind is off under [features]
/// is the excerpt of a plain note (#1109).
Future<String> notePayloadFor(
  String root,
  String notePath,
  String? content, {
  WidgetTheme? theme,
  Features features = const Features(),
}) async {
  if (content == null) {
    return noteWidgetPayload(
      libraryPath: root,
      notePath: notePath,
      title: noteWidgetTitle(notePath),
      kind: 'missing',
      truncated: false,
      theme: theme,
    );
  }
  if (isListNoteContent(content, features)) {
    final list = checklistRows(content);
    return noteWidgetPayload(
      libraryPath: root,
      notePath: notePath,
      title: noteWidgetTitle(notePath),
      kind: 'list',
      rows: list.rows,
      truncated: list.truncated,
      total: list.total,
      theme: theme,
    );
  }
  final excerpt = noteExcerpt(content);
  return noteWidgetPayload(
    libraryPath: root,
    notePath: notePath,
    title: noteWidgetTitle(notePath),
    kind: 'note',
    body: excerpt.text,
    truncated: excerpt.truncated,
    theme: theme,
  );
}

/// Parses a `niman://note-row-toggle?id=&library=&note=&line=` URI, or
/// null when it carries nothing toggleable — or when its note path
/// escapes the library (issue #332).
///
/// Like the todo toggle, the native rows append the payload's theme,
/// so the re-push wears it; taps without it resolve live.
({int id, String library, String note, int line, WidgetTheme? theme})?
parseNoteRowToggleUri(Uri? uri) {
  if (uri == null) return null;
  if (uri.scheme != 'niman' || uri.host != 'note-row-toggle') return null;
  final params = uri.queryParameters;
  final id = int.tryParse(params['id'] ?? '');
  final line = int.tryParse(params['line'] ?? '');
  final library = params['library'];
  final note = params['note'];
  if (id == null ||
      id < 0 ||
      line == null ||
      line < 0 ||
      library == null ||
      library.isEmpty ||
      note == null ||
      note.isEmpty ||
      !widgetNotePathInLibrary(note)) {
    return null;
  }
  return (
    id: id,
    library: library,
    note: note,
    line: line,
    theme: widgetThemeFromUri(uri),
  );
}

/// Flips the task box of the note's target line and re-pushes the
/// widget.
///
/// True when the flip landed; false (quiet) on a stale tap — the note
/// missing or the line no longer a task box since the push — the next
/// refresh converges the widget anyway. [readNote]/[writeNote] and
/// [updater] are injected in tests.
Future<bool> toggleWidgetNoteRow(
  Uri? uri, {
  Future<String?> Function(String root, String notePath)? readNote,
  Future<void> Function(String root, String notePath, String content)?
  writeNote,
  WidgetUpdater? updater,
  Future<Features> Function(String root)? readFeatures,
}) async {
  final target = parseNoteRowToggleUri(uri);
  if (target == null) {
    const AppLogger(name: 'widgets')
        .warning('note-row toggle without a target');
    return false;
  }
  try {
    late Features features;
    ListItem? tapped;
    final updated = await _changeNote(
      target.library,
      target.note,
      (content) async {
        features = await (readFeatures ?? readWidgetFeatures)(target.library);
        // A list whose kind is off is drawn as plain text: no row to flip.
        if (isListNoteOff(content, features)) {
          const AppLogger(name: 'widgets')
              .warning('note-row toggle: the list kind is off');
          return null;
        }
        final item = parseListItems(content)
            .where((item) => item.line == target.line)
            .firstOrNull;
        // Asked again of a note saved meanwhile, the line may hold another
        // item by now: that one was not tapped.
        final first = tapped ??= item;
        if (item == null ||
            item.text != first!.text ||
            item.checked != first.checked) {
          const AppLogger(name: 'widgets').warning(
            'note-row toggle: line ${target.line} is no longer the item',
          );
          return null;
        }
        return flipListItem(content, item);
      },
      op: 'note-row toggle',
      readNote: readNote,
      writeNote: writeNote,
    );
    if (updated == null) return false;
    await _pushNoteWidget(
      target.id,
      target.library,
      target.note,
      updated,
      updater,
      target.theme,
      features,
    );
    return true;
  } on Object catch (error) {
    // A note edited or moved since the push: the widget converges on the
    // next refresh.
    const AppLogger(name: 'widgets').warning('note-row toggle failed ($error)');
    return false;
  }
}

/// Parses a `niman://note-row-add?id=&library=&note=&text=` URI, or null
/// when it carries nothing appendable — or when its note path escapes the
/// library (issue #332).
///
/// The `text` param is what the home-screen add dialog captured:
/// RemoteViews cannot take typed text, so the dialog types it and the
/// background op lands it. The dialog appends the payload's theme like
/// the rows do, so the re-push wears it.
({int id, String library, String note, String text, WidgetTheme? theme})?
parseNoteRowAddUri(Uri? uri) {
  if (uri == null) return null;
  if (uri.scheme != 'niman' || uri.host != 'note-row-add') return null;
  final params = uri.queryParameters;
  final id = int.tryParse(params['id'] ?? '');
  final library = params['library'];
  final note = params['note'];
  final text = params['text'];
  if (id == null ||
      id < 0 ||
      library == null ||
      library.isEmpty ||
      note == null ||
      note.isEmpty ||
      !widgetNotePathInLibrary(note) ||
      text == null ||
      text.trim().isEmpty) {
    return null;
  }
  return (
    id: id,
    library: library,
    note: note,
    text: text,
    theme: widgetThemeFromUri(uri),
  );
}

/// Appends the typed item to the note and re-pushes the widget.
///
/// True when the append landed; false (quiet) on a stale tap — the note
/// missing or no longer a list note since the push — the next refresh
/// converges the widget anyway. [readNote]/[writeNote] and [updater] are
/// injected in tests.
Future<bool> addWidgetNoteRow(
  Uri? uri, {
  Future<String?> Function(String root, String notePath)? readNote,
  Future<void> Function(String root, String notePath, String content)?
  writeNote,
  WidgetUpdater? updater,
  Future<Features> Function(String root)? readFeatures,
}) async {
  final target = parseNoteRowAddUri(uri);
  if (target == null) {
    const AppLogger(name: 'widgets').warning('note-row add without a target');
    return false;
  }
  try {
    late Features features;
    final updated = await _changeNote(
      target.library,
      target.note,
      (content) async {
        features = await (readFeatures ?? readWidgetFeatures)(target.library);
        if (!isListNoteContent(content, features)) {
          const AppLogger(name: 'widgets')
              .warning('note-row add: note is no longer a list');
          return null;
        }
        return appendListItem(content, target.text.trim());
      },
      op: 'note-row add',
      readNote: readNote,
      writeNote: writeNote,
    );
    if (updated == null) return false;
    await _pushNoteWidget(
      target.id,
      target.library,
      target.note,
      updated,
      updater,
      target.theme,
      features,
    );
    return true;
  } on Object catch (error) {
    // A note edited or moved since the push: the widget converges on the
    // next refresh.
    const AppLogger(name: 'widgets').warning('note-row add failed ($error)');
    return false;
  }
}

/// Re-pushes the note widget of [id] from [content], wearing [theme]
/// (live-resolved when the tap carried none).
Future<void> _pushNoteWidget(
  int id,
  String library,
  String note,
  String content,
  WidgetUpdater? updater,
  WidgetTheme? theme,
  Features features,
) async {
  final payload = await notePayloadFor(
    library,
    note,
    content,
    theme: theme ?? resolveWidgetTheme(),
    features: features,
  );
  final push = updater ?? WidgetUpdater();
  await push.push(
    provider: WidgetProvider.note,
    androidWidgetId: id,
    payload: payload,
  );
  const AppLogger(name: 'widgets')
      .debug('note-row op: pushed $id $note (${payload.length} chars)');
}
