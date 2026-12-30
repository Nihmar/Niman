import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:niman/src/core/sealed/sealed_files.dart';

/// A file outside the encrypted folders: as `dart:io` has it, but for the
/// ways into one. The disk would move or copy it there as it is, for anyone
/// to read.
final class OutsideFile implements File {
  /// Stands for the file at [path].
  new(this.path) : _raw = rawFile(path);

  @override
  final String path;

  final File _raw;

  @override
  Future<File> copy(String newPath) async {
    if (SealedFiles.keyOf(newPath) == null) return await _raw.copy(newPath);
    final to = File(newPath);
    final sink = to.openWrite();
    try {
      await sink.addStream(openRead());
    } finally {
      await sink.close();
    }
    return to;
  }

  @override
  File copySync(String newPath) {
    if (SealedFiles.keyOf(newPath) == null) return _raw.copySync(newPath);
    final to = File(newPath);
    final from = openSync();
    try {
      final out = to.openSync(mode: FileMode.write);
      try {
        for (
          var data = from.readSync(1 << 16);
          data.isNotEmpty;
          data = from.readSync(1 << 16)
        ) {
          out.writeFromSync(data);
        }
      } finally {
        out.closeSync();
      }
    } finally {
      from.closeSync();
    }
    return to;
  }

  @override
  Future<File> rename(String newPath) async {
    if (SealedFiles.keyOf(newPath) == null) return await _raw.rename(newPath);
    final modified = await lastModified();
    final to = await copy(newPath);
    await to.setLastModified(modified);
    await delete();
    return to;
  }

  @override
  File renameSync(String newPath) {
    if (SealedFiles.keyOf(newPath) == null) return _raw.renameSync(newPath);
    final modified = lastModifiedSync();
    final to = copySync(newPath)..setLastModifiedSync(modified);
    deleteSync();
    return to;
  }

  // Everything else is the disk's.

  // Flutter reads a picture without a copy when it is a file of the disk's.
  @override
  Type get runtimeType => File;

  @override
  File get absolute => _raw.absolute;

  @override
  bool get isAbsolute => _raw.isAbsolute;

  @override
  Directory get parent => _raw.parent;

  @override
  Uri get uri => _raw.uri;

  @override
  Future<File> create({bool recursive = false, bool exclusive = false}) =>
      _raw.create(recursive: recursive, exclusive: exclusive);

  @override
  void createSync({bool recursive = false, bool exclusive = false}) =>
      _raw.createSync(recursive: recursive, exclusive: exclusive);

  @override
  Future<FileSystemEntity> delete({bool recursive = false}) =>
      _raw.delete(recursive: recursive);

  @override
  void deleteSync({bool recursive = false}) =>
      _raw.deleteSync(recursive: recursive);

  @override
  Future<bool> exists() => _raw.exists();

  @override
  bool existsSync() => _raw.existsSync();

  @override
  Future<DateTime> lastAccessed() => _raw.lastAccessed();

  @override
  DateTime lastAccessedSync() => _raw.lastAccessedSync();

  @override
  Future<DateTime> lastModified() => _raw.lastModified();

  @override
  DateTime lastModifiedSync() => _raw.lastModifiedSync();

  @override
  Future<void> setLastAccessed(DateTime time) async =>
      await _raw.setLastAccessed(time);

  @override
  void setLastAccessedSync(DateTime time) => _raw.setLastAccessedSync(time);

  @override
  Future<void> setLastModified(DateTime time) async =>
      await _raw.setLastModified(time);

  @override
  void setLastModifiedSync(DateTime time) => _raw.setLastModifiedSync(time);

  @override
  Future<int> length() => _raw.length();

  @override
  int lengthSync() => _raw.lengthSync();

  @override
  Future<RandomAccessFile> open({FileMode mode = FileMode.read}) =>
      _raw.open(mode: mode);

  @override
  RandomAccessFile openSync({FileMode mode = FileMode.read}) =>
      _raw.openSync(mode: mode);

  @override
  Stream<List<int>> openRead([int? start, int? end]) =>
      _raw.openRead(start, end);

  @override
  IOSink openWrite({
    FileMode mode = FileMode.write,
    Encoding encoding = utf8,
  }) => _raw.openWrite(mode: mode, encoding: encoding);

  @override
  Future<Uint8List> readAsBytes() => _raw.readAsBytes();

  @override
  Uint8List readAsBytesSync() => _raw.readAsBytesSync();

  @override
  Future<List<String>> readAsLines({Encoding encoding = utf8}) =>
      _raw.readAsLines(encoding: encoding);

  @override
  List<String> readAsLinesSync({Encoding encoding = utf8}) =>
      _raw.readAsLinesSync(encoding: encoding);

  @override
  Future<String> readAsString({Encoding encoding = utf8}) =>
      _raw.readAsString(encoding: encoding);

  @override
  String readAsStringSync({Encoding encoding = utf8}) =>
      _raw.readAsStringSync(encoding: encoding);

  @override
  Future<String> resolveSymbolicLinks() => _raw.resolveSymbolicLinks();

  @override
  String resolveSymbolicLinksSync() => _raw.resolveSymbolicLinksSync();

  @override
  Future<FileStat> stat() => _raw.stat();

  @override
  FileStat statSync() => _raw.statSync();

  @override
  Stream<FileSystemEvent> watch({
    int events = FileSystemEvent.all,
    bool recursive = false,
  }) => _raw.watch(events: events, recursive: recursive);

  @override
  Future<File> writeAsBytes(
    List<int> bytes, {
    FileMode mode = FileMode.write,
    bool flush = false,
  }) => _raw.writeAsBytes(bytes, mode: mode, flush: flush);

  @override
  void writeAsBytesSync(
    List<int> bytes, {
    FileMode mode = FileMode.write,
    bool flush = false,
  }) => _raw.writeAsBytesSync(bytes, mode: mode, flush: flush);

  @override
  Future<File> writeAsString(
    String contents, {
    FileMode mode = FileMode.write,
    Encoding encoding = utf8,
    bool flush = false,
  }) => _raw.writeAsString(
    contents,
    mode: mode,
    encoding: encoding,
    flush: flush,
  );

  @override
  void writeAsStringSync(
    String contents, {
    FileMode mode = FileMode.write,
    Encoding encoding = utf8,
    bool flush = false,
  }) => _raw.writeAsStringSync(
    contents,
    mode: mode,
    encoding: encoding,
    flush: flush,
  );

  @override
  String toString() => _raw.toString();
}
