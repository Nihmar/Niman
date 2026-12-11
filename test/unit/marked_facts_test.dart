// #1455: what the marked rows can be given, read off the rows themselves.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/ui/shell_marked_batch.dart';

Note _row(String path, {bool isDir = false, bool pinned = false}) => Note(
  id: path.hashCode & 0x7fffffff,
  path: path,
  parent: 0,
  name: path.split('/').last,
  nameKey: nameSortKey(path.split('/').last),
  isDir: isDir,
  size: 0,
  modified: DateTime.fromMillisecondsSinceEpoch(0),
  created: DateTime.fromMillisecondsSinceEpoch(0),
  pinned: pinned,
);

void main() {
  test('only Markdown notes are pinnable, and a pinned row whatever it is', () {
    final facts = MarkedFacts([
      _row('a.md'),
      _row('Box', isDir: true),
      _row('scan.pdf'),
      _row('todo.txt', pinned: true),
    ]);

    expect([for (final n in facts.pinnable) n.path], ['a.md', 'todo.txt']);
  });

  test('the pin is one to take off only when every pinnable note has it', () {
    expect(MarkedFacts([_row('a.md'), _row('b.md')]).unpins, isFalse);
    expect(
      MarkedFacts([_row('a.md'), _row('b.md', pinned: true)]).unpins,
      isFalse,
    );
    expect(
      MarkedFacts([
        _row('a.md', pinned: true),
        _row('b.md', pinned: true),
        _row('Box', isDir: true),
      ]).unpins,
      isTrue,
    );
    expect(MarkedFacts([_row('Box', isDir: true)]).unpins, isFalse);
  });

  test('the files are what is duplicated: no folder', () {
    final facts = MarkedFacts([_row('a.md'), _row('Box', isDir: true)]);

    expect([for (final n in facts.files) n.path], ['a.md']);
  });
}
