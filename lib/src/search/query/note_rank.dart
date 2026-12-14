/// How the notes a search found are ordered by relevance (#1506).
library;

import 'dart:math' as math;

import 'package:niman/src/search/index_fold.dart';
import 'package:niman/src/search/vocab/index_token_chars.dart';

/// How much the words standing close together add to a note's relevance.
///
/// The three additions are small next to what the words themselves weigh: a
/// title match counts ten times a body match, so none of them, nor all of
/// them together, lifts a note that mentions the words in passing over one
/// about them. `test/unit/search_ranking_test.dart` pins the orders they give.
const double nearWeight = 0.25;

/// How much a note modified this moment gains; half of it after
/// [recencyHalfLife], a quarter after two.
const double recentWeight = 0.15;

/// How much a note linked from [mostLinks] places or more gains.
const double linkWeight = 0.15;

/// The age at which the gain of a recent note has halved.
const Duration recencyHalfLife = Duration(days: 30);

/// The links to a note that are counted at most: past it a note is a hub
/// whatever the number, and counting them all would read every link to it.
const int mostLinks = 64;

/// What is known of a found note when the results are put in order.
final class NoteRank {
  /// The signals of the note [id].
  const new({
    required this.id,
    required this.score,
    required this.modified,
    required this.links,
    this.exact = false,
    this.near = false,
  });

  /// The note's row.
  final int id;

  /// How well the words match, bigger the better: bm25 with its sign
  /// turned; 0 for a note its name alone found.
  final double score;

  /// When the note was modified.
  final DateTime modified;

  /// How many links lead to the note, [mostLinks] at most.
  final int links;

  /// Whether the query is the note's whole title, name or alias.
  final bool exact;

  /// Whether the words stand close together in it.
  final bool near;

  /// The relevance the note is ordered by at [now], within its group: the
  /// exact names, then the rest.
  double relevance(DateTime now) {
    final days = now.difference(modified).inMinutes / Duration.minutesPerDay;
    // A clock ahead, or a file dated in the future, is as recent as now.
    final recent = math.pow(0.5, math.max(0, days) / recencyHalfLife.inDays);
    final linked =
        math.log(1 + math.min(links, mostLinks)) / math.log(1 + mostLinks);
    return score *
        (1 +
            (near ? nearWeight : 0) +
            recentWeight * recent +
            linkWeight * linked);
  }
}

/// The ids of [notes], the most relevant at [now] first: those the query
/// names exactly, then by relevance, the one modified last breaking a tie.
List<int> rankNotes(Iterable<NoteRank> notes, {required DateTime now}) {
  final ranked =
      [for (final note in notes) (note: note, relevance: note.relevance(now))]
        ..sort((a, b) {
          if (a.note.exact != b.note.exact) return a.note.exact ? -1 : 1;
          final byRelevance = b.relevance.compareTo(a.relevance);
          if (byRelevance != 0) return byRelevance;
          final byDate = b.note.modified.compareTo(a.note.modified);
          return byDate != 0 ? byDate : a.note.id.compareTo(b.note.id);
        });
  return [for (final entry in ranked) entry.note.id];
}

/// [name] as two names are compared for being the same: its words as the
/// index folds them, whatever stands between them (`Meeting-notes` is
/// `meeting notes`). Empty for a name without a word.
String nameWords(String name) {
  final out = StringBuffer();
  var between = false;
  for (final rune in foldForIndex(name).runes) {
    if (!isIndexTokenChar(rune)) {
      between = out.isNotEmpty;
      continue;
    }
    if (between) out.write(' ');
    between = false;
    out.writeCharCode(rune);
  }
  return out.toString();
}
