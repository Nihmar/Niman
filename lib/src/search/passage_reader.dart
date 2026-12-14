/// Reading the best passage of a note for a search, and how many matches it
/// holds.
///
/// A note is read from its file when its row comes on screen, as the
/// excerpt always was (`search_excerpt.dart`): a slice at a time, and no
/// further than [passageScanCap] characters. Up to there every match is
/// found and counted and the passage is where the typed words are most and
/// closest (`passage_picker.dart`). A note with no match in that part goes
/// on as the excerpt does, to the first slice that has one, so the 247 MB
/// note costs a page, not a scan.
library;

import 'dart:async';
import 'dart:io';

import 'package:niman/src/frontmatter/note_language.dart';
import 'package:niman/src/markdown/note_bytes.dart';
import 'package:niman/src/search/passage_matcher.dart';
import 'package:niman/src/search/passage_needle.dart';
import 'package:niman/src/search/passage_picker.dart';
import 'package:niman/src/search/passage_set.dart';
import 'package:niman/src/search/search_excerpt.dart';
import 'package:niman/src/search/tokens/index_bounds.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:niman/src/search/tokens/stem_languages.dart';
import 'package:niman/src/search/tokens/word_stemmer.dart';

/// How much of a note is read to find its passages, in characters: whole
/// slices, so a little more.
const int passageScanCap = 256 * 1024;

/// What is kept of a slice when the note goes on, so a match that straddles
/// two slices is found.
const int _keep = 160;

/// How far past the cap a match that starts before it is followed to its
/// end: a word or a phrase longer than this across the cut is cut short.
const int _lookahead = 1024;

/// The passages of the note at [path] for [needles], null when there is no
/// match or the note cannot be read.
///
/// A needle with stems is found in another form of its word as well (#1508),
/// stemmed in the note's own language when it names one, else in the
/// [library]'s: what the index did with the note, so a word is marked as a
/// form of the one searched for where the index found it so.
///
/// Top-level for `Isolate.run`: it carries the path, the needles and the
/// numbers.
Future<PassageSet?> passagesInFile(
  String path,
  List<PassageNeedle> needles, {
  int cap = passageScanCap,
  int limit = passageLimit,
  Set<StemLanguage> library = const {},
}) async {
  if (PassageMatcher(needles).isEmpty) return null;
  final Stream<String> slices;
  try {
    slices = decodeNoteTextStream(File(path).openRead());
  } on FileSystemException {
    return null;
  }
  final iterator = StreamIterator<String>(slices);
  try {
    final read = StringBuffer();
    var ended = true;
    while (await iterator.moveNext()) {
      read.write(iterator.current);
      if (read.length >= cap) {
        ended = false;
        break;
      }
    }
    var text = read.toString();
    final matcher = PassageMatcher(
      needles,
      stemmers: await _stemmersOf(path, text, needles, library),
    );
    // What was read and not scanned, and so what the note goes on with.
    var carry = '';
    var more = false;
    if (!ended) {
      if (text.length > cap) {
        carry = text.substring(cap);
        text = text.substring(0, cap);
      }
      more = carry.isNotEmpty;
      if (!more && await iterator.moveNext()) {
        more = true;
        carry = iterator.current;
      }
    }
    // A match that starts before the cut is whole, though it ends past it: a
    // word the cut splits, a phrase across a space just before it. What
    // starts at the cut or after is the next slice's.
    final first = _passagesIn(
      more ? text + _ahead(carry) : text,
      matcher,
      limit: limit,
      fromStart: true,
      more: more,
      scanned: text.length,
    );
    if (first != null || !more) return first;
    // No match in what was read: on, a slice at a time, to the first slice
    // with one.
    var tail = carry;
    while (true) {
      final found = _passagesIn(
        tail,
        matcher,
        limit: limit,
        fromStart: false,
        more: true,
        scanned: tail.length,
        counted: false,
      );
      if (found != null) return found;
      if (!await iterator.moveNext()) return null;
      tail = tail.length > _keep
          ? tail.substring(tail.length - _keep) + iterator.current
          : tail + iterator.current;
    }
  } on FileSystemException {
    return null;
  } finally {
    await iterator.cancel();
  }
}

/// The passages of [text], a whole piece of text already read — a page of a
/// PDF, a chapter of a book (#1510) — for [needles], null when there is no
/// match; [stemmers] are the ones the needles' stems are found with.
PassageSet? passagesInText(
  String text,
  List<PassageNeedle> needles, {
  List<WordStemmer>? stemmers,
  int limit = passageLimit,
}) {
  final matcher = PassageMatcher(needles, stemmers: stemmers);
  if (matcher.isEmpty) return null;
  return _passagesIn(
    text,
    matcher,
    limit: limit,
    fromStart: true,
    more: false,
    scanned: text.length,
  );
}

/// The stemmers the words of the note at [path], starting with [text], are
/// read with: null when no needle has a stem, or the note is past the size
/// the index stems; none when its language has no stemmer, the stems the index
/// asks the exact columns for being found as words all the same.
Future<List<WordStemmer>?> _stemmersOf(
  String path,
  String text,
  List<PassageNeedle> needles,
  Set<StemLanguage> library,
) async {
  if (needles.every((needle) => needle.stems.isEmpty)) return null;
  if (await File(path).length() > maxStemmedBytes) return null;
  return [
    for (final language in stemLanguagesOfNote(noteLanguage(text), library))
      language.createStemmer(),
  ];
}

/// The start of what the note goes on with, enough to finish a match that
/// starts before the cut.
String _ahead(String carry) =>
    carry.length > _lookahead ? carry.substring(0, _lookahead) : carry;

PassageSet? _passagesIn(
  String text,
  PassageMatcher matcher, {
  required int limit,
  required bool fromStart,
  required bool more,
  required int scanned,
  bool counted = true,
}) {
  final found = matcher.hitsIn(foldForSearch(text), text: text);
  final hits = [
    for (final hit in found.hits)
      if (hit.start < scanned) hit,
  ];
  if (hits.isEmpty) return null;
  final marks = marksOf(hits);
  final spans = pickPassages(
    hits,
    matcher.needleCount,
    text.length,
    limit: limit,
  );
  return PassageSet(
    passages: [
      for (final span in spans)
        _passageText(
          text,
          span,
          marks,
          cutBefore: span.start > 0 || !fromStart,
          cutAfter: span.end < text.length || more,
        ),
    ],
    count: counted ? marks.length : null,
    atLeast: more || found.cut,
    forms: found.forms,
  );
}

/// The text of [span] in [text] with [marks] marked.
String _passageText(
  String text,
  PassageSpan span,
  List<PassageSpan> marks, {
  required bool cutBefore,
  required bool cutAfter,
}) {
  final out = StringBuffer(cutBefore ? '…' : '');
  var at = span.start;
  // The first mark that ends past the passage's start.
  var low = 0;
  var high = marks.length;
  while (low < high) {
    final mid = (low + high) ~/ 2;
    if (marks[mid].end > span.start) {
      high = mid;
    } else {
      low = mid + 1;
    }
  }
  for (var i = low; i < marks.length && marks[i].start < span.end; i++) {
    final start = marks[i].start < at ? at : marks[i].start;
    final end = marks[i].end > span.end ? span.end : marks[i].end;
    out
      ..write(_flat(text.substring(at, start)))
      ..write('<mark>${_flat(text.substring(start, end))}</mark>');
    at = end;
  }
  out
    ..write(_flat(text.substring(at, span.end)))
    ..write(cutAfter ? '…' : '');
  return out.toString();
}

String _flat(String s) => s.replaceAll(_spaces, ' ');

final RegExp _spaces = RegExp(r'\s+');
