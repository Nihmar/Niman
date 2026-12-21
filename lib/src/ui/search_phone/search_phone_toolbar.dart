/// What the phone's Search page tells its app bar: the page owns the query and
/// the saved searches, the bar owns the room, so the bar's Replace and
/// bookmark are drawn from what the page says here.
library;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/ui/search_memory.dart';

/// The tools the page lends its app bar.
///
/// The page sets them while it builds, and the bar is another subtree: the
/// bar hears of a change after the frame, and only the bar's own icons are
/// rebuilt for it.
final class SearchPhoneToolbar extends ChangeNotifier {
  TextEditingController? _query;
  SearchMemory? _memory;
  VoidCallback? _replace;
  bool _canReplace = false;
  bool _pending = false;
  bool _disposed = false;

  /// The query box's text, or null while no page is mounted.
  TextEditingController? get query => _query;

  /// The saved searches, or null while no page is mounted.
  SearchMemory? get memory => _memory;

  /// Replaces the query's words across the matching notes, or null when
  /// there is nothing to replace.
  VoidCallback? get replace => _canReplace ? _replace : null;

  /// A page is up: its box, its saved searches, and what its Replace does.
  void attach({
    required TextEditingController query,
    required SearchMemory memory,
    required VoidCallback replace,
  }) {
    _query = query;
    _memory = memory;
    _replace = replace;
    _changed();
  }

  /// The page is gone.
  void detach() {
    _query = null;
    _memory = null;
    _replace = null;
    _canReplace = false;
    _changed();
  }

  /// Whether the page has something to replace.
  bool get canReplace => _canReplace;

  set canReplace(bool value) {
    if (_canReplace == value) return;
    _canReplace = value;
    _changed();
  }

  void _changed() {
    if (_pending || _disposed) return;
    _pending = true;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        _pending = false;
        if (!_disposed) notifyListeners();
      })
      ..scheduleFrame();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
