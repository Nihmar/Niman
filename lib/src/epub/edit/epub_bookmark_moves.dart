/// Where a bookmark of a chapter went when its text was edited (#1573).
///
/// A highlight is its words, and is gone with them. A bookmark is a place:
/// with its words gone it is where the reader would be left
/// (`ChapterMoves.nearestBlock`), and quotes the paragraph that is there, so
/// that the next edit finds it again.
library;

import 'package:niman/src/annotations/bookmark_quote.dart';
import 'package:niman/src/epub/edit/epub_moves.dart';
import 'package:niman/src/epub/edit/epub_quote_key.dart';

/// A bookmark followed through a chapter's moves.
extension BookmarkMoves on ChapterMoves {
  /// Where the bookmark at [line] — on [chars] of its paragraph, quoting
  /// [quote] — is now: as [move] says for a passage that is still there, and
  /// never gone.
  PlaceMove moveBookmark(
    int line, {
    ({int start, int end})? chars,
    String quote = '',
  }) {
    final moved = move(line, chars: chars, quote: quote);
    final near = switch (moved.kind) {
      MoveKind.gone || MoveKind.unknown => nearestBlock(line),
      _ => null,
    };
    if (near == null) return moved;
    if (moved.kind == MoveKind.unknown) {
      // Its words say nothing of where it is: they are left as they are.
      return near.line == line
          ? moved
          : PlaceMove(MoveKind.moved, line: near.line, chars: chars);
    }
    // A quote the reader wrote in is theirs, and only the place follows.
    final own =
        chars != null && oldWords(line, chars) == QuoteKey.of(quote).text;
    final words = own ? firstWordsOf(near.text) : null;
    return words == null
        ? PlaceMove(MoveKind.moved, line: near.line)
        : PlaceMove(
            MoveKind.edited,
            line: near.line,
            chars: (start: words.start, end: words.end),
            quote: words.quote,
          );
  }
}
