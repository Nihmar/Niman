import 'package:drift/drift.dart';
import 'package:niman/src/attachments/attachment_kind.dart';
import 'package:niman/src/attachments/unused/library_texts.dart';
import 'package:niman/src/attachments/unused/texts_that_name.dart';
import 'package:niman/src/db/attachments_table.dart';
import 'package:niman/src/db/whiteboard_index_table.dart';
import 'package:niman/src/search/tokens/index_bounds.dart';

/// The texts to read for their names, by what the index knows of them, and
/// whether that is all of them.
typedef ListedTexts = ({List<IndexedText> texts, bool complete});

/// The texts of a library whose words are not in its index (#1581): the files
/// that are no notes, whiteboards among them, the notes that could not be read when they were indexed
/// and those too long for their ideograms to be parted.
///
/// Listed again only when the index was written.
final class TextsListed {
  /// Lists the texts of the library indexed in [_db].
  new(this._db);

  final DatabaseConnectionUser _db;

  /// The notes left out of the word index that are read one by one. More of
  /// them is an index still being made.
  static const int _mostUnindexed = 200;

  static final String _kept = [for (final path in keptAtTheRoot) "'$path'"]
      .join(', ');

  Object? _asOf;
  ListedTexts? _listed;

  /// The texts, now.
  Future<ListedTexts> list() async {
    final state = await _db
        .customSelect(
          'SELECT total_changes() AS made, '
          '(SELECT data_version FROM pragma_data_version) AS seen',
        )
        .getSingle();
    final asOf = (state.read<int>('made'), state.read<int>('seen'));
    if (_listed case final listed? when _asOf == asOf) return listed;
    final files = await _db
        .customSelect(
          'SELECT n.path, n.size, n.modified FROM $attachmentsTable AS a '
          'CROSS JOIN notes AS n ON n.id = a.id '
          'WHERE a.kind <> ${AttachmentKind.audio.stored} '
          'AND (a.kind <> ${AttachmentKind.image.stored} '
          "OR lower(substr(n.name, -4)) = '.svg') "
          'UNION ALL SELECT n.path, n.size, n.modified '
          'FROM $whiteboardIndexTable AS w '
          'CROSS JOIN notes AS n ON n.id = w.id '
          'UNION ALL SELECT path, size, modified FROM notes '
          'WHERE is_dir = 0 AND parent = 0 '
          'AND lower(path) IN ($_kept)',
        )
        .get();
    // The word index keeps the length of each note it has in this table.
    final notes = await _db
        .customSelect(
          'SELECT n.path, n.size, n.modified FROM notes AS n '
          'LEFT JOIN notes_fts_docsize AS d ON d.id = n.id '
          "WHERE n.is_dir = 0 AND lower(substr(n.name, -3)) = '.md' "
          'AND (d.id IS NULL OR n.size > $maxBigramBytes) '
          'LIMIT ${_mostUnindexed + 1}',
        )
        .get();
    final listed = (
      texts: [
        for (final row in files)
          if (mayNameFiles(row.read<String>('path'))) _text(row),
        for (final row in notes.take(_mostUnindexed)) _text(row),
      ],
      complete: notes.length <= _mostUnindexed,
    );
    _asOf = asOf;
    _listed = listed;
    return listed;
  }

  static IndexedText _text(QueryRow row) => (
    path: row.read<String>('path'),
    size: row.read<int>('size'),
    modified: row.read<int>('modified'),
  );
}
