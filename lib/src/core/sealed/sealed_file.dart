import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:niman/src/core/sealed/sealed_files.dart';
import 'package:niman/src/core/sealed/sealed_format.dart';
import 'package:niman/src/core/sealed/sealed_piece_file.dart';
import 'package:path/path.dart' as p;

/// A file of an encrypted folder, as the app sees it: with its own name, size
/// and content.
///
/// One found as it is, put there by another program, is read as it is; it is
/// encrypted when it is written, renamed, or the library is next opened.
final class SealedFile implements File {
  /// The file at [path], encrypted with [_key].
  const new(this.path, this._key);

  @override
  final String path;

  final Uint8List _key;

  /// Above this, encrypting and opening is left to another isolate.
  static const int _apart = 256 << 10;

  File get _sealed => rawFile('$path$sealedSuffix');

  File get _hereSync => rawFile(SealedFiles.placeOf(path));

  Future<File> get _here async => rawFile(await SealedFiles.findPlaceOf(path));

  bool _isSealed(File file) => file.path != path;

  /// Takes away the one that was there as it is, now that it is encrypted.
  Future<void> _dropPlain() async {
    final plain = rawFile(path);
    if (await plain.exists()) await plain.delete();
  }

  void _dropPlainSync() {
    final plain = rawFile(path);
    if (plain.existsSync()) plain.deleteSync();
  }

  // --- reading -------------------------------------------------------------

  @override
  Future<Uint8List> readAsBytes() async {
    final file = await _here;
    final bytes = await file.readAsBytes();
    if (!_isSealed(file)) return bytes;
    final (key, name) = (_key, path);
    return bytes.length < _apart
        ? openBytes(key, bytes, name)
        : await Isolate.run(() => openBytes(key, bytes, name));
  }

  @override
  Uint8List readAsBytesSync() {
    final file = _hereSync;
    final bytes = file.readAsBytesSync();
    return _isSealed(file) ? openBytes(_key, bytes, path) : bytes;
  }

  String _decoded(Uint8List bytes, Encoding encoding) {
    try {
      return encoding.decode(bytes);
    } on FormatException {
      throw FileSystemException(
        "Failed to decode data using encoding '${encoding.name}'",
        path,
      );
    }
  }

  @override
  Future<String> readAsString({Encoding encoding = utf8}) async =>
      _decoded(await readAsBytes(), encoding);

  @override
  String readAsStringSync({Encoding encoding = utf8}) =>
      _decoded(readAsBytesSync(), encoding);

  @override
  Future<List<String>> readAsLines({Encoding encoding = utf8}) async =>
      const LineSplitter().convert(await readAsString(encoding: encoding));

  @override
  List<String> readAsLinesSync({Encoding encoding = utf8}) =>
      const LineSplitter().convert(readAsStringSync(encoding: encoding));

  @override
  Stream<List<int>> openRead([int? start, int? end]) async* {
    final file = await _here;
    if (!_isSealed(file)) {
      yield* file.openRead(start, end);
      return;
    }
    final raw = await file.open();
    try {
      final length = openedLength(await raw.length());
      final from = start ?? 0;
      final until = math.min(end ?? length, length);
      if (from >= until) return;
      final cipher = PieceCipher.of(_key, await raw.read(sealedHeader), path);
      for (var i = from ~/ sealedPiece; i * sealedPiece < until; i++) {
        await raw.setPosition(pieceOffset(i));
        final base = i * sealedPiece;
        final data = cipher.open(
          await raw.read(math.min(sealedPiece, length - base) + sealedExtra),
          i,
          last: i == lastPiece(length),
          path: path,
        );
        yield Uint8List.sublistView(
          data,
          math.max(0, from - base),
          math.min(data.length, until - base),
        );
      }
    } finally {
      await raw.close();
    }
  }

  // --- writing -------------------------------------------------------------

  static bool _adds(FileMode mode) =>
      mode == FileMode.append || mode == FileMode.writeOnlyAppend;

  @override
  Future<File> writeAsBytes(
    List<int> bytes, {
    FileMode mode = FileMode.write,
    bool flush = false,
  }) async {
    if (_adds(mode)) {
      final file = await open(mode: mode);
      try {
        await file.writeFrom(bytes);
        if (flush) await file.flush();
      } finally {
        await file.close();
      }
      return this;
    }
    final key = _key;
    final sealed = bytes.length < _apart
        ? sealBytes(key, bytes)
        : await Isolate.run(() => sealBytes(key, bytes));
    await _sealed.writeAsBytes(sealed, flush: flush);
    await _dropPlain();
    return this;
  }

  @override
  void writeAsBytesSync(
    List<int> bytes, {
    FileMode mode = FileMode.write,
    bool flush = false,
  }) {
    if (_adds(mode)) {
      final file = openSync(mode: mode);
      try {
        file.writeFromSync(bytes);
        if (flush) file.flushSync();
      } finally {
        file.closeSync();
      }
      return;
    }
    _sealed.writeAsBytesSync(sealBytes(_key, bytes), flush: flush);
    _dropPlainSync();
  }

  @override
  Future<File> writeAsString(
    String contents, {
    FileMode mode = FileMode.write,
    Encoding encoding = utf8,
    bool flush = false,
  }) => writeAsBytes(encoding.encode(contents), mode: mode, flush: flush);

  @override
  void writeAsStringSync(
    String contents, {
    FileMode mode = FileMode.write,
    Encoding encoding = utf8,
    bool flush = false,
  }) => writeAsBytesSync(encoding.encode(contents), mode: mode, flush: flush);

  @override
  Future<RandomAccessFile> open({FileMode mode = FileMode.read}) async {
    if (mode != FileMode.read) await _sealWhatIsThere(mode);
    final file = mode == FileMode.read ? await _here : _sealed;
    final raw = await file.open(mode: _rawMode(mode));
    return _isSealed(file) ? _over(raw, mode) : raw;
  }

  @override
  RandomAccessFile openSync({FileMode mode = FileMode.read}) {
    if (mode != FileMode.read && rawFile(path).existsSync()) {
      if (_adds(mode)) writeAsBytesSync(readAsBytesSync());
      _dropPlainSync();
    }
    final file = mode == FileMode.read ? _hereSync : _sealed;
    final raw = file.openSync(mode: _rawMode(mode));
    return _isSealed(file) ? _over(raw, mode) : raw;
  }

  Future<void> _sealWhatIsThere(FileMode mode) async {
    if (!await rawFile(path).exists()) return;
    if (_adds(mode)) await writeAsBytes(await readAsBytes());
    await _dropPlain();
  }

  // Written a piece at a time, it is read a piece at a time too.
  static FileMode _rawMode(FileMode mode) => switch (mode) {
    FileMode.writeOnly => FileMode.write,
    FileMode.writeOnlyAppend => FileMode.append,
    _ => mode,
  };

  RandomAccessFile _over(RandomAccessFile raw, FileMode mode) {
    try {
      return SealedPieceFile.over(raw, path: path, key: _key, mode: mode);
    } on Object {
      raw.closeSync();
      rethrow;
    }
  }

  @override
  IOSink openWrite({
    FileMode mode = FileMode.write,
    Encoding encoding = utf8,
  }) => IOSink(_SealedConsumer(this, mode), encoding: encoding);

  // --- the file itself -----------------------------------------------------

  @override
  Future<File> create({bool recursive = false, bool exclusive = false}) async {
    if (await exists()) {
      if (exclusive) throw _taken;
      return this;
    }
    await _sealed.create(recursive: recursive, exclusive: exclusive);
    return this;
  }

  @override
  void createSync({bool recursive = false, bool exclusive = false}) {
    if (existsSync()) {
      if (exclusive) throw _taken;
      return;
    }
    _sealed.createSync(recursive: recursive, exclusive: exclusive);
  }

  PathExistsException get _taken =>
      PathExistsException(path, const OSError('File exists', 17));

  @override
  Future<bool> exists() async => await (await _here).exists();

  @override
  bool existsSync() => _hereSync.existsSync();

  @override
  Future<FileSystemEntity> delete({bool recursive = false}) async {
    final file = await _here;
    await file.delete(recursive: recursive);
    if (_isSealed(file)) await _dropPlain();
    return this;
  }

  @override
  void deleteSync({bool recursive = false}) {
    final file = _hereSync..deleteSync(recursive: recursive);
    if (_isSealed(file)) _dropPlainSync();
  }

  @override
  Future<File> rename(String newPath) async {
    final file = await _here;
    final to = File(newPath);
    if (to is SealedFile && _isSealed(file) && identical(to._key, _key)) {
      await file.rename(to._sealed.path);
      await to._dropPlain();
      return to;
    }
    await _copyTo(to);
    await file.delete();
    return to;
  }

  @override
  File renameSync(String newPath) {
    final file = _hereSync;
    final to = File(newPath);
    if (to is SealedFile && _isSealed(file) && identical(to._key, _key)) {
      file.renameSync(to._sealed.path);
      to._dropPlainSync();
      return to;
    }
    copySync(newPath);
    file.deleteSync();
    return to;
  }

  /// Copies the content, and when it was last changed.
  Future<void> _copyTo(File to) async {
    final modified = await lastModified();
    final sink = to.openWrite();
    try {
      await sink.addStream(openRead());
    } finally {
      await sink.close();
    }
    await to.setLastModified(modified);
  }

  @override
  Future<File> copy(String newPath) async {
    final to = File(newPath);
    await _copyTo(to);
    return to;
  }

  @override
  File copySync(String newPath) {
    final to = File(newPath);
    final from = openSync();
    try {
      final out = to.openSync(mode: FileMode.write);
      try {
        for (
          var data = from.readSync(sealedPiece);
          data.isNotEmpty;
          data = from.readSync(sealedPiece)
        ) {
          out.writeFromSync(data);
        }
      } finally {
        out.closeSync();
      }
    } finally {
      from.closeSync();
    }
    to.setLastModifiedSync(lastModifiedSync());
    return to;
  }

  @override
  Future<int> length() async {
    final file = await _here;
    final length = await file.length();
    return _isSealed(file) ? openedLength(length) : length;
  }

  @override
  int lengthSync() {
    final file = _hereSync;
    final length = file.lengthSync();
    return _isSealed(file) ? openedLength(length) : length;
  }

  @override
  Future<DateTime> lastModified() async => await (await _here).lastModified();

  @override
  DateTime lastModifiedSync() => _hereSync.lastModifiedSync();

  @override
  Future<void> setLastModified(DateTime time) async =>
      await (await _here).setLastModified(time);

  @override
  void setLastModifiedSync(DateTime time) =>
      _hereSync.setLastModifiedSync(time);

  @override
  Future<DateTime> lastAccessed() async => await (await _here).lastAccessed();

  @override
  DateTime lastAccessedSync() => _hereSync.lastAccessedSync();

  @override
  Future<void> setLastAccessed(DateTime time) async =>
      await (await _here).setLastAccessed(time);

  @override
  void setLastAccessedSync(DateTime time) =>
      _hereSync.setLastAccessedSync(time);

  @override
  Future<FileStat> stat() => FileStat.stat(path);

  @override
  FileStat statSync() => FileStat.statSync(path);

  @override
  Future<String> resolveSymbolicLinks() async =>
      SealedFiles.nameOf(await (await _here).resolveSymbolicLinks());

  @override
  String resolveSymbolicLinksSync() =>
      SealedFiles.nameOf(_hereSync.resolveSymbolicLinksSync());

  @override
  Stream<FileSystemEvent> watch({
    int events = FileSystemEvent.all,
    bool recursive = false,
  }) => IOOverrides.current!.fsWatch(path, events, recursive);

  @override
  File get absolute => isAbsolute ? this : File(p.absolute(path));

  @override
  bool get isAbsolute => p.isAbsolute(path);

  @override
  Directory get parent => Directory(p.dirname(path));

  @override
  Uri get uri => Uri.file(path);

  @override
  String toString() => "File: '$path'";
}

/// Encrypts what is poured in a file, a piece at a time.
final class _SealedConsumer implements StreamConsumer<List<int>> {
  new(this._file, this._mode);

  final SealedFile _file;
  final FileMode _mode;
  Future<RandomAccessFile>? _open;

  Future<RandomAccessFile> get _to => _open ??= _file.open(mode: _mode);

  @override
  Future<void> addStream(Stream<List<int>> stream) async {
    final to = await _to;
    await for (final data in stream) {
      await to.writeFrom(data);
    }
  }

  @override
  Future<void> close() async => await (await _to).close();
}
