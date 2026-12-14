/// The searches the box remembers (#1462): the saved ones of the library and
/// the recent ones of this device, as the Search screen holds them.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/library/library_preferences.dart';
import 'package:niman/src/search/saved_search.dart';
import 'package:niman/src/search/search_lists.dart';

/// The recent and the saved searches, read from the library's settings and
/// written back through them.
///
/// A change shows at once and is written behind it, against the list the
/// settings hold at that moment ([LibraryPreferences.editSavedSearches]), so
/// what a sync brought in the meantime is not written over. [load] reads
/// the lists again: when the screen mounts, whenever they are about to be
/// shown, and after the last of the writes.
final class SearchMemory extends ChangeNotifier {
  /// A memory over the library's settings (read through the first function),
  /// for the search box whose text the second gives and whose third says
  /// whether it holds a search worth remembering.
  new({required this._settings, required this._text, required this._canSearch});

  final LibraryPreferences Function() _settings;
  final String Function() _text;
  final bool Function() _canSearch;

  static const AppLogger _log = AppLogger(name: 'search.memory');

  List<String> _recent = const [];
  List<SavedSearch> _saved = const [];
  int _writing = 0;
  bool _disposed = false;

  /// The recent searches, the newest first.
  List<String> get recent => _recent;

  /// The saved searches, in the order they are listed.
  List<SavedSearch> get saved => _saved;

  /// Whether there is nothing to list.
  bool get isEmpty => _recent.isEmpty && _saved.isEmpty;

  /// Whether the query [text] is a saved search.
  bool isSavedQuery(String text) => isSaved(_saved, text);

  /// Reads both lists from the settings. While a change is being written
  /// nothing is taken, what it carries being newer: the end of the write reads
  /// them again.
  Future<void> load() async {
    try {
      final settings = _settings();
      final recent = await settings.recentSearches;
      final saved = await settings.savedSearches;
      if (_disposed || _writing > 0) return;
      if (listEquals(recent, _recent) && listEquals(saved, _saved)) return;
      _recent = recent;
      _saved = saved;
      notifyListeners();
    } on Object catch (error) {
      _log.warning('searches not read: $error');
    }
  }

  /// The search in the box was meant — a hit opened from it, Enter pressed —
  /// and goes to the head of the recent ones; a box that holds no search
  /// (empty, too short) is none.
  void meant() {
    final text = _text().trim();
    if (!_canSearch() || (_recent.isNotEmpty && _recent.first == text)) return;
    _changeRecent((recent) => withRecent(recent, text));
  }

  /// Takes [text] out of the recent searches.
  void removeRecent(String text) =>
      _changeRecent((recent) => withoutRecent(recent, text));

  /// Empties the recent searches.
  void clearRecent() => _changeRecent((_) => const []);

  /// Saves the query [text], or takes it out when [isSavedQuery] says it is
  /// saved: asked here once, of what the bookmark shows, since the list the
  /// settings hold may say otherwise by the time the change is written.
  void toggleSaved(String text) => isSavedQuery(text)
      ? removeSaved(text)
      : _changeSaved((saved) => withSaved(saved, text));

  /// Takes the saved search of [query] out.
  void removeSaved(String query) =>
      _changeSaved((saved) => withoutSaved(saved, query));

  /// Calls the saved search of [query] [name]; empty clears the name.
  void rename(String query, String name) =>
      _changeSaved((saved) => renamedSaved(saved, query, name));

  /// Moves the saved search of [query] to the top of the list.
  void moveToTop(String query) =>
      _changeSaved((saved) => savedFirst(saved, query));

  void _changeRecent(List<String> Function(List<String>) change) {
    _recent = change(_recent);
    notifyListeners();
    _write(() => _settings().editRecentSearches(change));
  }

  void _changeSaved(List<SavedSearch> Function(List<SavedSearch>) change) {
    _saved = change(_saved);
    notifyListeners();
    _write(() => _settings().editSavedSearches(change));
  }

  void _write(Future<Object?> Function() write) {
    _writing++;
    unawaited(() async {
      try {
        await write();
      } on Object catch (error) {
        _log.warning('searches not saved: $error');
      } finally {
        _writing--;
      }
      if (_writing == 0 && !_disposed) await load();
    }());
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
