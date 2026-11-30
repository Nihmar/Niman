// The walk that writes a pack: the headwords in StarDict order, each with
// everything known of it. For an own edition's pack that is two sorted
// streams met in one pass: the own edition's entries, and what the English
// edition says (its forms, and its entries, which stand in for a word the own
// edition lacks).
import 'dart:typed_data';

import 'entry_records.dart';
import 'record_io.dart';
import 'star_dict_order.dart';

/// One headword with its records.
typedef PackGroup = ({
  Uint8List key,
  List<SortRecord> records,
  List<EnglishFact> facts,
});

/// The groups of [entries], sorted, in StarDict order. With a [cursor], the
/// English edition's facts of each headword come with it, and a headword that
/// only the English edition has is a group of its own, with no records.
Iterable<PackGroup> packGroups(
  Iterable<SortRecord> entries,
  FactCursor? cursor,
) sync* {
  Uint8List? key;
  var records = <SortRecord>[];
  for (final record in entries) {
    if (key != null && compareBytes(key, record.key) != 0) {
      yield* _own(key, records, cursor);
      records = [];
    }
    key = record.key;
    records.add(record);
  }
  if (key != null) yield* _own(key, records, cursor);
  if (cursor != null) yield* cursor.englishOnlyBefore(null);
}

Iterable<PackGroup> _own(
  Uint8List key,
  List<SortRecord> records,
  FactCursor? cursor,
) sync* {
  if (cursor == null) {
    yield (key: key, records: records, facts: const []);
    return;
  }
  yield* cursor.englishOnlyBefore(key);
  yield (key: key, records: records, facts: cursor.factsFor(key));
}

/// The English edition's facts, read forward in step with the entries.
final class FactCursor {
  /// A cursor over [records], sorted by lemma.
  new(Iterable<SortRecord> records) : _iterator = records.iterator {
    _advance();
  }

  final Iterator<SortRecord> _iterator;
  SortRecord? _head;
  Uint8List? _lastHeadword;
  Uint8List? _lastLemma;

  /// The distinct lemmas the English edition has an entry for, and the senses
  /// of them: complete once the walk is over.
  int headwords = 0;
  int senses = 0;

  /// Of those headwords, the distinct ones with an entry that is not an
  /// inflection page: the ones a fallback can stand in for.
  int lemmas = 0;

  void _advance() => _head = _iterator.moveNext() ? _iterator.current : null;

  /// The facts of exactly [key]. The facts of keys before it must have been
  /// taken already (see [englishOnlyBefore]).
  List<EnglishFact> factsFor(Uint8List key) {
    final facts = <EnglishFact>[];
    for (var head = _head; head != null; head = _head) {
      final order = compareStarDictKeys(head.key, key);
      if (order > 0) break;
      final fact = EnglishFact.decode(head.value);
      switch (fact) {
        case EnglishHeadword(:final senses):
          final last = _lastHeadword;
          if (last == null || compareBytes(last, head.key) != 0) headwords++;
          _lastHeadword = head.key;
          this.senses += senses;
        case EnglishSection():
          final last = _lastLemma;
          if (last == null || compareBytes(last, head.key) != 0) lemmas++;
          _lastLemma = head.key;
        case EnglishForm():
      }
      if (order == 0) facts.add(fact);
      _advance();
    }
    return facts;
  }

  /// The headwords the English edition has and the entries lack, before
  /// [key] (all that remain, for null), each with its facts.
  Iterable<PackGroup> englishOnlyBefore(Uint8List? key) sync* {
    for (var head = _head; head != null; head = _head) {
      if (key != null && compareStarDictKeys(head.key, key) >= 0) break;
      yield (key: head.key, records: const [], facts: factsFor(head.key));
    }
  }
}
