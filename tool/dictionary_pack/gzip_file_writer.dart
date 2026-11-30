// A file written as gzip, a piece at a time: the pipeline is synchronous (see
// record_io.dart), and `dart:io`'s `gzip.encoder` is a stream.
import 'dart:io';

/// A gzip file being written through zlib's own filter, which holds a window
/// of the data and no more, however big the file grows.
final class GzipFileWriter {
  /// Creates [file], replacing what was there. [level] is zlib's: 9 is the
  /// smallest, and the pack is built once and downloaded many times.
  new(File file, {int level = 9})
    : _out = file.openSync(mode: FileMode.write),
      _filter = RawZLibFilter.deflateFilter(gzip: true, level: level);

  final RandomAccessFile _out;
  final RawZLibFilter _filter;

  /// Appends `bytes[start, end)`.
  void write(List<int> bytes, [int start = 0, int? end]) {
    _filter.process(bytes, start, end ?? bytes.length);
    _drain(end: false);
  }

  /// Ends the gzip stream and closes the file.
  void close() {
    try {
      _drain(end: true);
    } finally {
      _out.closeSync();
    }
  }

  void _drain({required bool end}) {
    for (;;) {
      final part = end
          ? _filter.processed(end: true)
          : _filter.processed(flush: false);
      if (part == null || part.isEmpty) break;
      _out.writeFromSync(part);
    }
  }
}
