// "Search in this folder" is the `in:` filter typed for the user (#1462): the
// text built for a folder reads back, through the grammar's own parser, as
// that folder and nothing else.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/query/folder_scope.dart';
import 'package:niman/src/search/query/query_filter.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/query/search_query.dart';

void main() {
  /// The folder the text names, with nothing else in the query.
  String? folderOf(String text) {
    final query = parseQuery(text);
    if (query.filters.length != 1 || query.branches.isNotEmpty) return null;
    final filter = query.filters.single;
    return filter.kind == FilterKind.folder && !filter.negated
        ? filter.value
        : null;
  }

  test('a plain folder is `in:` and a space for the caret', () {
    expect(inFolderQuery('Projects'), 'in:Projects ');
    expect(inFolderQuery('Projects/2026'), 'in:Projects/2026 ');
  });

  test('a folder with a space is quoted', () {
    expect(inFolderQuery('My notes'), 'in:"My notes" ');
  });

  group('the text reads back as the folder', () {
    const names = [
      'Projects',
      'Projects/2026',
      'My notes',
      'My notes/Q1 plans/draft one',
      'Été',
      'été/Cafè société',
      'OR',
      'a OR b',
      'Meeting OR Notes/OR',
      'AND',
      'NOT',
      'work: today',
      'http: stuff',
      'a:b',
      'C: drive',
      '12:30',
      'say "hi"',
      '"quoted"',
      'He said "hi there" twice',
      'a""b',
      "it's",
      "Bob's \"best\" notes",
      'a-b',
      '-minus',
      '#hash tag',
      'one=two',
      'x = y',
      '[[Link]]',
      '[[Link]] and more',
      'a*b',
      '日本語 ノート',
      'Ünïcödé Ordner/ß',
      'trailing.',
      '.hidden folder',
    ];
    for (final name in names) {
      test(name, () {
        expect(folderOf(inFolderQuery(name)), name);
      });
    }
  });

  test('words typed after the scope are words, the folder stays', () {
    final query = parseQuery('${inFolderQuery('My notes/Q1')}budget');
    expect(query.filters.single.value, 'My notes/Q1');
    expect(query.branches.single.single.text, 'budget');
    // The word is the one being typed: a prefix.
    expect(query.branches.single.single.prefix, isTrue);
  });

  test('the scope is one chip, and the chip says the same text', () {
    final filter = parseQuery(inFolderQuery('My "best" notes')).filters.single;
    expect(filter.label, inFolderQuery('My "best" notes').trim());
  });

  test('a folder is a folder whatever else the box holds', () {
    final text = 'status:draft ${inFolderQuery('A B')}-#old';
    final query = parseQuery(text, fieldKeys: const {'status'});
    expect([
      for (final filter in query.filters) filter.kind,
    ], containsAll([FilterKind.field, FilterKind.folder, FilterKind.tag]));
    expect(
      query.filters.firstWhere((f) => f.kind == FilterKind.folder).value,
      'A B',
    );
  });

  group('quote', () {
    test('leaves a name that needs none', () {
      expect(QueryFilter.quote('Projects'), 'Projects');
      expect(QueryFilter.quote('a:b'), 'a:b');
    });

    test('doubles the quotes of a quoted name', () {
      expect(QueryFilter.quote('say "hi"'), '"say ""hi"""');
      expect(QueryFilter.quote('"x"'), '"""x"""');
    });
  });

  group('a quoted value as it was typed before the doubling', () {
    test('a single embedded quote still reads as one value', () {
      expect(parseQuery('in:"a"b"').filters.single.value, 'a"b');
    });

    test('a doubled quote is one quote in either spelling of a field', () {
      for (final text in [
        'status:"say ""hi"" now"',
        'status = "say ""hi"" now"',
        "status = 'say \"hi\" now'",
      ]) {
        final query = parseQuery(text, fieldKeys: const {'status'});
        expect(query.filters.single.value, 'say "hi" now', reason: text);
        expect(query.hasWords, isFalse, reason: text);
      }
    });

    test('a field value with spaces keeps them', () {
      final query = parseQuery(
        'author:"Ada Lovelace"',
        fieldKeys: const {'author'},
      );
      expect(query.filters.single.value, 'Ada Lovelace');
    });
  });
}
