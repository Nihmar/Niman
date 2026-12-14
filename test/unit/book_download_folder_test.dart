// The folder downloaded books go in is named on the first download, in the
// library's settings, and kept (#1521).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/opds/download/book_download_folder.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory lib;
  late LibraryConfigRepo repo;
  late BookDownloadFolder folder;

  setUp(() async {
    lib = await Directory.systemTemp.createTemp('niman_book_folder_');
    repo = LibraryConfigRepo(lib.path);
    folder = BookDownloadFolder(repo);
  });

  tearDown(() => lib.delete(recursive: true));

  Map<String, Object?> file() => (jsonDecode(
    File(p.join(lib.path, '.niman', 'settings.json')).readAsStringSync(),
  ) as Map).cast<String, Object?>();

  test('has none until a download names it', () async {
    expect(await folder.current(), isEmpty);
    expect(
      File(p.join(lib.path, '.niman', 'settings.json')).existsSync(),
      isFalse,
    );
  });

  test('is named by the first download, in the words it brings', () async {
    expect(await folder.resolve('Libri'), 'Libri');
    expect(file()['booksFolder'], 'Libri');
  });

  test('keeps the name once named, whatever words come next', () async {
    await folder.resolve('Libri');
    expect(await folder.resolve('Books'), 'Libri');
    expect(file()['booksFolder'], 'Libri');
  });

  test('is Books when the default is no folder name', () async {
    expect(await folder.resolve('  /../ '), 'Books');
  });

  test('can be changed, and forgotten', () async {
    await folder.resolve('Libri');
    await folder.set('/Media/Letture/');
    expect(await folder.current(), 'Media/Letture');
    await folder.set('');
    expect(await folder.current(), isEmpty);
    expect(await folder.resolve('Books'), 'Books');
  });
}
