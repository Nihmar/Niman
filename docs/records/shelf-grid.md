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
| A place and how far it is | `.niman/reading.json` |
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

Title, author and date added are the index's. **Last read** and **rating** have
some books to put first, and the facts know their order: those come first, by
id, and the rest follow by title. A page's cursor says how many of the first
were given, or where in the rest it is.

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
