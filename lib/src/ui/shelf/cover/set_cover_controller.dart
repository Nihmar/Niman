import 'package:flutter/foundation.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/epub/cover/epub_cover_picture.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/ui/shelf/cover/set_cover_words.dart';
import 'package:niman/src/ui/shelf/rewrite/book_rewrite_words.dart';

/// What the Set cover dialog holds: the picture chosen, what is under way and
/// what went wrong.
final class SetCoverController extends ChangeNotifier {
  /// Makes the pictures it is given a cover with [_prepare], and writes the
  /// one chosen into the book with [_apply].
  new({required this._prepare, required this._apply});

  static const AppLogger _log = AppLogger(name: 'epub-cover');

  final Future<EpubCoverPicture> Function(Uint8List bytes) _prepare;
  final Future<EpubRewriteResult> Function(EpubCoverPicture picture) _apply;

  EpubCoverPicture? _picture;
  String? _error;
  bool _taking = false;
  bool _setting = false;
  bool _disposed = false;

  /// The picture the book would have; null until one is chosen.
  EpubCoverPicture? get picture => _picture;

  /// What went wrong last, in words.
  String? get error => _error;

  /// Whether a picture is on its way.
  bool get isTaking => _taking;

  /// Whether the book is being written.
  bool get isSetting => _setting;

  /// Whether nothing can be asked now.
  bool get isBusy => _taking || _setting;

  /// Takes the picture [source] gives; null leaves the one there is. What is
  /// no picture leaves it too, and says why.
  Future<void> take(Future<Uint8List?> Function() source) async {
    if (isBusy) return;
    _taking = true;
    _error = null;
    notifyListeners();
    try {
      final bytes = await source();
      if (bytes != null && !_disposed) _picture = await _prepare(bytes);
    } on Object catch (error) {
      // What it was, and not from where: an address may hold a secret.
      _log.info('no picture for a cover: ${error.runtimeType}');
      _error = coverPictureErrorWords(error);
    }
    _taking = false;
    if (!_disposed) notifyListeners();
  }

  /// Says [words] in place of what went wrong before.
  void fail(String words) {
    _error = words;
    notifyListeners();
  }

  /// Writes the picture into the book; what it came to when the book has it,
  /// and null when it has not, with the reason in [error].
  Future<EpubRewritten?> set() async {
    final picture = _picture;
    if (picture == null || isBusy) return null;
    _setting = true;
    _error = null;
    notifyListeners();
    final result = await _apply(picture);
    _setting = false;
    if (result is EpubNotRewritten) {
      _log.warning('no cover set: ${result.problem.name}');
      _error = bookRewriteFailureWords(result);
    }
    if (!_disposed) notifyListeners();
    return result is EpubRewritten ? result : null;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
