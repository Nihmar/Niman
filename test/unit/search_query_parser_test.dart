// #1502: the grammar of the search box, row by row; what is not grammar is
// text; and nothing typed ever throws or reaches the index as syntax.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/query/query_compiler.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/query/search_query.dart';

/// The frontmatter keys the library of these tests has.
const _keys = {'status', 'author', 'author.name', 'title', 'projects'};

SearchQuery parse(String text) => parseQuery(text, fieldKeys: _keys);

/// The words of every alternative, a phrase in quotes, the prefix starred.
List<List<String>> words(SearchQuery q) => [
  for (final branch in q.branches)
    [
      for (final w in branch)
        '${w.phrase ? '"${w.text}"' : w.text}${w.prefix ? '*' : ''}',
    ],
];

List<String> labels(SearchQuery q) => [for (final f in q.filters) f.label];

void main() {
  test('a word knows where it stands in the text typed', () {
    const text = 'recieve  "new york" -draft or bet';
    final q = parse(text);
    final spans = [
      for (final branch in q.branches)
        for (final word in branch)
          text.substring(word.span!.start, word.span!.end),
    ];
    // A phrase keeps its quotes and the last word its prefix: the span is
    // what a correction replaces.
    expect(spans, ['recieve', '"new york"', 'or', 'bet']);
    expect(q.branches.single.last.prefix, isTrue);
  });

  group('words', () {
    test('every word is required, the last one also a prefix', () {
      final q = parse('meeting budget');
      expect(words(q), [
        ['meeting', 'budget*'],
      ]);
      expect(q.filters, isEmpty);
      expect(q.excluded, isEmpty);
    });

    test('a word followed by something is finished, not a prefix', () {
      expect(words(parse('meeting #work')), [
        ['meeting'],
      ]);
      expect(words(parse('meeting -draft')), [
        ['meeting'],
      ]);
      expect(words(parse('"agenda item"')), [
        ['"agenda item"'],
      ]);
    });

    test('trailing space does not change the word being typed', () {
      expect(words(parse('meeting ')), [
        ['meeting*'],
      ]);
    });

    test('a phrase keeps its words together', () {
      final q = parse('say "agenda item" now');
      expect(words(q), [
        ['say', '"agenda item"', 'now*'],
      ]);
    });

    test('an unclosed quote is a quote being typed, not text', () {
      expect(words(parse('"agenda it')), [
        ['agenda', 'it*'],
      ]);
      expect(words(parse('say "')), [
        ['say'],
      ]);
    });

    test('tokens with no letter or digit in them are dropped', () {
      expect(parse('& - -- "" ...').isEmpty, isTrue);
      expect(words(parse('a & b')), [
        ['a', 'b*'],
      ]);
    });

    test('`-word` and `-"phrase"` exclude', () {
      final q = parse('meeting -draft -"old plan"');
      expect(words(q), [
        ['meeting'],
      ]);
      expect([for (final w in q.excluded) w.text], ['draft', 'old plan']);
      expect(q.excluded.last.phrase, isTrue);
    });

    test('a hyphen inside a word, or a lone one, is text', () {
      expect(words(parse('well-known')), [
        ['well-known*'],
      ]);
      expect(parse('a - b').excluded, isEmpty);
    });

    test('OR joins alternatives and binds looser than the space', () {
      expect(words(parse('sea OR mountain')), [
        ['sea'],
        ['mountain*'],
      ]);
      expect(words(parse('sea hotel OR mountain hut')), [
        ['sea', 'hotel'],
        ['mountain', 'hut*'],
      ]);
    });

    test('OR is uppercase only, and a dangling OR means nothing', () {
      expect(words(parse('sea or mountain')), [
        ['sea', 'or', 'mountain*'],
      ]);
      expect(words(parse('OR sea')), [
        ['sea*'],
      ]);
      expect(words(parse('sea OR')), [
        ['sea'],
      ]);
      expect(words(parse('a OR OR b')), [
        ['a'],
        ['b*'],
      ]);
    });

    test('| is not an operator: alone it is nothing, inside a word text', () {
      expect(words(parse('a | b')), [
        ['a', 'b*'],
      ]);
      expect(words(parse('sea|mountain')), [
        ['sea|mountain*'],
      ]);
    });
  });

  group('tags', () {
    test('#tag is a filter, with words or alone', () {
      final q = parse('#Work meeting');
      expect(labels(q), ['#work']);
      expect(q.filters.single.kind, FilterKind.tag);
      expect(words(q), [
        ['meeting*'],
      ]);
    });

    test('a nested tag is one tag', () {
      expect(parse('#inbox/work').filters.single.value, 'inbox/work');
    });

    test('a hash with no letter after it is text', () {
      expect(parse('#').filters, isEmpty);
      expect(parse('#1502').filters, isEmpty);
      expect(parse('##').filters, isEmpty);
    });

    test('-#tag leaves the notes with the tag out', () {
      final f = parse('-#draft').filters.single;
      expect(f.negated, isTrue);
      expect(f.label, '-#draft');
    });
  });

  group('fields', () {
    test('key:value and key = value are the same filter', () {
      for (final text in ['status:draft', 'status = draft', 'status=draft']) {
        final f = parse(text).filters.single;
        expect(f.kind, FilterKind.field, reason: text);
        expect((f.key, f.value), ('status', 'draft'), reason: text);
        expect(f.label, 'status:draft', reason: text);
      }
    });

    test('a quoted value keeps its spaces', () {
      for (final text in [
        'author:"Ada Lovelace"',
        'author = "Ada Lovelace"',
        "author = 'Ada Lovelace'",
      ]) {
        final f = parse(text).filters.single;
        expect(f.value, 'Ada Lovelace', reason: text);
        expect(f.label, 'author:"Ada Lovelace"', reason: text);
      }
    });

    test('key = at the end names every note that has the key', () {
      final f = parse('status =').filters.single;
      expect((f.key, f.value), ('status', ''));
    });

    test('a field combines with words', () {
      final q = parse('status = draft meeting');
      expect(labels(q), ['status:draft']);
      expect(words(q), [
        ['meeting*'],
      ]);
    });

    test('keys are lowercased, dotted keys work', () {
      expect(parse('Author.Name:Ada').filters.single.key, 'author.name');
    });

    test('a word and a colon is a field only for a key the notes have', () {
      expect(parseQuery('status:draft').filters, isEmpty, reason: 'no keys');
      expect(parse('status:draft').filters.single.kind, FilterKind.field);
      for (final text in [
        'error:404',
        're:budget',
        'ratio:3',
        'TODO:fix',
        r'c:\temp',
        'note:x',
      ]) {
        final q = parse(text);
        expect(q.filters, isEmpty, reason: text);
        expect(q.branches, hasLength(1), reason: text);
      }
      // `key = value` names any key.
      expect(parse('error = 404').filters.single.key, 'error');
    });

    test('a colon in a URL, a time or at the end is text', () {
      expect(parse('https://example.com').filters, isEmpty);
      expect(parse('12:30').filters, isEmpty);
      expect(parse('status:').filters, isEmpty);
      expect(parse(':draft').filters, isEmpty);
    });

    test('a bare = is text', () {
      expect(parse('a == b').filters, isEmpty);
      expect(parse('= draft').filters, isEmpty);
    });

    test('type: is the note kind, whatever keys the library has', () {
      final f = parseQuery('type:kanban').filters.single;
      expect((f.kind, f.key, f.value), (FilterKind.field, 'type', 'kanban'));
    });

    test('title: is the frontmatter title, never an index column', () {
      final q = parse('title:foo');
      expect(q.filters.single.key, 'title');
      expect(compileQuery(q).match, isNull);
    });
  });

  group('folders', () {
    test('in: and path: are the same filter', () {
      for (final text in ['in:Projects/2026', 'path:Projects/2026']) {
        final f = parse(text).filters.single;
        expect(f.kind, FilterKind.folder, reason: text);
        expect(f.value, 'Projects/2026', reason: text);
        expect(f.label, 'in:Projects/2026', reason: text);
      }
    });

    test('a quoted folder keeps its spaces; slashes at the ends go', () {
      final f = parse('in:"/My Notes/Sub/"').filters.single;
      expect(f.value, 'My Notes/Sub');
      expect(f.label, 'in:"My Notes/Sub"');
    });

    test('in: with nothing, or only slashes, is text', () {
      expect(parse('in:').filters, isEmpty);
      expect(parse('in:/').filters, isEmpty);
    });
  });

  group('dates', () {
    test('a year, a month and a day are the whole span', () {
      var f = parse('created:2026').filters.single;
      expect(f.kind, FilterKind.created);
      expect((f.from, f.until), (DateTime(2026), DateTime(2027)));
      f = parse('modified:2026-11').filters.single;
      expect(f.kind, FilterKind.modified);
      expect((f.from, f.until), (DateTime(2026, 11), DateTime(2026, 12)));
      f = parse('modified:2026-11-03').filters.single;
      expect((f.from, f.until), (DateTime(2026, 11, 3), DateTime(2026, 11, 4)));
    });

    test('the comparisons', () {
      DateTime? from(String v) => parse('modified:$v').filters.single.from;
      DateTime? until(String v) => parse('modified:$v').filters.single.until;
      expect(from('>2026-11-01'), DateTime(2026, 11, 2));
      expect(until('>2026-11-01'), isNull);
      expect(from('>=2026-11-01'), DateTime(2026, 11));
      expect(until('<2026-11-01'), DateTime(2026, 11));
      expect(from('<2026-11-01'), isNull);
      expect(until('<=2026-11-01'), DateTime(2026, 11, 2));
      expect(from('>2026'), DateTime(2027));
      expect(until('<=2026-12'), DateTime(2027));
    });

    test('a date the calendar does not have is text', () {
      expect(parse('modified:2026-13').filters, isEmpty);
      expect(parse('modified:2026-02-30').filters, isEmpty);
      expect(parse('modified:yesterday').filters, isEmpty);
      expect(parse('created:>').filters, isEmpty);
    });

    test('the label is what was typed', () {
      expect(
        parse('modified:>2026-11-01').filters.single.label,
        'modified:>2026-11-01',
      );
    });
  });

  group('links', () {
    test('has:link', () {
      final f = parse('has:link').filters.single;
      expect(f.kind, FilterKind.hasLinks);
      expect(parse('has:links').filters.single.kind, FilterKind.hasLinks);
    });

    test('has:task', () {
      final f = parse('-has:Tasks').filters.single;
      expect(f.kind, FilterKind.hasTasks);
      expect(f.label, '-has:task');
    });

    test('has: of something the index does not know is text', () {
      expect(parse('has:banana').filters, isEmpty);
    });

    test('linksto:[[Note]], with its spaces, alias and heading', () {
      for (final text in [
        'linksto:[[My Note]]',
        'linksto:[[My Note|label]]',
        'linksto:[[My Note#Heading]]',
        'linksto:"My Note"',
        'linksto:[[My Note.md]]',
      ]) {
        final f = parse(text).filters.single;
        expect(f.kind, FilterKind.linksTo, reason: text);
        expect(f.value, 'My Note', reason: text);
      }
    });

    test('words after a link with spaces still parse', () {
      final q = parse('linksto:[[My Note]] budget');
      expect(labels(q), ['linksto:[[My Note]]']);
      expect(words(q), [
        ['budget*'],
      ]);
    });
  });

  group('combining', () {
    test('filters of every kind and words in one query', () {
      final q = parse('#work in:Projects has:link modified:>2026 plan');
      expect(labels(q), ['#work', 'in:Projects', 'has:link', 'modified:>2026']);
      expect(words(q), [
        ['plan*'],
      ]);
    });

    test('OR between filters makes them alternatives', () {
      final q = parse('#a OR #b #c');
      expect([for (final g in q.filterGroups) g.length], [2, 1]);
    });

    test('an OR between a word and a filter is the word OR', () {
      var q = parse('budget OR #work');
      expect(words(q), [
        ['budget', 'OR'],
      ]);
      expect(q.filterGroups, hasLength(1));
      q = parse('#work OR budget');
      expect(words(q), [
        ['OR', 'budget*'],
      ]);
      expect(parse('#a OR').filterGroups, hasLength(1));
      expect(words(parse('#a OR')), isEmpty);
    });

    test('the span of a filter is where it was typed', () {
      const text = 'plan #work  status = draft x';
      final q = parse(text);
      expect(
        [for (final f in q.filters) text.substring(f.span.start, f.span.end)],
        ['#work', 'status = draft'],
      );
    });

    test('taking a filter out takes its space with it', () {
      final q = parse('plan #work status:draft');
      expect(q.without(q.filters.first.span), 'plan status:draft');
      expect(q.without(q.filters.last.span), 'plan #work');
      final alone = parse('#work');
      expect(alone.without(alone.filters.single.span), '');
    });

    test('plain text for Contains and the replace', () {
      final q = parse('say "agenda item" -old #work now');
      expect(q.containsText, 'say agenda item now');
      expect(q.replaceTerm, 'say agenda item now');
      expect(parse('a OR b').replaceTerm, isNull);
      expect(parse('#work').replaceTerm, isNull);
    });

    test('Contains keeps the tokens the index has no word for', () {
      expect(parse('a & b').containsText, 'a & b');
      expect(parse('x = y').containsText, '');
      expect(parse('"x = y"').containsText, 'x = y');
      expect(parse('C++ #work').containsText, 'C++');
    });

    test('the word being typed is a tiny prefix at one character', () {
      expect(parse('plan a').endsInTinyPrefix, isTrue);
      expect(parse('plan ab').endsInTinyPrefix, isFalse);
      expect(parse('a #work').endsInTinyPrefix, isFalse);
      expect(parse('#work').endsInTinyPrefix, isFalse);
    });
  });

  group('what the index is handed', () {
    String? match(String text) => compileQuery(parse(text)).match;

    test('every word is quoted, the last one starred', () {
      expect(match('hello world'), '"hello" "world"*');
      expect(match('a b c'), '"a" "b" "c"*');
    });

    test('phrases, exclusions and alternatives', () {
      expect(match('"agenda item" budget'), '"agenda item" "budget"*');
      expect(match('meeting -draft'), '("meeting") NOT ("draft")');
      expect(match('sea OR mountain'), '"sea" OR "mountain"*');
      expect(
        match('sea hotel OR mountain hut -old'),
        '(("sea" "hotel") OR ("mountain" "hut")) NOT ("old")',
      );
    });

    test('quotes inside a word are doubled, never left open', () {
      expect(match('say"hi'), '"say""hi"*');
      expect(match('a"b"c d'), '"a""b""c" "d"*');
    });

    test('operators, wildcards and column filters are words', () {
      expect(match('AND NOT'), '"AND" "NOT"*');
      expect(match('wild*card'), '"wild*card"*');
      expect(match('NEAR(a b)'), '"NEAR(a" "b)"*');
      expect(match('^start'), '"^start"*');
      expect(match('a (b OR c)'), '("a" "(b") OR "c)"*');
      expect(match('{title body}: foo'), '"{title" "body}:" "foo"*');
    });

    test('a query of filters has no MATCH', () {
      expect(match('#work in:Projects'), isNull);
      expect(match('-draft'), isNull);
    });

    test('parsing never throws', () {
      for (final text in [
        '"',
        '""',
        '"""',
        "'",
        '-',
        '--',
        '-"',
        '#',
        ':',
        'in:"',
        'in:"x',
        'linksto:[[',
        'linksto:[[]]',
        'linksto:[[x',
        'a = ',
        '= = =',
        'OR',
        'OR OR OR',
        '\u0301',
        '\u{1F600} \u{1F600}',
        '(((',
        ')',
        '*',
        '^',
        'NEAR(',
        'a:b:c',
        'modified:>=',
        '\t\n',
        'x' * 5000,
      ]) {
        final q = parse(text);
        expect(compileQuery(q), isNotNull, reason: text);
      }
    });
  });
}
