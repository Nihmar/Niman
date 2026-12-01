import 'dart:typed_data';

/// Which stretches of a note's lines hold a mark, in a space that does not
/// grow with the marks (#1402): the lines are cut into at most [limit] equal
/// buckets and a bucket is lit when a marked line falls in it.
///
/// A note of up to [limit] lines is kept exactly, a line a bucket; a longer
/// one is kept to within `lines / limit` lines, which is under a pixel row of
/// any track the ruler is drawn on. A million errors cost what one does.
final class LineBuckets {
  /// Buckets for a note of [lines] lines.
  new(this.lines) : _lit = Uint8List(lines < limit ? lines : limit);

  /// The most buckets.
  static const int limit = 8192;

  /// The lines of the note the buckets were made for.
  final int lines;

  final Uint8List _lit;

  int _bucketOf(int line) => line * _lit.length ~/ lines;

  /// Lights the bucket of [line].
  void add(int line) {
    if (line < 0 || line >= lines) return;
    _lit[_bucketOf(line)] = 1;
  }

  /// Whether a bucket touching the lines `[from, to)` is lit.
  bool any(int from, int to) {
    if (_lit.isEmpty) return false;
    final first = from < 0 ? 0 : from;
    final last = to > lines ? lines : to;
    if (first >= last) return false;
    for (var at = _bucketOf(first); at <= _bucketOf(last - 1); at++) {
      if (_lit[at] != 0) return true;
    }
    return false;
  }
}
