/// Which waiting page the worker serves next (#1420).
///
/// A fast run of turns, or a scroll through the pages grid, asks for far
/// more pages than are read before the reader moves on: served in the order
/// asked, the page the reader lands on would wait behind every one skipped.
library;

import 'dart:collection';

import 'package:niman/src/comic/comic_messages.dart';

/// Takes out of [waiting], and returns, the request to serve next: the one
/// for a page in [focus] nearest its first page, else the newest.
///
/// [waiting] must not be empty. [focus] is the pages the reader is on, first
/// and last, or null before the reader said.
ComicPageRequest takeNextComicRequest(
  Queue<ComicPageRequest> waiting,
  ({int first, int last})? focus,
) {
  ComicPageRequest? best;
  if (focus != null) {
    for (final request in waiting) {
      if (request.index < focus.first || request.index > focus.last) continue;
      if (best == null ||
          request.index - focus.first < best.index - focus.first) {
        best = request;
      }
    }
  }
  best ??= waiting.last;
  waiting.remove(best);
  return best;
}
