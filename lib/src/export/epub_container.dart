/// The zip an EPUB is (#303), on a disk or in memory.
///
/// A folder's book can be a library's worth of chapters and pictures, so it is
/// written to its file as it is made. A single note's book is handed on as
/// bytes, so it is made as bytes: no file is written and read back.
library;

import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';

/// Where a book's entries go, in the order they are added.
abstract interface class EpubContainer {
  /// Writes [file].
  void add(ArchiveFile file);

  /// Writes the file on the disk at [path] as [name], stored, not deflated.
  Future<void> addStored(String name, String path);

  /// Ends the container: nothing is added after it.
  Future<void> close();
}

/// A container written to a file.
final class EpubFileContainer implements EpubContainer {
  /// Creates the file at [path].
  new(String path) {
    _encoder.create(path);
  }

  final ZipFileEncoder _encoder = ZipFileEncoder();

  @override
  void add(ArchiveFile file) => _encoder.addArchiveFile(file);

  @override
  Future<void> addStored(String name, String path) async {
    final input = InputFileStream(path);
    try {
      add(ArchiveFile.stream(name, input)..compression = CompressionType.none);
    } finally {
      await input.close();
    }
  }

  @override
  Future<void> close() => _encoder.close();
}

/// A container in memory.
final class EpubMemoryContainer implements EpubContainer {
  /// Starts an empty container.
  new() {
    // The level a file's encoder deflates at when it is told none.
    _encoder.startEncode(_output, level: null);
  }

  final ZipEncoder _encoder = ZipEncoder();
  final _Parts _output = _Parts();

  @override
  void add(ArchiveFile file) => _encoder.add(file);

  @override
  Future<void> addStored(String name, String path) async => add(
    ArchiveFile.bytes(name, await File(path).readAsBytes())
      ..compression = CompressionType.none,
  );

  @override
  Future<void> close() async => _encoder.endEncode();

  /// The closed container's bytes, to hand to another isolate.
  TransferableTypedData take() => _output.take();
}

/// What the zip encoder writes, kept in the parts it came in.
///
/// A stored picture is kept as the bytes it was given, not copied into a
/// buffer that doubles as it grows: a book of photos then takes the photos
/// and, at the end, the book.
final class _Parts extends OutputStream {
  new() : super(byteOrder: ByteOrder.littleEndian);

  /// The size from which bytes are worth a part of their own.
  static const int _ownPart = 4096;

  final List<Uint8List> _parts = <Uint8List>[];
  final BytesBuilder _open = BytesBuilder();

  @override
  int length = 0;

  TransferableTypedData take() {
    _seal();
    return TransferableTypedData.fromList(_parts);
  }

  void _seal() {
    if (_open.isNotEmpty) _parts.add(_open.takeBytes());
  }

  @override
  void writeByte(int value) {
    _open.addByte(value);
    length++;
  }

  @override
  void writeBytes(List<int> bytes, {int? length}) {
    _open.add(
      length == null || length == bytes.length
          ? bytes
          : bytes.sublist(0, length),
    );
    this.length += length ?? bytes.length;
  }

  @override
  void writeStream(InputStream stream) {
    final bytes = stream.toUint8List();
    // An entry's own bytes, which nothing writes to any more; another
    // stream's may be a buffer it reads into again.
    if (stream is! InputMemoryStream || bytes.length < _ownPart) {
      writeBytes(bytes);
      return;
    }
    _seal();
    _parts.add(bytes);
    length += bytes.length;
  }

  @override
  void flush() {}

  @override
  void clear() => throw UnsupportedError('a container is not cleared');

  @override
  Uint8List subset(int start, [int? end]) =>
      throw UnsupportedError('a container is not read back');
}
