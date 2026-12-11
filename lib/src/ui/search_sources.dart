import 'package:niman/src/core/logging.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/search/search_repo.dart';

/// Where the Search screen reads from: the search source, the screen's
/// override (widget tests inject a fake) or else the open library session's.
final class SearchSources {
  /// Creates the sources over [session], with the screen's overrides.
  new({required this.session, required this.searchOverride});

  /// The open library session.
  final LibrarySession Function() session;

  /// The search-source override, or null to resolve it from [session].
  final SearchSource? Function() searchOverride;

  /// The search source: the override, else the [cached] one the screen
  /// holds, else the session's; null when it cannot be had.
  Future<SearchSource?> search({SearchSource? cached}) async {
    final own = searchOverride();
    if (own != null) return own;
    if (cached != null) return cached;
    try {
      return await session().searchSource;
    } on Object catch (e) {
      // The session owns one cached background connection, so a failure
      // here is a real (rare) startup problem; the next query retries.
      const AppLogger(name: 'search.ui')
          .warning('search source unavailable: $e');
      return null;
    }
  }
}
