/// A contents list being edited put over what the book says now, when it
/// changed on disk meanwhile.
library;

import 'package:niman/src/epub/contents/contents_entry.dart';
import 'package:niman/src/epub/contents/contents_match.dart';
import 'package:niman/src/epub/contents/contents_tree.dart';
import 'package:niman/src/epub/contents/epub_contents_list.dart';

/// What a list being edited is, over a book that changed: its [entries], the
/// [book]'s own list with the same numbers for the same entries, and the
/// [next] number no entry has.
typedef RebasedContents = ({
  List<ContentsEntry> entries,
  EpubContentsList book,
  int next,
});

/// [now], what became of the list of [was], over the book that says [fresh].
///
/// What was done here stays: the order, the levels, the titles changed, the
/// entries put in and taken out. An entry whose title was not changed here
/// takes the one the book gives it now, and goes when the book has it no
/// more. One that is new in the book comes in after the one it follows
/// there. New numbers start at [id].
RebasedContents rebasedContents({
  required EpubContentsList was,
  required List<ContentsEntry> now,
  required EpubContentsList fresh,
  required int id,
}) {
  List<ContentsMark> marks(List<ContentsEntry> entries) => [
    for (final (index, entry) in entries.indexed)
      (title: entry.title, landing: landingOf(entries, index)),
  ];
  var next = id;
  final same = matchContents(marks(fresh.entries), marks(was.entries));
  final book = fresh.withEntries([
    for (final (index, entry) in fresh.entries.indexed)
      entry.numbered(switch (same[index]) {
        final at? => was.entries[at].id,
        null => next++,
      }),
  ]);
  final before = {for (final entry in was.entries) entry.id: entry};
  final after = {for (final entry in book.entries) entry.id: entry};

  var out = <ContentsEntry>[];
  final gone = <int>{};
  for (final entry in now) {
    final old = before[entry.id];
    final said = after[entry.id];
    if (old == null) {
      out.add(entry);
    } else if (said != null) {
      final kept = old.title == entry.title ? said.title : entry.title;
      out.add(said.titled(kept).at(entry.level));
    } else {
      out.add(entry.from(nav: null, ncx: null));
      if (old.title == entry.title) gone.add(entry.id);
    }
  }
  for (var i = out.length - 1; i >= 0; i--) {
    if (gone.contains(out[i].id)) out = removed(out, i);
  }
  for (final (index, entry) in book.entries.indexed) {
    if (before.containsKey(entry.id)) continue;
    // After the nearest one before it in the book that is still here.
    var at = 0;
    for (var i = index - 1; i >= 0 && at == 0; i--) {
      at = out.indexWhere((e) => e.id == book.entries[i].id) + 1;
    }
    out = inserted(out, at, entry);
  }
  return (entries: out, book: book, next: next);
}
