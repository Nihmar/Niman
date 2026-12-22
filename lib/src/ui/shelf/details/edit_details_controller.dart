import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/epub/details/epub_details.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/ui/shelf/details/details_draft.dart';
import 'package:niman/src/ui/shelf/rewrite/book_rewrite_words.dart';

/// What the book said and what it is to say.
typedef EpubDetailsChange = ({EpubDetails was, EpubDetails now});

/// Reads a book's details, to edit them; or why they cannot be.
typedef EpubDetailsLoader =
    Future<({EpubDetails? details, EpubNotRewritten? failed})> Function();

/// What the form of a book's details does: reads them, and writes them.
final class EditDetailsController extends ChangeNotifier {
  /// Reads the book with [_load] and writes it with [_apply].
  new({required this._load, required this._apply}) {
    unawaited(_open());
  }

  static const AppLogger _log = AppLogger(name: 'epub-details');

  final EpubDetailsLoader _load;
  final Future<EpubRewriteResult> Function(EpubDetailsChange change) _apply;

  DetailsDraft? _draft;
  String? _error;
  bool _saving = false;
  bool _disposed = false;

  /// What is typed; null until the book was read, and for good when it
  /// cannot be edited.
  DetailsDraft? get draft => _draft;

  /// What went wrong last, in words.
  String? get error => _error;

  /// Whether the book is being written.
  bool get isSaving => _saving;

  /// Whether something was changed.
  bool get isChanged => _draft?.changed.isNotEmpty ?? false;

  /// Whether the book can be written now.
  bool get canSave => !_saving && isChanged && _draft!.isValid;

  Future<void> _open() async {
    final loaded = await _load();
    if (_disposed) return;
    if (loaded.details case final details?) {
      _draft = DetailsDraft(details)..addListener(notifyListeners);
    } else {
      _error = bookRewriteFailureWords(loaded.failed!);
    }
    notifyListeners();
  }

  /// Writes what changed into the book; what it came to when the book has it,
  /// and null when it has not, with the reason in [error].
  ///
  /// A book that says something else than when it was read is read again: the
  /// next try is on it as it is, with what was typed here.
  Future<EpubRewritten?> save() async {
    final draft = _draft;
    if (draft == null || !canSave) return null;
    _saving = true;
    _error = null;
    notifyListeners();
    final result = await _apply((was: draft.was, now: draft.now));
    if (result is EpubNotRewritten) {
      _log.warning('details not saved: ${result.problem.name}');
      if (result.problem == EpubRewriteProblem.changedOnDisk && !_disposed) {
        final fresh = (await _load()).details;
        if (fresh != null && !_disposed) draft.rebase(fresh);
      }
      _error = bookRewriteFailureWords(result);
    }
    _saving = false;
    if (!_disposed) notifyListeners();
    return result is EpubRewritten ? result : null;
  }

  @override
  void dispose() {
    _disposed = true;
    _draft?.dispose();
    super.dispose();
  }
}
