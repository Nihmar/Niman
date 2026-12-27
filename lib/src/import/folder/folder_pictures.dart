/// The pictures of the pages of an imported folder (#1295), kept once for the
/// whole import whichever pages show them.
library;

import 'package:niman/src/capture/capture_pictures.dart'
    show maxCapturedPictures;
import 'package:niman/src/import/html/html_picture_pool.dart';
import 'package:niman/src/import/html/html_picture_source.dart';
import 'package:niman/src/import/html/html_picture_store.dart';

/// Keeps the pictures of an import's pages in [store].
///
/// One for the import, on the isolate that writes it, however many isolates
/// convert the pages: a picture is asked for once, and the web ones are
/// counted against one limit.
final class FolderPictures {
  /// Keeps pictures in [store].
  new({required this.store, required this.step, this.stopped, this.progress});

  /// Where the pictures are kept.
  final HtmlPictureStore store;

  /// Awaited before each picture; throws to stop.
  final Future<void> Function() step;

  /// Asked while pictures are on their way.
  final bool Function()? stopped;

  /// Hears the name of the picture being kept.
  final void Function(String what)? progress;

  /// Where each picture kept is, by its address.
  final Map<String, String> _kept = {};

  /// The addresses already tried, kept or not: a picture of a site's logo is
  /// asked for once, not once a page.
  final Set<String> _tried = {};

  /// The page whose pictures are being kept: the next one waits, or it would
  /// find a picture tried and not know yet where it is.
  Future<void> _turn = Future<void>.value();

  /// Keeps the pictures of a page, each address in [pictures] once; answers
  /// where each kept one is. Of the web ones it takes no more than a capture
  /// does. Throws what [step] throws.
  Future<Map<String, String>> keep(List<PictureSource> pictures) {
    final kept = _turn.then((_) => _keep(pictures));
    _turn = kept.then<void>((_) {}, onError: (Object _) {});
    return kept;
  }

  Future<Map<String, String>> _keep(List<PictureSource> pictures) async {
    final fresh = <PictureSource>[];
    var web = 0;
    for (final picture in pictures) {
      if (!_tried.add(picture.address)) continue;
      if (picture.kind == PictureKind.web && ++web > maxCapturedPictures) {
        continue;
      }
      fresh.add(picture);
    }
    if (fresh.isNotEmpty) {
      _kept.addAll(
        await keepPictures(
          store,
          fresh,
          step: step,
          stopped: stopped,
          progress: (_, what) => progress?.call(what),
        ),
      );
    }
    return {
      for (final picture in pictures) picture.address: ?_kept[picture.address],
    };
  }
}
