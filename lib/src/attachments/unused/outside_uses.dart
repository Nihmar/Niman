import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:niman/src/attachments/unused/library_texts.dart';
import 'package:niman/src/attachments/unused/names_kept.dart';
import 'package:niman/src/attachments/unused/texts_that_name.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/attachments_table.dart';

/// The files something outside the notes uses, by the id of their row, and
/// whether everything was read: when it was not, one more may be used.
typedef OutsideFiles = ({Set<int> ids, bool complete});

/// The uses of the files that are no edge of the index (#1581): the tasks,
/// the events, the Home, the settings, the notes in the trash. A file with
/// one is not unused, whatever the notes say.
///
/// Told by the name alone, whatever the folder and the case: of two files of
/// one name, both are kept.
final class OutsideUses {
  /// The outside uses in the library at [_root], whose settings are
  /// [_config]'s.
  const new({
    required this._root,
    required this._db,
    required this._config,
    required this._texts,
  });

  final String _root;
  final DatabaseConnectionUser _db;
  final LibraryConfigRepo _config;
  final LibraryTexts _texts;

  static const AppLogger _log = AppLogger(name: 'niman.attachments');

  /// The files used now. Asked at every opening of the view and before a
  /// removal: what did not change is not read again.
  Future<OutsideFiles> files() async {
    var complete = true;
    final written = <String>{};
    final linked = <String>{};
    final tasks = await _texts.read([
      for (final path in keptAtTheRoot) (path: path, size: -1, modified: -1),
    ], fresh: true);
    final trash = await _texts.trashed();
    complete = tasks.complete && trash.complete;
    for (final text in tasks.texts.values.followedBy(trash.texts.values)) {
      written.addAll(text.written);
      linked.addAll(text.linked);
    }
    try {
      written
        ..addAll(await namesInHome(_root))
        ..addAll(namesInSettings((await _config.config).toJsonMap()));
    } on Object catch (e) {
      _log.warning('could not read the files the Home names: $e');
      complete = false;
    }
    return (ids: await _idsOf(written, linked), complete: complete);
  }

  /// The attachments named: [written] in full, [linked] in full or without
  /// the extension.
  Future<Set<int>> _idsOf(Set<String> written, Set<String> linked) async {
    if (written.isEmpty && linked.isEmpty) return {};
    final rows = await _db
        .customSelect(
          'SELECT a.id FROM json_each(?1) AS w '
          'CROSS JOIN note_stems AS s ON s.stem = w.value '
          'CROSS JOIN $attachmentsTable AS a ON a.id = s.note_id '
          "WHERE s.source = 'file' "
          'UNION SELECT a.id FROM json_each(?2) AS l '
          'CROSS JOIN note_stems AS s ON s.stem >= l.value '
          // The character after the dot.
          "AND s.stem < substr(l.value, 1, length(l.value) - 1) || '/' "
          'CROSS JOIN $attachmentsTable AS a ON a.id = s.note_id '
          "WHERE s.source = 'file'",
          variables: [
            Variable.withString(jsonEncode([...written, ...linked])),
            Variable.withString(
              jsonEncode([for (final name in linked) '$name.']),
            ),
          ],
        )
        .get();
    return {for (final row in rows) row.read<int>('id')};
  }
}
