# The grid of the library's books (#1523)

Part of the Shelf work (#1518, [the design](../design/shelf/README.md)), over
[the books' index](shelf-books.md) and [their covers](shelf-covers.md). This is
how the grid is filtered, ordered, counted and paged: `lib/src/shelf/grid/`.

## Two kinds of filter

What a **book's file** says (its kind, title, authors, series, the day it came)
is in the index, and is filtered and ordered there.

What its **reader made of it** is not, and is not copied into it:

| What | Where it is |
|---|---|
| A place, how far it is and in which chapter | `.niman/reading.json` |
| Where the file came from | `.niman/books.json` |
| Stars, and *read* | `rating` and `finished` of the companion note |
| A review, annotations | The companion note's text |

`ShelfFactsReader` gathers these into `ShelfFacts`, sets of book ids. They are
the size of what somebody did, not of the library, and a filter by one of them
is a set the index is asked for, or the others.

- **Why not columns.** Two of the sources are files the sync writes, the others
  are notes: a column would be a third copy to keep in step with each.
- The facts are read when the grid asks and kept until something they come from
  changes: the index, a place written by a reader, an origin recorded, or either
  file brought by the sync (`LibraryShelf`).
- A book with several companion notes takes its stars, its date and its review
  from the first by path, the one they are written to. Annotations count in any.
- **A note's text is read only when a filter asks for it** (*With a review*,
  *With highlights*), on an isolate, and again only when the note changes.

## The read states

A book has exactly one, so the three counts add up to the books:

- **Read**: its note has a `finished` date, whatever its place.
- **Reading**: it has a place, short of the end (`readingFinished`), and no
  such date.
- **Unread**: neither. A book left at its last page and never said to be read is
  here: the app does not decide that somebody finished a book.

The Reading row is the books of that state, the latest first.

## The orders

Title, author, year, date added and chapters are the index's. **Last read**
and **rating** have some books to put first, and the facts know their order:
those come first, by id, and the rest follow by title. A page's cursor says how
many of the first were given, or where in the rest it is.

Each order has its own direction, and the user can turn it over: ascending and
descending are passed to the index with the order, the ranked lists turned
around, and the unread states' groups and each group's title order reversed.
The books without the value an order goes by come after the others either way.
In the index their key is a sentinel, greater than any other
(`ShelfBookOrder.unknown`), so an order turned over is read in two stretches
(`ShelfBookPageQuery`): the books below the sentinel backwards, then the ones at
it forwards. Both are seeks of the same index, and a cursor's own key says
which one it is in.

**Chapters** goes by the number the tile shows, the most first. The index has
the spine's count and the facts the reader's own, of the few books opened: the
page is read from the index without those books, the same page of those books
is read by their ids, and the two are merged by SQLite, which sorts two pages at
most and never the library.

**Unread first** is three pages one after the other: the unread books, those
being read, the read ones, each by title (chosen by the user, 2026-12-23). The
unread are the index's titles without the ids the facts name, as their filter
has them, and the other two groups are those ids: no read state is in the index,
and none has to be. The cursor says which group a page ended in. A book opened
or marked as read changes group when the grid reads again what it had loaded,
and the grid stays where it was scrolled, as in the order of the last read.

With a series chosen the title's place is taken by the place in the series.

## The search

Every word has to be in the title or in an author, in any order, whatever the
case and the accents. The file's name stands for the title only of a book that
has none.

## The cost

Measured on the development machine, 200 000 notes and 50 000 books, 2000 of
them opened, rated and from a catalog (`test/perf/shelf_grid_perf_test.dart`):

| What | Cost |
|---|---|
| A page of 60, any filter, any order | 1–3 ms |
| A search no book answers | 20–35 ms |
| The authors that match a word | 2–15 ms |
| Reading the facts again, with the counts | 170–270 ms |

## What is done to the books from the grid

A tile and a card of the Reading row have the same menu, and the books selected
have what of it makes sense for many (`ui/shelf/actions/`).

- **The menu is the tree's**: `showActionSheet`, a sheet under a thumb and a menu
  at the pointer; a hold, a right click, the menu key. The stars are a row in
  it (`LocalBookStars`, the page's own), so a rating is two taps.
- **The selection is the tree's `TreeMarks`**, held by `ShelfPlace` through
  `ShelfSelection`, which follows the grid: after each read it keeps the books
  still under the filter — asked of the index when the list is not all loaded —,
  and another library ends it. A range is over the books loaded, which are those
  one can click.
- **Select all is all**: `ShelfGridSource.paths` answers with the paths of every
  book that passes the filter, one query without a page's reads, so it does not
  stop at the page loaded.
- **The bar lies over the foot of the page**, not in the header's place: the
  header scrolls away with the books, and its height is not one. The page ends
  with room for the bar whether it is there or not, so the last row is never
  under it and nothing moves when a selection starts or ends. The box and the
  outline are drawn over the cover.
- **Writes are one queue.** The menu and the bar write through the
  `LibraryLocalBooks` the book's page uses (`LocalBookBatch`), so a review being
  saved and a rating of fifty books do not cross. A batch is one entry of the
  queue: the companions are looked up once for all of it — each lookup resolves
  every declared link of the library —, a book that fails does not stop the
  others, and `LibraryShelf.quietly` makes the grid read again once, at its end.
- **Delete is the tree's**, handed over by the shell (`ShelfBookHost.delete`):
  the open editors, the companion notes' question for one file, the Undo. Two
  things are the Books' own. Several are asked about once, because Select all is
  one key and may be a thousand books. And with the trash off nothing is
  deleted: the tree asks *delete for good?*, but a place that shows covers and
  not files is not where a file should be lost.
- **A copy goes through the save dialog or into a folder.** The dialog's plugin
  takes bytes, not a path, on every platform, and on the desktops writes them
  itself: there is no asking for a place first and copying after without
  emptying the file chosen. So a book is read on an isolate up to a limit
  (`largestThroughDialog`), and beyond it, or for several, a folder is asked for
  and the files are copied by the system on an isolate, each name claimed with
  an exclusive create so that nothing is written over.
