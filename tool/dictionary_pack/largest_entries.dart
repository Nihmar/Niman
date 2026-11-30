// What a pack's size is made of, kept so that a pack that outgrows dictzip
// can say which entries did it, and the report can show them.
import 'pack_report.dart';

/// The few biggest entries written so far.
final class LargestEntries {
  /// Keeps the [count] biggest.
  new({this.count = 5});

  /// How many are kept.
  final int count;

  final List<EntrySize> _entries = [];

  /// The biggest entries, the biggest first.
  List<EntrySize> get entries => List.unmodifiable(_entries);

  /// Notes that the entry of [headword] takes [bytes].
  void add(String headword, int bytes) {
    if (_entries.length == count && bytes <= _entries.last.bytes) return;
    _entries
      ..add((headword: headword, bytes: bytes))
      ..sort((a, b) => b.bytes.compareTo(a.bytes));
    if (_entries.length > count) _entries.removeLast();
  }

  /// The entries as a line of text: `caminetto 1234, amare 987`.
  String describe() =>
      _entries.map((e) => '${e.headword} ${e.bytes}').join(', ');
}

/// A pack whose `.dict` is more than a dictzip file can hold.
final class PackTooLarge implements Exception {
  /// The pack [id] reached [bytes] at [headword], past the [limit] dictzip
  /// holds; [largest] are the biggest entries it had written by then.
  const new(this.id, this.headword, this.bytes, this.limit, this.largest);

  /// The pack.
  final String id;

  /// The headword whose entry crossed the limit.
  final String headword;

  /// How big the `.dict` was by then.
  final int bytes;

  /// What dictzip holds.
  final int limit;

  /// The biggest entries until then, as [LargestEntries.describe] says them.
  final String largest;

  @override
  String toString() =>
      '$id.dict reached $bytes bytes at "$headword", more than the $limit a '
      'dictzip file holds. Its largest entries so far: $largest. An entry '
      'that big lists too much (see tool/dictionary_pack/principal_forms.dart).';
}
