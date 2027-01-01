import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
import 'package:niman/src/core/sealed/sealed_files.dart';
import 'package:niman/src/core/sealed/sealed_format.dart';
import 'package:path/path.dart' as p;

/// The password given does not open the library.
final class WrongPassword implements Exception {
  /// It is another one.
  const new();

  @override
  String toString() => 'wrong password';
}

/// A library is encrypted, and this program has not been given its password.
final class LibraryLocked implements Exception {
  /// The library at [root] is locked.
  const new(this.root);

  /// Where the library is.
  final String root;

  @override
  String toString() => 'the library is locked: $root';
}

/// How far encrypting a library, or opening it, has come.
typedef SealProgress = void Function(int done, int all);

/// The encryption of a library's files on this device: its password, and the
/// two ways between files anyone can read and files only Niman can.
///
/// The files are encrypted with a key drawn once, and the key with the
/// password, in [sealMarker]: another password is another marker, not every
/// file again.
abstract final class LibrarySeal {
  static const int _iterations = 2;
  static const int _memory = 19 << 10;

  static File _marker(String root) => rawFile(p.join(root, sealMarker));

  /// Whether the library at [root] is encrypted on this device.
  static Future<bool> isSealed(String root) => _marker(root).exists();

  /// Whether it is, and cannot be read: nothing may look at its files then,
  /// or it would find none and take them for deleted.
  static Future<bool> isLocked(String root) async =>
      !SealedFiles.covers(root) && await isSealed(root);

  /// Throws [LibraryLocked] when the library at [root] is.
  static Future<void> check(String root) async {
    if (await isLocked(root)) throw LibraryLocked(root);
  }

  static Future<Uint8List> _passwordKey(
    String password,
    List<int> salt, {
    int iterations = _iterations,
    int memory = _memory,
  }) => Isolate.run(() async {
    final key = await DartArgon2id(
      parallelism: 1,
      memory: memory,
      iterations: iterations,
      hashLength: 32,
    ).deriveKey(secretKey: SecretKeyData(utf8.encode(password)), nonce: salt);
    return Uint8List.fromList(await key.extractBytes());
  });

  /// Draws the key of the library at [root] and leaves it there under
  /// [password]. The files are encrypted by [sealFiles]. Throws where there is
  /// one already: what it encrypted could never be read again.
  static Future<Uint8List> create(String root, String password) async {
    if (await isSealed(root)) {
      throw FileSystemException('Encrypted already', root);
    }
    final key = sealedRandom(32);
    await setPassword(root, key, password);
    return key;
  }

  /// Leaves the library's [key] under another [password].
  static Future<void> setPassword(
    String root,
    Uint8List key,
    String password,
  ) async {
    final salt = sealedRandom(16);
    final under = await _passwordKey(password, salt);
    final marker = _marker(root);
    final next = rawFile('${marker.path}$sealingSuffix');
    await next.writeAsString(
      jsonEncode({
        'about':
            'The files of this library are encrypted by Niman on this device. '
            'Without this file and its password they cannot be read.',
        'version': 1,
        'salt': base64.encode(salt),
        'iterations': _iterations,
        'memory': _memory,
        'key': base64.encode(sealBytes(under, key)),
      }),
      flush: true,
    );
    await next.rename(marker.path);
  }

  /// The key of the library at [root]; throws [WrongPassword].
  static Future<Uint8List> unlock(String root, String password) async {
    final json =
        jsonDecode(await _marker(root).readAsString()) as Map<String, Object?>;
    if (json['version'] != 1) {
      throw FileSystemException('Encrypted by a newer Niman', root);
    }
    final under = await _passwordKey(
      password,
      base64.decode(json['salt']! as String),
      iterations: json['iterations']! as int,
      memory: json['memory']! as int,
    );
    try {
      return openBytes(under, base64.decode(json['key']! as String), root);
    } on FileSystemException {
      throw const WrongPassword();
    }
  }

  /// Encrypts every file of the library at [root] that is not yet, and says
  /// which could not be. A file is replaced only once its encrypted copy was
  /// read back and is the same, so stopping half way loses nothing: the rest
  /// is done the next time.
  static Future<List<String>> sealFiles(
    String root,
    Uint8List key, {
    SealProgress? progress,
  }) => _each(root, key, progress, _sealAll);

  /// Leaves every file of the library at [root] as anyone can read it, and
  /// then forgets the key: only when none was left out.
  static Future<List<String>> openFiles(
    String root,
    Uint8List key, {
    SealProgress? progress,
  }) async {
    final failed = await _each(root, key, progress, _openAll);
    if (failed.isEmpty) await _marker(root).delete();
    return failed;
  }

  static Future<List<String>> _each(
    String root,
    Uint8List key,
    SealProgress? progress,
    List<String> Function((String, Uint8List, SendPort)) work,
  ) async {
    final port = ReceivePort()
      ..listen((message) {
        final (int done, int all) = message as (int, int);
        progress?.call(done, all);
      });
    try {
      return await _apart((root, key, port.sendPort), work);
    } finally {
      port.close();
    }
  }

  // On its own, so that the isolate is sent these and nothing else: beside
  // the progress it was sent the whole screen that shows it.
  static Future<List<String>> _apart(
    (String, Uint8List, SendPort) job,
    List<String> Function((String, Uint8List, SendPort)) work,
  ) => Isolate.run(() => work(job));

  static List<String> _files(String root, {required bool sealed}) => [
    for (final one in rawDirectory(
      root,
    ).listSync(recursive: true, followLinks: false))
      if (one is File &&
          p.basename(one.path) != sealMarker &&
          one.path.endsWith(sealedSuffix) == sealed)
        one.path,
  ];

  static List<String> _through(
    List<String> paths,
    SendPort progress,
    void Function(String path) work,
  ) {
    final failed = <String>[];
    for (final (i, path) in paths.indexed) {
      try {
        // Half a copy, from a time it was stopped.
        if (path.endsWith(sealingSuffix)) {
          rawFile(path).deleteSync();
        } else {
          work(path);
        }
      } on FileSystemException {
        failed.add(path);
      }
      if (i % 20 == 0 || i == paths.length - 1) {
        progress.send((i + 1, paths.length));
      }
    }
    return failed;
  }

  static List<String> _sealAll((String, Uint8List, SendPort) job) {
    final (root, key, progress) = job;
    return _through(_files(root, sealed: false), progress, (path) {
      final file = rawFile(path);
      var done = rawFile('$path$sealedSuffix');
      if (done.existsSync()) {
        // The app wrote it and was stopped before this one went; or another
        // program put this one here since, and then both are kept.
        if (_isSame(file, done, key)) return file.deleteSync();
        done = rawFile('${_free(path)}$sealedSuffix');
      }
      final next = rawFile('$path$sealingSuffix');
      _pour(file, next, key, seal: true);
      _same(file, next, key);
      next.setLastModifiedSync(file.lastModifiedSync());
      // Written by the app while this was: that one is newer, and stays.
      if (done.existsSync()) done = rawFile('${_free(path)}$sealedSuffix');
      next.renameSync(done.path);
      file.deleteSync();
    });
  }

  static List<String> _openAll((String, Uint8List, SendPort) job) {
    final (root, key, progress) = job;
    return _through(_files(root, sealed: true), progress, (path) {
      final file = rawFile(path);
      var done = SealedFiles.nameOf(path);
      if (rawFile(done).existsSync()) {
        // Opened before this was stopped; or put there since by another
        // program, and then both are kept.
        if (_isSame(rawFile(done), file, key)) return file.deleteSync();
        done = _free(done);
      }
      final next = rawFile('$done$sealingSuffix');
      _pour(file, next, key, seal: false);
      next
        ..setLastModifiedSync(file.lastModifiedSync())
        ..renameSync(done);
      file.deleteSync();
    });
  }

  static void _pour(File from, File to, Uint8List key, {required bool seal}) {
    final source = from.openSync();
    try {
      final sink = to.openSync(mode: FileMode.write);
      try {
        final length = source.lengthSync();
        if (seal) {
          final cipher = PieceCipher.fresh(key);
          sink.writeFromSync(cipher.header);
          for (var i = 0; i <= lastPiece(length); i++) {
            sink.writeFromSync(
              cipher.seal(
                source.readSync(sealedPiece),
                i,
                last: i == lastPiece(length),
              ),
            );
          }
        } else if (length > 0) {
          _opened(source, key, from.path, sink.writeFromSync);
        }
        sink.flushSync();
      } finally {
        sink.closeSync();
      }
    } finally {
      source.closeSync();
    }
  }

  static void _opened(
    RandomAccessFile file,
    Uint8List key,
    String path,
    void Function(Uint8List) take,
  ) {
    final cipher = PieceCipher.of(key, file.readSync(sealedHeader), path);
    final last = lastPiece(openedLength(file.lengthSync()));
    for (var i = 0; i <= last; i++) {
      take(
        cipher.open(
          file.readSync(sealedPiece + sealedExtra),
          i,
          last: i == last,
          path: path,
        ),
      );
    }
  }

  /// [path] with a number after its name, the first that no file has.
  static String _free(String path) {
    final (name, type) = (p.withoutExtension(path), p.extension(path));
    for (var n = 2; ; n++) {
      final other = '$name $n$type';
      if (!rawFile(other).existsSync() &&
          !rawFile('$other$sealedSuffix').existsSync()) {
        return other;
      }
    }
  }

  static bool _isSame(File plain, File sealed, Uint8List key) {
    try {
      _same(plain, sealed, key);
      return true;
    } on FileSystemException {
      return false;
    }
  }

  /// Throws unless [sealed] opens into what [plain] is now.
  static void _same(File plain, File sealed, Uint8List key) {
    final original = plain.openSync();
    try {
      final copy = sealed.openSync();
      try {
        _opened(copy, key, sealed.path, (data) {
          final here = original.readSync(data.length);
          var same = here.length == data.length;
          for (var i = 0; same && i < data.length; i++) {
            same = here[i] == data[i];
          }
          if (!same) throw FileSystemException('Changed meanwhile', plain.path);
        });
        if (original.readByteSync() != -1) {
          throw FileSystemException('Changed meanwhile', plain.path);
        }
      } finally {
        copy.closeSync();
      }
    } finally {
      original.closeSync();
    }
  }
}
