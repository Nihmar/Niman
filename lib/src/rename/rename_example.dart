/// The rules that give the names a person wrote by hand: one name shown, and
/// the others follow.
library;

import 'dart:math' as math;

import 'package:niman/src/core/files.dart';
import 'package:niman/src/rename/rename_date.dart';
import 'package:niman/src/rename/rename_file.dart';
import 'package:niman/src/rename/rename_rule.dart';

/// A name written by hand for [RenameFile], the one at `place` (from 0) among
/// those renamed.
typedef RenameExample = ({RenameFile file, int place, String wanted});

/// The shortest list of rules that gives every one of [examples]; null when
/// none is found, and no rule when every name is the one the file has.
///
/// Rules are guessed from what differs, a few hundred ways of combining them,
/// and each guess is run: what comes back gives the examples to the letter.
List<RenameRule>? rulesFromExamples(List<RenameExample> examples) {
  final asked = [
    for (final example in examples)
      (
        file: example.file,
        place: example.place,
        wanted: sanitizeName(example.wanted, fallback: example.file.name),
      ),
  ];
  if (asked.every((example) => example.wanted == example.file.name)) {
    return const [];
  }
  List<RenameRule>? best;
  var bestCost = double.infinity;
  for (final clean in _cleans(asked)) {
    for (final date in _dates(asked, clean)) {
      for (final letters in [null, ...RenameCase.values]) {
        final words = _words(asked, [
          ?clean,
          ?date,
        ], ignoreCase: letters != null);
        if (words == null) continue;
        final (:finds, :extra, :cost) = words;
        final caseRule = letters == null ? null : CaseRule(letters);
        for (final rules in [
          [?clean, ?date, ...finds, ?caseRule, ?extra],
          if (extra != null && caseRule != null)
            [?clean, ?date, ...finds, extra, caseRule],
        ]) {
          final total =
              cost +
              (date == null ? 0 : 1 + date.place.index / 10) +
              (letters == null ? 0 : 1 + letters.index / 10);
          if (total < bestCost && _gives(asked, rules)) {
            best = rules;
            bestCost = total;
          }
        }
      }
    }
  }
  return best;
}

bool _gives(List<RenameExample> asked, List<RenameRule> rules) =>
    asked.every((example) {
      final name = _applied(rules, example);
      return sanitizeName(name, fallback: example.file.name) == example.wanted;
    });

String _applied(List<RenameRule> rules, RenameExample example) {
  var name = example.file.name;
  for (final rule in rules) {
    name = rule.apply(name, example.file, example.place);
  }
  return name;
}

/// The cleaning the examples show, and none. It costs nothing: what one name
/// is rid of, the others are better without.
Iterable<CleanRule?> _cleans(List<RenameExample> asked) {
  bool shows(bool Function(String old, String wanted) sign) =>
      asked.any((example) => sign(example.file.name, example.wanted));
  bool alone(CleanRule rule, String old, String wanted) =>
      rule.apply(old, asked.first.file, 0) != old &&
      rule.apply(wanted, asked.first.file, 0) == wanted;
  const none = CleanRule(underscores: false, spaces: false, copies: false);
  final clean = CleanRule(
    underscores: shows((old, now) => old.contains('_') && !now.contains('_')),
    copies: shows((old, now) => alone(none.copyWith(copies: true), old, now)),
    accents: shows((old, now) => alone(none.copyWith(accents: true), old, now)),
  );
  return [
    if (clean.underscores ||
        clean.copies ||
        clean.accents ||
        shows((old, now) => old.contains('  ')))
      clean,
    null,
  ];
}

/// What may have been done to the date of the examples' names.
Iterable<DateRule?> _dates(List<RenameExample> asked, CleanRule? clean) {
  final dates = [
    for (final example in asked)
      if (dateInName(_applied([?clean], example)) case final found?)
        (date: found.date, wanted: example.wanted),
  ];
  if (dates.isEmpty) return const [null];
  return [
    null,
    for (final format in RenameDateFormat.values)
      if (dates.every((d) => d.wanted.contains(format.write(d.date))))
        for (final place in RenamePlace.values)
          if (format != RenameDateFormat.none || place == RenamePlace.start)
            DateRule(format: format, place: place),
  ];
}

typedef _Words = ({List<FindRule> finds, RenameRule? extra, double cost});

/// What the words of the names say is left to do once [first] has run: those
/// replaced or taken out, and those put before or after the rest. Null when
/// it is nothing a rule can say.
_Words? _words(
  List<RenameExample> asked,
  List<RenameRule> first, {
  required bool ignoreCase,
}) {
  final finds = <String, FindRule>{};
  RenameRule? extra;
  var cost = 0.0;
  for (final example in asked) {
    final from = _split(_applied(first, example));
    final to = _split(example.wanted);
    final starts = <String>[];
    final ends = <String>[];
    for (final hunk in _hunks(from, to, ignoreCase: ignoreCase)) {
      final now = to.sublist(hunk.to, hunk.toEnd);
      if (hunk.from < hunk.fromEnd) {
        final find = from.sublist(hunk.from, hunk.fromEnd).join(' ');
        final rule = FindRule(find: find, replace: now.join(' '));
        if (finds.putIfAbsent(find.toLowerCase(), () => rule).replace !=
            rule.replace) {
          return null;
        }
      } else if (hunk.from == 0) {
        starts.addAll(now);
      } else if (hunk.from == from.length) {
        ends.addAll(now);
      } else {
        // Words put between two others: said as the one before and them. One
        // with a number in it is this file's alone, and would say nothing of
        // the others.
        final before = from[hunk.from - 1];
        if (before.contains(_digit)) return null;
        finds.putIfAbsent(
          before.toLowerCase(),
          () => FindRule(find: before, replace: [before, ...now].join(' ')),
        );
        cost += 3;
      }
    }
    if (starts.isEmpty && ends.isEmpty) continue;
    extra ??= _numbered(starts, ends, example.place);
    if (extra == null) {
      final written = [...starts, RenameToken.name.written, ...ends].join(' ');
      final template = _withTokens(written, example);
      extra = TemplateRule(template);
      cost += template == written ? 3 : 1;
    }
  }
  return (
    finds: finds.values.toList(),
    extra: extra,
    cost:
        finds.values.fold<double>(cost, (sum, rule) => sum + _costOf(rule)) +
        (extra == null ? 0 : 1),
  );
}

final RegExp _digit = RegExp(r'\d');

/// What a text taken for another is worth: the longer it is, and with a number
/// in it, the more it is this file's alone and the less it says of the others.
double _costOf(FindRule rule) =>
    3 +
    (rule.find.length + rule.replace.length) / 10 +
    (rule.find.contains(_digit) || rule.replace.contains(_digit) ? 5 : 0);

List<String> _split(String name) => [
  for (final word in name.split(' '))
    if (word.isNotEmpty) word,
];

/// A number alone, before or after the name, as the numbering that gives it.
/// Four digits are a year.
NumberRule? _numbered(List<String> starts, List<String> ends, int place) {
  final text = [...starts, ...ends];
  if (text.length != 1 || !RegExp(r'^\d{1,3}$').hasMatch(text.single)) {
    return null;
  }
  final from = int.parse(text.single) - place;
  if (from < 0) return null;
  return NumberRule(
    from: from,
    digits: text.single.length,
    place: starts.isEmpty ? RenamePlace.end : RenamePlace.start,
  );
}

/// [text] with what this file says of itself written as the tokens that say
/// it of any file.
String _withTokens(String text, RenameExample example) {
  final file = example.file;
  final date = dateInName(file.name)?.date ?? file.date;
  var out = text;
  void token(String value, RenameToken token) {
    if (value.length < 2) return;
    out = out.replaceFirst(
      RegExp(
        '(?<![\\p{L}\\p{N}{])${RegExp.escape(value)}(?![\\p{L}\\p{N}}])',
        unicode: true,
      ),
      token.written,
    );
  }

  if (date != null) token(RenameDateFormat.iso.write(date), RenameToken.date);
  token(file.author, RenameToken.author);
  token(file.folder, RenameToken.folder);
  token('${example.place + 1}'.padLeft(2, '0'), RenameToken.number);
  return out;
}

typedef _Hunk = ({int from, int fromEnd, int to, int toEnd});

/// Where the words of [from] and of [to] differ, by their longest common
/// subsequence.
List<_Hunk> _hunks(
  List<String> from,
  List<String> to, {
  required bool ignoreCase,
}) {
  bool same(int i, int j) => ignoreCase
      ? from[i].toLowerCase() == to[j].toLowerCase()
      : from[i] == to[j];
  final length = [
    for (var i = 0; i <= from.length; i++) List<int>.filled(to.length + 1, 0),
  ];
  for (var i = from.length - 1; i >= 0; i--) {
    for (var j = to.length - 1; j >= 0; j--) {
      length[i][j] = same(i, j)
          ? length[i + 1][j + 1] + 1
          : math.max(length[i + 1][j], length[i][j + 1]);
    }
  }
  final hunks = <_Hunk>[];
  var (i, j) = (0, 0);
  while (i < from.length || j < to.length) {
    final (fromAt, toAt) = (i, j);
    while (i < from.length || j < to.length) {
      if (i < from.length && j < to.length && same(i, j)) break;
      if (j >= to.length ||
          (i < from.length && length[i + 1][j] >= length[i][j + 1])) {
        i++;
      } else {
        j++;
      }
    }
    if (i > fromAt || j > toAt) {
      hunks.add((from: fromAt, fromEnd: i, to: toAt, toEnd: j));
    }
    while (i < from.length && j < to.length && same(i, j)) {
      i++;
      j++;
    }
  }
  return hunks;
}
