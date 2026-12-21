import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/known_library_list.dart';

/// The known libraries, kept at hand so the library menu opens with its list
/// already in it: read when the shell comes up and again, quietly, each time
/// the menu opens. A read that finds the same list tells nobody, so a menu
/// already open does not move.
final class KnownLibrariesCache extends ChangeNotifier {
  /// An empty cache; [refresh] fills it.
  new();

  List<KnownLibrary> _entries = const [];
  Set<String> _missing = const {};
  bool _loaded = false;

  /// The known libraries, most recently opened first.
  List<KnownLibrary> get entries => _entries;

  /// The paths whose folder is not there right now.
  Set<String> get missing => _missing;

  /// Whether a read has finished.
  bool get loaded => _loaded;

  /// Reads the list again, off the UI isolate ([loadKnownLibraries]).
  Future<void> refresh(LibrarySession session) async {
    final read = await loadKnownLibraries(session);
    final same =
        _loaded &&
        listEquals(_entries, read.entries) &&
        setEquals(_missing, read.missing);
    _loaded = true;
    if (same) return;
    _entries = read.entries;
    _missing = read.missing;
    notifyListeners();
  }
}
