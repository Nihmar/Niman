/// How the note's find bar reads its query (#1394): which of its toggles are
/// on, and how they are kept on the device.
library;

import 'package:flutter/foundation.dart';

/// The toggles of the find bar that stay as they are between notes and
/// sessions. Find *in selection* is not one of them: it is a range of one
/// note, so it is the controller's.
@immutable
final class FindOptions {
  /// The toggles given; every one is off by default.
  const new({
    this.caseSensitive = false,
    this.regex = false,
    this.wholeWord = false,
    this.preserveCase = false,
  });

  /// The options [encoded] names (see [encode]); ids this build does not know
  /// are left out, as an unreadable value is no options at all.
  factory parse(String encoded) {
    final ids = encoded.split(',').map((id) => id.trim()).toSet();
    return FindOptions(
      caseSensitive: ids.contains(_case),
      regex: ids.contains(_regex),
      wholeWord: ids.contains(_word),
      preserveCase: ids.contains(_preserve),
    );
  }

  static const String _case = 'case';
  static const String _regex = 'regex';
  static const String _word = 'word';
  static const String _preserve = 'preserve';

  /// Whether the query is matched letter by letter, case included.
  final bool caseSensitive;

  /// Whether the query is a regular expression (Dart's `RegExp`, one line at
  /// a time) and the replacement may name its groups.
  final bool regex;

  /// Whether a match has to be a whole word: neither side of it is a word
  /// character.
  final bool wholeWord;

  /// Whether a replacement takes the case of what it replaces.
  final bool preserveCase;

  /// The options as they are kept on the device: the ids of those that are
  /// on, comma separated, and empty when none is.
  String encode() => <String>[
    if (caseSensitive) _case,
    if (regex) _regex,
    if (wholeWord) _word,
    if (preserveCase) _preserve,
  ].join(',');

  /// A copy with the given toggles replaced.
  FindOptions copyWith({
    bool? caseSensitive,
    bool? regex,
    bool? wholeWord,
    bool? preserveCase,
  }) => FindOptions(
    caseSensitive: caseSensitive ?? this.caseSensitive,
    regex: regex ?? this.regex,
    wholeWord: wholeWord ?? this.wholeWord,
    preserveCase: preserveCase ?? this.preserveCase,
  );

  @override
  bool operator ==(Object other) =>
      other is FindOptions &&
      caseSensitive == other.caseSensitive &&
      regex == other.regex &&
      wholeWord == other.wholeWord &&
      preserveCase == other.preserveCase;

  @override
  int get hashCode =>
      Object.hash(caseSensitive, regex, wholeWord, preserveCase);
}
