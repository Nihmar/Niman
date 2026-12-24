# The Shelf's books in the index (#1522)

Part of the Shelf work (#1518, [the design](../design/shelf/README.md)). The
Shelf draws every EPUB, PDF and comic of a library with its cover, its title
and its authors, in an order, a page at a time. This record is the engine under
it: `lib/src/db/shelf_books_table.dart` and `lib/src/shelf/`. The covers have
[a record of their own](shelf-covers.md). The grid and its filters have [theirs](shelf-grid.md) (#1523); the book's page
is #1524.

## The rows

`shelf_books` has one row for every book of `notes`, by the same id, and
`shelf_authors` one for every author of a book, in the book's order.

- **SQLite keeps them, through triggers on `notes`**, as it keeps `tag_counts`
  and `stem_trigrams`. A walk, a save, a move, a sync or a delete keeps the
  shelf without knowing of it, and there is no comparing of two lists to find
  what changed.
- **The shelf is whole before any book is opened.** A row starts *waiting*, with
  the key of the file's name for its title. Reading the file fills it in.
- **A file whose size or time changed waits again**, and shows what it said
  before until it is read. Its fingerprint goes at once: a cover made of the new
  content is never kept under the old one's. A rename reads nothing again. A file that becomes
  another kind starts afresh: what the EPUB said is not the PDF's.
- **No schema bump.** The issue planned one, after the search's
  (#1507–#1509). A bump wipes the index file and reads every note again, on
  every device, for tables no note is in. They are made on a file from before
  them behind the tree, as the Home's indexes are (`ensureDerived`), from the
  rows on hand. An upgrade of the index drops them with the rest.
- **The year and the publisher came later**, on tables already filled. An index
  from before them gets the columns where it is (`ensureShelfBooks`), and the
  EPUBs and comics already read are set back to *waiting*, once, in the same
  transaction: they are read again behind the Shelf and show what they had
  meanwhile. PDFs are not, since they say neither. Still no bump, for the same
  reason.
- **The chapters came later still**, the same way, and only the EPUBs are read
  again. The number is of the spine's files the zip holds: which of them have no
  text is known only by converting each, which is the reader's. The reader's own
  count is written with the place (`chapterNumber` and `chapters` in
  `.niman/reading.json`) and wins over this one. The order's key
  (`chapters_key`, the count negated with a sentinel for none) is filled from
  the count where the column is already there, so nothing is read again for it;
  its indexes are added where the tables lack them.
- **The description is not here.** It is one or two kilobytes against a row of a
  few hundred bytes, every page of the grid would carry it, and only the page of
  one book shows it. `BookDescriptions` reads it off the file when that page
  asks, once for a fingerprint.
- Nothing here is of the library's own: delete the index and the files fill it
  again.

### What is written

`ShelfBookStore.write` writes what a file said **for the file as it was
found**: the row must still have the size, the time and the kind the job read.
A row that moved on is left alone, and its file waits its turn.

An author is ordered by the name as the book files it (`Svevo, Italo`). A book
that does not say is taken to write the surname last. A book with no author, or
no series, has the last character there is for its key, and comes after the
others. The place in a series is ordered as file names are, so `2` comes before
`10` and `Annual 1` is a place too.

### The orders

Title, author, series, year, date added and chapters, each over every kind or
one. The year and the chapter count are kept negated beside themselves
(`year_key`, `chapters_key`), so that the latest and the most come first and
the books without one last while the index is read forwards. Each has an index
that ends in the id, and a page starts where the one before ended (a cursor of
the last row's values), so a page costs the page wherever it is. An order can
also be read the other way round: the direction turns its index around, as the
grid asks, and the books without what it goes by are read after the others, forwards
(`ShelfBookPageQuery`).

Measured on the development machine, 200 000 notes and 50 000 or 100 000 books
(`test/perf/shelf_books_perf_test.dart`):

| What | Cost |
|---|---|
| A page of 60, first or half-way, any order | 0.3–2 ms |
| The triggers on a note that is no book | 2 µs when it is added, 4 µs when it is written again |
| Filling an index from before the tables | 0.2 s, behind the tree |
| Finding the next file to read and writing it, 50 000 waiting | 0.7 ms |

## Reading the books

`LibraryShelf` is what an open library hands the UI
(`session.librarySettings.shelf`): the queries, a signal when the rows changed,
the covers, and `want()`, which the Shelf calls when it is opened.

- **Nothing is read before `want()`.** Who never opens the Shelf pays nothing,
  and no file kept only in the cloud is fetched for it.
- `ShelfBookQueue` reads one file at a time, the newest first, each on an
  isolate or on pdfium's worker, and holds it in `FileHolds` meanwhile.
- **Unreadable and busy are two things.** A file that is not what its name says
  is marked *failed* and is not opened again until it changes. A file held by
  another program, or a pdfium that did not start, is nothing the file said: it
  is tried again after 30 seconds, then a minute, up to half an hour.
- The queue stops with the library, at once. The file in hand is let go of when
  its read ends, and what it said is not written.
- A write already begun is waited for: the Shelf's writes run beside the
  indexer's (`Indexer.beside`), so the index never closes in the middle of one.

| Kind | What is read |
|---|---|
| EPUB | The container and the package: title, creators with how they are filed and their role, series, year, publisher, language, ISBN or identifier. The description when its page asks. A translator or an illustrator is no author, unless there is no one else. A book under DRM says all this too |
| Comic | `ComicInfo.xml`: `Title`, or `Series` and `Number`; `Writer`; `Year`; `Publisher`; `LanguageISO`. `Summary` when its page asks, and of a CBZ only: a CBR or CB7 is unpacked to be read |
| PDF | `Title` and `Author` of the information dictionary, when they are a person's: a file name, `Microsoft Word - …`, `Untitled` and an account's name are dropped, and the file's own name is shown. XMP is not read |

The **fingerprint** is a SHA-256 over the size, the first 64 KiB and the last
64 KiB: a PDF of 500 MB costs what a small one does. It follows a book through a
rename. A change in the middle of a file, with the same size and the same ends,
is not seen by it.
