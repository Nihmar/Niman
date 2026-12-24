/// Writing an object or an array again with some of its entries changed,
/// taken out, added or put in another order (#1608).
///
/// One rule for all of it: an entry that stays keeps its bytes, and so does
/// what stood between two entries that stay next to each other; the rest is
/// written the way the container is.
library;

/// What stands around the entries of a container: after its opening bracket,
/// between two entries (the comma included) and before the closing one.
typedef JsonGaps = ({String open, String between, String close});

/// One entry of a container as it is to be written.
final class JsonEntry {
  /// The entry at [index] of the container as it was, or [text] in its place.
  const new kept(int this.index, [this.text]);

  /// An entry the container did not have.
  const new added(String this.text) : index = null;

  /// Where the entry was, or null for a new one.
  final int? index;

  /// What to write, or null for the entry as it was.
  final String? text;
}

/// Writes the container from [start] to [end] of [text] to [out], its
/// entries at [spans] replaced with [entries]; [gaps] is how it is laid out
/// where it has nothing to go by.
void writeJsonEntries(
  StringBuffer out,
  String text, {
  required int start,
  required int end,
  required List<({int start, int end})> spans,
  required List<JsonEntry> entries,
  required JsonGaps gaps,
}) {
  out.write(text[start]);
  if (entries.isNotEmpty) {
    out.write(
      spans.isEmpty ? gaps.open : text.substring(start + 1, spans.first.start),
    );
    int? before;
    for (var i = 0; i < entries.length; i++) {
      final JsonEntry(:index, text: own) = entries[i];
      if (i > 0) {
        out.write(
          index != null && index > 0
              ? text.substring(spans[index - 1].end, spans[index].start)
              : before != null && before + 1 < spans.length
              ? text.substring(spans[before].end, spans[before + 1].start)
              : gaps.between,
        );
      }
      out.write(own ?? text.substring(spans[index!].start, spans[index].end));
      before = index;
    }
    out.write(
      spans.isEmpty ? gaps.close : text.substring(spans.last.end, end - 1),
    );
  }
  out.write(text[end - 1]);
}
