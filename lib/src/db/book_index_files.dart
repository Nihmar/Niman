/// The books' index file of a library (#1510): where it is, how it is opened
/// and how it goes.
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/sealed/device_folders.dart';
import 'package:niman/src/db/book_index_database.dart';
import 'package:niman/src/db/index_database.dart' show indexDatabaseSetup;
import 'package:niman/src/db/sqlite_cause.dart';
import 'package:path/path.dart' as p;

/// The books' file beside [indexFile], the library's index: the same name,
/// `.books.db`. It is that library's own, and goes with the library when it
/// is forgotten.
File bookIndexFileBeside(File indexFile) =>
    File('${p.withoutExtension(indexFile.path)}.books.db');

/// Opens the books' index at [file] on drift's background isolate.
///
/// A file sqlite says is damaged is deleted and made again, empty: the queue
/// reads the shelf into it, as it does into a file that is not there.
Future<BookIndexDatabase> openBookIndexFile(File file) async {
  Future<BookIndexDatabase> open() async {
    final db = BookIndexDatabase(
      NativeDatabase.createInBackground(
        file,
        setup: databaseSetup(file.path, indexDatabaseSetup),
      ),
    );
    try {
      await db.customSelect('SELECT 1').get();
      return db;
    } on Object {
      await db.close().then<void>((_) {}, onError: (Object _) {});
      rethrow;
    }
  }

  try {
    return await open();
  } on Object catch (error) {
    final cause = sqliteCauseOf(error);
    if (cause == null || !isDamagedFile(cause)) {
      rethrow;
    }
    const AppLogger(name: 'books')
        .warning('the books index is damaged: $cause');
    await deleteBookIndexFile(file);
    return await open();
  }
}

/// Deletes the books' index [file], with the write-ahead log beside it; best
/// effort, a file left costs disk space and nothing else.
Future<void> deleteBookIndexFile(File file) async {
  for (final sidecar in const ['', '-wal', '-shm']) {
    try {
      final part = File('${file.path}$sidecar');
      if (await part.exists()) await part.delete();
    } on Object catch (error) {
      const AppLogger(name: 'books').warning('books index not removed: $error');
    }
  }
}
