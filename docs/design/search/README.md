# Search rework (#1511)

The design of the search rework, written before the code of its first
phase (2026-12-11): one query language, filters that combine, and the three
phases after it. The review that found the limits, and the owner's report
the plan comes from, are in [the record](../../records/search-rework.md);
what a user reads is [docs/user/search.md](../../user/search.md). Where this
text and the app disagree, the app is what ships.

**Phases.** 1 — no index change: the grammar (#1502, this document in
detail), Contains from the vocabulary (#1504), "Did you mean…" (#1503), the
best passage and the match count (#1505), richer ranking (#1506). 2 — one
index rebuild: weighted columns (#1507), word stems per language (#1508),
CJK words (#1509). 3 — opt-in per library: PDFs and books in the library
search (#1510, [built](books.md)). A semantic (embedding) search is out. Each phase starts
with its own design here and its own record; the tests pin results and
order, and a `test/perf/` file holds the bars behind `NIMAN_PERF`.

## Phase 1 — one query language (#1502)

Today the search is four modes that exclude each other. Words, Contains, a
lone `#tag` and a lone `key = value` each have a path of their own;
`#work meeting` is a word search for *work* and *meeting*; quotes, `-` and
`OR` are neutralised on purpose, because every token is quoted before it
reaches the index. Phase 1 replaces the four with one field, one small
grammar, and one SQL statement per query.

### Decisions (the owner's, 2026-12-11)

- A field filter is typed `status:draft` or `status = draft`; both are the
  same filter, and the chips show the short form, `status:draft`.
- The folder filter is `in:`; `path:` is a silent synonym.
- Alternation is the uppercase `OR`, and only that: `|` stays text.
- The **abc** toggle stays: Contains applies to the word part of the query.
  (A word search with no result retrying inside words by itself is a later
  change, not this one.)
- The saved and recent searches of #1462 come later on the same branch,
  built on this grammar: `in:` and *Search in this folder* are one thing,
  and a saved search is the query text. Nothing here needs rebuilding for
  them; nothing of them is built here. (Built since: see the record's
  "Folder scope, recent and saved searches" — a quote inside a quoted value
  is typed twice, so any folder name reads back.)
- Semantic search is out.

### The grammar

| Typed | Means | Through |
|---|---|---|
| `meeting budget` | both words, the last one also as a prefix — as today | `notes_fts MATCH` |
| `"agenda item"` | the exact phrase | `notes_fts MATCH` |
| `-draft`, `-"old plan"` | notes without the word or the phrase | `MATCH … NOT …` |
| `sea OR mountain` | either; `OR` binds looser than the space | `MATCH … OR …` |
| `#work` | has the tag (exact: `#work/plans` is another tag) | `note_tags` primary key |
| `status:draft`, `status = draft` | frontmatter field holds the value, any case; `status:` only where `status` is a key the library has | `fields_key_value` |
| `status =` | the field is there, with any value | `fields_key_value` |
| `words:>1000`, `age:18..30`, `when:<312-08` | a field's number or date (#1598) | `fields_key_worth`, `notes_words` |
| `sort:when`, `sort:-words` | the order of the results (#1598) | the same two |
| `in:Projects/2026`, `path:…` | under that folder, subfolders too, in any case, accents too | `notes_dir_path` to find the folder, then `notes.path` unique index |
| `modified:>2026-11-01`, `created:2026` | dates | `notes_recent`, `notes_created` |
| `has:link` | holds a link to another note | `note_links` primary key |
| `type:kanban` | the note kind: its frontmatter `type:`, where every kind is stored | `fields_key_value` |
| `linksto:[[Note]]` | notes that link to Note | `note_stems`, `links_to` |

`-` also negates a filter: `-#draft`, `-in:Archive`, `-has:link`,
`-status:draft`, `-type:note`, `-linksto:[[Note]]`, `-modified:2026`.

**Dates.** A year (`2026`), a month (`2026-11`) or a day (`2026-11-03`),
read in the local time zone. Alone, or with `=`, it is that whole span. `>`
is after the span, `>=` from its start, `<` before its start, `<=` to its
end: `modified:>2026-11-01` is from 2 November on, `modified:>=2026-11`
from 1 November. A month past 12 or a day the month does not have is text.

**Deferred: `has:task`.** It is not in the grammar yet: the index keeps no
fact about the tasks of a note — a note's checkboxes are lines of its text,
and the full-text index drops the punctuation they are written with — so
there is no index to go through. The owner deferred it to #1529, which adds a
task table to the index and lands with the phase-2 schema bump. Until then
`has:task` is text, like any
`has:` of a value that is not known; the user documentation and the `?` help
say it is not available yet. Nothing scans the notes to answer it.

**`type:`** is the note's kind as the app stores it: the `type:` of its
frontmatter (`kanban`, `flashcard`, `slides`, `audio`, `list`,
`shopping-list`; each kind class of `lib/src/ui/kinds/` names its own). The
frontmatter field index answers it, so `type:` is the field `type` — and,
alone among the names, it is a filter whatever keys the library has.

### Reading the text

The parser (`lib/src/search/query/`) is a pass over the text that finds,
in order, **words**, **phrases**, **exclusions**, **`OR`** and **filters**.
It never throws and loses nothing: what it does not recognise is a word,
literally.

- A token is a run up to a space; a quoted value after a `:` and a
  `[[link]]` keep their spaces (`author:"Ada Lovelace"`,
  `linksto:[[My Note]]`); a quote inside a quoted value is typed twice
  (`in:"say ""hi"""`), which is how any folder name reads back (#1462).
- `"…"` at the start of a token is a phrase; an unclosed quote is a quote
  being typed, and is dropped. `-` at the start of a token, followed by
  something, is an exclusion; a lone `-` is nothing.
- `key = value` is read where a token starts with a key (a letter, then
  letters, digits, `_`, `.`, `-`), spaces, `=`, spaces and a value, quoted
  or not: `status = draft`, `status=draft`, `author = "Ada Lovelace"`. With
  no value at the end of the text it is "any value". `x = y + 1` is the
  filter `x = y` and the words `+`, `1`.
- `name:value` is a filter when `name` is a key and the value is not empty
  and does not start with `//` (a URL, a time such as `12:30`, and a lone
  colon are text). The names of the grammar — `in`, `path`, `modified`,
  `created`, `has`, `type`, `linksto` — are the filters above, and a value
  they do not accept (`modified:soon`, `has:task`) is text. **Any other name
  is a field filter only if it is a frontmatter key the library has**:
  `status:draft`, `author.name:Ada`. `error:404`, `re:budget`, `ratio:3`,
  `TODO:fix` and `c:\temp` are text. The keys are one skip scan of
  `fields_key_value` (a lookup of the next key past the last, one index
  entry per key, never a pass over the fields), read when the search opens
  and again, at most every two seconds, after the index changes; the parser
  takes them as an argument and stays a pure function of its input.
  `key = value` is the explicit form, and names any key.
- `#tag` is a tag when what follows the hash is made of letters, digits,
  `_`, `-` and `/`, with a letter among them: `#1502` and a lone `#` are
  text.
- A token with no letter or digit in it (`&`, `--`) is no word of the
  index: it is kept for Contains, which looks for the text as typed, and
  for nothing else.
- Case: tags, keys, field values and folder names do not tell it. A folder
  typed in any case is looked up among the folder rows (`is_dir = 1`, a few
  thousand at a million notes, by `notes_dir_path`), compared as the word
  index folds words (`foldForIndex`: case and accents, past ASCII too), and
  the range is taken on the paths found, so `in:projects` is `Projects` and
  `in:ete` is `Été`; two
  folders that differ only by case are both searched, and one the library
  does not have finds nothing.

**Precedence.** `OR` is looser than the space, as in the index's own
syntax: `sea hotel OR mountain hut` is *(sea and hotel)* or *(mountain and
hut)*. There are no parentheses; they are text. An `OR` joins the words
around it or the filters around it. Between a word and a filter it cannot
(the notes of either would have to be a union of a `MATCH` and a filter, with
nothing to rank the notes of the filter by), and it is **the word `OR`**, as
typed: `meeting OR #work` is the notes tagged *work* that say *meeting* and
*or*. One at either end, while it is being typed, means nothing and is
dropped. The `?` says so. Filters and
exclusions are not part of any alternative: they apply to the whole query.
Consecutive filters joined by `OR` are alternatives of each other
(`#a OR #b`), and go together with the rest (`#a OR #b #c` is *(a or b)
and c*).

**The word being typed.** The last token, when it is a plain word, is also
a prefix, as today; a word with anything after it — a filter, an
exclusion, a phrase — is finished. A single character in that place is not
searched (the floor of #1039: every term that starts with one letter is the
whole vocabulary).

### One SQL statement

The words are one `MATCH`, whose expression is **built**, never copied: each
word and phrase is put between quotes with its quotes doubled, the last
word is followed by `*`, alternatives by `OR`, groups by parentheses,
exclusions by `NOT (…)`. `AND`, `NEAR(`, `*`, `^`, `title:` and a lone
quote are words; they are quoted like every other. The filters are
conditions on `notes`, every value a bound variable.

```sql
SELECT notes.id, notes.path, notes.name, notes.title
FROM notes_fts JOIN notes ON notes.id = notes_fts.rowid
WHERE notes_fts MATCH ?1
  AND (EXISTS (SELECT 1 FROM note_tags t
               WHERE t.note_id = notes.id AND t.tag = ?2))      -- #work
  AND (notes.path >= ?3 AND notes.path < ?4)                    -- in:Projects
  AND (notes.modified >= ?5)                                    -- modified:>…
ORDER BY bm25(notes_fts, 10.0, 1.0) LIMIT ?6
```

- **With words**, the notes are ranked by bm25, title ten times the body, at
  most 200. By relevance, that statement picks twice as many, and what the
  words do not say — an exact name, the words close together, a recent note,
  a linked one — puts those in order (#1506, [the
  record](../../records/search-rework.md#ranking-and-orders-1506)). The #1039
  cap stays: a last word of one to four letters is ranked over the first
  20 000 matches that pass the filters, in the index's own order, found by a first statement that stops at the cap.
- **By last modified or by name** (#1506), with words or without, every match
  counts and the cap does not apply; a page of filters starts after the last
  row's place in that order.
- **Without words** — filters, or exclusions alone — there is nothing to
  rank, and the notes come in path order unless another is asked for, a page
  of 500 at a time from where the last row stood (`(path, id) > (?, ?)`), with the count read from the index
  after the first page is on screen (#1037). The count waits in the same line
  as the searches (`_turn`), so one a newer query superseded is never run and
  one that is superseded while it runs is dropped. A word left out is asked
  of the word index once per statement, `notes.id NOT IN (SELECT rowid FROM
  notes_fts WHERE notes_fts MATCH ?)`, for the page and the count alike. Asked
  note by note instead (`NOT EXISTS … notes_fts.rowid = notes.id`, which the
  index honours: `INDEX 0:=M2`) a page costs 16 ms for a rare word and 32 ms
  for one in 60 % of the notes, but 31 s for one in every note, which holds
  the index connection — every search and every index write behind it — for
  as long. As a set a page costs 2, 75 and 307 ms at a million notes, the
  word being in a thousandth, 60 % and all of them, so there is one form and
  no choice to make.
- **A filter** is `EXISTS` on the row of a table whose key leads with the
  note: `note_tags (tag, note_id)`, `frontmatter_fields (key, value,
  note_id)`, `note_links (from_note)`; `linksto:` is an `IN` over the
  referrers of the notes a name answers, `note_stems (stem)` then
  `links_to (to_note)`; the folder is a range of the unique `path`, `folder/`
  to `folder0` (`0` follows `/`), with no `LIKE`; a date is a range of
  `notes_recent (is_dir, modified)` or `notes_created (is_dir, created)`.
  Negated, each is the same condition under `NOT`.
- **`notes_created`** and **`notes_name`** are the two indexes added.
  `created` had none, and a `created:` filter alone would read the table; a
  list by name would sort every note that passes, for each of its pages. They
  are made where the other after-the-fact indexes are (`ensureCreatedIndex` and
  `ensureNameIndex`, beside `ensureRecentIndex`, from `ensureDerived`, and with the schema's own
  `CREATE INDEX IF NOT EXISTS`): no schema bump, and a file from before it
  answers, only slower, until they are built.
- **Every statement is held to its plan** by `test/perf/search_query_perf_test.dart`:
  `EXPLAIN QUERY PLAN` of the heavy combinations — a short prefix with a
  date, a tag, a folder, a field, a link — never reads `notes` whole, and
  the timings are printed, with their bars behind `NIMAN_PERF`.

**Known limit.** A list of filters without words walks `notes` in path order
(the unique `path` index) checking each note against the filters, and stops
when a page is full. For a filter most notes pass the page fills at once;
for a rare one — a tag on a thousand notes of a million — the walk reads on
until it has found the page or the end. It is an index walk with an index
lookup per note, measured at 60 ms for the first page of such a tag at a
million notes, and it grows with the library, not with the matches. A
probe that picks the narrowest filter and drives from it is the next step
if that is ever too slow.

### Contains, with filters

**Contains** reads the notes themselves, as it does today. With filters or
exclusions in the box it reads only the notes they name: a page at a time
off the index (`QueryNoteSource`), an exclusion asked of the word index note
by note like any other page. The words are what it looks for, as typed: phrases without their
quotes, `OR` as the text it is, exclusions and filters taken out. A query
with filters and no words in Contains mode is the list of its filters.

### Replace

A replace goes through **the notes the query finds**: the scope is the
query itself (`ReplaceSource.scope`). Whole words ask the index for the
notes the full query names; Contains and a regular expression read the notes
the filters name. The term replaced is the words of the query, as typed; a
query of alternatives has no one text to replace, and offers no Replace,
nor does one of filters alone. A replace of one note (*Replace in this
note…*) is that note, whatever the query says.

### The interface

- **Chips** under the field and its toolbar — under, so a chip that comes
  and goes moves nothing the thumb is on — one per recognised filter, in the
  short form, with the icon of its kind. The delete button takes the filter
  out of the text, its space with it.
- **Filters** is a menu that writes a filter into the text: *Tag* (a name),
  *Folder* (the folder picker), *Modified since / before* and *Created
  since / before* (a date picker: `modified:>=2026-11-01`), *Has links*,
  *Kind of note* (`type:`), *Links to* (the note picker).
- **`?`** shows the grammar, one line to each row of the table.
- **Phone and desktop.** On a pointer the Filters and the help sit in the
  toolbar row under the field, after Replace, which comes and goes on the
  side the row grows from; on a phone, where that row holds the mode switch
  and has no room, the Filters sit in the field, after its clear button, and
  the help is the last entry of their menu.
- The prefix icon of the field is the filter's when the text holds a filter
  or an exclusion.

### What changes in the code

- `lib/src/search/query/` — `search_query.dart` (the parsed query and its
  words), `query_filter.dart`, `query_dates.dart`, `query_parser.dart`,
  `query_compiler.dart` (the statements), `query_filter_sql.dart` (a filter
  as a condition), `query_note_source.dart` (the notes of a query of
  filters, for a scan).
- `SearchSource.search(SearchQuery, …)` replaces the FTS string, and gains
  `count(query, id:)` and `fieldKeys()`; the contains scan gains `within`. `search/query.dart` keeps the
  plain `buildFtsQuery` the wikilink suggester asks for.
- `ui/search_filter_chips.dart`, `search_filters_button.dart`,
  `search_help_dialog.dart`, `search_query_pager.dart` (the field pager,
  made general); the Home's saved search tile reads the same grammar.
- Kanban and `todo` query blocks have their own queries
  (`notesWithTagField`, the block parsers) and are untouched.

### Out of this phase

The issues built on this one since — the sort order and the saved and recent
searches (#1462), the retry inside words (#1504), the passages (#1505), the
ranking (#1506) — are in [the record](../../records/search-rework.md). Left
out: `has:task` (deferred to #1529: the
index holds no task), an `OR` between a word and a filter (a union of the `MATCH` and
the filter, with nothing to rank its notes by), regular expressions in the
query, parentheses, and relative dates (`today`, `7d`).
