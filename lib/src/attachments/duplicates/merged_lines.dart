/// The links in the tasks and the calendar of a merge of identical files
/// (#1582): rewritten, and put back.
library;

import 'dart:io';

import 'package:niman/src/attachments/duplicates/kept_instead.dart';
import 'package:niman/src/calendar/calendar_file.dart';
import 'package:niman/src/calendar/calendar_store.dart' show calendarFileName;
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/todo/todo_file_names.dart';
import 'package:path/path.dart' as p;

/// One line rewritten, where it was, and the copies it named.
typedef _Line = ({int at, String before, String after, Set<String> named});

/// Rewrites `todo.txt`, `done.txt` and `calendar.txt` a line at a time, as
/// their stores do: the file is read right before it is written, and every
/// other line goes back byte for byte.
final class MergedLines {
  /// The files at [root]; [onWritten] hears of each one written.
  new({required this.root, required this.onWritten});

  /// The library's absolute path.
  final String root;

  /// Tells the index and the sync of a file written.
  final Future<void> Function(String path) onWritten;

  final Map<String, List<_Line>> _done = {};

  static const List<String> _files = [
    todoFileName,
    doneFileName,
    calendarFileName,
  ];

  static const AppLogger _log = AppLogger(name: 'duplicates');

  /// The files rewritten.
  List<String> get rewritten => _done.keys.toList();

  /// Points the links of the lines at the file [instead] keeps. A file that
  /// cannot be read or written is left: [named] says so of it.
  Future<void> rewrite(KeptInstead instead) async {
    for (final path in _files) {
      try {
        final file = await _read(path);
        final edits = <_Line>[];
        for (final (at, line) in file.lines.indexed) {
          if (!_mayLink(line.text)) continue;
          final next = await instead.rewrite(line.text, from: path);
          if (next == null || next.text == line.text) continue;
          edits.add((
            at: at,
            before: line.text,
            after: next.text,
            named: next.named,
          ));
        }
        if (edits.isEmpty) continue;
        await _write(path, file, {
          for (final edit in edits) edit.at: edit.after,
        });
        _done[path] = edits;
      } on Object catch (error) {
        _log.warning('could not rewrite the links in $path: $error');
      }
    }
  }

  /// The copies of [instead] a line still names; every one of them when a file
  /// does not say.
  Future<Set<String>> named(KeptInstead instead) async {
    final out = <String>{};
    for (final path in _files) {
      try {
        for (final line in (await _read(path)).lines) {
          if (!_mayLink(line.text)) continue;
          out.addAll(await instead.namedIn(line.text, from: path));
        }
      } on Object catch (error) {
        _log.warning('could not read the links in $path: $error');
        return instead.copies;
      }
    }
    return out;
  }

  /// Puts the lines back; the files where one was left as it is: changed since,
  /// or naming a copy that is not among [there].
  Future<List<String>> undo(Set<String> there) async {
    final left = <String>{};
    for (final MapEntry(key: path, value: edits) in _done.entries) {
      try {
        final file = await _read(path);
        final back = <int, String>{};
        for (final edit in edits) {
          final at = there.containsAll(edit.named)
              ? _find(file, edit, back.keys.toSet())
              : -1;
          if (at < 0) {
            left.add(path);
          } else {
            back[at] = edit.before;
          }
        }
        if (back.isNotEmpty) await _write(path, file, back);
      } on Object catch (error) {
        _log.warning('could not put the links in $path back: $error');
        left.add(path);
      }
    }
    return left.toList();
  }

  /// Where the line [edit] wrote is now: its own place, or the first line like
  /// it that is not [taken]; -1 when it is gone.
  static int _find(CalendarFileContent file, _Line edit, Set<int> taken) {
    bool isIt(int at) =>
        !taken.contains(at) && file.lines[at].text == edit.after;
    if (edit.at < file.lines.length && isIt(edit.at)) return edit.at;
    for (var at = 0; at < file.lines.length; at++) {
      if (isIt(at)) return at;
    }
    return -1;
  }

  /// A cheap look before a line is read as Markdown: most have no link.
  static bool _mayLink(String line) => line.contains('[') || line.contains('<');

  /// The lines of the file at [path] with their own endings, whichever of the
  /// three it is; none when there is no file.
  Future<CalendarFileContent> _read(String path) async {
    try {
      return splitCalendarFile(await File(p.join(root, path)).readAsBytes());
    } on PathNotFoundException {
      return splitCalendarFile(null);
    }
  }

  Future<void> _write(
    String path,
    CalendarFileContent file,
    Map<int, String> lines,
  ) async {
    if (!file.validUtf8) throw FormatException('$path is not UTF-8');
    await writeFileAtomically(
      File(p.join(root, path)),
      encodeCalendarFile(
        CalendarFileContent(
          bom: file.bom,
          lines: [
            for (final (at, line) in file.lines.indexed)
              CalendarRawLine(lines[at] ?? line.text, line.ending),
          ],
        ),
      ),
    );
    await onWritten(path);
  }
}
