import 'dart:async';
import 'dart:typed_data';

/// Reads a stream of byte chunks in sizes of the caller's choosing, holding
/// no more than the chunk in hand: what a tar reader needs of a gzip
/// decoder's output, which has no length and no seeking.
final class ChunkReader {
  /// A reader of [source], which is listened to once.
  new(Stream<List<int>> source) : _chunks = StreamIterator(source);

  final StreamIterator<List<int>> _chunks;
  List<int> _chunk = const [];
  int _at = 0;

  /// The next [count] bytes: fewer only when the stream ends first.
  Future<Uint8List> read(int count) async {
    final out = Uint8List(count);
    var filled = 0;
    while (filled < count && await _fill()) {
      final take = _take(count - filled);
      out.setRange(filled, filled + take, _chunk, _at - take);
      filled += take;
    }
    return filled == count ? out : Uint8List.sublistView(out, 0, filled);
  }

  /// Hands the next [count] bytes to [write], a chunk at a time, and returns
  /// how many there were: fewer only when the stream ends first.
  Future<int> copy(
    int count,
    void Function(List<int> bytes, int start, int end) write,
  ) async {
    var left = count;
    while (left > 0 && await _fill()) {
      final take = _take(left);
      write(_chunk, _at - take, _at);
      left -= take;
    }
    return count - left;
  }

  /// Drops the next [count] bytes and returns how many there were.
  Future<int> skip(int count) => copy(count, (_, _, _) {});

  /// Reads to the end, so the stream's own checks (a gzip trailer's CRC) run.
  Future<void> drain() async {
    while (await _fill()) {
      _at = _chunk.length;
    }
  }

  /// Stops listening; call it when done, whatever was read.
  Future<void> close() => _chunks.cancel();

  /// Takes up to [most] bytes of the chunk in hand, moving past them.
  int _take(int most) {
    final available = _chunk.length - _at;
    final take = available < most ? available : most;
    _at += take;
    return take;
  }

  Future<bool> _fill() async {
    while (_at >= _chunk.length) {
      if (!await _chunks.moveNext()) return false;
      _chunk = _chunks.current;
      _at = 0;
    }
    return true;
  }
}
