import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:niman/src/core/app_channel.dart';
import 'package:niman/src/core/sealed/library_seal.dart';
import 'package:niman/src/core/sealed/sealed_files.dart';
import 'package:niman/src/library/container_path.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

/// Where the app keeps what it makes of a library outside its folder: the
/// index, the covers, a book's draft. Those of an encrypted library are in a
/// place of their own, encrypted with the same key.
abstract final class DeviceFolders {
  /// The app's folder for what is kept; a test gives its own.
  static Future<String> Function() support = _support;

  /// The app's folder for what can be made again; a test gives its own.
  static Future<String> Function() cache = _cache;

  /// The folder of the indexes that are not encrypted; a test gives its own.
  static Future<String> Function() plain = _plain;

  static Future<String> _plain() async => (await appSupportDirectory()).path;

  static Future<String> _support() async =>
      (await getApplicationSupportDirectory()).path;

  static Future<String> _cache() async =>
      (await getApplicationCacheDirectory()).path;

  /// The encrypted library open at present; null while the one open is not,
  /// or none is.
  static String? sealedLibrary;

  static String _of(String app, String library) => p.join(
    app,
    'sealed',
    '${sha256.convert(utf8.encode(libraryIndexKey(library)))}'.substring(0, 16),
  );

  /// The two places of [library]'s own.
  static Future<List<String>> own(String library) async => [
    _of(await support(), library),
    _of(await cache(), library),
  ];

  /// Where to keep the index of [library].
  static Future<String> supportOf(String library) async =>
      await LibrarySeal.isSealed(library)
      ? _of(await support(), library)
      : await plain();

  /// Where to keep something of the library open.
  static Future<String> supportNow() async => switch (sealedLibrary) {
    final library? => _of(await support(), library),
    null => await support(),
  };

  /// Where to keep what can be made again of the library open.
  static Future<String> cacheNow() async => switch (sealedLibrary) {
    final library? => _of(await cache(), library),
    null => await cache(),
  };
}

/// What a database at [path] is opened with: its key, when it is in an
/// encrypted place, and then [setup]. To be asked for where the encrypted
/// folders are known, and handed to the isolate that opens it.
void Function(Database db) databaseSetup(
  String path,
  void Function(Database db) setup,
) {
  final key = SealedFiles.keyOf(path);
  if (key == null) return setup;
  final hex = key.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return (db) {
    db.execute('PRAGMA key = "raw:$hex"');
    setup(db);
  };
}
