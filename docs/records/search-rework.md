# Search rework (#1511, phase 1: #1502)

What the search could not do, what was decided, and what was measured for
its first phase — one query language with filters that combine. The design
is [docs/design/search](../design/search/README.md); this is the record
behind it, written 2026-12-11 with the first phase's code.

## The limits that started it

A review of `lib/src/search` and the index found these, in the order the
owner's report ranked them:

- four modes that exclude each other: words, Contains, a lone `#tag`, a lone
  `key = value` — `#work meeting` was a word search for *work* and *meeting*;
- no phrases, no NOT, no OR: every token was quoted on purpose
  (`buildFtsQuery`), so FTS5's own operators were out of reach;
- a syntax nobody discovers: the tag and field searches were two lines in the
  documentation;
- Contains reads the disk; no typo tolerance; no word stems; CJK words not
  found inside sentences; ranking on title and body only; the first match as
  the excerpt; books and PDFs not searchable from the library.

Phase 1 is the first three (#1502) and the three after it that need no new
index (#1503–#1506). The rest are phases 2 and 3 of the plan.

## Decisions

The owner's, taken before the design (2026-12-11):

| Question | Decided |
|---|---|
| `status:draft` beside `status = draft`? | both, the same filter; chips show `status:draft` |
| `in:` or `path:`? | `in:`, with `path:` a silent synonym |
| `OR` only, or `|` too? | uppercase `OR` only; `|` stays text |
| Contains: a switch, or automatic? | the abc switch stays; Contains applies to the word part of the query. A word search with no result retrying inside words is a later change |
| #1462 (folder scope, sort, saved searches) | rebuilt on this grammar, later on the same branch: `in:` and *Search in this folder* are one thing, a saved search is the query text |
| Semantic search | out |

Taken while building it:

- **`OR` is looser than the space** (as FTS5's own), not tighter (as a web
  search's): `sea hotel OR mountain hut` is two alternatives of two words each.
  No parentheses: they are text, and a grammar one could not nest is a grammar
  that cannot be misread.
- **Filters and exclusions are global.** They apply to the whole query, not
  to the alternative they sit beside. Filters joined by `OR` are
  alternatives of each other; an `OR` between a word and a filter means
  nothing.
- **A tag is exact**, as the tag search of the Tags screen has always been
  (`notesWithTag`): `#work` is not `#work/plans`.
- **`has:task` is deferred.** Nothing in the index says that a note has an
  open task: the checkboxes are lines of text and the word index drops the
  punctuation they are written with. A scan of the notes to answer it is what
  this rework removes, not adds. It is literal text, like any `has:` of an
  unknown value — the user documentation and the `?` help say it is not
  available yet — and the only filter of the owner's table that is not here.
  The owner deferred it to #1529: a task table in the index, which lands with
  the phase-2 schema bump (an index change, so not a phase-1 one).
- **`has:link` is a resolved link.** `note_links` has an edge for a link or an
  embed to a note the library has; an external address and a link to a note
  that is not there have none. The filter says what the index knows.
- **`type:` is the `type` frontmatter field.** Every note kind
  (`lib/src/ui/kinds/`: kanban, flashcard, slides, audio, list,
  shopping-list) is the `type:` line of the note's frontmatter, which
  `frontmatter_fields` indexes; `type:` is the one `name:` that is a filter
  whatever keys the library has.
- **`name:value` is a field filter only for a key the library has** (review,
  2026-12-11). Taking every unknown `word:value` for a field turned
  `error:404`, `re:budget`, `ratio:3`, `TODO:fix` and `c:\temp` into
  conditions that found nothing. The keys are a skip scan of
  `fields_key_value` — the next key past the last, one entry per key: 2 ms at
  a million notes, where `SELECT DISTINCT key` reads every field — read when
  the search opens and again after the index changes, at most every two
  seconds. `key = value` stays the explicit form for any key.
- **An `OR` between a word and a filter is the word `OR`.** A union of the
  `MATCH` and the filter's rowids is one statement and uses indexes, but the
  notes that only the filter names have no bm25 to be ranked by, and the
  ranked query's cap and the paging of a list would each need a second form.
  It is kept as text, and the `?` says so.
- **`in:` finds the folder in any case, accents too.** The folder rows
  (`is_dir = 1`, through `notes_dir_path`: a few thousand at a million notes)
  are read and compared with the typed folder as the word index folds words
  (`foldForIndex`), and the range is taken on the real path. `COLLATE NOCASE`
  was the first form and folds ASCII only: `in:été` did not find `Été`.
  Case and accents in the middle of a path are told apart as little as at its
  start.
- **A word left out is asked of the word index once per statement.** The
  first form was `NOT EXISTS (… notes_fts MATCH ? AND notes_fts.rowid =
  notes.id)`, note by note, so that a page reads as far as it fills (the index
  honours the rowid: `INDEX 0:=M2`); the one before it read the whole list
  into memory for a Contains scan or a replace. Measured, one page of 500 at a
  million notes, on the synthetic index:

  | the left-out word is in | note by note | `NOT IN` (a set) |
  |---|---|---|
  | a thousandth of the notes (`-word7`) | 16 ms | 2 ms |
  | 60 % of them (`-context`) | 32 ms | 75 ms |
  | all of them (`-alpha`) | 30 891 ms | 307 ms |

  Note by note a word in every note reads every note to say that none passes,
  one lookup each, and holds the index connection — every search and every
  index write waits — for 31 s. As a set the index gives the word's notes in
  one pass and each note is a probe of about a microsecond; the cost is
  the word's notes, once per page, never more than 0.3 s here. A choice per
  query from the word's note count (`fts5vocab`, a `term = ?` lookup) was
  built and measured to pick between them; the set is as good within a
  factor of two where it loses and 100 times better where the other fails, so
  the choice, and its failure modes, went. The count uses the set as well.
- **The count is in the line of searches** (`_turn`): a count that a newer
  query superseded is never run, which at a million notes is up to 665 ms of
  the one connection.
- **Dates are the local calendar's.** `created` is the file system's, which on
  Linux and macOS is the modification time, as the tree's own *date created*
  order has it (#726).
- **One index added: `notes_created (is_dir, created)`.** `created` had none.
  It is made where `notes_recent` is — `CREATE INDEX IF NOT EXISTS` with the
  schema's other ones, and `ensureCreatedIndex` from `ensureDerived` for a
  file from before it — so the schema version stays 13 and no library is
  rescanned.
- **A phrase and an exclusion go to the index, never to Dart.** The full-text
  expression is built from the parsed words only, each quoted; the query
  text itself never reaches the index.
- **A query of filters is paged by path**, 500 at a time from a cursor, with
  the count read after the first page is shown — the pager of the `key =
  value` filter (#1037), made general; before, the count was awaited before the
  list showed.
- **The Home's saved search tile** reads the same grammar.
- **The replace's scope is the query**, not a list of paths: `ReplaceSource`
  gets the parsed query and asks the index itself, so a library-wide replace
  of a million-note tag is never a list the screen holds.

## What was measured

`test/perf/search_query_perf_test.dart` builds an index in SQL (the way
`index_scale_test.dart` does): notes in folders of a thousand, six or seven
years of dates, a tag on half of them, one on 5 %, one on 0.1 %, a field on
most, links on a fifth, a prefix that half of the notes start a word with.
Plans and timings are printed on every run; the plans are asserted on every
run (no `SCAN notes` without an index; the index each filter should go
through is named in the plan), and the timings are held to the design's
ceilings on a run with `NIMAN_PERF=1` and to a backstop three times as wide
otherwise.

Every statement of every combination went through an index:

| Filter | Index the plan names |
|---|---|
| tag | `note_tags` primary key `(tag, note_id)` |
| field, `type:` | `fields_key_value (key, value, note_id)` |
| folder | `notes_dir_path (is_dir, path)`, a range |
| modified | `notes_recent (is_dir, modified)` |
| created | `notes_created (is_dir, created)` |
| `has:link` | `note_links` primary key `(from_note, …)` |
| `linksto:` | `note_stems` primary key, then `links_to (to_note, …)` |
| words | `notes_fts`, the notes row by its primary key |

Timings of the first page, best of two runs, on the Windows machine of the
review, the index in memory (`NIMAN_PERF=1`, so the ceilings held):

| | 200 000 notes | 1 000 000 notes |
|---|---|---|
| short prefix + a filter (`#rare co`, `status:draft co`, …) | 29–125 ms | 68–459 ms |
| words + a tag / a folder / a field (`#big context`, …) | 23–86 ms | 115–455 ms |
| exclusion with words (`-#big context`, `-zebra co`) | 17–91 ms | 47–695 ms |
| exclusion alone, a page (`-word7`, `-context`, `-alpha`) | 1–20 ms | 0–351 ms |
| first page of a list of filters | 0–57 ms | 0–80 ms |
| count of a list of filters | 6–112 ms | 1–927 ms |

The count runs after the first page is on screen. The widest query at a
million notes, a short prefix with a rare tag, takes about half a second,
and nothing grows faster than the library: the ceilings are 1.5 s for a
ranked query and 1 s for a list.

**What was rejected.** Driving a list from the filter's own rows (`notes.id
IN (SELECT note_id FROM note_tags …)`) instead of walking `notes` in path
order: SQLite takes it for the narrow filter and the broad one alike, and
for a tag on half the library that is a sort of half a million ids for a
page of 500. The path walk stops at the first full page, which a broad
filter fills at once. What it costs is a rare filter — a tag of a hundred
notes in a million — reading on until the end: about 60 ms for a thousand
notes in a million, so linear in the library and bounded. A probe that
counts the narrowest filter's rows up to a cap and drives from it when it is
small is the step to take if that is ever measured too slow; it was left
out because nothing measured needs it.

## Wired into the screen

- **The best passage (#1505).** A word hit's row asks the source for its
  passages (`SearchSource.passages`, `passagesInFile` on an isolate) as it
  is built; `SearchPassageReads` keeps the read per note for the words the
  results were searched for, so a rebuild or a scroll never reads a note
  again, and results for other words drop the reads. The index's changes
  (`SearchSource.changes`) drop them too, so the same query run again after a
  note was edited shows the note's new count. The needles are the
  query's positive words and phrases (`passageNeedlesOf`): the word being
  typed as a prefix, a quoted phrase as a phrase, never an exclusion or a
  filter. The rows whose other passages are open are a set of paths the
  screen keeps, closed by another query, so a row scrolled away and back is
  as it was left. A Contains scan's hits carry the excerpt the scan cut and
  keep it; the old word excerpt (`SearchSource.excerpt`, `wordFinder`) is
  gone.

- **Contains from the index (#1504).** `SearchRepo.searchContainsStream`
  asks the vocabulary first (`ContainsLookups` over `ContainsExpander`, on an
  `IsolateVocabulary` made where the repo is: `LibrarySources`, from the
  index file's path; without a file — a test with an index in memory — there
  is no vocabulary and Contains reads the notes). An expansion is the word
  part of one statement: `compileQuery(…, wordsExpression:)` joins the
  engine-built expression to the filters and exclusions and ranks it by bm25,
  as a word search is; it is never built from typed text. A fallback reads
  the notes as before; `cancelled` ends the stream with nothing, so a
  dropped lookup never starts the disk scan. `begin()` — a new query, or Stop
  — cancels the lookup that is on, and a keystroke calls it while a scan is
  on, so the walk stops within a slice. The index's change signal
  (`indexChanges`) invalidates the terms kept and the folder list. The stream's
  first event says the terms are being looked up (`ContainsProgress.looking`),
  and the bar's wording follows it. A piece across words lists notes where
  the words are adjacent whatever lies between them, and so does the passage
  of a hit: the matcher takes anything but a letter or a digit for the
  piece's space. One needle for each word would count every `to` and `do` of
  a note for the piece `to do`.
- **The retry on zero (owner decision).** A word search of one run of words
  that lands with no result and no Tasks-and-events rows is looked for inside
  words by `SearchSource.searchInsideWords` (`retriesInsideWords`): each
  positive word is its own piece, looked up through `ContainsLookups` one
  after the other, their expressions joined with `AND` in one statement with
  the filters and exclusions, ranked like a word search. It is the index's
  answer only. When any word falls back (punctuation, spacing, too many words
  or terms, an unreadable vocabulary, none at all) the one event is
  `ContainsProgress.needsScan`, no note is read, and the screen shows *No whole
  words found* with a button that switches Contains on — the disk scan is the
  user's to ask for, since at a million notes it is minutes of reading every
  file. A word inside more than 500 terms (`di`, `the`) does not stop the
  others: it is looked for as typed, as a whole word, beside them; only when
  every word is that broad, or nothing is found so, has the index not
  answered. The line and the bar are up before the source says anything; Stop, a
  keystroke or a retry that ends with nothing clears them. Replace is off while
  the line is up. The Contains toggle is unchanged: its text is one piece.
  The passages of those hits look for each word (`insideWordsNeedlesOf`, one
  Contains needle per word), and opening one goes to the first of them.
- **`in:` reads the folders once** (`FolderIndex`, cached in the repo and
  dropped on the index's changes, as the field keys are refreshed): the
  folder rows are not read again for every query.

- **"Did you mean…" (#1503).** `SearchSource.suggest` asks
  `WordSuggester.check` (the word is a term or, for the word still being
  typed, the start of one: nothing is suggested, and the near-terms walk is
  not run; else the nearest terms) on the vocabulary's isolate; `begin()`
  ends the questions on, as it does the lookups. `SearchSuggestions` is the
  screen's collaborator: when a word search has landed with fewer than three
  results (`suggestBelowResults`) — after its retry inside words, if there was
  one — and 400 ms pass with no keystroke (`suggestSettle`), it asks for each
  word of the query that is not a phrase, four at most. A word's replacement
  is placed by the span the parser now gives each `QueryWord`, so the
  corrected text is the box's own with the words swapped: filters, phrases and
  spacing stay as typed. Tapping puts it in the box, which runs it like any
  typed query. The first term is the nearest, then the one most notes hold;
  with several words wrong, each takes its own nearest.
- **The screen's run moved out** (`SearchRunner`): the screen was at the
  600-line ceiling, so the code that runs a query — a word search, a query
  of filters, Contains, the retry — and the hit cursor went to their own
  files.

## Ranking and orders (#1506)

- **Two steps.** The index picks twice as many notes as are wanted by bm25
  (`CompiledQuery.best`), and `rankedNotes` puts those in order with signals
  read for them alone, so what the signals cost does not grow with the
  matches. The weights are in `note_rank.dart`: a note's bm25 times
  `1 + 0.25` for its words within ten words of each other, `+ 0.15` halving
  every 30 days since it was modified, `+ 0.15` growing with the logarithm of
  the links to it up to 64. `test/unit/search_ranking_test.dart` is a small
  library with its expected orders.
- **An exact name goes first** and is looked up by name (`note_stems` and the
  `title` field), so it is found past the cut of a short prefix, and by an
  alias its text does not hold. The filters and exclusions still apply to it.
- **Closeness is one pass, not a question per note.** `NEAR` asked of the
  picked notes one by one took 23 ms for two whole words and 27–35 s when the
  last word is a prefix of five letters or more, or the words are never near:
  each question builds the whole prefix again. One pass over the matches,
  filtered by the picked ids (`+rowid`), took 76–226 ms at a million notes.
- **Links are counted to 64**, through `links_to`, rather than kept in a
  column: a hub with half a million links costs no more than any note, and
  the index file does not change shape.
- **"Opened lately" is left out.** The index does not know it; only the
  modification date is used.
- **By date and by name every match counts**, so a short prefix is not cut.
  The matches are read and sorted: 80–425 ms at a million notes. The join is a
  `CROSS JOIN`, so that SQLite cannot walk the notes by date and ask the word
  index about each.
- **A page starts after the last row's place as it was read** (`order_key`
  and the id), not after its path: a note edited between two pages moves in the
  list by date, and the next page still starts where the last one ended.
- **One index added: `notes_name (is_dir, name_key)`**, made as
  `notes_created` is, with no schema bump and no rescan. Without it a page of
  filters by name sorted every note that passes, up to 1.4 s at a million
  notes for every page; with it, 0–119 ms.
- A Contains scan of the notes stays in path order and the Sort button is off:
  it stops at 200 hits, and the first 200 by path put by date would pass for
  the last 200 modified.

Ranked queries at a million notes (`search_query_perf_test.dart`): 8–606 ms,
under the 1.5 s bar.

## Folder scope, recent and saved searches (#1462)

Built on the grammar, as decided: none of the three has a mechanism of its own.

- **Search in this folder** is an entry of the folder row's menu — one list
  that the phone's sheet and the pointer's menu share, so the tree, the grid and
  the journal's calendar all have it — and of the grid's menu on empty space
  inside a folder. It asks the Search tab (`SearchRequest.inFolder`) to type
  `in:<folder> ` into the box, the caret after it, and to focus the field; a
  wide window shows the sidebar first. The text is `inFolderQuery`
  (`search/query/folder_scope.dart`): the folder through `QueryFilter.quote`,
  the same function the chips and the Filters menu use. It follows the Search
  feature, as the rest of Search does.
- **Quoting had a hole.** `QueryFilter.quote` quoted a value with a space and
  the parser closed a quoted value at the next quote, so a folder with a quote
  in its name (legal on Linux and Android) did not read back — with a space as
  well (`Bob's "best" notes`), not at all. A quote in a quoted value is now
  typed twice, as CSV and the full-text index's own syntax do, and the parser
  (`_quoteEnd`, `_colonFilter`) takes the pair for one quote. A value typed the
  old way, with no doubled quote, reads as it did. The round-trip test builds the
  text for thirty-odd awkward names (spaces, quotes, accents, `OR`, a colon, an
  `=`, `[[…]]`, a leading `-` or `#`) and parses it back to the folder. Not
  representable: a name with a backslash, which the grammar reads as a slash so
  that a Windows path can be typed.
- **Recent searches are the device's** (owner decision): the `recentSearches`
  key of `LibraryConfig`, one of its `deviceKeys`, so they are in the app
  database's `library_device_settings` row of the library — the pattern
  `treeView` and `todoCollapsedSections` follow — and never in the folder. No
  migration: the row is a JSON object per library. Newest first, trimmed text
  once, **20** at most (`recentSearchLimit`: a screenful on a phone). A search
  is recorded when it was **meant**: a hit opened from it (tap, Enter, the
  menu's *Open*, Ctrl-click or *Open in new tab*), or Enter, even with no hit;
  not on a keystroke, and not a query too short to search. Showing the list does
  not record, and running a row of it does not either until a hit is opened.
- **Saved searches are the library's** (owner decision): the `savedSearches`
  key of `settings.json` — `[{"query": …, "name": …}]` — through
  `LibraryConfig`, the repo and `LibraryPreferences`, so they travel with the
  folder and the sync. A saved search is the query text and an optional name;
  nothing else of the screen's state (not the Words/Contains mode) is part of
  it, because nothing else is the query. The list is **ordered by the file**, and
  *Move to top* is how one is **pinned**: one gesture covers "reorder" and
  "pin" without a second field or a drag handle in a list of a few rows. A new
  one goes to the end.
- **Nothing is lost.** The key is absent until the first save, so a library
  that never saves keeps its file byte for byte. An older build keeps the key
  as an unknown one and writes it back (the file's existing rule); inside the
  list, an entry's keys this build does not know (`SavedSearch.extra`) are
  written back too, and an entry may be a bare string. Entries without a
  query are dropped, and a `savedSearches` that is not a list reads as none.
  A change is made **on the list the settings hold at that moment**
  (`editSavedSearches(change)`, inside the repo's write chain), never on the
  copy the screen read earlier, so what a sync brought in after the screen
  loaded is not written over; the screen shows its change at once, writes it
  behind, and re-reads both lists each time they come on screen.
- **Where it sits.** `SearchMemory` is the screen's one collaborator (the lists
  and their writes); `SearchMemoryLists` is what the empty box shows in place of
  the hint (saved above recent) and `SearchSaveButton` is the bookmark, one of the
  field's tools after Filters — in the row under the box on a pointer, where
  Replace comes and goes on its left, and in the box itself on a phone, where
  **?** moved into the Filters menu to leave the text its room — and
  disabled, not hidden, while the box is empty, so it keeps its place.
  `search_screen.dart` only wires them in. The list ops are plain functions
  (`search/search_lists.dart`), the entry is `search/saved_search.dart`. The
  strings are seven in all 37 locales.

## Weighted columns (#1507)

The first of the three issues of phase 2 (the index changes once, schema 13 →
14, so a library is read once more). Design: [index-v2](../design/search/index-v2.md).

- **Five columns.** `notes_fts(title, aliases, headings, tags, body)`, weights
  10, 8, 4, 3, 1. The columns are made where the note is parsed, on the read
  isolate (`IndexColumns`): the title as it was, the aliases and headings one
  to a line, the tags (frontmatter and inline, each once) as words, and the
  text, which still holds its headings. The writer on the main isolate binds
  five strings.
- **One place for the weights.** `lib/src/db/notes_fts.dart` holds the column
  names, the weights, the `bm25(...)` expression and the table's `CREATE`.
  There were two positional `bm25(notes_fts, 10.0, 1.0)` calls (the search and
  the unlinked mentions) that a new column would have left on the old weights;
  both read `notesBm25` now, and `test/unit/index_columns_test.dart` fails any
  `bm25(` literal in `lib/` outside that file.
- **Order of the columns in a ranking.** The same word alone in the title, an
  alias, a heading, a tag and the text of five notes of a library of forty
  more comes back in that order, title first (`index_columns_test`).
- **What did not change.** `note_finder`'s `title : (…)` filter is a column
  filter and means the same; the exact-name rule of #1506 looks a name up in
  `note_stems` and the `title` field, not in the word index, so an alias is
  found first as before, now also through its column; Contains reads the
  `body` column and the retry inside words the whole row, as before.
- **Cost, measured** (`test/perf/index_v2_scan_test.dart`: real Italian notes of
  about 2.3 KB with a title, aliases on a quarter, two tags and two headings,
  written to disk and scanned into a file by the indexer, 20 000 notes, 47.0 MB
  of text, the JIT VM `flutter test` runs):

  | | schema 13 (`title`, `body`) | schema 14 (five columns) |
  |---|---|---|
  | first scan | 80.0 s (4.0 ms a note) | 79.7 s (4.0 ms a note) |
  | index file | 93.7 MB (2.00 bytes a byte of text) | 95.7 MB (2.04) |

  The same words in more columns: the file grows 2 %, the scan not at all. The
  scan is read, parse and write of the notes, not the full-text insert. For a
  million notes of the same size the file is about 4.8 GB and the first scan
  about 66 minutes at this rate, JIT, with the disk of a laptop; that is a
  figure to read as a rate, not measured at that size.

## Word forms (#1508)

A word finds the notes that hold another form of it (`casa` finds `case`),
after the notes that hold the word itself. The shape is the owner's
(2026-12-11): a table of its own, `stems_fts(title_stem, headings_stem,
body_stem)`, only the stems that differ from their word, `detail = full`, no
prefix index.

**Decisions taken while building it** (the design left them open):

- **Languages.** A note is stemmed in its own `lang:` when it has one — none
  when that language has no stemmer, not the library's — else in the
  library's: the spell-check dictionaries of its settings that have a
  stemmer, and the language of the system when none is chosen, as the
  spell checker's own default is. A query is stemmed in the library's
  languages together with the `lang:` values its notes have (a skip scan of
  `fields_key_value`, kept until the index changes).
- **Over 8 MB of text, no stem row.** Bytes of the file, not characters: the
  index reads the bytes of the note and the passages the size of the file, so
  both say the same thing.
- **Tokens over 64 code units are not stemmed**: a hash or a run of base64 is
  no word, and a stemmer's cost grows with its length. Numbers and words with
  CJK characters have no stem either.
- **A query word is stemmed only when it is one token.** `re-read` is two
  tokens and a phrase of the index; it is exact.
- **The stem equal to the word is still asked of the stem table.** The exact
  table holds the word, the stem table holds the forms of it: `run` finds
  `running` because `run` is in `stems_fts`. Only the exact table's `OR "run"`
  is left out, being the word again.
- **Exact first is by statement, and by the sets for the rest.** By relevance
  the exact statement is the one of phase 1, unchanged; the stems are asked
  only when it gave fewer notes than the limit, excluding the notes it gave —
  which are all of its matches then — and the second statement fills what
  is left. By date or by name every match counts, and there is no "first" to
  keep: the notes with the words as written are in the set of the forms (every
  word's exact notes are among its forms), so one statement over that set is
  the answer and the exact one is not run beside it. The decision's wording
  ("both are needed there") was about the result, which holds.
- **The AND is per word, across the two tables** (see the numbers below): for
  each word the rowids of both tables, the words intersected in one compound
  select, the alternatives of an `OR` united, the filters and exclusions on the
  notes joined. A phrase and an exclusion go to `notes_fts` alone.
- **The matches are ranked over the first 20 000 in rowid order**, as a short
  prefix's are (#1039), for the stem statement always, not only for a short
  prefix: a word whose forms fill most of a library has more matches than
  ranking them is worth, and they come after the exact ones anyway. The two
  `bm25` passes that score the candidates stop at the last candidate's rowid.
- **The score** of a note found by forms is the sum of the two tables'
  weighted `bm25` (exact 10, 8, 4, 3, 1; stems 4, 1.5, 0.4), then the same
  signals as an exact hit has (recency, links), not the closeness of the
  words: another form is no word to stand beside another.
- **Passages.** A needle with stems is found in the words of the note whose
  stem is one of them, stemmed in the note's own language when it names one,
  else the library's, so a word is marked as a form where the index found it
  so. The matches of the forms are counted with the exact ones; the forms found
  (as the note writes them, eight at most) come back with the passages, and
  opening a hit sends the words typed and those forms to the editor's find.
  A note over the size the index stems has none. The index also asks the exact
  columns for each stem as a word, which finds a note by a word that *is* a
  stem of the query whatever that word's own stem is (`universo` has the Italian
  stem `univers`; a French note with `univers`, whose French stem is `univer`,
  is found so): the passage marks that word too, in a note whose language has no
  stemmer as well. Opening a hit waits 300 ms at most for the passage read of
  its note (the row's own, started if the row was never built) and opens at the
  words as typed if it has not landed; a later open takes the place of one
  still waiting, so that two taps in a row end on the second.
- **What is stored.** `index_state` (a small table made with the file) holds
  `stems_done`, the signature of the stemmers every row was written with,
  `stems_pending`, the signature a pass is making, and `stems_cursor`. A
  signature is the sorted codes of the stemmers (`en,it`): adding Russian
  changes nothing.
- **The pass.** When the languages change so that the signature does — in
  settings, or an open that finds them differ — `stems_done` is cleared and
  the pass is pending from the first note; it reads the notes in id order, as
  the content pass reads them (progress in the tree's footer), writes the stem
  rows alone, and moves the cursor in the same transaction as each chunk of
  200. It is finished by the step that finds no note left, in the same
  transaction as that look. Interrupted — the library closes, the app is
  killed — it goes on from its cursor at the next open; a change of languages
  during a pass starts it again; a note whose read began before the change and
  is written after it rewinds the cursor to that note. A note changed on disk
  between the pass's read and its write (the digest differs) is left to its
  own write.

  *Review of the first form, 2026-12-14.* A chunk is read off the lock and
  written under it, and the languages can change between the two: the change
  starts the pass again from note 0, and the old chunk's write then moved the
  cursor to its last note, skipping every note up to it for good. A chunk is
  now taken with the pass it belongs to (its signature and its cursor, read
  together) and written only if both are still the pass's; else nothing is
  written and the loop reads the new pass's first chunk. Each change of the
  state (`arm`, `stale`, `finish`) is one transaction, so a process killed
  between its writes leaves the state as it was. A note that exists but could
  not be read (gone since the listing, locked) is no longer taken for a changed
  note: its row loses its digest, so the next scans try that note again until one
  reads it, and the pass ends without it (kept pending for it, a note no one can
  read would have had the rest of the library read at every open). A chunk whose
  notes were read with other languages is dropped even when the languages are
  back to the pass's by the time it is written. A note over 8 MB (its `size` in the
  index) is not in the page or the count: it has no stem row and was read whole
  for nothing. The passes of the library (the first read of the notes, the
  stems made again) run one after the other, for they share the indexer's one
  progress callback, which the first to end cleared for the other; one that
  finds the line empty starts at once. The tests for each, with the failure they
  were written against, are `index_stems_test`, `stem_state_test`,
  `library_stems_test`, `query_languages_test`, `search_open_forms_test`,
  `search_stems_test` and the widget test of the screen. A first index writes every row with the languages in effect and
  owes no pass. Search answers throughout, with the stems of the notes made so
  far and the exact words of all.
- **The retry inside words and "Did you mean…"** are decided by the results
  of the word search, which now include the notes found by forms: they run
  after the stems found nothing (the retry) or fewer than three (the
  suggestions), as they ran after the exact words.
- **Replace stays exact.** The statements of a replace are compiled with no
  stems; a note found by a form alone is neither previewed nor rewritten.

**What was measured.**

*How the words meet across the two tables* (`test/perf/search_stems_forms_test.dart`,
the rows of the two tables of a synthetic index built in SQL; `sun` in the even
notes and `moon` in the odd ones, the forms of both in a third; `casa` in one note
of 20 000 and a fifth with its forms; `context` in 60 %):

| query | sets, 1 M notes | sets, 200 000 | chained `IN`, 200 000 |
|---|---|---|---|
| `casa` | 40 ms | 36 ms | 8 ms |
| `zebra casa` | 133 ms | 24 ms | 1 252 ms |
| `context casa` | 367 ms | 118 ms | 985 ms |
| `moon casa` | 415 ms | 135 ms | 1 260 ms |
| `sun moon` (the worst: two words whose notes never meet, the forms in a third) | 641 ms | 180 ms | 4 062 ms |

*Sets* is the form built: each word's two tables as one set of rowids, the words
intersected, the first 20 000 in rowid order scored in one pass over each
table. The *chained `IN`* is the first word's set with each other word as
`id IN (set)`: SQLite asks the full-text table once for each row of the first
set, as the per-note `NOT EXISTS` and `NEAR` of phase 1 did (35 s at a million
notes), and it grows with the first set. Without the cap of 20 000 on the
candidates the same sets took 109 to 1 593 ms at a million notes (the worst
being `sun moon`): the cap is what keeps the worst case under the bar.

*The queries of the phase-1 perf test with the forms added* (`NIMAN_PERF=1`, one
million notes, the first page, after a warm-up; the ceiling is 1.5 s):

| query | relevance | modified | name |
|---|---|---|---|
| `case` (a fifth of the notes by form) | 118 ms | 72 ms | 68 ms |
| `casa` | 151 ms | 89 ms | 90 ms |
| `case #big` | 214 ms | 158 ms | 153 ms |
| `context case` | 365 ms | 282 ms | 280 ms |
| `zebra case` | 147 ms | 60 ms | 70 ms |
| `sun moon` | 699 ms | 524 ms | 557 ms |
| `moon casa` | 461 ms | 356 ms | 409 ms |
| `sun OR moon case` | 69 ms | 730 ms | 643 ms |
| `sun moo` (the word being typed) | 547 ms | 411 ms | 462 ms |

The queries of phase 1 are as they were (`#big context` 637 ms, `-#big
context` 559 ms, the widest).

*The cost of the stems at indexing time* (`test/perf/index_v2_scan_test.dart`,
20 000 notes of 2.3 KB, 47.0 MB of text, Italian, the JIT):

| | exact columns only | with the stems of Italian |
|---|---|---|
| first scan | 79.7 s (4.0 ms a note) | 100.6 s (5.0 ms a note), +26 % |
| index file | 95.7 MB | 111.8 MB, +16.8 % |
| making the stems again for another language | | 54.8 s (2.7 ms a note) |

The pass reads and parses every note again, which is most of its 2.7 ms: at a
million notes of this size it is some 45 minutes in the background on this
machine, resumable. A lighter read for it (the frontmatter, the headings and
the text, with no references or links) is the way to make it shorter, and was
not built.

**Not tried.** A device, and a library with two languages that mix inside
notes.

## Chinese, Japanese and Korean words (#1509)

A word inside a sentence written without spaces is a word of the index. Each
run of CJK characters is written into the five columns as its overlapping
bigrams, space-separated, and the run's last character as a token of its own
(`cjkIndexText`, made where the note is parsed, on the read isolate): `今日は天気`
is `今日 日は は天 天気 気`. The query side asks a run as its bigrams
(`wordMatch`, `word_expression.dart`): one character is a prefix over the bigrams
that start with it (the trailing token covers a character that ends a run), two
are one bigram, more are a phrase of them. There is no CJK stem.

**Decisions taken while building it:**

- **One function turns a typed word into an expression**, for the search, its
  `NEAR`, its exclusions, the replace's candidates and the wikilink finder; the
  four places that quoted a word by hand (`wordExpression`) ask it.
- **A quoted phrase with CJK in it is one phrase of the index's tokens.** A run
  followed by more words keeps its last character (`"手机 机 iPhone"`), as the
  index writes it after every run, so that what follows is next to it; a run
  that ends the phrase is its bigrams alone, and one character there is a
  prefix. A word that mixes scripts without a phrase asks both parts, AND-ed.
  Punctuation beside a run is no word and is left out: asked as a phrase it
  would be one with no token.
- **One CJK character is a word** in the rule that keeps a lone letter from
  running (`canSearchQuery`, `endsInTinyPrefix`), in Contains, and in the
  wikilink finder's minimum; the line *Type at least 2 characters* follows the
  rule, being what shows when it says no. The floor stays for every other
  script.
- **Contains answers a piece that is one CJK run by its bigrams, never by the
  vocabulary**: a term is at most two characters, so a piece of three would
  match none, and the one-character piece, which the terms could answer, is a
  prefix over the bigrams and costs less than a walk. A piece with anything else
  beside the run (`e手机`, `天気 予報`) is in no term or bigram: a new fallback
  reason (`cjk`) reads the notes. `test/unit/contains_vocabulary_proof_test.dart`
  (every piece against the disk scan, CJK notes among the fourteen) holds with
  the fixture indexing as the app does.
- **Passages** have no boundary beside a CJK character of the needle, so the
  word is marked inside the sentence; Hangul is written with spaces and is
  found inside its words the same way, as the index finds it.
- **Unlinked mentions**: the candidates are the phrase of the name's bigrams,
  the name counts from two characters when it has a CJK one (three for the
  rest), and the reading of a note, which asks a boundary of a name, asks none
  beside a CJK character of the name: inside a sentence there is no boundary to
  ask, and the list would be empty for the text that the index offered.
- **Replace keeps its rule of whole words.** Its candidates are the notes that
  hold the term anywhere (the phrase of bigrams), and the disk's rule, which
  needs a non-letter on either side, narrows them: a term inside a sentence is
  for *Contains*, which rewrites it. This is the owner's to change if it is not
  wanted: relaxing it is the one pattern, `wholeWordPattern`, and makes
  *Words* rewrite a CJK term wherever it stands.
- **"Did you mean…" asks for no CJK word**: its terms are bigrams, nothing near
  them to suggest.
- **The text of a note of more than 32 MB keeps each run as one token**
  (`maxBigramBytes`): the bigrams of a text are about three times its length,
  and a string that size is not built for the 247 MB note. It is found by the CJK
  words of its title, aliases, headings and tags, which are cut as any other's.
- **The parts of a mixed word are marked apart** (`queryPartsOf`): `iPhone手机`
  is asked of the index as two words, so the passages and the opened note look
  for two.
- **`note_anchors_fts` is not cut** (the `[[##` and `[[^^` suggester): a heading
  is searched there by what it starts with, as before.

**What was measured** (`test/perf/index_v2_scan_test.dart` with
`NIMAN_SCAN_TEXT=cjk`: 20 000 notes of about 1 100 Chinese-like characters, words
of two to four characters of a 3 000-character alphabet, Zipf-like, with a CJK
title, tag and heading; the JIT):

| | one token a run (#1508's index) | bigrams |
|---|---|---|
| first scan | 76.8 s (3.8 ms a note) | 85.4 s (4.3 ms a note), +11 % |
| index file | 64.0 MB | 139.1 MB, +117 % (9.7 bytes a character, against 5.5) |

The index of text that cannot be found inside a sentence is half the size; the
comparison that matters is with a Latin text, where the index is 2.0 bytes to the
byte and the CJK one 4.4 to the estimated byte (three bytes a character). The
FTS insert alone is linear: 20 000 such notes in 17.8 s, 0.9 ms a note, from
3 200 notes to 20 000. One run of this measurement took 994 s, an 11-fold outlier
on a machine that was busy with other work; it was run again alone and gave the
figure in the table, and the stems made again in the same runs (2.8 ms a note)
were not affected.

*Queries at a million notes* (`test/perf/search_query_perf_test.dart`, the
fixture's body with the bigrams of `天気予報` in a third of the notes and of
`今日は天気` in one in a thousand; `NIMAN_PERF=1`, the ceiling is 1.5 s; the first
page, after a warm-up):

| query | relevance | by modified | by name |
|---|---|---|---|
| `天気` (a third of the notes) | 36 ms | 89 ms | 95 ms |
| `天気予報` (a phrase of three bigrams) | 69 ms | 121 ms | 129 ms |
| `今日は天気` (one note in a thousand) | 15 ms | 4 ms | 4 ms |
| `報` (one character, a prefix over the bigrams) | 62 ms | 94 ms | 93 ms |
| `天` | 64 ms | 99 ms | 88 ms |
| `天気 #big` | 325 ms | 211 ms | 209 ms |
| `天気 context` (a word in 60 % of the notes) | 326 ms | 91 ms | 95 ms |

**Not tried.** A device; a text of Japanese with kanji and kana mixed at the size
of a library; the 247 MB stress note with CJK text, which keeps its runs as one
token by the bound above.

## PDFs and books (#1510)

The third phase: the text of the library's PDFs and EPUBs in the search, off by
default, a switch per library (`searchBooks` in `.niman/settings.json`). The
design is [books.md](../design/search/books.md); what follows is what was built,
what was decided on the way, what the two last reviews' faults became here, and
what was measured (2026-12-14, a Windows desktop, the JIT of `flutter test`).

**What was built.**

- `BookIndexDatabase` (`db/book_index_database.dart`): a file of its own beside
  the library's index (`<digest>.books.db`), opened only while the switch is on,
  deleted when it goes off, kept when the library closes. Tables `books`,
  `book_parts`, `parts_fts` and `part_stems_fts`, the last two made as
  `notes_fts` and `stems_fts` are (same tokenizer, the prefix lists of 2, 3 and
  4, contentless with deletable rows). Its version is
  `layout × 1 000 000 + pdf extraction × 1 000 + epubConversionVersion`: an
  upgrade is a wipe, and the queue fills it.
- The token code is the notes' own: `bookPartRow` makes a part's columns with
  `cjkIndexText` and `differingStemText` (a test pins it equal to
  `IndexColumns.of`), the query is cut by `wordMatch` and `stemTermsOf`, and the
  sets of rowids are `StemQueries.sets` made generic over the two tables.
- Reading (`search/books/`): a PDF page by page through pdfrx, an EPUB from
  `readCachedEpub` when the reader has opened it, else `readEpub(…,
  pictures: false)`, which extracts nothing and is never cached; a chapter is
  `buildBookText` over its own lines, the paragraphs joined into parts of at
  most 64 KB cut at a paragraph. `joinHyphenated` is the one function that joins
  the words a PDF cuts at a line's end, for the index and for the excerpt.
- The queue (`book_queue.dart`) and its owner (`library/library_books.dart`).
- The group (`book_queries.dart`, `book_search.dart`, `ui/search_book_*.dart`),
  and the open at the place (`find` through `AttachmentView` to the two panes).

**Decisions taken while building it** (the design left them open):

- **pdfium marks a cut hyphen itself.** Reading a hand-written PDF through
  pdfium showed `esem\x02pio`: pdfium writes the hyphen it takes for a cut word,
  with its line break, as U+0002, whatever follows it (`Nord-` / `Est` is
  `NordEst`). `joinHyphenated` drops that character first and then joins the
  hyphens other generators leave. A hyphen that really is the writer's, at a
  line's end, is lost with it; the design accepts it.
- **One statement groups the parts into books** (`GROUP BY` with SQLite's bare
  columns: the best part's place and label come with `min(score)`, or with
  `min(ordinal)` when the order is not by relevance). By relevance the parts are
  ranked over the first 20 000 matches in the index's order, as the notes' are;
  by date and by name every match counts.
- **A file that cannot answer a filter.** A positive `#tag`, `status:`,
  `has:link` or `linksto:` is false for a file, so the group has no row and the
  statement is not run; the same filter negated is true. `in:`, `modified:` and
  `created:` read the book's row, whose size, times and path the queue keeps in
  step with the index's. (`type:` is not in the grammar yet.)
- **The group follows the words query only.** It lands with the notes' results
  when their mode is Words, is cleared by Contains and by a query of filters,
  and is *kept* by the retry inside words, which is the notes' own.
- **The place is a link's fragment**, `page=34` or `chapter=<file>&line=<n>`,
  the line being the first paragraph's of the part in its chapter. The
  fragment goes to the shell as the anchor of the open (`OpenRequest.anchor`
  already carried it) and the word as its `find`; `onOpenHit` takes the anchor as
  an optional third argument.
- **The word the find opens on** is the first one marked in the place's
  passage, as the book writes it (`Spices`, not `spice`), read from the passage
  that was already on screen; a tap never waits for a read, and without one the
  first word typed is used.
- **PDF find from a page.** pdfrx's `startTextSearch(startPageNumber:)` makes the
  first hit at or after the page the current one; the EPUB's find already
  chooses the first hit at or after the line the view is at. The bar opens with
  the word and without the keyboard.
- **The switch is the library's Features rule too**: with Search itself off the
  books are not read (`LibraryConfigRepo.searchBooks` is both).
- **A change of the library's languages reads the books again**, a book at a
  time, keeping its parts until the new ones land: a contentless table cannot
  restem, and the stems depend on the languages, so the rows say which
  signature they were made with (`books.stems`) and a book whose own language
  (EPUB `dc:language`) has a stemmer is stemmed in it whatever the library says.
  A shelf of PDFs read again for a change of spell-check language is hours; this
  is the cost of the stems and is the design's.
- **Following the index.** The queue compares its rows with the library's
  (`shelfOf`: the `.pdf` and `.epub` rows of `notes`) before each file, at most
  once in two seconds and at most once in ten times what the last comparison
  cost. A move is a path that vanished and a new one with the same size, time
  and name; its rows are kept. The listing goes through a partial index of its
  own (see the first review, below).

**What the reviews of #1508 and #1537 found, and where it is held here.**

| Fault | Here | Test |
|---|---|---|
| A page of work read, then written after the state changed under it | `BookStore.write` checks that the row is still waiting, with the size and time the read began at, in the transaction that writes | `book_store_test` (changed meanwhile, read twice, forgotten), `book_queue_test` (changes during its read) |
| State changed in several statements | `write`, `settle` and `reconcile` are each one transaction, parts and row together | `book_store_test` (killed in the middle; a read again killed keeps the parts it had) |
| One unreadable file making every open redo the pass | a failed file is a state of its row with its size and time: not tried until the file changes; a busy file records nothing, waits a minute and then twice as long each time, to an hour | `book_queue_test` (never retried, three opens) |
| A pass of one library running on another opened meanwhile | each library has a queue, a connection and a progress of its own, and a switch or a close ends them one after the other | `library_books_test` (each library its own reading, a switch turned off and on at once) |
| A shared progress callback | none: `BookQueue.progress` is its own notifier, not the indexer's `onProgress` | `book_queue_test` (two libraries) |
| A tap that waits on a slow read | a tap uses the passage already read, else the word typed; the places are read when the row is built | `search_screen_books_test` (a tap does not wait) |
| A cache filled by a read that began before an invalidation | the places are kept only if the results they were read for are still on screen, and are dropped when the books' index changes | `search_screen_books_test` (read again when the index changed) |
| FTS5 asked row by row (`rowid IN` without the `+`) | the sets of rowids of `StemQueries`, and `rowid <= max AND +rowid IN (…)` for the scores; the places of one book ask the table by a `rowid BETWEEN` of the book's own parts | the perf table below |

**What was measured.** `test/perf/book_search_perf_test.dart` and
`book_read_perf_test.dart`, `NIMAN_PERF=1`.

*A query at 400 000 parts* (4 000 books of 100 parts, in a file on disk, the
`BookSearch` the app asks; the first page of 30 books, median of three after a
warm-up; the bar is 500 ms):

| query | relevance | modified | name |
|---|---|---|---|
| `zebra` (a part in a hundred) | 37 ms | 25 ms | 22 ms |
| `casa` (and its form `cas`) | 88 | 106 | 96 |
| `common` (three parts in five) | 135 | 228 | 186 |
| `zebra casa` | 75 | 46 | 39 |
| `common context` | 250 | 332 | 278 |
| `sun moon` (words that never meet, their forms elsewhere) | 296 | 311 | 272 |
| `"alpha beta"` (a phrase) | 183 | 306 | 295 |
| `common -zebra` | 202 | 266 | 265 |
| `zebra in:Folder3` | 15 | 11 | 11 |
| `common modified:>2023-11-14` | 131 | 216 | 207 |
| `wor` (a prefix) | 148 | 273 | 277 |

The slowest is 332 ms. (A run with the two perf files at once on the same host
read up to 405 ms; the bar holds in both.) The places of one book, with their
SQL and no file to read passages from, take 40 ms.

*The file*: the repository's own documentation as 3 000-character pages, 2.42
MB of text in 847 parts, English stems: **3.81 MB, 1.57 bytes a byte**, written
in 0.17 s. The fixture of 400 000 parts of about 25 words is 62 MB. (The notes'
index is 1.9 bytes a byte on its Italian fixture of phase 2; this is another
text and another language: the ratio to read is the order of magnitude.)

*Reading*, in the JIT of `flutter test`; an AOT build is quicker:

| | |
|---|---|
| a PDF of 1 000 pages (2.2 KB of text each, text only) | 1.7–2.2 s: **450–580 pages a second** |
| an EPUB of 1 000 chapters (3 KB each) | 1.8–2.8 s: **350–550 chapters a second** |
| the stall of the caller's event loop during the PDF | worst 5–6 ms, no tick over 16 ms in 850–1 100 |
| the same during the EPUB | worst 15–24 ms, 0–9 ticks over 16 ms (167 ms in all) |
| the resident set while a PDF of 500 pages is read | 255–260 MB before, **+6 MB** at the peak |

pdfium runs on pdfrx's worker, so the page text reaches the reader as a string
and the UI isolate does little: the stalls are the pieces of the loop between
pages and the isolate's messages. The columns (bigrams, stems) are made on an
isolate in chunks of 24 pages. The EPUB's conversion is one `Isolate.run`; its
stalls are the hand-over of 1 000 parts.

*Following the index*: at a million notes, 3 000 PDFs and EPUBs among them,
listing the shelf takes 32 ms, the first comparison with the rows 0.11 s and the
ones after it, listing included, 27 ms. The queue does it at most once in ten
times what the last one cost, and not at all while nothing changes.

**The first review (2026-12-17).** Ten findings, each with the test that
fails without its fix (checked by undoing the fix):

1. *A fallback is not an off.* `LibraryConfigStore.readChecked` says when the
   defaults stood in for a missing, unreadable or invalid `settings.json`, and
   the switch is a `BooksSwitch`: `on`, `off`, or `held` (not known: stop and
   keep the file). Only a valid file that reads off, or an edit that sets the
   switch itself, deletes; a repo that was let go of no longer moves the
   notifiers the next library shares; and after a fallback an edit of another
   setting — which writes the defaults over the file — leaves the switch held
   (`search_books_setting_test`). The file written over an unreadable one says
   `searchBooks: false` for good, so the next open reads off: that is the
   existing overwrite of an invalid settings file, which this does not change.
2. *Faults of a PDF.* pdfium reports every open error as a `PdfException`; only
   the codes for format, password and security are unreadable (`pdfFault`); the
   file error, an unnamed one and a failed start are busy. An EPUB's isolate
   that cannot start or ran out of memory is busy, what the zip's parse refuses
   is unreadable (`book_reader_test`, with a real garbage file reading as the
   format code).
3. *The queue's timer.* One timer is set when the loop ends, for the next
   comparison or the end of a busy file's wait, and a change that arrives as
   the loop ends is seen by it. A busy file waits a minute, then twice as long
   each time, to an hour; what the index says changed or moved is tried at
   once. A comparison that failed is made again after the same waits, or at the
   next change (`book_queue_test`, with the timers and the clock held: no test
   waits for a time to pass).
4. *One place for the row and the tap*: the places of a book come with
   `BookHit.place` first, in every order (`book_search_test`, a page that is the
   better match and a page that is first).
5. *A second hit in a book already open* is followed. Each opening of a hit
   hands the reader a list of words of its own: the same list handed again (a
   tab that comes back, a file read again after a rename) moves nothing and
   opens no bar that was closed, a new one does both, also at the same place.
   The bar's field says what the reader searches for, whoever asked; and what a
   note was opened for is not asked of the tab shown next
   (`search_open_book_test`, `search_open_pdf_test` with the PDF viewer and
   pdfium themselves, `shell_selection_test`).
6. *The EPUBs' rows* (`EpubTexts`): two conversions at a time, none for a query
   that has gone, one for a book whoever asks, and the parts of the last books
   kept up to 48 MB by path, size and time; a book that was read again is
   forgotten by its path and no other (`epub_texts_test`, `book_search_test`,
   `search_screen_books_test`).
7. *The shelf's rows*: listing the books was a walk of the table of the files.
   It reads `shelf_books`, the rows the index keeps for the Shelf (#1522)
   through triggers, made first for an index from before them; `CROSS JOIN`
   goes from the books to their files (`book_shelf_test`, with the query plan).
   A partial index of its own was built first and dropped when the Shelf's
   table came: two structures for one list.
8. *`languagesChanged` after `useLanguages`.* The order is not observable by a
   test: the queue waits two seconds before comparing, so the session test
   (`library_session_books_test`) passes with either order.
9. *A leftover file* is deleted when the switch reads off and nothing is
   reading (`book_reading_test`).
10. *A failed open of the search* is not kept for the session and leaves no
    listener (`book_reading_test`).

**The second review (2026-12-17)**, of those fixes, found four things, fixed
with their tests: changes that keep coming put the comparison off for ever (the
wait counts from the first of them now); a book saved while a search converted
it was counted twice in the cache, and one made while a row waited for its turn
was made again; and the bound of that cache was described wrongly.

*Measured for 6* (`test/perf/book_places_perf_test.dart`, eight EPUBs of 500
chapters never opened, a word typed in four letters 150 ms apart, every row of
every query built as the screen builds them): before, **32 conversions and 3.8
s** until the last row was read; after, **8 conversions (one a book) and 2.1
s**. The typing is the same; the 24 conversions saved are what the
superseded queries' rows asked for.

*Measured for 7* (`book_read_perf_test`, one million notes, 3 000 books among
them): listing the shelf was a walk of the table, **254 ms**; from the Shelf's
rows it is **32 ms**, and the comparison of the queue (listing and comparing)
**27 ms** where it was 270–420 ms.

**Not measured, not tried.**

- A real shelf: PDFs with fonts, images and scans (the fixtures are text-only
  with one font, so the memory and the speed are the lower bound of a PDF of
  that length), books with pictures, a shelf of thousands of files on a phone.
- A device of any kind: Android, iOS and macOS were not run; the reading of a
  shelf under battery and thermal limits is unknown.
- The first read of a real library of a few hundred PDFs, end to end, with the
  library open and being used; the queue was tried against scripted readers and
  real small files.
- Hyphens: only what pdfium and a hand-made PDF do. Text laid out in columns or
  in an order the PDF does not give is searched as pdfium returns it.
- The translations of the new strings of the Search area and the results group
  (37 languages) were written without a native review.
- The indexing speed of a book in Chinese, Japanese or Korean (the bigrams of a
  whole book): measured for notes in phase 2, not for a book.

## Open

- Nothing has been tried on a device: the chips, the Filters menu and the
  phone's field with its extra buttons are checked by widget tests only.
- The same for the books' group and the reader's find opened by a hit
  (#1510).
