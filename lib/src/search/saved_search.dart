/// A search kept in the library (#1462): its query text, and a name.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/core/settings/json_equality.dart';

/// A saved search: the query text as it is typed in the box, with an optional
/// name to show in its place.
///
/// The text is the whole of it: a folder's scope, a tag, a date are the
/// query's own words, so saving one needs nothing the grammar does not have.
/// The list is kept in `.niman/settings.json` (`savedSearches`), in the order
/// it shows.
@immutable
final class SavedSearch {
  /// A saved search of [query], called [name] when that is not empty.
  ///
  /// [extra] holds the keys of an entry this build does not understand,
  /// written back as they were, so a later build's entry survives this one.
  const new(this.query, {this.name = '', this.extra = const {}});

  /// Reads one entry of the file's list: an object with a `query`, or the
  /// query alone as a string. Null for anything else, or for a query that is
  /// empty.
  static SavedSearch? fromJson(Object? raw) {
    switch (raw) {
      case final String query when query.trim().isNotEmpty:
        return SavedSearch(query.trim());
      case final Map<Object?, Object?> map:
        final query = map['query'];
        if (query is! String || query.trim().isEmpty) return null;
        final name = map['name'];
        return SavedSearch(
          query.trim(),
          name: name is String ? name.trim() : '',
          extra: {
            for (final entry in map.entries)
              if (entry.key case final String key when !_keys.contains(key))
                key: entry.value,
          },
        );
    }
    return null;
  }

  static const Set<String> _keys = {'query', 'name'};

  /// The query text, trimmed.
  final String query;

  /// What the list shows in place of the query, or empty.
  final String name;

  /// The keys of the entry this build does not know.
  final Map<String, Object?> extra;

  /// What the list shows: the name, or the query when there is none.
  String get label => name.isEmpty ? query : name;

  /// This search called [name] (trimmed; empty clears it).
  SavedSearch named(String name) =>
      SavedSearch(query, name: name.trim(), extra: extra);

  /// The entry as the file keeps it: the unknown keys last.
  Map<String, Object?> toJson() => {
    'query': query,
    if (name.isNotEmpty) 'name': name,
    ...extra,
  };

  @override
  bool operator ==(Object other) =>
      other is SavedSearch &&
      other.query == query &&
      other.name == name &&
      jsonDeepEquals(other.extra, extra);

  @override
  int get hashCode => Object.hash(query, name, jsonStableHash(extra));
}

/// The list in the settings file's [raw] `savedSearches`: the entries it can
/// read, the first of a query that is there twice.
List<SavedSearch> savedSearchesFrom(Object? raw) {
  if (raw is! List<Object?>) return const [];
  final seen = <String>{};
  return [
    for (final entry in raw)
      if (SavedSearch.fromJson(entry) case final saved?
          when seen.add(saved.query))
        saved,
  ];
}
