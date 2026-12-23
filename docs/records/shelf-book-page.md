# A library book's page (#1524)

Part of the Shelf work (#1518, [the design](../design/shelf/README.md)): the
page of one EPUB, PDF or comic of the library, with its read state, stars,
review and highlights. The engine is `lib/src/shelf/book/`, the screen
`lib/src/ui/shelf/book/`.

## Where each thing comes from

| On the page | Read from |
|---|---|
| Title, authors, series, year, publisher, language, cover | The index and the covers' cache, as on the grid |
| The description | The book's file, when the page opens and when the file is another (`BookDescriptions`) |
| The place, how far | The book's entry in `.niman/reading.json` |
| The catalog it came from | The book's entry in `.niman/books.json` |
| Stars, the day it was read, the review | The first companion note, **on disk** |
| Highlights and annotations | Every companion note, on disk |

The verdict is read from the note and not from the index, which may lag a write
by a moment. The read state is the grid's, by one function
(`ShelfReadState.of`): a page and a tile cannot disagree.

With `LibraryFeature.annotations` off, no note is looked up, read or written,
and the page has none of those parts.

## The writes

`LibraryLocalBooks` writes through `VerdictNotes`
([annotations.md](annotations.md)).

- **One after another, in the order asked.** Each part is a change of one note:
  two quick taps on the stars end on the second, and a review saved meanwhile
  loses neither. A write that fails fails for its caller and blocks none.
- **Only in its own library.** One `LibraryLocalBooks` belongs to one
  `LibraryShelf`. A review may be written late, from a page that is gone; once
  its library is closed the write fails, rather than make a companion note in
  the library opened after it.
- **An open editor of the companion note is saved first**, and that one alone
  (`UnsavedTracker.saveUnder`). Saving every open text would wait for the
  review, which waits for the write in hand. After the write the note's editors
  are told to look at the file (`notifyDiskChanged`); the pane on screen is not
  reloaded, since it may be the book itself, which would go back to the place
  it was opened at.

## The review

It is a text the disk may not have yet, so it is one of `UnsavedTracker`'s,
under the **book's** path: closing the window, leaving the library, a sync and
a delete treat it as they treat a note being edited. It is written when the
field loses the focus, when the app is hidden, a moment after the last key, and
when the page goes; one that could not be written when its page went is held
and tried again, and given back to the page if it opens again.

A change of the note shows in the field unless the field has text of its own
not written yet.

## Deleting the book

**Delete** ends the page's actions: a text button in the error colour on a wide
page, the last entry of the **⋮** menu, under a divider, on a narrow one. Chosen
over the foot of the page, which many highlights push far down, and over a **⋮**
menu on wide pages too, which would hold one entry.

It is the grid's delete (`ShelfBookActions.deleteBook`), which is the tree's
(`ShellRowActions.delete`): the page only says when.

- **What was chosen is written first.** The stars and the read state on their
  way are waited for, and none is taken until the delete ends
  (`LocalBookController.deleteWith`): written after it, they would make the
  companion note of a book that is gone.
- **The open editors save before the question, not after it.** The review being
  typed may be what makes the companion note, and the question is asked only
  when there is one. Turning back leaves it written.
- **The page closes when the delete says the book went**, without waiting for
  the index; the index's own word, if it comes first, closes it as before.
- **With the trash off** it says so when pressed, as the selection's bar does.
  A greyed button would have to follow the setting while the page is open.

## Reading again from the start

`ReadingPositions.startOver` takes the place away and leaves the entry **dated
now**: the sync merges the entries by their time, so a place written before on
another device does not come back, where an entry removed would let it. What is
no place in the entry (the dictionary's language, the comic's choice) stays.

A reader that has the file open is told before the write
(`ReadingPositions.restarts`, synchronous): it goes to its start and drops the
place it had not written yet, which would otherwise land after. A file being
opened at that moment does not go to the place it has already read.

The finished day stays: it is what the reader said, not where they are.
