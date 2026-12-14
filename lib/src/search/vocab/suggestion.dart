/// A term of the vocabulary near a typed word: what "did you mean" offers.
library;

/// A term of the vocabulary near a typed word.
final class Suggestion implements Comparable<Suggestion> {
  /// The [term], held by [docs] notes, [distance] edits from the word.
  const new(this.term, this.docs, this.distance);

  /// The term, as the index holds it: lowercase, without accents.
  final String term;

  /// How many notes hold it.
  final int docs;

  /// How many edits it is from the typed word.
  final int distance;

  /// The nearest first, then the one most notes hold, then by name.
  @override
  int compareTo(Suggestion other) {
    if (distance != other.distance) return distance.compareTo(other.distance);
    if (docs != other.docs) return other.docs.compareTo(docs);
    return term.compareTo(other.term);
  }

  @override
  String toString() => '$term ($docs notes, $distance edits)';
}
