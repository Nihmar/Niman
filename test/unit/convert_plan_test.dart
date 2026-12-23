// Where each converted note goes (#1547): the names are decided before the
// first file is written, so a link between two notes can name the file the
// other becomes. The plan is pure: it works over a listing, not the disk.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/export/export_note.dart';
import 'package:niman/src/export/export_tree_pages.dart';
import 'package:niman/src/export/files/convert_plan.dart';
import 'package:path/path.dart' as p;

final String _root = p.join(Directory.systemTemp.path, 'plan_lib');

/// A tree of the notes (and folders) [rels], as the walk would list them.
ExportTreeWalk _tree(List<String> rels, {List<String> folders = const []}) =>
    ExportTreePages.index(_root, [
      for (final folder in folders)
        (abs: p.join(_root, folder), rel: folder, isDir: true),
      for (final rel in rels)
        (abs: p.joinAll([_root, ...rel.split('/')]), rel: rel, isDir: false),
    ]);

String _at(String parent, List<String> parts) => p.joinAll([parent, ...parts]);

void main() {
  group('into a new folder', () {
    final folder = p.join(Directory.systemTemp.path, 'out', 'Converted');

    test('the subfolders are kept, and only the notes are planned', () {
      final plan = ConvertPlanner.plan(
        tree: _tree(['a.md', 'sub/c.md', 'photo.png'], folders: ['sub']),
        root: _root,
        format: ExportFormat.html,
        folder: folder,
      );
      expect(plan.folder, folder);
      expect(
        [for (final entry in plan.entries) entry.target],
        [
          _at(folder, ['a.html']),
          _at(folder, ['sub', 'c.html']),
        ],
      );
      expect(
        [for (final entry in plan.entries) entry.note],
        ['a.md', 'sub/c.md'],
      );
    });

    test('each format has its own extension', () {
      for (final (format, extension) in [
        (ExportFormat.markdown, '.md'),
        (ExportFormat.html, '.html'),
        (ExportFormat.pdf, '.pdf'),
        (ExportFormat.epub, '.epub'),
      ]) {
        final plan = ConvertPlanner.plan(
          tree: _tree(['a.md']),
          root: _root,
          format: format,
          folder: folder,
        );
        expect(plan.entries.single.target, _at(folder, ['a$extension']));
      }
    });

    test('two notes whose names differ only by case get a file each', () {
      final plan = ConvertPlanner.plan(
        tree: _tree(['a.md', 'a.MD', 'A.md']),
        root: _root,
        format: ExportFormat.html,
        folder: folder,
      );
      final names = [
        for (final entry in plan.entries) p.basename(entry.target),
      ];
      expect(names, ['a.html', 'a 2.html', 'A 3.html']);
      expect({for (final name in names) name.toLowerCase()}, hasLength(3));
    });

    test('a file does not take the name of a folder of the tree', () {
      final plan = ConvertPlanner.plan(
        tree: _tree(['x.md', 'x.html/c.md'], folders: ['x.html']),
        root: _root,
        format: ExportFormat.html,
        folder: folder,
      );
      expect(plan.entries.first.target, _at(folder, ['x 2.html']));
      expect(plan.entries.last.target, _at(folder, ['x.html', 'c.html']));
    });
  });

  group('into a folder that is there', () {
    final folder = p.join(Directory.systemTemp.path, 'out', 'Books');

    test('a name taken in it, or in a subfolder, gets the next one', () {
      final tree = _tree(['a.md', 'sub/c.md'], folders: ['sub']);
      final sub = p.join(folder, 'sub');
      expect(ConvertPlanner.directoriesOf(tree, folder: folder), {folder, sub});
      final plan = ConvertPlanner.plan(
        tree: tree,
        root: _root,
        format: ExportFormat.epub,
        folder: folder,
        taken: {
          folder: {'a.epub', 'sub'},
          sub: {'c.epub', 'c 2.epub'},
        },
      );
      expect(
        [for (final entry in plan.entries) entry.target],
        [
          _at(folder, ['a 2.epub']),
          _at(folder, ['sub', 'c 3.epub']),
        ],
      );
    });
  });

  group('beside the originals', () {
    test('a taken name gets the next free one, whatever its case', () {
      final plan = ConvertPlanner.plan(
        tree: _tree(['a.md', 'sub/b.md']),
        root: _root,
        format: ExportFormat.pdf,
        taken: {
          _root: {'a.pdf', 'a 2.pdf', 'a.md'},
          p.join(_root, 'sub'): {'b.md'},
        },
      );
      expect(
        [for (final entry in plan.entries) entry.target],
        [
          _at(_root, ['a 3.pdf']),
          _at(_root, ['sub', 'b.pdf']),
        ],
      );
      expect(plan.folder, isNull);
    });

    test('a note beside a copy of its own kind is not overwritten', () {
      // A Markdown file beside the note it is a copy of: the name is taken.
      final plan = ConvertPlanner.plan(
        tree: _tree(['a.md']),
        root: _root,
        format: ExportFormat.markdown,
        taken: {
          _root: {'a.md'},
        },
      );
      expect(plan.entries.single.target, _at(_root, ['a 2.md']));
    });

    test('the folders to list are those that hold a note, once each', () {
      final tree = _tree(['a.md', 'b.md', 'sub/c.md', 'sub/pic.png']);
      expect(ConvertPlanner.directoriesOf(tree), {
        p.join(_root),
        p.join(_root, 'sub'),
      });
    });
  });
}
