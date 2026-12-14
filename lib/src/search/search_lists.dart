/// What the recent and the saved searches do to their lists (#1462), as
/// functions of the list: the screen keeps no rule of its own, and a test
/// reads each one without a library.
library;

import 'package:niman/src/search/saved_search.dart';

/// How many recent searches a library remembers on a device: twenty is a
/// screenful on a phone, and a list a user scrolls is one they search in.
const int recentSearchLimit = 20;

/// [recent] with [text] at the head: the newest first, the same text
/// (trimmed) once, and no more than [recentSearchLimit] of them.
List<String> withRecent(List<String> recent, String text) {
  final query = text.trim();
  if (query.isEmpty) return recent;
  return [
    query,
    for (final entry in recent)
      if (entry != query) entry,
  ].take(recentSearchLimit).toList(growable: false);
}

/// [recent] without [text].
List<String> withoutRecent(List<String> recent, String text) => [
  for (final entry in recent)
    if (entry != text.trim()) entry,
];

/// Whether [text] (trimmed) is one of [saved].
bool isSaved(List<SavedSearch> saved, String text) =>
    saved.any((search) => search.query == text.trim());

/// [saved] with [text] at its end, unless it is there.
List<SavedSearch> withSaved(List<SavedSearch> saved, String text) {
  final query = text.trim();
  if (query.isEmpty || isSaved(saved, query)) return saved;
  return [...saved, SavedSearch(query)];
}

/// [saved] without the search of [text].
List<SavedSearch> withoutSaved(List<SavedSearch> saved, String text) => [
  for (final search in saved)
    if (search.query != text.trim()) search,
];

/// [saved] with the search of [query] called [name]; empty clears the name.
List<SavedSearch> renamedSaved(
  List<SavedSearch> saved,
  String query,
  String name,
) => [
  for (final search in saved)
    if (search.query == query) search.named(name) else search,
];

/// [saved] with the search of [query] first: the way a search is pinned.
List<SavedSearch> savedFirst(List<SavedSearch> saved, String query) {
  final at = saved.indexWhere((search) => search.query == query);
  if (at <= 0) return saved;
  return [saved[at], ...saved.sublist(0, at), ...saved.sublist(at + 1)];
}
