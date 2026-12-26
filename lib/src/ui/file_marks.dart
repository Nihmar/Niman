/// The marks of the file a pane shows (#285), kept current: asked when the
/// pane opens the file, and again a moment after a note changes — a
/// companion edited, an annotation written — so the file shows what its
/// notes say without being reopened.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show BuildContext, Rect;
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/annotations/annotation_mark_source.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/ui/annotation_mark_chooser.dart';

/// The marks of the file at one path.
final class FileMarks extends ChangeNotifier {
  /// Follows the marks of the file at library-relative [path].
  new(this.source, this.path) {
    _changes = source.changes.listen((_) {
      _timer?.cancel();
      _timer = Timer(settleDelay, () => unawaited(_load()));
    });
    unawaited(_load());
  }

  /// How long the notes rest before the marks are asked again: a note
  /// being typed in saves often.
  static const Duration settleDelay = Duration(milliseconds: 500);

  static const AppLogger _log = AppLogger(name: 'annotations');

  /// Where the marks come from.
  final AnnotationMarkSource source;

  /// The file, library-relative.
  final String path;

  /// The marks, as last read; none until they are.
  List<AnnotationMark> get marks => _marks;
  List<AnnotationMark> _marks = const [];

  late final StreamSubscription<Object?> _changes;
  Timer? _timer;
  int _loads = 0;
  bool _disposed = false;

  /// Asks the marks again now, without waiting for the notes to rest: a
  /// change the pane itself made — a highlight written, recoloured or
  /// removed — is shown as soon as it is on disk.
  Future<void> refresh() {
    _timer?.cancel();
    return _load();
  }

  /// Opens the annotations [picked] of the marks, tapped at [anchor], and
  /// asks the marks again once they were looked at.
  Future<void> open(
    BuildContext context,
    List<AnnotationMark> picked, {
    required LinkType linkType,
    Rect? anchor,
  }) async {
    await openAnnotationMarks(
      context,
      picked,
      source,
      path: path,
      linkType: linkType,
      anchor: anchor,
    );
    await refresh();
  }

  Future<void> _load() async {
    if (_disposed) return;
    final load = ++_loads;
    try {
      final marks = await source.marksOf(path);
      if (_disposed || load != _loads || listEquals(marks, _marks)) return;
      _marks = marks;
      notifyListeners();
    } on Object catch (error) {
      _log.warning('could not read the marks of $path: $error');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    unawaited(_changes.cancel());
    super.dispose();
  }
}
