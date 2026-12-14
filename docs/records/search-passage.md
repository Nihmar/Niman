# Search: the best passage and the match count (#1505)

Phase 1 of the search rework (#1511). Under a word result the app showed the
**first** occurrence of any typed word (`wordFinder`, 40 characters a side),
often a stop-word in the first paragraph, and said nothing of how many
matches the note had. It now shows the passage where the typed words are most
and closest, and the count.

## What is read, and when

Nothing changed in when: a row reads its note as it comes on screen, on an
isolate (`Isolate.run` around `passagesInFile`), and the index still holds no
text. What changed is how far. The note is read a slice at a time (the
notes' own decoder, so a Latin-1 `café` is found as the index found it) up to
**256 KB of text** (`passageScanCap`, whole slices, so a little more; the
end is moved back to the start of its last word). Within that part every
match is found.

Past the cap:

- the note had matches in the part read: the answer stands, and the count is
  *at least* that many;
- it had none: reading goes on a slice at a time to the first slice with one,
  as the excerpt always did, and that slice is analysed the same way. Its
  count would be only a slice's, which says nothing of a note that may hold
  thousands, so `PassageSet.count` is **null** and the row shows no number: it
  says *Matches further on* next to the passage. A 247 MB note whose words
  are on the first page costs one cap's scan (about 10 ms for 48 MB in
  `test/perf/`), and one whose words are nowhere costs what it cost before.

The cut is wherever the cap falls, and the text analysed goes 1024 characters
past it (`_lookahead`). A match **starts** before the cut or it is the next
slice's: one that starts before is found whole and counted though it ends
past the cut, so a word the cut splits (a URL, a run of CJK, base64 — no
break to back up to) and a phrase across a space just before it are not
lost; one that starts at the cut or later is not counted, so nothing is
counted twice. What stays missed is a word or a phrase longer than the
lookahead across the cut.

## Which window wins

The needles are a list of `PassageNeedle` (text and mode: whole word, prefix
of the last word, contains), not the query's modes, so the query parser can
change under it (#1502). Each is compiled to one regular expression over the
folded text (`foldForSearch`: case and diacritics, one character for one,
so offsets are the note's own): words are runs of letters and digits, a
phrase joins its words with any run of other characters, only its last word
may be a prefix, contains is a literal but for its spaces, which any run of
other characters answers. The word search feeds every word as a
prefix, as `wordFinder` did.

Every occurrence is a hit with its needle. A **window** is a hit and the hits
that start within 90 characters after it. Windows are ordered by:

1. how many *different* needles it holds (a phrase is one needle);
2. how many occurrences;
3. the shorter stretch from its first start to its last end;
4. the earlier one.

So the words together beat a lone word early in the note, and when nothing
sets one apart the first occurrence stays the answer. Passages are taken from
that order, best first, each dropped if it shares text with one already
taken, up to 20; the best is shown first and the others in the order they are
in the note. A passage shows 40 characters each side of its words, fewer when
the words are far apart (about 160 characters in all), with every match in it
marked.

## The count

The count is the number of **marks** in the part read: occurrences of any
needle, where two overlap they are one (a phrase and the words in it are one
match). It is a count of what is highlighted, not of notes' words that
satisfy the whole query. `N+` when the part read is not the whole note, or a
needle has more than 50 000 occurrences (kept, the rest not looked at); no
number at all when the first match is past the part read (above).

Contains needles go through the same reader: the typed text is a literal
(regular-expression characters are text), looked for inside words, case and
accents folded, and where it has a space any run of characters that are not
letters or digits may stand, as the index finds a piece across words; the passage and the marks are the
note's own text. They count, and compete for the best window, like words.

## API and what is left to wire

`passage_reader.dart`: `Future<PassageSet?> passagesInFile(path, needles)`,
null when there is no match or the note cannot be read.
`PassageSet` has `passages`, `count` (null: matches further on) and `atLeast`.

The row takes it as `SearchHitRow.passages`. The **count sits on the path's
own line**, at its right end, so the row is as tall as it was without it,
before and after the passages come (#1044); only a tap on the count, which
opens the other passages, makes a row taller. Whether they are open is the
list's to keep, as a lazy list drops the row's state when it scrolls away:
`passagesExpanded` and `onTogglePassages` (with neither, the row keeps it
itself). `search_excerpt.dart` still serves the contains scan.

The word excerpt call site (`SearchSource.excerpt`, `_wordExcerpt` in
`search_repo.dart`; `_excerptOf` in `search_screen.dart`) is not moved over
here, because the query parser is being rewritten on another branch: it
feeds the positive words and phrases as `PassageNeedle`s and passes the
future as `passages:`.

## Strings

`searchMatches(count)`, `searchMatchesAtLeast(count)` and
`searchMatchesFurther`. Languages with more
than two plural forms use a label with the number (`Dopasowania: 7`), as the
neighbouring counts do.
