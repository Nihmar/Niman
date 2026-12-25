// #1489: a board over a tag query — what its frontmatter says, how the
// notes of the tag fall into columns by one field, and the one-line write a
// move makes in a card's note.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/kanban/kanban_query.dart';
import 'package:niman/src/kanban/query_grouping.dart';
import 'package:niman/src/kanban/query_note.dart';

QueryNote note(String path, String? value) => QueryNote(
  path: path,
  title: path,
  modified: DateTime.utc(2026, 12),
  value: value,
);

void main() {
  group('readKanbanQuery', () {
    test('reads `query: #tag` as written, though YAML calls it a comment', () {
      final query = readKanbanQuery(
        '---\n'
        'type: kanban\n'
        'query: #work\n'
        'columns: [To do, Doing, Done]\n'
        '---\n',
      );
      expect(query, isNotNull);
      expect(query!.tag, 'work');
      expect(query.field, 'status');
      expect(query.columns, ['To do', 'Doing', 'Done']);
    });

    test('a quoted query and a trailing comment read the same', () {
      expect(readKanbanQuery('---\nquery: "#Work"\n---\n')!.tag, 'work');
      expect(readKanbanQuery("---\nquery: '#work'\n---\n")!.tag, 'work');
      expect(
        readKanbanQuery('---\nquery: #work # the work board\n---\n')!.tag,
        'work',
      );
    });

    test('group names the field; a block list names the columns', () {
      final query = readKanbanQuery(
        '---\n'
        'query: #work\n'
        'group: stage\n'
        'columns:\n'
        '  - Idea\n'
        '  - Draft\n'
        '  - idea\n'
        '---\n',
      )!;
      expect(query.field, 'stage');
      expect(query.columns, ['Idea', 'Draft']);
    });

    test('a note with no tag query is not a query board', () {
      expect(readKanbanQuery('---\ntype: kanban\n---\n## A\n'), isNull);
      expect(readKanbanQuery('---\nquery: work\n---\n'), isNull);
      expect(readKanbanQuery('---\nquery: "#"\n---\n'), isNull);
      expect(readKanbanQuery('## A\n'), isNull);
      expect(readKanbanQuery('---\nquery: #work\n'), isNull);
    });

    test('a board with no columns list has none', () {
      expect(readKanbanQuery('---\nquery: #work\n---\n')!.columns, isEmpty);
    });
  });

  group('groupQueryCards', () {
    const query = KanbanQuery(
      tag: 'work',
      field: 'status',
      columns: ['To do', 'Doing', 'Done'],
    );

    test('puts each note in the column its value names, case apart', () {
      final columns = groupQueryCards(query, [
        note('a.md', 'to do'),
        note('b.md', 'Done'),
        note('c.md', 'DOING'),
        note('d.md', 'To do'),
      ]);
      expect(columns.map((c) => c.name).toList(), ['To do', 'Doing', 'Done']);
      expect(columns[0].cards.map((n) => n.path).toList(), ['a.md', 'd.md']);
      expect(columns[1].cards.map((n) => n.path).toList(), ['c.md']);
      expect(columns[2].cards.map((n) => n.path).toList(), ['b.md']);
      expect(columns.any((c) => c.unsorted), isFalse);
    });

    test('a note with no value or an unlisted one is unsorted, in front', () {
      final columns = groupQueryCards(query, [
        note('a.md', null),
        note('b.md', 'blocked'),
        note('c.md', 'Done'),
      ]);
      expect(columns.first.unsorted, isTrue);
      expect(columns.first.cards.map((n) => n.path).toList(), ['a.md', 'b.md']);
      expect(columns.length, 4);
    });

    test('a board with no notes has its columns, empty', () {
      final columns = groupQueryCards(query, const []);
      expect(columns.map((c) => c.cards.length).toList(), [0, 0, 0]);
    });
  });

  group('withQueryField', () {
    test('rewrites the field line and no other byte', () {
      const text =
          '---\n'
          'title: Brief\n'
          'status: Doing   # since monday\n'
          'tags: [work]\n'
          '---\n'
          '\n'
          'Body with status: Done in it.\n';
      expect(
        withQueryField(text, 'status', 'Done'),
        text.replaceFirst(
          'status: Doing   # since monday',
          'status: Done # since monday',
        ),
      );
    });

    test('adds the field to a note that lacks it', () {
      const text = '---\ntitle: Brief\n---\nBody\n';
      expect(
        withQueryField(text, 'status', 'To do'),
        '---\ntitle: Brief\nstatus: To do\n---\nBody\n',
      );
    });

    test('a note with no frontmatter gains a block', () {
      expect(
        withQueryField('Body #work\n', 'status', 'Done'),
        '---\nstatus: Done\n---\n\nBody #work\n',
      );
    });

    test('a value YAML would misread is quoted', () {
      const list = '---\nstatus: [Idea, "a, b", Draft]\n---\n';
      expect(
        withQueryField(list, 'status', 'Done', from: 'idea'),
        '---\nstatus: [Done, "a, b", Draft]\n---\n',
      );
      expect(
        withQueryField(list, 'status', 'draft', from: 'Idea'),
        '---\nstatus: ["a, b", Draft]\n---\n',
      );
      expect(
        withQueryField('---\nstatus: Idea\n---\n', 'status', 'x', from: 'Idea'),
        '---\nstatus: x\n---\n',
      );
      final out = withQueryField('---\nstatus: a\n---\n', 'status', 'yes: no');
      expect(out, '---\nstatus: "yes: no"\n---\n');
    });

    test('a null value takes the field away', () {
      expect(
        withQueryField('---\ntitle: x\nstatus: Done\n---\nB\n', 'status', null),
        '---\ntitle: x\n---\nB\n',
      );
    });

    test('the same value hands the text back unchanged', () {
      const text = '---\nstatus: Done\n---\nB\n';
      expect(withQueryField(text, 'status', 'Done'), text);
    });
  });
}
