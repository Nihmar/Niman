/// The rules a file's name goes through, one after the other: each takes the
/// name the one before left and answers another.
///
/// They work on the name without its extension, and never on the path.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/rename/rename_date.dart';
import 'package:niman/src/rename/rename_file.dart';

/// Where a rule puts what it writes.
enum RenamePlace {
  /// Before the rest of the name.
  start,

  /// After it.
  end,

  /// Where it was.
  stay,
}

/// The letters a [CaseRule] writes.
enum RenameCase {
  /// The first letter a capital, the others small.
  sentence,

  /// The first letter of each word a capital.
  title,

  /// All small.
  lower,

  /// All capitals.
  upper,
}

/// One rule. Immutable: changing one makes another.
@immutable
sealed class RenameRule {
  const new({this.on = true});

  /// Whether it is used: one that is off keeps its place and its settings.
  final bool on;

  /// [name] as the rule writes it, for the file at [place] (from 0) among
  /// those renamed.
  String apply(String name, RenameFile file, int place);

  /// The rule on or off.
  RenameRule turned({required bool on});

  /// The rule as it is kept in the library's settings.
  Map<String, Object?> toJson();

  /// The rule in [raw]; null for one this version does not know.
  static RenameRule? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final on = raw['on'] != false;
    bool flag(String key) => raw[key] == true;
    String text(String key) => switch (raw[key]) {
      final String text => text,
      _ => '',
    };
    T among<T extends Enum>(List<T> values, String key) =>
        values.asNameMap()[raw[key]] ?? values.first;
    return switch (raw['rule']) {
      'clean' => CleanRule(
        underscores: flag('underscores'),
        spaces: flag('spaces'),
        copies: flag('copies'),
        accents: flag('accents'),
        on: on,
      ),
      'date' => DateRule(
        format: among(RenameDateFormat.values, 'format'),
        place: among(RenamePlace.values, 'place'),
        on: on,
      ),
      'case' => CaseRule(among(RenameCase.values, 'letters'), on: on),
      'find' => FindRule(
        find: text('find'),
        replace: text('replace'),
        regex: flag('regex'),
        matchCase: flag('matchCase'),
        on: on,
      ),
      'number' => NumberRule(
        from: switch (raw['from']) {
          final int from => from,
          _ => 1,
        },
        digits: switch (raw['digits']) {
          final int digits => digits.clamp(1, 9),
          _ => 2,
        },
        place: among(RenamePlace.values, 'place'),
        on: on,
      ),
      'template' => TemplateRule(text('template'), on: on),
      _ => null,
    };
  }
}

final RegExp _spaces = RegExp(' {2,}');
final RegExp _copyNumber = RegExp(r'[ _]?\(\d+\)$');
final RegExp _edges = RegExp(r'^[ _]+|[ _]+$');
final RegExp _letter = RegExp(r'\p{L}', unicode: true);
final RegExp _wordStart = RegExp(r'(?<![\p{L}\p{N}’\x27])\p{L}', unicode: true);

String _tidy(String name) => name.replaceAll(_spaces, ' ').trim();

/// [text] beside [name], at its start or its end.
String _beside(String text, String name, RenamePlace place) =>
    (place == RenamePlace.end ? '$name $text' : '$text $name').trim();

/// Takes out what a download, a copy or a scanner left in the name.
final class CleanRule extends RenameRule {
  /// Cleans what is asked.
  const new({
    this.underscores = true,
    this.spaces = true,
    this.copies = true,
    this.accents = false,
    super.on,
  });

  /// Whether an underscore becomes a space.
  final bool underscores;

  /// Whether several spaces become one, and those at the ends none.
  final bool spaces;

  /// Whether the `(1)` of a copy goes.
  final bool copies;

  /// Whether letters lose their accents.
  final bool accents;

  @override
  String apply(String name, RenameFile file, int place) {
    var out = name;
    if (underscores) out = out.replaceAll('_', ' ');
    if (copies) out = out.trimRight().replaceFirst(_copyNumber, '');
    if (accents) out = _unaccented(out);
    return spaces ? _tidy(out) : out;
  }

  /// [foldName] with the capitals kept.
  static String _unaccented(String name) {
    final out = StringBuffer();
    for (final rune in name.runes) {
      final letter = String.fromCharCode(rune);
      final small = letter.toLowerCase();
      final folded = foldName(letter);
      if (folded == small) {
        out.write(letter);
      } else if (small == letter || folded.isEmpty) {
        out.write(folded);
      } else {
        out.write('${folded[0].toUpperCase()}${folded.substring(1)}');
      }
    }
    return out.toString();
  }

  @override
  CleanRule turned({required bool on}) => copyWith(on: on);

  /// The rule with some of it changed.
  CleanRule copyWith({
    bool? underscores,
    bool? spaces,
    bool? copies,
    bool? accents,
    bool? on,
  }) => CleanRule(
    underscores: underscores ?? this.underscores,
    spaces: spaces ?? this.spaces,
    copies: copies ?? this.copies,
    accents: accents ?? this.accents,
    on: on ?? this.on,
  );

  @override
  Map<String, Object?> toJson() => {
    'rule': 'clean',
    'underscores': underscores,
    'spaces': spaces,
    'copies': copies,
    'accents': accents,
    'on': on,
  };
}

/// Writes the date found in the name another way, or in another place. A name
/// without one is left as it is.
final class DateRule extends RenameRule {
  /// Writes the date as [format] at [place].
  const new({
    this.format = RenameDateFormat.iso,
    this.place = RenamePlace.start,
    super.on,
  });

  /// How it is written.
  final RenameDateFormat format;

  /// Where.
  final RenamePlace place;

  @override
  String apply(String name, RenameFile file, int index) {
    final found = dateInName(name);
    if (found == null) return name;
    final written = format.write(found.date);
    final before = name.substring(0, found.start);
    final after = name.substring(found.end);
    if (place == RenamePlace.stay && format != RenameDateFormat.none) {
      return '$before$written$after';
    }
    final rest = [
      for (final part in [before, after])
        if (part.replaceAll(_edges, '') case final part when part.isNotEmpty)
          part,
    ].join(' ');
    return _beside(written, rest, place);
  }

  @override
  DateRule turned({required bool on}) => copyWith(on: on);

  /// The rule with some of it changed.
  DateRule copyWith({RenameDateFormat? format, RenamePlace? place, bool? on}) =>
      DateRule(
        format: format ?? this.format,
        place: place ?? this.place,
        on: on ?? this.on,
      );

  @override
  Map<String, Object?> toJson() => {
    'rule': 'date',
    'format': format.name,
    'place': place.name,
    'on': on,
  };
}

/// Writes capitals and small letters one way.
final class CaseRule extends RenameRule {
  /// Writes [letters].
  const new(this.letters, {super.on});

  /// Which letters are capitals.
  final RenameCase letters;

  @override
  String apply(String name, RenameFile file, int place) => switch (letters) {
    RenameCase.upper => name.toUpperCase(),
    RenameCase.lower => name.toLowerCase(),
    RenameCase.sentence => name.toLowerCase().replaceFirstMapped(
      _letter,
      (m) => m[0]!.toUpperCase(),
    ),
    RenameCase.title => name.toLowerCase().replaceAllMapped(
      _wordStart,
      (m) => m[0]!.toUpperCase(),
    ),
  };

  @override
  CaseRule turned({required bool on}) => CaseRule(letters, on: on);

  @override
  Map<String, Object?> toJson() => {
    'rule': 'case',
    'letters': letters.name,
    'on': on,
  };
}

/// Writes a text in the place of another.
final class FindRule extends RenameRule {
  /// Writes [replace] for each [find].
  const new({
    this.find = '',
    this.replace = '',
    this.regex = false,
    this.matchCase = false,
    super.on,
  });

  /// What is looked for: a text, or an expression.
  final String find;

  /// What takes its place; `$1` is an expression's first group, `$0` what it
  /// found, `$$` a dollar.
  final String replace;

  /// Whether [find] is a regular expression.
  final bool regex;

  /// Whether capitals count.
  final bool matchCase;

  /// Whether [find] is an expression that cannot be read, as one half typed:
  /// the rule then does nothing.
  bool get broken => regex && _expression == null;

  RegExp? get _expression {
    try {
      return RegExp(
        regex ? find : RegExp.escape(find),
        unicode: true,
        caseSensitive: matchCase,
      );
    } on FormatException {
      return null;
    }
  }

  static final RegExp _group = RegExp(r'\$(\d|\$)');

  @override
  String apply(String name, RenameFile file, int place) {
    final expression = find.isEmpty ? null : _expression;
    if (expression == null) return name;
    return name.replaceAllMapped(
      expression,
      (match) => !regex
          ? replace
          : replace.replaceAllMapped(_group, (group) {
              final number = int.tryParse(group[1]!);
              if (number == null) return r'$';
              return number <= match.groupCount
                  ? match[number] ?? ''
                  : group[0]!;
            }),
    );
  }

  @override
  FindRule turned({required bool on}) => copyWith(on: on);

  /// The rule with some of it changed.
  FindRule copyWith({
    String? find,
    String? replace,
    bool? regex,
    bool? matchCase,
    bool? on,
  }) => FindRule(
    find: find ?? this.find,
    replace: replace ?? this.replace,
    regex: regex ?? this.regex,
    matchCase: matchCase ?? this.matchCase,
    on: on ?? this.on,
  );

  @override
  Map<String, Object?> toJson() => {
    'rule': 'find',
    'find': find,
    'replace': replace,
    'regex': regex,
    'matchCase': matchCase,
    'on': on,
  };
}

/// Numbers the files in the order they are listed.
final class NumberRule extends RenameRule {
  /// Numbers from [from], with at least [digits] digits.
  const new({
    this.from = 1,
    this.digits = 2,
    this.place = RenamePlace.start,
    super.on,
  });

  /// The first number.
  final int from;

  /// How many digits it has at least.
  final int digits;

  /// Where it is written.
  final RenamePlace place;

  @override
  String apply(String name, RenameFile file, int index) =>
      _beside('${from + index}'.padLeft(digits, '0'), name, place);

  @override
  NumberRule turned({required bool on}) => copyWith(on: on);

  /// The rule with some of it changed.
  NumberRule copyWith({int? from, int? digits, RenamePlace? place, bool? on}) =>
      NumberRule(
        from: from ?? this.from,
        digits: digits ?? this.digits,
        place: place ?? this.place,
        on: on ?? this.on,
      );

  @override
  Map<String, Object?> toJson() => {
    'rule': 'number',
    'from': from,
    'digits': digits,
    'place': place.name,
    'on': on,
  };
}

/// What a [TemplateRule] can write besides its own text. The words are the
/// same in every language, as the note templates' are, so a recipe shared
/// with a library means the same to whoever opens it.
enum RenameToken {
  /// The name as the rules above left it.
  name,

  /// The date in the name, or in the note's properties.
  date,

  /// Who wrote it.
  author,

  /// The folder it is in.
  folder,

  /// Its place among the files renamed.
  number;

  /// As it is written in a template.
  String get written => '{${this.name}}';
}

/// Writes the name anew from a template.
final class TemplateRule extends RenameRule {
  /// Writes [template].
  const new(this.template, {super.on});

  /// The text, with the [RenameToken]s in it.
  final String template;

  static final RegExp _token = RegExp(
    '\\{(${RenameToken.values.map((token) => token.name).join('|')})\\}',
  );

  @override
  String apply(String name, RenameFile file, int place) {
    if (template.trim().isEmpty) return name;
    return _tidy(
      template.replaceAllMapped(
        _token,
        (match) => switch (RenameToken.values.byName(match[1]!)) {
          RenameToken.name => name,
          RenameToken.date => _dateOf(name, file),
          RenameToken.author => file.author,
          RenameToken.folder => file.folder,
          RenameToken.number => '${place + 1}'.padLeft(2, '0'),
        },
      ),
    );
  }

  /// The date of the name as it is now, or as it was: a rule above may have
  /// taken it out for this one to write it elsewhere.
  static String _dateOf(String name, RenameFile file) {
    final date =
        dateInName(name)?.date ?? dateInName(file.name)?.date ?? file.date;
    return date == null ? '' : RenameDateFormat.iso.write(date);
  }

  @override
  TemplateRule turned({required bool on}) => TemplateRule(template, on: on);

  @override
  Map<String, Object?> toJson() => {
    'rule': 'template',
    'template': template,
    'on': on,
  };
}
