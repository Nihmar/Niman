import 'dart:io';
import 'dart:typed_data';

import 'package:niman/src/core/sealed/outside_file.dart';
import 'package:niman/src/core/sealed/sealed_directory.dart';
import 'package:niman/src/core/sealed/sealed_file.dart';
import 'package:niman/src/core/sealed/sealed_format.dart';
import 'package:path/path.dart' as p;

/// What an encrypted file has after its name on the disk. The app never sees
/// it: to it, `note.md.sealed` is `note.md`.
const String sealedSuffix = '.sealed';

/// What a file being encrypted, or opened, has after its name until it is
/// whole.
const String sealingSuffix = '.sealing';

/// The file that says a library is encrypted on this device, and holds its
/// key under the password. Never shown, and never synced.
const String sealMarker = '.niman-sealed.json';

/// A folder whose files are encrypted, and with what key: an unlocked library, or a
/// folder of the app's with something of one.
typedef SealedRoot = ({String path, Uint8List key});

/// The app's files as they are where nothing is encrypted.
final class _Raw extends IOOverrides;

final _Raw _raw = _Raw();

/// The file at [path] as it is on the disk, encrypted or not.
File rawFile(String path) => _raw.createFile(path);

/// The folder at [path] as it is on the disk. What it lists has the names of
/// the disk, and only those are to be used.
Directory rawDirectory(String path) => _raw.createDirectory(path);

/// Stands between the whole app and the disk (`dart:io` asks here for every
/// file), so that what is in an unlocked library's folder is encrypted on the
/// disk and nothing in the app has to know.
///
/// An isolate has its own: the ones the app starts are given this one's
/// (`runApart`). Native code reads the disk by itself, and has to be handed a
/// copy (`plainCopy`).
final class SealedFiles extends IOOverrides {
  new _();

  static List<SealedRoot> _installed = const [];

  /// The folders encrypted at present.
  static List<SealedRoot> get roots => _installed;

  /// Encrypts what is in [roots] from here on, in this isolate, and nothing
  /// else.
  static set roots(List<SealedRoot> roots) {
    _installed = List.unmodifiable(roots);
    IOOverrides.global = roots.isEmpty ? null : SealedFiles._();
  }

  static final bool _windows = Platform.isWindows;

  static String _plain(String path) {
    final one = path.contains('..') || path.contains('./')
        ? p.normalize(path)
        : path;
    return _windows ? one.replaceAll('/', r'\').toLowerCase() : one;
  }

  /// The key of the folder [path] is in, or null when it is in none.
  static Uint8List? keyOf(String path) {
    if (_installed.isEmpty) return null;
    final at = _plain(path);
    for (final root in _installed) {
      final folder = _plain(root.path);
      if (at.length > folder.length &&
          at.startsWith(folder) &&
          at[folder.length] == p.separator) {
        return root.key;
      }
    }
    return null;
  }

  /// Whether [path] is one of the encrypted folders, or in one.
  static bool covers(String path) =>
      keyOf(path) != null ||
      _installed.any((root) => _plain(root.path) == _plain(path));

  @override
  File createFile(String path) => switch (keyOf(path)) {
    null => OutsideFile(path),
    _ when p.basename(path) == sealMarker => super.createFile(path),
    final key => SealedFile(path, key),
  };

  @override
  Directory createDirectory(String path) => SealedDirectory(path);

  /// Where what the app calls [path] is on the disk.
  static String placeOf(String path) =>
      keyOf(path) != null && rawFile('$path$sealedSuffix').existsSync()
      ? '$path$sealedSuffix'
      : path;

  /// [placeOf], off the calling isolate.
  static Future<String> findPlaceOf(String path) async =>
      keyOf(path) != null && await rawFile('$path$sealedSuffix').exists()
      ? '$path$sealedSuffix'
      : path;

  /// What the app calls the file at [place] on the disk.
  static String nameOf(String place) => place.endsWith(sealedSuffix)
      ? place.substring(0, place.length - sealedSuffix.length)
      : place;

  @override
  Future<FileStat> stat(String path) async {
    final place = await findPlaceOf(path);
    final stat = await super.stat(place);
    return place == path ? stat : _SealedStat(stat);
  }

  @override
  FileStat statSync(String path) {
    final place = placeOf(path);
    final stat = super.statSync(place);
    return place == path ? stat : _SealedStat(stat);
  }

  @override
  Future<FileSystemEntityType> fseGetType(
    String path,
    bool followLinks,
  ) async => await super.fseGetType(await findPlaceOf(path), followLinks);

  @override
  FileSystemEntityType fseGetTypeSync(String path, bool followLinks) =>
      super.fseGetTypeSync(placeOf(path), followLinks);

  @override
  Future<bool> fseIdentical(String path1, String path2) async => await super
      .fseIdentical(await findPlaceOf(path1), await findPlaceOf(path2));

  @override
  bool fseIdenticalSync(String path1, String path2) =>
      super.fseIdenticalSync(placeOf(path1), placeOf(path2));

  @override
  Stream<FileSystemEvent> fsWatch(String path, int events, bool recursive) {
    final place = placeOf(path);
    final seen = super.fsWatch(place, events, recursive);
    if (!covers(path)) return seen;
    return seen
        .where(
          (event) =>
              !event.path.endsWith(sealingSuffix) &&
              p.basename(event.path) != sealMarker &&
              // One that was found plain and is encrypted now is still there.
              !(event is FileSystemDeleteEvent &&
                  !event.path.endsWith(sealedSuffix) &&
                  placeOf(event.path) != event.path),
        )
        .map(_named);
  }

  static FileSystemEvent _named(FileSystemEvent event) {
    final path = nameOf(event.path);
    return switch (event) {
      FileSystemMoveEvent(:final destination, :final isDirectory) =>
        FileSystemMoveEvent(
          path,
          isDirectory,
          destination == null ? null : nameOf(destination),
        ),
      _ when path == event.path => event,
      FileSystemCreateEvent(:final isDirectory) => FileSystemCreateEvent(
        path,
        isDirectory,
      ),
      FileSystemModifyEvent(:final isDirectory, :final contentChanged) =>
        FileSystemModifyEvent(path, isDirectory, contentChanged),
      FileSystemDeleteEvent() => FileSystemDeleteEvent(path, false),
    };
  }
}

/// The disk's word on an encrypted file, with the size of its content.
final class _SealedStat implements FileStat {
  const new(this._raw);

  final FileStat _raw;

  @override
  int get size => openedLength(_raw.size);

  @override
  DateTime get changed => _raw.changed;

  @override
  DateTime get modified => _raw.modified;

  @override
  DateTime get accessed => _raw.accessed;

  @override
  FileSystemEntityType get type => _raw.type;

  @override
  int get mode => _raw.mode;

  @override
  String modeString() => _raw.modeString();
}
