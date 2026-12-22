# The contents of a book — the screens, and the decisions

The mockups the contents panel was chosen from (2026-12-16), before any code.
On a desktop a book's contents were a menu that covered the text, as high as
the window, opened at the first of sixty chapters and gone at every pick. They
are in `html/`, drawn in Niman's dark palette with invented books; where a
mockup and the app disagree, the app is what ships. How it works is
[docs/records/epub-reader.md](../../records/epub-reader.md).

| Screen | Mockup |
|---|---|
| A panel beside the text, open while reading | [Beside](html/1-Beside.html) |
| The same in full screen | [Full screen](html/2-FullScreen.html) |
| The filter | [Filter](html/3-Filter.html) |
| Two panes: each book has its own | [Split](html/4-Split.html) |
| A narrow window: over the text | [Over](html/5-Over.html) |
| A book opened from outside any library | [Outside](html/6-Outside.html) |
| A PDF, its entries nested | [PDF](html/7-PDF.html) |
| A phone: the sheet, at the chapter being read | [Phone](html/8-Phone.html) |
| Not taken: a tab of the notes' side panel | [Side panel](html/Alternative-Dock.html) |
| Not taken: the menu, lower and with a filter | [Menu](html/Alternative-Menu.html) |

## Why the reader's own panel

- **The notes' side panel** is where a note's outline is, and one place for
  both would have been the plain answer. But it belongs to the library's
  window: it is not there in full screen, nor for a book opened from outside a
  library, so those would have needed a second shape; its other tabs have
  nothing to say of a book; and with two panes it speaks of the active one
  only. (It does share its column with the reader's panel, see below.)
- **A better menu** was the smallest change, and still covered the text and
  went at every pick: looking for a passage over three chapters is opening it
  three times.

## Decided with them

- **It stays open, and follows the reading.** The list moves only when the
  chapter being read has left it, and never under the pointer of someone
  looking through it.
- **Each entry says where it begins**: a share of the book, or a PDF's page. A
  book's pages depend on the window, so they are not given.
- **The room decides the shape, not the platform.** With 480 pixels left to
  the text beside its 300, the panel is beside it; with less, over it, and a
  pick puts it away. A thumb without the room has the sheet.
- **The same for a book and a PDF**, in one piece of code.
- **The notes' side panel stays, and takes turns with the panel** (changed
  2026-12-17; first it was "with both open there are two columns at the
  right, each with its own button"). The owner tried it on Windows with the
  side panel open: two columns side by side, the side panel empty for a book,
  and the panel glued square inside the text's island. One right column is
  what the window has, so now a reader's panel beside the text stands in the
  side panel's place, as an island of its own (the gap and the corners of the
  side panel's, the book's island beside it with its own four), and the side
  panel is not shown meanwhile. The last one asked for wins: the side
  panel's button, its shortcut or a command that opens one of its panes puts the
  reader's panel away, and the reader's button puts the side panel away. The
  side panel's *open or shut* is remembered, not changed, so it is back as it
  was when the panel goes or another kind of file takes the pane. Where there
  is no column to share, the panel stays a strip of its pane: in a split
  window (the side panel speaks for the focused pane, and hiding it by focus
  would move the layout at every click), in full screen and for a book from
  outside any library.
- **The column is the reader's while its file is on stage** (changed
  2026-12-22; before, the side panel came back whenever the reader's panel was
  shut, and "the last one asked for wins"). In use the side panel beside a book
  was a calendar or an empty outline, and a book's own contents were one press
  further. Now a reader's file never has the side panel beside it: its panel
  opens with it where the side panel is open, the side panel's button and
  shortcut are the panel's, and shut, the text has the width. What the reader
  does to the panel is remembered apart from the side panel's *open or shut*,
  so reading without the contents does not close the notes' outline. While the
  file is being read the island is there, empty, so that the text does not
  move when its contents come.
- **Pages are the panel's second part** (2026-12-17). A PDF's and a comic's
  page grid was a modal sheet. It is the same panel as the contents now, with
  the same three shapes; its button swaps what the panel shows, the lit one
  closes it, and the grid follows the page read, never under the pointer.
- **The panel is not a setting.** The next file opened has it as it was left,
  until the app is closed; nothing is written down.
- **The button does not move**: it is greyed for a file without contents, and
  lit while the panel shows.
