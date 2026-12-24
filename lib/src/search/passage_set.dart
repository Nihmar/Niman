/// What a note answers a search with: its best passage, the others, and how
/// many matches it holds.
library;

/// The passages of one note for a search, plain values so they come back
/// from an isolate as they are.
final class PassageSet {
  /// Creates the answer.
  const new({
    required this.passages,
    required this.count,
    required this.atLeast,
    this.forms = const [],
    this.place,
  });

  /// The passages, each with its matches between `<mark>` and `</mark>` and
  /// `…` where the cut is not the note's edge: the best first, the others in
  /// the order they are in the note, at most `passageLimit` of them.
  final List<String> passages;

  /// How many matches the part of the note that was read holds: the words
  /// and phrases found, one where two overlap. Null when the first match is
  /// past that part, so what holds the passage is only a slice of the note
  /// and no number would say anything: the matches are further on.
  final int? count;

  /// Whether the note has more than [count] (always, when it is null): it
  /// goes on past what was read, or past the number of matches that are
  /// kept. The row says `N+`.
  final bool atLeast;

  /// The words of the note, as it writes them, that matched as another form
  /// of a word searched for (#1508): what the note is opened at, since the
  /// word as typed may not be in it.
  final List<String> forms;

  /// Where in the file the best passage is, for one that opens at a place: the
  /// card of a whiteboard (#1614). Null for a note, opened at its words.
  final String? place;

  /// The best passage, or empty when there is none.
  String get best => passages.isEmpty ? '' : passages.first;
}
