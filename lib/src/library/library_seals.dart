import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/sealed/device_folders.dart';
import 'package:niman/src/core/sealed/library_seal.dart';
import 'package:niman/src/core/sealed/plain_copy.dart';
import 'package:niman/src/core/sealed/sealed_files.dart';
import 'package:niman/src/core/secure_key_store.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/library/container_path.dart';
import 'package:niman/src/library/library_databases.dart';
import 'package:niman/src/library/library_index_files.dart';
import 'package:path/path.dart' as p;

/// Keeps the key of an encrypted library for this device, so that it opens
/// without its password.
typedef SealKeyStore = ({
  Future<String?> Function(String key) read,
  Future<void> Function(String key, String value) write,
  Future<void> Function(String key) delete,
});

/// The libraries encrypted on this device: which can be read now, and the
/// ways from one state to the other (docs/user/encryption.md).
final class LibrarySeals {
  /// Keys kept in [keys], the system's own store when none is given.
  new([SealKeyStore? keys]) : _keys = keys ?? _systemKeys();

  /// The app's.
  static LibrarySeals shared = LibrarySeals();

  static const _log = AppLogger(name: 'seal');

  static SealKeyStore _systemKeys() {
    final store = SecureKeyStore(log: _log);
    return (read: store.read, write: store.write, delete: store.delete);
  }

  final SealKeyStore _keys;

  /// The library that was to be opened and asks for its password; null while
  /// none does.
  final ValueNotifier<String?> asks = ValueNotifier(null);

  Future<void> _strays = Future.value();

  static String _name(String root) => 'seal.${libraryIndexKey(root)}';

  /// Lets the app read the library at [root], when it is encrypted: with the
  /// key it has, or the one kept on the device. Throws [LibraryLocked] when
  /// there is none, and [asks] says so.
  Future<void> admit(String root) async {
    asks.value = null;
    if (!await LibrarySeal.isSealed(root)) {
      DeviceFolders.sealedLibrary = null;
      return;
    }
    if (!SealedFiles.covers(root)) {
      final kept = await _kept(root);
      if (kept == null) {
        asks.value = root;
        throw LibraryLocked(root);
      }
      await _install(root, kept);
    }
    DeviceFolders.sealedLibrary = root;
    _strays = _sealStrays(root);
  }

  /// [admit] for something that runs with no one to ask, a widget or a
  /// reminder: whether the library at [root] can be read.
  Future<bool> admitQuietly(String root) async {
    DeviceFolders.sealedLibrary = await LibrarySeal.isSealed(root)
        ? root
        : null;
    if (!await LibrarySeal.isLocked(root)) return true;
    final kept = await _kept(root);
    if (kept != null) await _install(root, kept);
    return kept != null;
  }

  Future<Uint8List?> _kept(String root) async {
    try {
      final kept = await _keys.read(_name(root));
      return kept == null ? null : base64.decode(kept);
    } on Object catch (error) {
      _log.warning('the key kept does not read: $error');
      return null;
    }
  }

  Future<void> _install(String root, Uint8List key) async {
    final own = await DeviceFolders.own(root);
    for (final folder in own) {
      await rawDirectory(folder).create(recursive: true);
    }
    SealedFiles.roots = [
      ...SealedFiles.roots,
      for (final path in [root, ...own]) (path: path, key: key),
    ];
  }

  /// Files another program left in the folder since: they are encrypted too.
  // ponytail: walks the whole folder at every opening, on an isolate; the
  // index's own walk could tell which are plain.
  Future<void> _sealStrays(String root) async {
    try {
      final left = await LibrarySeal.sealFiles(
        root,
        SealedFiles.keyOf(p.join(root, '_'))!,
      );
      if (left.isNotEmpty) _log.warning('not encrypted: ${left.join(', ')}');
    } on Object catch (error) {
      _log.warning('looking for files to encrypt: $error');
    }
  }

  /// Opens the way into the library at [root] with its [password], and keeps
  /// its key on the device with [keep]. Throws [WrongPassword].
  Future<void> unlock(
    String root,
    String password, {
    required bool keep,
  }) async {
    final key = await LibrarySeal.unlock(root, password);
    if (!SealedFiles.covers(root)) await _install(root, key);
    if (keep) await _keys.write(_name(root), base64.encode(key));
    asks.value = null;
  }

  /// Whether the library at [root] opens without its password here.
  Future<bool> opensAlone(String root) async => await _kept(root) != null;

  /// Has the library at [root], open now, ask for its password the next time,
  /// or not.
  Future<void> keep(String root, {required bool keep}) async {
    final key = SealedFiles.keyOf(p.join(root, '_'));
    if (keep && key != null) {
      await _keys.write(_name(root), base64.encode(key));
    } else {
      await _keys.delete(_name(root));
    }
  }

  /// Takes the key of the library at [root] off the system's store, when one
  /// is there; only its password opens it then.
  Future<void> forgetKey(String root) async {
    try {
      await _keys.delete(_name(root));
    } on Object catch (error) {
      _log.warning('the key kept is still there: $error');
    }
  }

  /// Forgets the key of the library at [root], which must be closed: from
  /// here on only the password opens it.
  Future<void> lock(String root) async {
    await forgetKey(root);
    await _forget(root);
    asks.value = root;
  }

  Future<void> _forget(String root) async {
    await _strays;
    final own = {root, ...await DeviceFolders.own(root)};
    SealedFiles.roots = [
      for (final one in SealedFiles.roots)
        if (!own.contains(one.path)) one,
    ];
    if (DeviceFolders.sealedLibrary == root) {
      DeviceFolders.sealedLibrary = null;
    }
    await forgetPlainCopies();
  }

  /// Encrypts the library at [root], which must be closed, under [password],
  /// and answers the files that could not be.
  Future<List<String>> seal(
    String root,
    String password, {
    required bool keep,
    SealProgress? progress,
  }) async {
    final drafts = await _drafts(root);
    // Found by where it is while the library is not encrypted.
    await LibraryIndexFiles(
      openDb: defaultIndexDatabase,
      locate: libraryIndexFile,
    ).delete(root, books: true);
    final key = await LibrarySeal.create(root, password);
    await _install(root, key);
    if (keep) await _keys.write(_name(root), base64.encode(key));
    final left = await LibrarySeal.sealFiles(root, key, progress: progress);
    _log.info('encrypted $root, ${left.length} left as they are');
    final [support, _] = await DeviceFolders.own(root);
    await _carry(drafts, await DeviceFolders.support(), support);
    await _clearDerived();
    return left;
  }

  /// Leaves the library at [root], which must be closed, as anyone can read
  /// it; throws [WrongPassword]. Answers the files that could not be opened:
  /// while there are any, it stays encrypted.
  Future<List<String>> unseal(
    String root,
    String password, {
    SealProgress? progress,
  }) async {
    final key = await LibrarySeal.unlock(root, password);
    if (!SealedFiles.covers(root)) await _install(root, key);
    await _strays;
    final drafts = await _drafts(root);
    final own = await DeviceFolders.own(root);
    final left = await LibrarySeal.openFiles(root, key, progress: progress);
    if (left.isNotEmpty) return left;
    await _carry(drafts, own.first, await DeviceFolders.support());
    await forgetKey(root);
    await _forget(root);
    for (final folder in own) {
      await _drop(folder);
    }
    _log.info('no longer encrypted: $root');
    return const [];
  }

  /// The names of the drafts the books of the library at [root] may have.
  static Future<List<String>> _drafts(String root) async => [
    await for (final one in Directory(
      root,
    ).list(recursive: true, followLinks: false))
      if (one is File && p.extension(one.path).toLowerCase() == '.epub')
        EpubDrafts.fileNameOf(
          root,
          p.split(p.relative(one.path, from: root)).join('/'),
        ),
  ];

  static Future<void> _carry(
    List<String> drafts,
    String from,
    String to,
  ) async {
    for (final name in drafts) {
      final file = File(p.join(from, EpubDrafts.folderName, name));
      if (!await file.exists()) continue;
      final folder = p.join(to, EpubDrafts.folderName);
      await Directory(folder).create(recursive: true);
      await file.rename(p.join(folder, name));
    }
  }

  /// Deletes what the app made of the libraries' texts and pictures outside
  /// them, in the clear. All of it is made again when it is asked for, that
  /// of the other libraries too: it does not say whose it is.
  static Future<void> _clearDerived() async {
    final cache = await DeviceFolders.cache();
    for (final name in const [
      'attachment-thumbnails',
      'comic',
      'epub',
      'opds-pages',
      'opds-thumbnails',
      'shelf-covers',
    ]) {
      await _drop(p.join(cache, name));
    }
    final support = await DeviceFolders.support();
    await _drop(p.join(support, 'whiteboard-merges'));
    await _drop(p.join(support, 'sync-server'));
  }

  static Future<void> _drop(String folder) async {
    try {
      final there = rawDirectory(folder);
      if (await there.exists()) await there.delete(recursive: true);
    } on FileSystemException catch (error) {
      _log.warning('left in the clear: $folder ($error)');
    }
  }
}
