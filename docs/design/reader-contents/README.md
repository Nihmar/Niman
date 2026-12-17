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
  only.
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
- **The notes' side panel stays**: with both open there are two columns at the
  right. Each has its own button.
- **The panel is not a setting.** The next file opened has it as it was left,
  until the app is closed; nothing is written down.
- **The button does not move**: it is greyed for a file without contents, and
  lit while the panel shows.
