import 'dart:collection';

import 'package:niman/src/core/percent.dart';
import 'package:niman/src/epub/contents/contents_lists.dart';

/// What an entry is told from the others of its book by.
typedef ContentsMark = ({String title, EpubTarget? landing});

/// For each of [these], which of [those] is the same entry, by its number;
/// null for none. None is given twice.
///
/// Two lists of one book say the same in most books, and nearly so in the
/// others: an entry is the one with its title and its place, else the one at
/// its place, else the one with its title.
List<int?> matchContents(List<ContentsMark> these, List<ContentsMark> those) {
  final out = List<int?>.filled(these.length, null);
  final taken = <int>{};
  void pass(Object? Function(ContentsMark mark) key) {
    final waiting = <Object, Queue<int>>{};
    for (final (index, mark) in those.indexed) {
      if (taken.contains(index)) continue;
      if (key(mark) case final at?) (waiting[at] ??= Queue()).add(index);
    }
    for (final (index, mark) in these.indexed) {
      if (out[index] != null) continue;
      final found = waiting[key(mark)];
      if (found == null || found.isEmpty) continue;
      taken.add(out[index] = found.removeFirst());
    }
  }

  (String, String)? place(ContentsMark mark) => switch (mark.landing) {
    final at? => (at.file, percentDecoded(at.fragment)),
    null => null,
  };
  pass((mark) => (mark.title, place(mark)));
  pass(place);
  pass((mark) => mark.title.isEmpty ? null : mark.title);
  return out;
}
