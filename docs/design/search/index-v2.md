# Search index v2 — weighted columns, word stems, CJK (#1507, #1508, #1509)

Phase 2 of the search rework (#1511) changes the shape of the word index once,
so the index is rebuilt once: one schema bump (`IndexDatabase.schemaVersion`
13 → 14, whose `onUpgrade` drops every table and lets the next full scan fill
them). This page is the design, and says at each part whether it is built:

- **Built, #1507:** the five weighted columns of `notes_fts`, the weights in
  one place (`lib/src/db/notes_fts.dart`), every reader of the table.
- **Built, #1508:** the stem table, the stems written with each note, the
  query side (the forms of each word, exact first), the passages and the open
  of a hit at the form found, the pass that makes the stems again when the
  library's languages change. What was measured and decided is in
  [the record](../../records/search-rework.md#word-forms-1508).
- **Built, #1509:** the CJK bigrams in the five columns, the query side
  (`word_expression.dart`), the one-character word, the passages that mark a
  word inside a sentence, Contains for a CJK piece, and every other reader of
  the index. See [the record](../../records/search-rework.md#chinese-japanese-and-korean-words-1509).

What exists in `lib/src/search/tokens/`, each held by tests to SQLite itself:

| File | What | Held to |
|---|---|---|
| `unicode61_tokens.dart` (+ `unicode61_ranges.dart`) | The tokens `unicode61 remove_diacritics 2` makes of a text, in Dart | a real FTS5 table, every code point and 3000 random mixes |
| `snowball_*.dart`, `stem_language.dart` | Snowball stemmers: Italian, English (Porter2), French, German, Spanish, Portuguese, ported from `algorithms/*.sbl` | the official vocabularies, 197 175 words, 100 % |
| `stemmed_tokens.dart` | The stems of a text, as terms of the index | the tokenizer (a stem is one term of it) |
| `cjk_bigrams.dart` | Overlapping bigrams for Han, kana and hangul, both sides | a real FTS5 table, every substring of random runs |

## The index

Two tables, one row per note in each (`rowid` = `notes.id`), both contentless
with deletable rows, as `notes_fts` is today:

```sql
-- the words as written: weighted columns (#1507)
CREATE VIRTUAL TABLE notes_fts USING fts5(
  title, aliases, headings, tags, body,
  content = '', contentless_delete = 1,
  tokenize = 'unicode61 remove_diacritics 2', prefix = '2 3 4');

-- the stems of the words, where they differ from the word (#1508)
CREATE VIRTUAL TABLE stems_fts USING fts5(
  title_stem, headings_stem, body_stem,
  content = '', contentless_delete = 1,
  tokenize = 'unicode61 remove_diacritics 2');
```

`notes_fts` keeps its tokenizer and its prefix indexes; it only splits its
words into columns, so a word in a title weighs more than the same word in the
body. `stems_fts` is a second table because the stem columns are the costly
part of the index and do not need what makes it costly: no prefix index (a stem
is looked up whole), and only the stems that differ from their word. It keeps
`detail = full` (the default), so `bm25` ranks its hits. A quoted phrase is
exact and is asked of `notes_fts` alone, so the stem columns never serve one.
The size comparison that leads to this shape is below.

**Decided by the owner on 2026-12-11:** this shape, a separate stem table
holding only the stems that differ from the word, with `detail = full`: +31 %
on the index (table below), with real `bm25` for the stem hits, and the exact
word still first.

### Weights

`bm25(notes_fts, 10, 8, 4, 3, 1)`:

| Column | Holds | Weight |
|---|---|---|
| `title` | the search title (frontmatter `title`, else the file name) | 10 |
| `aliases` | the frontmatter aliases | 8 |
| `headings` | the text of the note's headings | 4 |
| `tags` | frontmatter and inline tags, as words (`#a/b` is `a`, `b`) | 3 |
| `body` | the note's text, as today (headings included) | 1 |
| `title_stem` | the stems of `title` | 4 |
| `headings_stem` | the stems of `headings` | 1.5 |
| `body_stem` | the stems of `body` | 0.4 |

The three stem weights are two fifths of their exact column's. Aliases and tags
have no stem column: they are names, not prose. Headings stay in `body` too
(the text is the text), which costs the words of the headings once more:
negligible next to the body.

### Exact first, and how the two scores meet

**As built.** By relevance the exact statement is phase 1's, unchanged. Only
when it gives fewer notes than the limit are the forms asked, and then for the
notes it did not give; that second statement fills what is left of the limit.
Exact is first because it is a statement of its own and not a sort key: every
note that holds the words as written is before every note that holds a form of
one of them, whatever the weights say.

The second statement is the sets of rowids described under *The query side*,
and scores the first 20 000 of them in rowid order with the sum of the two
tables' weighted `bm25`, then the same signals as the exact ones (recency,
links):

```sql
WITH candidates AS MATERIALIZED (
       SELECT notes.id AS id FROM (…the sets…) AS found
       CROSS JOIN notes ON notes.id = found.id
       WHERE 1 AND notes.id NOT IN (…the notes given…) …filters…
       ORDER BY notes.id LIMIT 20000),
     exact AS MATERIALIZED (SELECT rowid AS id, bm25(notes_fts, 10, 8, 4, 3, 1) AS s
       FROM notes_fts WHERE notes_fts MATCH :exactOr
       AND rowid <= (SELECT max(id) FROM candidates)
       AND +rowid IN (SELECT id FROM candidates)),
     stemmed AS MATERIALIZED (SELECT rowid AS id, bm25(stems_fts, 4, 1.5, 0.4) AS s
       FROM stems_fts WHERE stems_fts MATCH :stemOr
       AND rowid <= (SELECT max(id) FROM candidates)
       AND +rowid IN (SELECT id FROM candidates))
SELECT candidates.id, COALESCE(exact.s, 0) + COALESCE(stemmed.s, 0) AS score
FROM candidates LEFT JOIN exact … LEFT JOIN stemmed … ORDER BY score LIMIT :n
```

By last modified or by name every match counts and nothing is "first": the
notes that hold a word as written are among the notes of its forms, so one
statement over the sets, ordered, is the answer.

*The sketch this replaced* was one statement over the two tables with an
`(e.id IS NULL)` sort key; the form built costs less (the first statement stops
when the limit is full) and answers by sets, which the sketch could not for a
query of several words. `test/unit/index_v2_ranking_test.dart` still pins the
orders of the weights on a small corpus (exact in the title, exact in the body,
stem in the title, stem in the body: `[3, 1, 4, 2]`).

The stem part is a real `bm25` because the table keeps `detail = full`. (With
`detail = column`, which would be 14 points smaller, SQLite's `bm25()` is 0 for
every row, and the stem hits would have to be ordered by the column they are in;
`test/unit/index_v2_ranking_test.dart` pins that finding too, and the shape was
not chosen.)

## Stems

### Which language

A note is stemmed **in its own `lang:`** when it has one (`noteLanguage`,
#1470/#1476), else **in the library's spellcheck languages** (the
dictionaries chosen in Settings, `EditorSpellCheck`, mapped with
`StemLanguage.fromTag`: `it_IT` is Italian). A library with two languages and
a note with no `lang:` gets the stems of each word in both, **and a stem the
two languages share is written once** (a bilingual library's term frequencies
do not double). A language with no stemmer (Japanese, Russian…) adds nothing:
its notes are found by the exact columns.

The **query** is stemmed in every language the library has, OR-ed: the
library's spellcheck languages together with the `lang:` values of its notes
(one `SELECT DISTINCT` over the frontmatter fields, cached), so an English note
in an Italian library is found by its stems too. A stem the languages share is
asked once.

### Only the stems that differ

A word that is its own stem (`di`, `che`, `oggi`) is not written to `stems_fts`:
the exact columns hold it. The query therefore asks the exact columns for the
word **and its stem**, and the stem table for the stem:

```
exact : (Q OR S)      stems : S        with Q the word, S its stem
```

so `running` (stem `run`) finds a note that holds `run`, through the exact
column, and a note that holds `runs`, through the stem table. A note found by
the full table of stems is found by this one too (`index_v2_ranking_test`
checks it on 400 random notes); a note that holds the stem itself as a word is
found as well, which the full table would miss when the stem is not its own
stem. About 57 % of the tokens of Italian prose are not their stem (measured on
a text with the 50 commonest words as 40 % of its tokens); an inflected
vocabulary alone gives 90 %.

### The order of folding and stemming

Snowball's rules are written for a lower-case word **with its accents**
(Italian `-à` and `-a`, French `-ée` and `-ee`, German `ü` are different
endings), and the index folds the accents (`remove_diacritics 2`). So a word
is stemmed first, lowered and accented as the text has it, and the **stem is
folded after** (`stemTerm`). Measured on the official vocabularies: stemming
the folded word instead would give `donnee` → `donne` where `donnée` → `don`,
`también` → `tambi` where the stem is `tambien`. Folding after also makes the
stem a term the index's own tokenizer yields, so the query side can quote it
as it quotes any word. A word written with a combining accent is stemmed
without the marks the fold drops (`isAccentMark`); any other combining mark is
a separator of SQLite's tokenizer, so it never lies inside a word.

### Cost of stemming

Measured with `test/perf/stem_throughput_test.dart` (8 MB of words per
language, the JIT VM `flutter test` runs, a desktop CPU, 2026-12-11):

| Language | Tokens alone | Tokens + stems | Words/s |
|---|---|---|---|
| Italian | 78 MB/s | 10.8 MB/s | 1.24 M |
| English | 131 MB/s | 11.9 MB/s | 1.53 M |
| French | 66 MB/s | 9.0 MB/s | 1.03 M |
| German | 43 MB/s | 8.6 MB/s | 0.85 M |
| Spanish | 63 MB/s | 9.1 MB/s | 1.00 M |
| Portuguese | 81 MB/s | 10.3 MB/s | 1.20 M |

(The words are the vocabularies' own, longer than running text's, so this
errs slow.) The **247 MB note**: 247 MB is about 40 M words of prose, so
stemming it is **~25–45 s in the JIT**, once per language, and an AOT build
is typically two to three times quicker (not measured here). Today the
first index of that note is about eleven seconds (`huge-notes.md`, AOT), 2.7 s
of them the FTS insert; stems would roughly quadruple it. **Decision proposed:**
a note whose text is over a bound (8 MB, a constant) gets no stem row, only the
exact columns. It stays searchable by its words, which is the case that matters
for a 247 MB note, and the bound keeps the first index of a stress note where
it is.

## CJK

### What happens today (pinned in `test/unit/cjk_search_test.dart`)

`unicode61` reads Han, kana and hangul as letters, so `今日は天気がいいです`
is **one token**; a word inside it is found only as the start of the
sentence (`"今日は"*` finds it, `"天気"` and `"天気"*` do not). Hangul is
written with spaces, so each word is a token, with its particles in it, and
a word is found only as a prefix of one (`"문장"*` finds `문장입니다`).
The issue's second claim is **partly refuted**: the 2-character minimum is not
FTS5's (a one-character prefix is answered) but `canSearchQuery`'s, a floor
for Latin letters kept for cost. It is lifted for a CJK character (built): the
rule, the word being typed, the Contains piece, the wikilink finder's text and
the line *Type at least 2 characters* all agree.

### Bigrams, inline, in the exact columns

A run of CJK characters is replaced, before the column is written, by its
**overlapping bigrams, space-separated, and the run's last character as a token
of its own** (`cjkIndexText`): `今日は天気` is `今日 日は は天 天気 気`; a run of
one character is itself; the Latin letters beside a run are kept apart from it
(`iPhone15手机` is `iPhone15`, `手机`, `机`). Text with no CJK is returned as
it came (a scan of its code units tells). The bigrams go **in the same columns
as the words** (`title`, `aliases`, `headings`, `tags`, `body`), with those
columns' weights, not in a column of their own, because:

- a separate bigram column would need its own copy of every weight (a CJK
  title is a title) and every mixed note would be written in two;
- phrases and proximity work across scripts, positions being the same;
- with the run cut, no sentence-long term is left in the vocabulary.

There is **no CJK stem**: the stem pipeline skips a token with CJK characters,
and the stem table holds the Latin-script stems only.

The trailing unigram is there for one reason: every character of a run is then
either the start of a bigram or that last token, so a character typed alone is
found wherever it stands in a word (`中` is found in `日本中`, where no bigram
starts with it). It costs one token per run, not one per character, and it
parts one run from the next in the positions (below).

### The query

`cjkQueryRuns` splits a typed word into CJK runs and the rest; each run
compiles by its length:

| Run | Expression | Finds |
|---|---|---|
| 1 character `天` | `"天"*` | the notes where 天 starts a bigram or is a run's last character: everywhere it occurs |
| 2 characters `天気` | `"天気"` | the bigram |
| 3 or more `天気予報` | `"天気 気予 予報"` | the characters in that order (a phrase of bigrams) |

A phrase **cannot join the end of one run to the start of the next** across
punctuation: FTS5 counts token positions and ignores punctuation, as it does
between Latin words, but the trailing token sits between the two runs, so
`天気、気予` does not hold `天気予` (pinned in the test).

**As built**, `wordMatch` (`lib/src/search/query/word_expression.dart`) is the
one place a typed word becomes an expression, for the search, its `NEAR`, its
exclusions, the replace's candidates and the wikilink finder:

- a word with CJK runs asks each run as the table says and each Latin piece as a
  word (the last one a prefix while it is typed), the pieces AND-ed; a piece of
  punctuation between them is nothing;
- a **quoted phrase** is one phrase of the index's tokens, so that its words
  stay next to each other: a run is its bigrams and, when the phrase goes on
  after it, its last character, which the index writes after every run
  (`"手机 机 iPhone"`); a run that ends the phrase is its bigrams alone, found
  wherever it stands, and one character there is a prefix;
- **Contains** (`vocab/contains_cjk.dart`): a piece that is one run, of any
  length, is its bigrams (`CjkRun.match`), which finds the notes the scan finds;
  a piece with anything else beside the run — a letter, a space — is in no term
  or bigram and reads the notes (`ContainsFallbackReason.cjk`). The vocabulary
  is not asked for CJK, where a term is two characters at most and a piece of
  three would match none;
- **passages** (`passage_matcher.dart`): a needle that starts or ends in a CJK
  character has no word boundary there, so the word is marked inside the
  sentence, as the index finds it; Hangul is written with spaces and is cut the
  same way;
- **unlinked mentions** (`unlinked_mentions.dart`): the candidates come from the
  same phrase, and a name is found inside a sentence (no boundary asked beside a
  CJK character of the name), from two characters instead of three;
- **replace** (`ftsPhraseOf`): the candidates are the notes that hold the term
  anywhere; *Words* mode still means whole words on disk, so a term inside a
  sentence is for *Contains* to rewrite;
- **"Did you mean…"** asks for no CJK word (`SearchSuggestions`,
  `SearchRepo.suggest`), the terms near it being bigrams;
- the text of a note of more than `maxBigramBytes` (32 MB) keeps each run as the
  one token the tokenizer reads: the bigrams of a text are three times its
  length, and a string that size is not built. Such a note is found by the CJK
  words of its title, aliases, headings and tags, which are cut as any other's.

### Cost

`test/perf/index_v2_size_test.dart`, 1000 synthetic notes of 2.07 M
characters (words of 2 to 4 characters, Zipf-like): the raw text as one token a
run is 10.9 MB; the bigrams with the trailing token are **19.2 MB** (9.7 bytes a
character, against 5.5), cut in 0.25 s. The trailing token adds **0.5 %** to the
file (19.1 → 19.2 MB) and 1.1 % to the terms (159 806 → 161 518). The raw figure
is the cost of an index that finds nothing inside a sentence; the comparison is
with a Latin text, 1.9 bytes of index to the byte.

## The query side

A typed word is asked of the two tables: the exact one for the word and its
stems (a note may hold the stem itself as a word), the stem table for the
stems. For `corrono casa` in a library of Italian and English (the Italian
stems `corr` and `cas`, the English ones `corrono` and `casa`), per word:

```
notes_fts :  ("corrono" OR "corr")        stems_fts :  "corr" OR "corrono"
notes_fts :  ("casa"* OR "cas")           stems_fts :  "cas" OR "casa"
```

The notes of a word are the union of the rowids its two matches give, and a
query's notes are the words' sets intersected: **full-text cannot AND across two
tables in one `MATCH`, so the answer is sets of rowids**, one compound select
(`stem_queries.dart`): `SELECT id FROM (word 1: exact UNION stems) INTERSECT
SELECT id FROM (word 2 …)`, the terms with no stem of a branch (a phrase, a
number) in one `MATCH` of the exact table, the alternatives of an `OR` united.
The sets come off the indexes in rowid order and the compound select is a
merge. Asked note by note — `id IN (set)` for each word after the first, which
asks the full-text table once for each row of the first set — it takes seconds
at 200 000 notes and is not an option (numbers in the record).

- The **last word** keeps its `*` on the exact columns (type as you grow) and
  is stemmed whole in the stem table, without one: the stem of a half-typed
  word means nothing, and its exact prefix already finds the forms that start
  with it.
- A stem equal in several languages is asked once; a stem equal to the word is
  left out of the exact table's `OR` and still asked of the stem table.
- A **quoted phrase** and an **exclusion** are exact: `notes_fts` alone, the
  stem table has no positions. They do not find another form of the words.
- A word is stemmed when it is one token with no CJK character, not a number,
  and no longer than 64 code units.
- A CJK run is searched in the exact columns alone, by the table above, and
  AND-ed with the rest of the word (#1509).
- A note with no stem row (over 8 MB, or a language with no stemmer) loses only
  the stem hits.
- The replace, the retry inside words and Contains are compiled with no stems.

## Why `note_anchors_fts` stays separate

It looks mergeable: its `headings` column is the same words as the new
`headings` column, a row per note, the same tokenizer. It stays apart because:

1. **Its access pattern is another.** `[[##term` and `[[^^term` are prefix
   queries on headings and block ids, cut to `candidateNotes` (200), ranked by
   `bm25` there, then read by key from `note_headings` and `note_blocks`. A
   prefix query on a column of a big table still reads, for each term, its
   whole doclist: the body's hits of `the*` too, whatever the column filter
   says. In a table of its own the doclist holds headings only, and the
   suggester's cost is bounded by the headings of the library, not by its
   text.
2. **It has a column the new table has not**: `blocks` (block ids and their
   first words) has no weight or meaning in a search over notes.
3. **Its writes are another path** (`_writeAnchors`, the heading and block
   rows are rewritten with the anchors) and its ranking is tuned by itself;
   merging couples two features' write paths and their `bm25` normalization.

The price is the headings' words twice in the file, small: headings are a
few percent of a note's words.

## Size and time

Measured with `test/perf/index_v2_size_test.dart`: 2000 synthetic Italian
notes (650 words each, 8.7 MB of text; 40 % of the tokens are the 50 commonest
words, the rest drawn from the Snowball vocabulary with Zipf-like frequencies),
written to a SQLite file with the tables as the index declares them. The
numbers are **ratios to read, not sizes to promise**: a real library's
vocabulary and repetition differ, and it is to be measured again on the
1M-note stress library when the index is wired. Insert times are one run, JIT,
±15 %.

Today's `notes_fts(title, body)` is 16.6 MB; split into the five columns it is
**16.8 MB** (+1 %: the same words), and that is the base of the table.

| Shape of the stems | exact | stems | total | over base | extra insert |
|---|---|---|---|---|---|
| none | 16.8 | – | 16.8 MB | – | – |
| `body_stem` only, in `notes_fts` | 26.6 | – | 26.6 MB | +59 % | +476 ms |
| the three stem columns, in `notes_fts` | 26.8 | – | 26.8 MB | +60 % | +497 ms |
| **(a)** only differing stems, in `notes_fts` | 24.3 | – | 24.3 MB | +45 % | +372 ms |
| **(b)** all stems, own table, no prefix, `detail = full` | 16.8 | 8.2 | 25.0 MB | +49 % | +153 ms |
| **(b)** all stems, own table, `detail = column` | 16.8 | 3.6 | 20.4 MB | +22 % | +102 ms |
| **(a)+(b)** differing, own table, `detail = full` (**decided**) | 16.8 | 5.3 | **22.0 MB** | **+31 %** | +94 ms |
| **(a)+(b)** differing, own table, `detail = column` | 16.8 | 2.8 | 19.6 MB | +17 % | +69 ms |

Stemming the three columns of the 2000 notes took 0.9 s (the JIT), on top of
the insert; 57 % of the body tokens differ from their stem. Reading:

- **Five columns cost nothing**: the same words, split.
- **The prefix indexes are the cost.** The word index is 1.9 bytes per byte of
  text, most of it the `prefix = '2 3 4'` lists, and in `notes_fts` the stem
  columns get them too. A stem is looked up whole, so a table of its own with no
  prefix index drops +60 % to +49 %.
- **`detail = column`** drops the positions and, with them, `bm25`: +22 % for
  all stems; **writing only the stems that differ** takes a further 5 points
  off, whichever the detail.
- **Insert**: the stem table is written in a fifth of the time the stem columns
  take inside `notes_fts`.

### The shape

**(a)+(b) with `detail = full`: +31 % on the index** (22.0 MB for the 16.8 MB
of five columns), against +60 % for the stem columns in `notes_fts`; the owner's
decision of 2026-12-11. What it gives up, and why it is little:

- phrases over stems: a quoted phrase is exact by definition, so the stem table
  is never asked one (its positions are the price of `bm25`, 14 points over
  `detail = column`);
- the stems of a word that is its own stem: the exact columns hold it, and the
  query asks them for the stem too.

### The one-time rescan of a million notes

A schema bump wipes the index file and the next full scan fills it: the
existing streamed scan (`index-reconcile.md`), with its progress in the
tree's footer, the library usable meanwhile as it is on any first open. What
phase 2 adds to it is the stems, the bigrams and a heavier insert. From the
rates above, for a library of **a million notes of 2 KB each (2 GB of
text)**, per language of stems, with the recommended shape:

| Part | Added to the scan |
|---|---|
| FTS insert of the exact columns | unchanged in order of magnitude (five columns instead of two; ~63 ms a MB, ≈ 2 min) |
| FTS insert of the stem table | +11 ms a MB, ≈ **+22 s** (+1.9 min if the stems sat in `notes_fts`) |
| Stemming | ~0.1 s a MB, ≈ **+3.5 min** in the JIT (~+1.5 min AOT, estimated) |
| CJK bigrams | 0.12 s a million characters of CJK, nothing for the rest (a scan of code units) |
| File | the exact index today × 1.31 (× 1.60 with the stems in `notes_fts`) |

So **a few minutes on top of a scan whose reads and parses are the larger
part**, once, and again only when the languages in effect change (the stems of
a note with no `lang:` depend on the library's, and a contentless table cannot
rewrite one column: the note is read again). A change of the library's
languages makes the stems again by itself, in the background (built, #1508);
the stemmers' algorithm changing is another schema bump.

## What wiring needs

- **Done in #1507.** `createNotesFts` (`lib/src/db/notes_fts.dart`), the insert
  of `IndexContentStore._writeContentRow` (five columns, made on the read
  isolate by `IndexColumns`), `schemaVersion` 14. The two `bm25` calls — the
  search's and the unlinked mentions' — were positional and took the old
  weights; both now read `notesBm25`, and a test fails a `bm25(` literal
  anywhere else in `lib/`. `note_finder`'s `title : (…)` filter keeps its
  meaning; `replace.dart` matches without ranking and never reads a column.
- **Done in #1508.** `stems_fts` and the `index_state` table (`notes_fts.dart`,
  `stem_state.dart`), the stems made where the note is parsed
  (`IndexColumns`, `differingStemText`), the library's languages
  (`stem_languages.dart`, `LibraryIndexPasses`), the query compiler and the
  ranking (`stem_queries.dart`, `stemmed_notes.dart`), the passages
  (`passage_matcher.dart`) and `SearchPassageReads.openTerms`, the pass
  (`index_restem.dart`).
- The query compiler emits the expressions above; `canSearchQuery`'s
  two-character floor learns that one CJK character is a word (#1509).
- **Done in #1509.** `IndexColumns` cuts the five columns; `wordMatch` and
  `phraseMatch`; `canSearchQuery`, `endsInTinyPrefix` and `NoteFinder` take one
  CJK character; Contains answers a CJK piece by its bigrams, never by the
  vocabulary, whose `instr(term, piece)` would match none for three characters.
- Tests: the exact-before-stem order and Italian and English forms meeting are
  in `test/unit/search_stems_test.dart` (#1508); a CJK note found by a word
  inside a sentence, and every reader of the index on CJK names and text, in
  `test/unit/search_cjk_index_test.dart` (#1509); the text each column is fed
  against `unicode61` itself in `test/unit/cjk_search_test.dart`.
- **A task table for `has:task` (#1529).** The new query language's `has:task`
  needs rows to ask; it should land with this schema bump, so a library is
  rescanned once and not twice.
- A record in `docs/records/` with the measured numbers of the wired index
  (the 1M-note library and the 247 MB note).

## Open points

- The size bound for stems stays at 8 MB of file (bytes): the stress note is
  found by its words.
- The rescan after a change of languages is automatic, in the background,
  resumable (`index_restem.dart`, `stem_state.dart`); no dialog. It reads every
  note again and takes about 2.7 ms a note on the measuring machine, a lighter
  read for it is the way to shorten it.
