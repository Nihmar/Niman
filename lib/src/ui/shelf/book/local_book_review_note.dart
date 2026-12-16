import 'package:niman/src/ui/shelf/book/local_book_review_saver.dart';
import 'package:niman/src/ui/unsaved_notes.dart';

/// The review being typed, as the app's `UnsavedTracker` sees it (#1524): an
/// open note whose path is the book's — the app never closes the window,
/// leaves the library, syncs or deletes it with the text unwritten.
final class LocalBookReviewNote implements UnsavedNote, UnsavedNoteDiscard {
  /// The review of the book at the absolute [path], held by `saver`.
  new({required this.path, required this._saver});

  final LocalBookReviewSaver _saver;

  @override
  final String path;

  @override
  bool get unsaved => _saver.isUnsaved;

  @override
  String get text => _saver.text;

  @override
  Future<void> save() => _saver.flush();

  @override
  Future<void> discard() => _saver.discard();

  @override
  void restore() => _saver.restore();
}
