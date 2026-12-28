import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/rename/rename_date.dart';
import 'package:niman/src/rename/rename_example.dart';
import 'package:niman/src/rename/rename_file.dart';
import 'package:niman/src/rename/rename_plan.dart';
import 'package:niman/src/rename/rename_planner.dart';
import 'package:niman/src/rename/rename_recipe.dart';
import 'package:niman/src/rename/rename_rule.dart';
import 'package:niman/src/rename/rename_steps.dart';

const _minutes = [
  'riunione_12-03-2024_budget',
  'Riunione 19-03-2024 fornitori',
  'riunione 02-04-2024 budget',
  'riunione 02-04-2024 budget (1)',
  'RIUNIONE_16-04-2024_assunzioni',
  'appunti 07-05-2024 fiera',
];

RenameFile _note(
  String name, {
  String folder = 'Verbali',
  String author = '',
}) => RenameFile('$folder/$name.md', author: author);

RenameRequest _request(
  List<RenameFile> files,
  List<RenameRule> rules, {
  Set<String> skipped = const {},
  Map<String, String> typed = const {},
  RenameTwins twins = RenameTwins.number,
  Map<String, Set<String>> others = const {},
}) => (
  files: files,
  rules: rules,
  skipped: skipped,
  typed: typed,
  twins: twins,
  others: others,
);

List<String> _names(RenameRequest request) => [
  for (final row in planRenames(request)) row.name,
];

String _one(RenameRule rule, String name, {RenameFile? file, int place = 0}) =>
    rule.apply(name, file ?? _note(name), place);

void main() {
  group('the date in a name', () {
    for (final (name, date) in [
      ('a 12-03-2024 b', DateTime.utc(2024, 3, 12)),
      ('a_12.3.2024', DateTime.utc(2024, 3, 12)),
      ('IMG_20240312_0901', DateTime.utc(2024, 3, 12)),
      ('2024-03-12', DateTime.utc(2024, 3, 12)),
      ('2024_3_2 x', DateTime.utc(2024, 3, 2)),
      // Month first, where it can be nothing else.
      ('03-25-2024', DateTime.utc(2024, 3, 25)),
    ]) {
      test('is read in "$name"', () => expect(dateInName(name)?.date, date));
    }

    for (final name in [
      '31-02-2024',
      '99999999',
      '12-03.2024',
      '112-03-2024',
      '2024-13-40',
      'v1.2.3',
    ]) {
      test('is not in "$name"', () => expect(dateInName(name), isNull));
    }
  });

  group('a rule', () {
    test('cleans', () {
      expect(_one(const CleanRule(), 'a_b  c (2)'), 'a b c');
      expect(_one(const CleanRule(underscores: false), 'a_b'), 'a_b');
      expect(_one(const CleanRule(copies: false), 'a (2)'), 'a (2)');
      expect(_one(const CleanRule(), '(2)'), '');
      expect(
        _one(const CleanRule(accents: true), 'Perché Ètienne Æon ß'),
        'Perche Etienne Aeon ss',
      );
    });

    test('moves and rewrites a date', () {
      const name = 'riunione 12-03-2024 budget';
      expect(_one(const DateRule(), name), '2024-03-12 riunione budget');
      expect(
        _one(
          const DateRule(
            format: RenameDateFormat.month,
            place: RenamePlace.end,
          ),
          name,
        ),
        'riunione budget 2024-03',
      );
      expect(
        _one(const DateRule(place: RenamePlace.stay), name),
        'riunione 2024-03-12 budget',
      );
      expect(
        _one(const DateRule(format: RenameDateFormat.none), name),
        'riunione budget',
      );
      expect(_one(const DateRule(), 'no date'), 'no date');
    });

    test('writes capitals', () {
      String by(RenameCase letters, String name) =>
          _one(CaseRule(letters), name);
      expect(by(RenameCase.sentence, '2024 ÈCCO Qua'), '2024 Ècco qua');
      expect(by(RenameCase.title, "l'uomo è qui"), "L'uomo È Qui");
      expect(by(RenameCase.upper, 'aè'), 'AÈ');
      expect(by(RenameCase.lower, 'AÈ'), 'aè');
    });

    test('finds and replaces', () {
      expect(_one(const FindRule(find: 'A.', replace: 'x'), 'a. ab'), 'x ab');
      expect(
        _one(const FindRule(find: 'A', matchCase: true, replace: 'x'), 'aA'),
        'ax',
      );
      const swap = FindRule(
        find: r'(\w+) (\w+)',
        replace: r'$2-$1 $$ $9',
        regex: true,
      );
      expect(_one(swap, 'uno due'), r'due-uno $ $9');
      const half = FindRule(find: '(a', regex: true);
      expect(half.broken, isTrue);
      expect(_one(half, '(a'), '(a');
      expect(const FindRule(find: '(a').broken, isFalse);
      expect(_one(const FindRule(), 'a'), 'a');
    });

    test('numbers and fills a template', () {
      expect(_one(const NumberRule(from: 9), 'a', place: 1), '10 a');
      expect(
        _one(const NumberRule(digits: 3, place: RenamePlace.end), 'a'),
        'a 001',
      );
      final file = _note('x 12-03-2024', author: 'Marta');
      expect(
        _one(
          const TemplateRule('{date} {folder} {number} {author} {name} {no}'),
          'x',
          file: file,
          place: 2,
        ),
        '2024-03-12 Verbali 03 Marta x {no}',
      );
      expect(_one(const TemplateRule(' '), 'a'), 'a');
      expect(_one(const TemplateRule('{date} {name}'), 'a'), 'a');
    });

    test('is the same after the settings kept it', () {
      const rules = <RenameRule>[
        CleanRule(accents: true, on: false),
        DateRule(format: RenameDateFormat.dayFirst, place: RenamePlace.stay),
        CaseRule(RenameCase.title),
        FindRule(find: 'a', replace: 'b', regex: true, matchCase: true),
        NumberRule(from: 4, digits: 3, place: RenamePlace.end),
        TemplateRule('{name}!'),
      ];
      final kept = jsonDecode(jsonEncode(const RenameRecipe('r', rules)));
      final read = RenameRecipe.listFrom([kept]).single;
      expect(read.isKnown, isTrue);
      expect(read.toJson(), kept);
      expect(read, const RenameRecipe('r', rules));
    });
  });

  test('a recipe with a rule of a later version is kept and not used', () {
    final entry = {
      'name': 'later',
      'rules': [
        {'rule': 'clean'},
        {'rule': 'translate', 'to': 'it'},
      ],
      'colour': 3,
    };
    final read = RenameRecipe.listFrom([
      entry,
      'x',
      3,
      {'name': ''},
    ]).single;
    expect(read.isKnown, isFalse);
    expect(read.toJson(), entry);
    expect(RenameRecipe.listFrom({'a': 1}), isEmpty);
  });

  group('the plan', () {
    test('applies the rules from the first, and numbers a name taken', () {
      final rows = planRenames(
        _request([
          for (final name in _minutes) _note(name),
        ], BuiltInRecipe.dateFirst.rules),
      );
      expect(
        [for (final row in rows) row.name],
        [
          '2024-03-12 Riunione budget',
          '2024-03-19 Riunione fornitori',
          '2024-04-02 Riunione budget',
          '2024-04-02 Riunione budget 2',
          '2024-04-16 Riunione assunzioni',
          '2024-05-07 Appunti fiera',
        ],
      );
      expect(
        [for (final row in rows) row.twin],
        [false, false, false, true, false, false],
      );
    });

    test('leaves out what is skipped and rules that are off', () {
      final files = [_note('a_a'), _note('b_b'), _note('c_c')];
      expect(
        _names(
          _request(
            files,
            const [NumberRule(), CleanRule(on: false)],
            skipped: {files[1].path},
          ),
        ),
        ['01 a_a', 'b_b', '02 c_c'],
      );
    });

    test('never takes the name of a file that is not renamed', () {
      final files = [_note('a_b'), _note('c')];
      const rules = [CleanRule()];
      const others = {
        'Verbali': {'A B.md', 'a b 2.md'},
      };
      expect(_names(_request(files, rules, others: others)), ['a b 3', 'c']);
      expect(
        _names(
          _request(files, rules, others: others, twins: RenameTwins.leave),
        ),
        ['a_b', 'c'],
      );
      // Another extension, or another folder, is another name.
      expect(
        _names(
          _request(
            files,
            rules,
            others: {
              'Verbali': {'a b.pdf'},
              'Altro': {'a b.md'},
            },
          ),
        ),
        ['a b', 'c'],
      );
    });

    test('a file left with its name keeps it from the ones above', () {
      // The first would take the name the second is left with.
      final rows = planRenames(
        _request(
          [_note('a'), _note('b')],
          const [],
          typed: {'Verbali/a.md': 'b', 'Verbali/b.md': 'c'},
          others: const {
            'Verbali': {'c.md'},
          },
          twins: RenameTwins.leave,
        ),
      );
      expect([for (final row in rows) row.name], ['a', 'b']);
      expect(renameSteps(rows), isEmpty);
    });

    test('gives a name the disk takes', () {
      expect(
        _names(
          _request(
            [_note('a'), _note('b.')],
            const [FindRule(find: 'a', replace: 'x/y: z?')],
          ),
        ),
        ['xy z', 'b.'],
      );
      // Nothing left of it: the name it had.
      expect(_names(_request([_note('a')], const [FindRule(find: 'a')])), [
        'a',
      ]);
    });

    test('says which words are new', () {
      ({int start, int end}) changed(String old, String now) =>
          RenameRow(_note(old), now, taken: true, twin: false).changed;
      expect(changed('a b c', 'a xb c'), (start: 2, end: 4));
      expect(changed('a b', 'a b'), (start: 0, end: 0));
      expect(changed('a b', '01 a b'), (start: 0, end: 3));
    });
  });

  group('the order', () {
    /// Carries out the steps as the disk would, where a name taken is not
    /// given twice.
    List<String> carriedOut(List<RenameRow> rows) {
      final disk = {for (final row in rows) row.file.path: row.file};
      final at = {for (final row in rows) row.file: row.file.path};
      for (final (:file, :name) in renameSteps(rows)) {
        final to = '${file.parent}/$name';
        final held = disk.keys.any(
          (path) =>
              path.toLowerCase() == to.toLowerCase() && disk[path] != file,
        );
        expect(held, isFalse, reason: '$to is taken');
        disk
          ..remove(at[file])
          ..[to] = file;
        at[file] = to;
      }
      return [for (final row in rows) at[row.file]!];
    }

    List<RenameRow> rows(Map<String, String> names) => [
      for (final MapEntry(:key, :value) in names.entries)
        RenameRow(_note(key), value, taken: true, twin: false),
    ];

    for (final (what, names) in [
      ('a chain', {'1': '2', '2': '3', '3': '4'}),
      ('a chain met half way', {'2': '3', '1': '2', '3': '4'}),
      ('a swap', {'a': 'b', 'b': 'a'}),
      ('a ring and a chain', {'a': 'b', 'x': 'y', 'b': 'c', 'c': 'a'}),
      ('capitals alone', {'a': 'A', 'b': 'c'}),
      ('a swap in other capitals', {'a': 'B', 'b': 'A'}),
    ]) {
      test('$what lands on free names', () {
        expect(carriedOut(rows(names)), [
          for (final name in names.values) 'Verbali/$name.md',
        ]);
      });
    }

    test('what is in a folder goes before the folder', () {
      final steps = renameSteps([
        const RenameRow(
          RenameFile('A', isDir: true),
          'B',
          taken: true,
          twin: false,
        ),
        const RenameRow(RenameFile('A/x.md'), 'y', taken: true, twin: false),
      ]);
      expect([for (final step in steps) step.name], ['y.md', 'B']);
    });
  });

  group('the rules read from an example', () {
    List<RenameRule>? from(
      Map<String, String> names, {
      String author = '',
      List<String> all = _minutes,
    }) => rulesFromExamples([
      for (final MapEntry(:key, :value) in names.entries)
        (
          file: _note(key, author: author),
          place: all.indexOf(key),
          wanted: value,
        ),
    ]);

    test('give it, and the names of the others', () {
      final rules = from({_minutes.first: '2024-03-12 Budget'})!;
      expect(rules.map((rule) => rule.runtimeType), [
        CleanRule,
        DateRule,
        FindRule,
        CaseRule,
      ]);
      expect(
        _names(_request([for (final name in _minutes) _note(name)], rules)),
        [
          '2024-03-12 Budget',
          '2024-03-19 Fornitori',
          '2024-04-02 Budget',
          // No example showed a copy's number.
          '2024-04-02 Budget (1)',
          '2024-04-16 Assunzioni',
          '2024-05-07 Appunti fiera',
        ],
      );
    });

    test('learn from a second one', () {
      final rules = from({
        _minutes.first: '2024-03-12 Budget',
        _minutes.last: '2024-05-07 Fiera',
        _minutes[3]: '2024-04-02 Budget',
      })!;
      expect(
        _names(_request([for (final name in _minutes) _note(name)], rules)),
        [
          '2024-03-12 Budget',
          '2024-03-19 Fornitori',
          '2024-04-02 Budget',
          '2024-04-02 Budget 2',
          '2024-04-16 Assunzioni',
          '2024-05-07 Fiera',
        ],
      );
    });

    test('know a number, an author, a folder and a date', () {
      expect(from({'b': '02 b'}, all: ['a', 'b'])!.single, isA<NumberRule>());
      final author = from({'b': 'Marta - b'}, author: 'Marta', all: ['b'])!;
      expect((author.single as TemplateRule).template, '{author} - {name}');
      final folder = from({'b': 'b, Verbali'}, all: ['b'])!;
      expect(
        rulesFromExamples([(file: _note('b'), place: 0, wanted: 'b Verbali')])!
            .single
            .toJson()['template'],
        '{name} {folder}',
      );
      expect(folder, isNotEmpty);
      final dated = from({
        'x 12-03-2024 y': '2024-03-12 Marta x y',
      }, author: 'Marta')!;
      final other = _note('z 13-03-2024', author: 'Ivo');
      expect(_names(_request([other], dated)), ['2024-03-13 Ivo z']);
    });

    test('are none for a name left as it was, and null for no sense', () {
      expect(from({'a': 'a'}, all: ['a']), isEmpty);
      // The same word cannot become two others.
      expect(from({'a x': 'b x', 'a y': 'c y'}, all: ['a x', 'a y']), isNull);
    });
  });

  group('the planner', () {
    test('plans many files off this isolate as it plans a few here', () async {
      final request = _request([
        for (var i = 0; i < 500; i++) _note('riunione_12-03-2024_$i'),
      ], BuiltInRecipe.dateFirst.rules);
      final rows = await RenamePlanner().plan(request);
      expect([for (final row in rows!) row.name], _names(request));
    });

    test('ends an expression that never ends', () async {
      final request = _request(
        [_note('${'a' * 60}!')],
        const [FindRule(find: r'(a+)+$', regex: true)],
      );
      final planner = RenamePlanner(patience: const Duration(milliseconds: 50));
      await expectLater(
        planner.plan(request),
        throwsA(isA<TimeoutException>()),
      );
      // And one asked for in its place does not wait for it.
      final slow = RenamePlanner(patience: const Duration(minutes: 1));
      final first = slow.plan(request);
      final second = slow.plan(_request([_note('a_b')], const [CleanRule()]));
      expect((await second)!.single.name, 'a b');
      expect(await first, isNull);
    });
  });
}
