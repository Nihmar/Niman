import 'dart:io';

import 'package:niman/src/core/sealed/sealed_files.dart';
import 'package:path/path.dart' as p;

/// A folder while there are encrypted ones: it lists the files of those with
/// their own names, and encrypts what is moved into one. Folders are as they
/// are on the disk.
final class SealedDirectory implements Directory {
  /// The folder at [path].
  const new(this.path);

  @override
  final String path;

  Directory get _raw => rawDirectory(path);

  /// What the app is to see for [found]; null for what is not for it.
  static FileSystemEntity? _seen(FileSystemEntity found) {
    final path = found.path;
    if (found is Directory) return Directory(path);
    if (found is Link) return found;
    if (SealedFiles.keyOf(path) == null) return File(path);
    if (path.endsWith(sealingSuffix) || p.basename(path) == sealMarker) {
      return null;
    }
    // Both are there for a moment, while one takes the other's place.
    if (!path.endsWith(sealedSuffix) && SealedFiles.placeOf(path) != path) {
      return null;
    }
    return File(SealedFiles.nameOf(path));
  }

  @override
  Stream<FileSystemEntity> list({
    bool recursive = false,
    bool followLinks = true,
  }) => _raw
      .list(recursive: recursive, followLinks: followLinks)
      .map(_seen)
      .where((one) => one != null)
      .cast<FileSystemEntity>();

  @override
  List<FileSystemEntity> listSync({
    bool recursive = false,
    bool followLinks = true,
  }) => [
    for (final found in _raw.listSync(
      recursive: recursive,
      followLinks: followLinks,
    ))
      ?_seen(found),
  ];

  @override
  Future<Directory> create({bool recursive = false}) async {
    await _raw.create(recursive: recursive);
    return this;
  }

  @override
  void createSync({bool recursive = false}) =>
      _raw.createSync(recursive: recursive);

  @override
  Future<Directory> createTemp([String? prefix]) async =>
      Directory((await _raw.createTemp(prefix)).path);

  @override
  Directory createTempSync([String? prefix]) =>
      Directory(_raw.createTempSync(prefix).path);

  @override
  Future<Directory> rename(String newPath) async {
    if (_together(newPath)) {
      await _raw.rename(newPath);
      return Directory(newPath);
    }
    await _copyTo(newPath);
    await delete(recursive: true);
    return Directory(newPath);
  }

  @override
  Directory renameSync(String newPath) {
    if (_together(newPath)) {
      _raw.renameSync(newPath);
    } else {
      for (final one in listSync(recursive: true, followLinks: false)) {
        final to = p.join(newPath, p.relative(one.path, from: path));
        if (one is File) {
          Directory(p.dirname(to)).createSync(recursive: true);
          one.copySync(to);
        } else if (one is Directory) {
          Directory(to).createSync(recursive: true);
        }
      }
      deleteSync(recursive: true);
    }
    return Directory(newPath);
  }

  /// Whether what is here can be moved to [other] as it is on the disk.
  bool _together(String other) => identical(
    SealedFiles.keyOf(p.join(path, '_')),
    SealedFiles.keyOf(p.join(other, '_')),
  );

  Future<void> _copyTo(String other) async {
    await Directory(other).create(recursive: true);
    await for (final one in list(recursive: true, followLinks: false)) {
      final to = p.join(other, p.relative(one.path, from: path));
      if (one is File) {
        await Directory(p.dirname(to)).create(recursive: true);
        await one.copy(to);
      } else if (one is Directory) {
        await Directory(to).create(recursive: true);
      }
    }
  }

  @override
  Future<FileSystemEntity> delete({bool recursive = false}) async {
    await _raw.delete(recursive: recursive);
    return this;
  }

  @override
  void deleteSync({bool recursive = false}) =>
      _raw.deleteSync(recursive: recursive);

  @override
  Future<bool> exists() => _raw.exists();

  @override
  bool existsSync() => _raw.existsSync();

  @override
  Future<FileStat> stat() => _raw.stat();

  @override
  FileStat statSync() => _raw.statSync();

  @override
  Future<String> resolveSymbolicLinks() => _raw.resolveSymbolicLinks();

  @override
  String resolveSymbolicLinksSync() => _raw.resolveSymbolicLinksSync();

  @override
  Stream<FileSystemEvent> watch({
    int events = FileSystemEvent.all,
    bool recursive = false,
  }) => IOOverrides.current!.fsWatch(path, events, recursive);

  @override
  Directory get absolute => isAbsolute ? this : Directory(p.absolute(path));

  @override
  bool get isAbsolute => p.isAbsolute(path);

  @override
  Directory get parent => Directory(p.dirname(path));

  @override
  Uri get uri => Uri.directory(path);

  @override
  String toString() => "Directory: '$path'";
}
