// #1601: the fields of a template changed in its own text — what is not
// changed stays as it was written, and what is reads back from the template.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/projects/novel_type.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/project_fields_reader.dart';
import 'package:niman/src/projects/type_edits.dart';
import 'package:niman/src/ui/strings.dart';

const _template = '''
---
# Who is in it.
niman:
  folder: "{{project}}/Characters" # where
  fields:
    # What they are for.
    role: # main
      label: Role
      choice: [protagonist, 'ally, or so'] # the first is ours
      colour: red
    born:
      label: "Born"
      type: story-date
      show: timeline

    # Where from.
    home: {label: Lives at, link: place}
    wants:
type: character # a kind
role: ally # as it starts
born:
home:
wants:
---

## How they speak
''';

/// The template above without the setting this build does not know, which is a
/// mistake to it.
final String _known = _template.replaceFirst('      colour: red\n', '');

List<String> _keys(String text) => [
  for (final field in readProjectFields(text).fields) field.key,
];

void main() {
  final fields = readProjectFields(_known).fields;

  /// The lines of [after] that [before] has not, and the other way round.
  (List<String>, List<String>) diff(String before, String after) {
    final (a, b) = (before.split('\n'), after.split('\n'));
    return (
      [
        for (final line in b)
          if (!a.contains(line)) line,
      ],
      [
        for (final line in a)
          if (!b.contains(line)) line,
      ],
    );
  }

  test('a setting changed is one line of the template', () {
    final role = fields.first;
    final out = writeField(
      _known,
      ProjectField(
        key: 'role',
        label: 'Part: "lead"',
        kind: role.kind,
        choices: role.choices,
        show: const {'list', 'whiteboard'},
      ),
      from: 'role',
    )!;
    final (added, gone) = diff(_known, out);
    expect(added, [
      r'      label: "Part: \"lead\""',
      '      show: [list, whiteboard]',
    ]);
    expect(gone, ['      label: Role']);
    expect(readProjectFields(out).fields.first.label, 'Part: "lead"');
    expect(out, contains("choice: [protagonist, 'ally, or so'] # the first"));
    expect(out, contains('role: # main'));
    expect(out, contains('# What they are for.'));
    expect(out.split('\n'), hasLength(_known.split('\n').length + 1));
  });

  test('another kind of field takes its own settings and leaves the old', () {
    final out = writeField(
      _known,
      const ProjectField(
        key: 'role',
        label: 'Role',
        kind: ProjectFieldKind.links,
        linksTo: 'place',
      ),
      from: 'role',
    )!;
    expect(out, contains('      links: place\n'));
    expect(out, isNot(contains('choice:')));
    final any = writeField(
      _known,
      const ProjectField(
        key: 'born',
        label: 'Born',
        kind: ProjectFieldKind.link,
        show: {'timeline'},
      ),
      from: 'born',
    )!;
    expect(any, contains('      label: "Born"\n'));
    expect(any, contains('      link:\n'));
    expect(any, isNot(contains('story-date')));
  });

  test('a field is added after the others, with its property', () {
    final out = writeField(
      _known,
      const ProjectField(
        key: 'due: date',
        label: 'Age',
        kind: ProjectFieldKind.number,
      ),
    )!;
    expect(_keys(out), ['role', 'born', 'home', 'wants', 'due: date']);
    expect(out, contains('wants:\n"due: date":\n---\n'));
    // The first of a template with none, and of a note with no frontmatter.
    for (final empty in [
      newKindTemplate(type: 'item', folder: 'Items'),
      '---\ntype: item\n---\nBody\n',
      '---\nniman:\n  folder: X\ntype: item\n---\n',
      'Body\n',
    ]) {
      final first = writeField(
        empty,
        const ProjectField(key: 'age', label: 'age'),
      )!;
      expect(_keys(first), ['age'], reason: empty);
      expect(first.contains('Body'), empty.contains('Body'));
    }
  });

  test('a field called otherwise keeps its settings and its place', () {
    final home = fields[2];
    final out = writeField(
      _known,
      ProjectField(
        key: 'lives',
        label: home.label,
        kind: home.kind,
        linksTo: home.linksTo,
      ),
      from: 'home',
    )!;
    expect(_keys(out), ['role', 'born', 'lives', 'wants']);
    expect(out, contains('born:\nlives:\nwants:\n'));
    expect(out, contains('    lives: {label: Lives at, link: place}\n'));
    // One written on a line is written on more when it changes.
    final more = writeField(
      _known,
      const ProjectField(
        key: 'home',
        label: 'Home',
        kind: ProjectFieldKind.link,
        linksTo: 'place',
      ),
      from: 'home',
    )!;
    expect(
      more,
      contains('    home:\n      label: Home\n      link: place\n    wants:'),
    );
  });

  test('a field taken off takes its property off the template alone', () {
    final out = removeField(_known, 'role')!;
    expect(_keys(out), ['born', 'home', 'wants']);
    expect(out, isNot(contains('role: ally')));
    expect(out, contains('type: character # a kind\nborn:'));
    var none = _known;
    for (final key in _keys(_known)) {
      none = removeField(none, key)!;
    }
    expect(_keys(none), isEmpty);
    expect(none, contains('folder: "{{project}}/Characters" # where'));
    expect(_keys(writeField(none, const ProjectField(key: 'a', label: 'a'))!), [
      'a',
    ]);
  });

  test('a field moved goes with the comment over it', () {
    final down = moveField(_known, 0, 2)!;
    expect(_keys(down), ['born', 'home', 'role', 'wants']);
    expect(
      down,
      contains('link: place}\n    # What they are for.\n    role: # main\n'),
    );
    expect(_keys(moveField(down, 2, 0)!), _keys(_known));
    expect(_keys(moveField(_known, 0, 3)!), ['born', 'home', 'wants', 'role']);
    expect(_keys(moveField(_known, 3, 0)!), ['wants', 'role', 'born', 'home']);
  });

  test('what cannot be is no edit', () {
    const text = ProjectField(key: 'born', label: 'x');
    expect(writeField(_known, text), isNull);
    expect(writeField(_known, text, from: 'role'), isNull);
    for (final key in ['', 'type', 'niman', 'Role']) {
      expect(
        writeField(_known, ProjectField(key: key, label: key)),
        isNull,
        reason: key,
      );
    }
    // A template with a mistake is changed by hand.
    expect(removeField(_template, 'born'), isNull);
  });

  test('the lines keep their ends', () {
    final windows = _known.replaceAll('\n', '\r\n');
    final out = writeField(
      windows,
      const ProjectField(
        key: 'wants',
        label: 'Wants',
        kind: ProjectFieldKind.number,
      ),
      from: 'wants',
    )!;
    expect(out.replaceAll('\r\n', ''), isNot(contains('\n')));
    expect(readProjectFields(out).fields.last.label, 'Wants');
  });

  test('the fields of the Novel are all changed and back', () {
    for (final MapEntry(key: name, value: text) in novelTemplates().entries) {
      for (final field in readProjectFields(text).fields) {
        final other = ProjectField(
          key: '${field.key}2',
          label: 'Other',
          kind: ProjectFieldKind.boolean,
        );
        final out = writeField(text, other, from: field.key);
        expect(out, isNotNull, reason: '$name ${field.key}');
        final back = writeField(out!, field, from: other.key);
        expect(back, isNotNull, reason: '$name ${field.key}');
        expect(readProjectFields(back!).fields.length, isPositive);
      }
    }
    expect(AppStrings.novelType, isNotEmpty);
  });
}
