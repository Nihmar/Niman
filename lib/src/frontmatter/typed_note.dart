import 'package:meta/meta.dart';
import 'package:niman/src/db/index_database.dart';

/// A note that has a `type:`, with every property the index holds of it.
@immutable
final class TypedNote {
  /// Creates the note of [row], of [type], with its [fields].
  const new({required this.row, required this.type, required this.fields});

  /// Its row in the index.
  final Note row;

  /// Its `type:`, lowercased.
  final String type;

  /// Its properties by key, lowercased, in the order their values are written.
  final Map<String, List<String>> fields;

  /// Its library-relative path.
  String get path => row.path;

  /// What it is called: its `title:`, else its file's name without the
  /// extension.
  String get name {
    final title = row.title;
    if (title != null && title.isNotEmpty) return title;
    final dot = row.name.lastIndexOf('.');
    return dot > 0 ? row.name.substring(0, dot) : row.name;
  }

  /// The first value of [key], or null when it has none.
  String? first(String key) => switch (fields[key]) {
    [final value, ...] when value.trim().isNotEmpty => value.trim(),
    _ => null,
  };
}
