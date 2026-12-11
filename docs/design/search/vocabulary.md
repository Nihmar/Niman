# Search from the index's vocabulary

The engine half of two issues of the search rework (#1511): **Contains**
answered from the terms the word index holds (#1504) and **"Did you mean…"**
(#1503). It is the code under `lib/src/search/vocab/`; the query compiler and
the search UI call it (wired in #1504, see
`docs/records/search-rework.md`). Nothing here changes the index: no new
table, no schema bump.

## The vocabulary

`notes_fts` is contentless (`content = ''`, `contentless_delete = 1`,
`unicode61 remove_diacritics 2`, `prefix = '2 3 4'`). FTS5 can list its
terms through `fts5vocab`, a virtual table over it. The engine makes one per
connection, as a temporary table, so the index file never sees it:

```sql
CREATE VIRTUAL TABLE IF NOT EXISTS temp.notes_vocab
  USING fts5vocab(main, 'notes_fts', 'row');
-- term, doc (notes holding it), cnt (occurrences)
```

### What the prototype showed

Measured with SQLite 3.54.1 (the build `sqlite3` 3.5.2 bundles), by
`test/unit/index_vocabulary_test.dart` and `test/perf/vocabulary_scale_test.dart`.

- **It works on the contentless index.** It lists the terms of the title and
  of the body, folded as the tokenizer folds them (`Résumé` is `resume`),
  counted by note. A note rewritten (`DELETE` then `INSERT`, as the indexer
  does) or deleted takes its terms off the counts, and a term no note holds
  any longer disappears from the list. The `prefix` lists are not terms.
- **It works on a read-only connection of its own**, while the app's
  connection has the file open for writing (WAL). The temporary table
  belongs to that connection; `sqlite_master` of the file is unchanged.
- **A term range is a range**: `term >= ? AND term < ?` is handed to the
  virtual table (the query plan shows an index number, not a bare scan).
- **A walk reads every posting list it passes.** `SELECT count(*)` costs as
  much as `SELECT sum(doc)`: the table counts a term's notes by reading its
  list. The cost is about 0.15 µs a term and 20–45 ns a posting (a
  posting costs more the larger the index: its list is further from the
  cache).

| Index (synthetic) | Terms | Postings | Full walk |
|---|---|---|---|
| 8,000 notes, 52 MB | 1.1 M | 1.9 M | 0.16 s |
| 30,000 notes, 190 MB | 4.2 M | 7.3 M | 0.8 s |
| **1,000,000 notes, 2.1 GB** | 5.0 M | 107 M | **5.0 s** |
| 20,000 notes, 300 terms (postings only) | 301 | 4.4 M | 0.09 s |

The 1 M-note index (`NIMAN_PERF_NOTES=1000000 NIMAN_PERF_OWN=4`, built in
8 minutes) has the vocabulary the issue estimates (5 M terms); it has
~107 postings a note, where a library of long notes has more, so a real one
is slower than this row. A walk of the whole vocabulary is **seconds** on a
desktop at that size, and more on a phone (not measured). That is why a
walk runs on an isolate that can be left behind, not on the index's
connection (see "Where it runs"), and why the engine avoids walking at all
where it can.

## Contains (#1504): `ContainsExpander`

`ContainsExpander(runner).expand(piece)` answers a `ContainsLookup`; its
`plan` is one of two things.

**`ContainsExpansion`** — the piece is answered from the terms:

| Piece | Terms looked up | Expression |
|---|---|---|
| `ell` | terms that contain it | `body : ("bello" OR "cellula" OR "hello")` |
| `lo wor` | terms that end in `lo` | `body : ("bello wor" * OR "hello wor" *)` |
| `lo wor ld` | the same, `wor` whole | `body : ("hello wor ld" * OR …)` |
| a piece no term holds | none | `expression == null`, `isEmpty`: no note |

Every term is quoted. The expression is a sub-expression for the compiler to
join with the rest of its query; it goes to `notes_fts MATCH` and is ranked
like any word search. A phrase is the suffix term followed, next word, by
the whole middle words, then a word that starts with the last: FTS5's
`"a b c" *` phrase prefix.

**`ContainsFallback(reason)`** — the notes are read instead (today's scan,
with its progress):

| Reason | When |
|---|---|
| `punctuation` | a character the index does not keep: `C++`, `a.b`, `a_b`, a tab, a newline, a non-breaking space |
| `spacing` | a space at either end of the piece, or two together |
| `empty` | nothing is left once folded |
| `tooManyWords` | more than 4 words |
| `shortPrefix` | across words and the last word has one letter (`lo w`): it would read the list of every term starting with it. A keystroke on the way to `lo wo` |
| `tooManyTerms` | more than `maxTerms` (default 500) terms hold it (`e`) |
| `unavailable` | the vocabulary could not be read (no word table, failed question) |
| `cancelled` | the lookup was cancelled (`cancel()`): **not** a reason to read the notes; the piece is no longer wanted |

"Characters the index keeps" are the tokenizer's own: letters, digits and
private-use characters. `index_token_chars.dart` says so conservatively
where SQLite's Unicode tables and Dart's differ, and
`test/unit/index_token_chars_test.dart` holds it to the tokenizer over the
first two planes: a character this takes for a letter is one SQLite does.

**Pieces are not trimmed**: a space at the end is part of the piece. The
compiler trims if it wants to.

### Which notes: equal to the disk scan, except where documented

`test/unit/contains_vocabulary_proof_test.dart` runs the vocabulary path and
`SearchRepo.searchContains` over the same fourteen notes (prose, accents,
code, numbers, CJK, other scripts, Markdown with frontmatter, every kind of
separator, a 250 KB note) for more than 300 pieces — every substring of one
to four letters of thirty words, the letters, the digits, upper case — and
requires the **same set of notes**, for every piece the vocabulary takes.
The expansion looks in the `body` column only: a note's title is its
frontmatter title or its file name, and a file name is not text the scan
reads (`ContainsColumns.all` includes it, by choice).

The two parts ways in three places, all deliberate, each pinned by a test:

1. **Marks and characters past the first plane.** The scan folds as
   `foldForSearch` does, the vocabulary as the index does (SQLite's
   `remove_diacritics 2`), and the two now agree on every letter: the scan's
   fold is built from `foldForIndex`, code unit by code unit, so `Việt` is
   `viet` to both, `Đ` stays `đ` as SQLite keeps it, and an excerpt marks what
   the index found. `test/unit/search_excerpt_test.dart` runs both folds over
   every code unit of the first plane and requires the same letter wherever the
   index's fold is one unit: **no precomposed letter of the first plane differs**.
   What differs is what cannot be folded one unit for one, because offsets in
   the folded text must stay the text's: the **25 combining accents** the index
   drops (the scan keeps them, lowercased) and the **40 Deseret capitals** past
   the first plane (the scan keeps them). So a decomposed `cafe\u0301` typed as
   a piece finds a composed `café` through the vocabulary and not through the
   scan. A difference in the vocabulary's favour: it finds more.
2. **Across words.** `lo wor` finds the words wherever two terms stand next
   to each other: `hello, world`, `hello\nworld`, `hello  world`,
   `hello-world`. The scan needs one space. A superset by design (it is what
   a person typing `lo wor` means), flagged `exact: false`. A caller that
   wants the scan's exact set re-checks those hits against the note, which it
   reads anyway for the excerpt.
3. **A token longer than 32 KiB** is cut by FTS5 (from its documentation,
   not tested here); a piece past the cut is not found. Not seen outside a
   base64 blob.

### The terms kept

The expander keeps the terms of the last piece it looked up for ten seconds.
A piece that holds it (`ello` after `ell`; `lo wor` after `lo wo`) holds
only terms the earlier one found, so it is answered from them: the first
keystroke is a walk, the rest of the word are not. Pieces that hit the cap
are not kept.

**Stale terms.** `invalidate()` forgets the kept terms, and nothing calls it
yet: a note saved in the ten seconds, with a new word that holds the piece,
is not in them. **The wiring must call it on the index's change signal** (the
indexer's notification that a note was written, renamed or deleted), and a
query that starts after one must not reuse the terms of the one before.

## "Did you mean…" (#1503): `WordSuggester`

`WordSuggester(runner).suggest(word)` answers a job of `Suggestion`s (term,
number of notes, edit distance): the terms of the vocabulary

- that start with the word's first letter and are at most `d` letters longer
  or shorter — one range of the term index, filtered by `length(term)`;
- within `d` edits of the word, `d = 1` up to five letters, `2` beyond,
  none under three: an edit is an insertion, a deletion, a substitution or
  a swap of neighbours (`recieve` → `receive` is one);
- the nearest first, then the one most notes hold, then alphabetical.

"Most frequent first" is the issue's wording; the nearest comes before it,
or a term of one note at one edit would sit below a common word at two. A
word that is itself a term is not suggested to itself. `minDocs` (default 1)
leaves out the terms few notes hold. A first letter mistyped is not
corrected: the range starts at it. Meant for a word search with zero or few
results once the typist has paused, not for every keystroke.

Measured (`test/perf/vocabulary_scale_test.dart`, this machine):

| Index | `recieve` → `receive` and six like it |
|---|---|
| 1.1 M terms | 30–90 ms |
| 4.2 M terms | 85–240 ms |
| 5.0 M terms, 107 M postings (1 M notes) | 330–460 ms |

## Where it runs

`VocabularyRunner` runs a `VocabularyRequest` and answers a
`VocabularyJob` (`result`, `cancel()`).

- **`IsolateVocabulary(indexFilePath)`** — an isolate per question, with its
  own read-only connection to the index file (`libraryIndexFile(path)` is
  the path). Not the index connection: that one takes a statement at a time
  and cannot stop one, so a walk of seconds would hold every search and
  every save behind it. The calling isolate sees none of the walk: the
  longest stretch it went without a turn of its event loop while the walk
  of the 1 M-note index ran was 17 ms, and a question costs 6–30 ms of spawn
  and open before any walk.
- **Cancelling** a job fails its `result` at once with `VocabularyCancelled`;
  the expander turns it into `ContainsFallback(cancelled)`, which a caller
  tells from every other fallback: a superseded lookup is dropped, not
  answered by reading the notes. The walk goes by slices of the term range
  (a letter or digit and the one after it, then each 256 code points of
  other scripts: 1,837 in all), and the isolate looks for the cancellation
  after each and gives the event loop a turn every 32, closing its
  connection as it ends. A statement that returns no row cannot be
  interrupted, so the longest slice is how soon a walk can stop: 6 ms on 1.1 M
  terms, 20 ms on 4.2 M, 110 ms on the 1 M-note index. Inside a slice, a walk that returns rows looks again every
  4096 of them. The slicing costs a fixed 0.1–0.2 s per walk on a large index.
  The isolate is not killed: a killed isolate leaves its connection open
  until the process ends.
- **`InlineVocabulary(db)`** — the same on the calling isolate, from a
  connection the caller owns: for tests, or a caller already off the UI
  isolate.

The vocabulary is read at the moment of the question: a note saved a moment
before is in it (the index connection writes before the question is asked).

## Cost, in short

| | Cost |
|---|---|
| a piece that hits the cap (`e`, `ba`) | a few ms: the walk stops at the 501st term |
| a piece in few terms, or none | a whole walk: 0.4 s on 1.1 M terms, 1.4 s on 4.2 M, **5.6 s on the 1 M-note index** (5 M terms, 107 M postings) |
| a piece typed on from the last | none: answered from the terms kept |
| a suggestion | one letter's range: 30–240 ms, 330–460 ms on the 1 M-note index |
| the calling isolate | nothing measurable (stalls of 3–17 ms, noise) |

The whole-walk cost of a rare piece grows with the library: 5.6 s at a million
notes, on a desktop. The wiring should show the same kind of progress the
disk scan has while it runs, and may start the disk scan at once and take
the vocabulary's answer if it comes first. Past a size the walk is too slow
to be the answer, and a term table (below) makes it proportional to the
matches.

## If the walk is too slow: a term table (not built)

The walk is proportional to the vocabulary and to its postings. A **persistent
table of the distinct terms** would make a Contains piece proportional to the
terms that hold it. It needs **no schema bump**: `lib/src/db/stem_trigrams.dart`
is the precedent, a trigram FTS5 table that is not a drift table, created with
`CREATE … IF NOT EXISTS`, kept in step by its writers, and filled behind the
tree on a file from before it (`ensureStemTrigrams`), a reader answering
without it until then. The term table would do the same:

- **Shape.** `vocab_terms(id INTEGER PRIMARY KEY, term TEXT UNIQUE)` and a
  contentless trigram index over it,
  `vocab_trigrams USING fts5(term, content = '', contentless_delete = 1,
  tokenize = 'trigram')`, `rowid = vocab_terms.id`. A piece of three letters or
  more is `vocab_trigrams MATCH '"ell"' LIMIT 501`, the terms checked with
  `instr`/suffix; shorter pieces keep walking (they reach the cap at once).
  The unique index on `term` is also the range the suggestions read, with no
  posting list to read: a letter's range is a b-tree range.
- **Who keeps it in step.** Not a trigger: `fts5vocab` is a virtual table and
  cannot carry one, and a trigger cannot see the terms of `notes_fts`, which
  is contentless. The writer is the indexer's: `IndexContentStore._writeContentRow`
  already holds the note's text for the `notes_fts` insert, and the content is
  parsed on an isolate (`NoteContent`). That isolate would also cut the text
  into terms — `foldForIndex` and `isIndexTokenChar`, both held to the
  tokenizer by tests — and the writer would `INSERT OR IGNORE` the terms the
  note has that the table lacks, and their trigram rows.
- **Deletes.** A term is not removed when its notes go: a term no note holds
  expands to an extra, harmless `OR` operand (it matches nothing), and counts
  toward the cap. A full scan compacts the table (empty it, refill from
  `fts5vocab`), where it already reclaims space (`incremental_vacuum`).
- **Older files.** Created empty, filled behind the tree by one walk of the
  vocabulary in slices (`INSERT … SELECT term FROM notes_vocab`), the cost of
  one rare piece. Until it is filled (a flag row, as `ensureStemTrigrams` has
  its check), the expander keeps walking.
- **Cost.** One more pass over a note's text at index time, off the UI
  isolate, and the table: about the size of the vocabulary's terms plus their
  trigrams (the order of 100 MB at 5 M terms; not measured).

**The bar at which it becomes necessary.** A rare piece is a whole walk, 0.4 s
at 1.1 M terms, 1.4 s at 4.2 M, 5.6 s on the 1 M-note index, and a phone is
3–5× slower (not measured). The proposed bar: **when a rare piece's walk
passes 2 s on the desktop reference** (`NIMAN_PERF=1`, about 4 M terms or 20 M
postings — a library of some 200,000 notes), the table is needed. Below it
the walk is a few hundred milliseconds, cancellable and off the UI isolate,
and the table would cost more than it saves. The 1 M-note index is past the
bar: a library that size should not rely on the walk.

**When.** The table lands with **phase 2 (#1507–#1509)**, not before. The
indexer has to know which terms a note adds, and for that it needs the Dart
mirror of the tokenizer that phase builds (the weighted columns, the stems
and the CJK words each change what a term is); a mirror written for this
alone would be written twice. **Until then**, a library past the bar meets the
walk, and the wiring must make it bearable: the automatic Contains retry on
zero results (an owner decision) shows its progress (an indeterminate bar,
the disk scan's own wording) and is stoppable (`ContainsLookup.cancel()`,
which a new keystroke or a Stop does, and which stops the walk within a
slice). A caller may also choose by the library's note count.

## Wiring it (for the query compiler)

```dart
final runner = IsolateVocabulary((await libraryIndexFile(root)).path);
final contains = ContainsExpander(runner);

final lookup = contains.expand(piece);       // cancel() when the piece changes
final plan = await lookup.plan;
switch (plan) {
  case ContainsExpansion(:final expression?): /* AND it into the MATCH */
  case ContainsExpansion():                   /* isEmpty: no note */
  case ContainsFallback(reason: ContainsFallbackReason.cancelled):
    /* superseded: drop it, read nothing */
  case ContainsFallback():                    /* the disk scan */
}

final suggestions = await WordSuggester(runner).suggest('recieve').result;
```

Call `contains.invalidate()` when the index has changed. Contains with the
`abc` toggle on keeps today's scan; a word search with zero results retries
inside words by itself and says so (owner decision), which is this engine's
`expand` on each word.
