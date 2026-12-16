/// One row of a zip's central directory, as it is on disk.
final class ZipEntry {
  /// A row of [length] bytes at [at] in the directory's bytes.
  const new({
    required this.at,
    required this.length,
    required this.name,
    required this.nameLength,
    required this.extraLength,
    required this.flags,
    required this.method,
    required this.crc,
    required this.compressedSize,
    required this.uncompressedSize,
    required this.localOffset,
  });

  /// Where the row starts in the directory's bytes.
  final int at;

  /// The row's length: its fixed part, its name, its extra field and its
  /// comment.
  final int length;

  /// The name `package:archive` resolves the row to (`zipEntryName`).
  final String name;

  /// The length of the name as written, in bytes.
  final int nameLength;

  /// The length of the row's extra field.
  final int extraLength;

  /// The general purpose bit flag.
  final int flags;

  /// The compression method: 0 stored, 8 deflated.
  final int method;

  /// The CRC-32 of the content.
  final int crc;

  /// The size of the data as stored.
  final int compressedSize;

  /// The size of the content.
  final int uncompressedSize;

  /// Where the entry's local header starts in the file.
  final int localOffset;

  /// Whether the entry's name says it is a folder.
  bool get isFolder => name.endsWith('/');
}
