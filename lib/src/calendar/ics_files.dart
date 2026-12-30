/// The disk side of importing and exporting `.ics` files (#1491): the file
/// is read, parsed and written on a background isolate, the pure work being
/// `ics_import.dart` and `ics_export.dart`'s.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:niman/src/calendar/calendar_file.dart';
import 'package:niman/src/calendar/calendar_store.dart';
import 'package:niman/src/calendar/ics_export.dart';
import 'package:niman/src/calendar/ics_import.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:path/path.dart' as p;

/// Imports the `.ics` file at [source] into the library at [root]'s
/// `calendar.txt`, and says what came of it.
///
/// A `calendar.txt` that is not UTF-8 is refused, as every write of it is.
/// Nothing is written when there is nothing to add.
Future<IcsImportReport> importIcsFile({
  required String root,
  required String source,
  DateTime? today,
}) {
  final now = today ?? DateTime.now();
  return runApart(() async {
    final text = utf8.decode(
      File(source).readAsBytesSync(),
      allowMalformed: true,
    );
    final plan = planIcsImport(
      text,
      today: DateTime(now.year, now.month, now.day),
    );
    final target = File(p.join(root, calendarFileName));
    final current = splitCalendarFile(
      target.existsSync() ? target.readAsBytesSync() : null,
    );
    if (!current.validUtf8) throw StateError('$calendarFileName is not UTF-8');
    final (next, report) = applyIcsImport(current, plan);
    if (report.imported > 0) {
      await writeFileAtomically(target, encodeCalendarFile(next));
    }
    return report;
  });
}

/// The `.ics` file of the library at [root]'s `calendar.txt`, for the days
/// from [from] to [to] (null: all of them), made at [now].
Future<({Uint8List bytes, int events, int openEnded})> exportIcsFile({
  required String root,
  DateTime? from,
  DateTime? to,
  DateTime? now,
}) {
  final at = now ?? DateTime.now();
  return runApart(() {
    final target = File(p.join(root, calendarFileName));
    final file = splitCalendarFile(
      target.existsSync() ? target.readAsBytesSync() : null,
    );
    final made = calendarToIcs(
      calendarSnapshotOf(file).entries,
      now: at,
      from: from,
      to: to,
    );
    return (
      bytes: Uint8List.fromList(utf8.encode(made.text)),
      events: made.events,
      openEnded: made.openEnded,
    );
  });
}
