// What keeps a folder a setting names from being used: a file in its place
// is trouble, a folder that is not there yet is not.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/library/folder_troubles.dart';
import 'package:niman/src/ui/settings_folder_check.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('niman_folder_troubles_');
  });

  tearDown(() => root.delete(recursive: true));

  test('a folder there, one still to create and the root are fine', () async {
    await Directory(p.join(root.path, 'Lists')).create();
    expect(await folderTroubles(root.path, ['Lists', 'a/b', '']), isEmpty);
  });

  test("a file with the folder's name, or with a parent's", () async {
    await File(p.join(root.path, 'assets')).writeAsString('x');
    expect(await folderTroubles(root.path, ['assets', 'assets/img', 'Lists']), {
      'assets': FolderTrouble.isFile,
      'assets/img': FolderTrouble.isFile,
    });
  });

  test('asked again while it looks, the page is told the newest last, and '
      'the questions in between are not looked at', () async {
    await File(p.join(root.path, 'first')).writeAsString('x');
    await File(p.join(root.path, 'last')).writeAsString('x');
    final answers = <Map<String, FolderTrouble>>[];
    final check = SettingsFolderCheck(answers.add);
    final looking = check.look(root.path, ['first']);
    await check.look(root.path, ['between']);
    await check.look(root.path, ['last']);
    await looking;
    expect(answers, [
      {'first': FolderTrouble.isFile},
      {'last': FolderTrouble.isFile},
    ]);
  });
}
