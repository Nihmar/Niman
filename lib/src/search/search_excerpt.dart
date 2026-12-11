/// Finding a match in a note on disk and cutting the lines around it — what
/// a search result shows under its path.
///
/// The index keeps no copy of the notes' text (only its word index), so a
/// result's excerpt is read from the note itself. A note is read a slice at
/// a time and no further than its first match: the 247 MB stress note whose
/// match is on its first page costs a page, and nothing is ever held whole.
library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:niman/src/markdown/note_bytes.dart';
import 'package:niman/src/search/index_fold.dart';

/// How many characters of context an excerpt keeps on each side of its
/// match.
const int excerptRadius = 40;

/// Where a match is in a piece of text.
typedef ExcerptMatch = ({int start, int end});

/// Finds the first match in folded text; see [foldForSearch].
typedef ExcerptFinder = ExcerptMatch? Function(String folded);

/// A finder for [pattern] anywhere, letters folded — the "contains" search.
ExcerptFinder containsFinder(String pattern) {
  final wanted = foldForSearch(pattern);
  return (folded) {
    if (wanted.isEmpty) return null;
    final at = folded.indexOf(wanted);
    return at < 0 ? null : (start: at, end: at + wanted.length);
  };
}

/// A finder for the first word that starts with one of [terms], letters
/// folded — the word search, whose index matches a term at the start of a
/// word ([wordTermsOf]).
ExcerptFinder wordFinder(List<String> terms) {
  final wanted = [
    for (final term in terms)
      if (foldForSearch(term) case final folded when folded.isNotEmpty) folded,
  ];
  return (folded) {
    ExcerptMatch? best;
    for (final term in wanted) {
      var from = 0;
      while (true) {
        final at = folded.indexOf(term, from);
        if (at < 0) break;
        if (best != null && at >= best.start) break;
        if (at == 0 || !_isWordChar(folded.codeUnitAt(at - 1))) {
          var end = at + term.length;
          while (end < folded.length && _isWordChar(folded.codeUnitAt(end))) {
            end++;
          }
          best = (start: at, end: end);
          break;
        }
        from = at + 1;
      }
    }
    return best;
  };
}

/// The terms of a word search typed as [userText]: its words, split where
/// the index's tokenizer splits them (anything that is not a letter or a
/// digit), so `re-read` looks for `re` and `read` as the index does.
List<String> wordTermsOf(String userText) => [
  for (final part in userText.split(_nonWord))
    if (part.isNotEmpty) part,
];

final RegExp _nonWord = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

bool _isWordChar(int unit) {
  if (unit < 0x80) {
    return (unit >= 0x30 && unit <= 0x39) ||
        (unit >= 0x61 && unit <= 0x7A) ||
        (unit >= 0x41 && unit <= 0x5A);
  }
  // Past ASCII a quote, a dash or an ellipsis is as common as a letter —
  // `“parola”` has to start a word — so the character is asked.
  return _wordChar.hasMatch(String.fromCharCode(unit));
}

final RegExp _wordChar = RegExp(r'[\p{L}\p{N}]', unicode: true);

/// The excerpt around the first match [find] makes in the note at [path],
/// the match between `<mark>` and `</mark>` and `…` where the cut is not
/// the note's edge; null when there is none, or the note cannot be read.
///
/// Top-level for `Isolate.run`: it carries the path and the finder.
Future<String?> excerptInFile(String path, ExcerptFinder find) async {
  final Stream<String> slices;
  try {
    // Read by the notes' own rule, as the index read it: a match the index
    // found in a Latin-1 `café` is there to be found in the excerpt too.
    slices = decodeNoteTextStream(File(path).openRead());
  } on FileSystemException {
    return null;
  }
  // What was read and not yet searched past: the slice, and before it
  // enough of the last one that a match — and its context — can straddle
  // the cut.
  final pending = StringBuffer();
  // Whether the window still begins where the note does.
  var atStart = true;
  try {
    await for (final slice in slices) {
      pending.write(slice);
      final window = pending.toString();
      final match = find(foldForSearch(window));
      if (match != null) {
        // The context after the match may still be to come: take what is
        // there, which is at worst a shorter excerpt at a slice's end.
        return _cut(window, match, atStart: atStart);
      }
      // Keep a tail long enough for a match and its context before it.
      const keep = excerptRadius * 4;
      if (window.length > keep) {
        pending
          ..clear()
          ..write(window.substring(window.length - keep));
        atStart = false;
      }
    }
  } on FileSystemException {
    return null;
  }
  return null;
}

String _cut(String text, ExcerptMatch match, {required bool atStart}) {
  var start = match.start - excerptRadius;
  var end = match.end + excerptRadius;
  if (start < 0) start = 0;
  if (end > text.length) end = text.length;
  final before = start > 0 || !atStart ? '…' : '';
  final after = end < text.length ? '…' : '';
  String flat(String s) => s.replaceAll(RegExp(r'\s+'), ' ');
  return '$before${flat(text.substring(start, match.start))}'
      '<mark>${flat(text.substring(match.start, match.end))}</mark>'
      '${flat(text.substring(match.end, end))}$after';
}

/// [text] folded as the word index folds it, one code unit for one, so an
/// offset in the folded text is the same offset in [text]: what makes
/// `perché` match `perche` and `Việt` match `viet`, as the index's tokenizer
/// (`remove_diacritics 2`) matches them.
///
/// Every code unit goes through the mapping `foldForIndex` gives it, which is
/// the index's own: lowercase, and the plain letter under an accented one.
/// Where the index's fold is not one unit — a combining accent it drops, a
/// character past the first plane (a pair of units here) — the unit keeps
/// itself, lowercased: dropping it would move every offset after it.
String foldForSearch(String text) {
  final units = List<int>.filled(text.length, 0);
  for (var i = 0; i < text.length; i++) {
    units[i] = _fold(text.codeUnitAt(i));
  }
  return String.fromCharCodes(units);
}

/// What each code unit folds to, worked out from `foldForIndex` the first
/// time the unit is met; zero is a unit not met yet (no unit above ASCII
/// folds to zero).
final Uint16List _folded = Uint16List(0x10000);

int _fold(int unit) {
  if (unit < 0x80) {
    return unit >= 0x41 && unit <= 0x5A ? unit + 0x20 : unit;
  }
  return _folded[unit] != 0 ? _folded[unit] : _folded[unit] = _foldOnce(unit);
}

int _foldOnce(int unit) {
  // Half of a pair: nothing to fold alone.
  if (unit >= 0xD800 && unit < 0xE000) return unit;
  final folded = foldForIndex(String.fromCharCode(unit));
  return folded.length == 1 ? folded.codeUnitAt(0) : _lower(unit);
}

int _lower(int unit) => String.fromCharCode(unit).toLowerCase().codeUnitAt(0);
