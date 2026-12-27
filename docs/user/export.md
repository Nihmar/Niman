# Convert: notes into files, books and pages into notes

Niman turns what it holds into other files — and other files into notes —
through the system's own pickers, with one function: **Convert…**. Nothing
leaves the app except what you ask for, and what leaves is yours to keep: no
account, no format of ours to get back in. The originals always stay.

## Convert…

**Convert…** is in the note's ⋮ menu, in the menu of a row of the tree — a
note, a folder, a book (`.epub`) or a saved web page (`.html`) — in the tree's
empty space (the library's, or the folder shown in the grid), in the menu and
the bar of [marked rows](organization.md#the-tree), in the palette, in
**Settings → Import, convert, export**, in the reader's **⋯** sheet and on a book or a page
opened from outside the library. A drop of web pages on the window, a book or a
page shared to Niman, and the pickers on that same page of the settings (*Convert a
book…*, *Convert a web page…*) open the same dialog with what they were handed.

It asks three things, each only when there is a choice:

| | Notes | A book (EPUB) | A web page |
|---|---|---|---|
| **Format** | HTML, PDF, EPUB, Markdown | notes | a note, EPUB, PDF |
| **How** | one file a note, one book (EPUB) or one PDF, one zip | a note a chapter, or one note | the same, when the page is a book |
| **Where** | outside the app, in a library folder, beside the originals | a library folder, beside the originals | as its format |

- **How** is not asked for a single note. A book — or a page that is a
  [book](organization.md#a-page-that-is-a-book) — is cut into a note a chapter
  (a folder with an `index.md`) or kept as one note.
- **Where**: *outside the app* writes loose files straight into a folder you
  pick once — those of a whole folder, or of the library, into a new folder
  there, named after it — and never one save dialog a file; one file, a zip or
  a book goes through the system's dialog or picker; *into the library* writes
  into a folder of the open library, picked with Niman's own folder picker;
  *beside the originals* puts each result next to its file, under the first
  free name (`name.html`, then `name 2.html`). A book or a page that becomes
  notes is written into the library, so *outside the app* is not offered for it.
  *Beside* is not offered for a zip or a book, for a file that is outside the
  library, or for Markdown: a note made Markdown beside itself would only be a
  copy.
- A selection of several kinds shows a format for each. A file with nothing to
  become — a picture, a PDF — is named in a line as left out; what a folder
  holds beyond its notes is not.
- **PDF** is offered where the machine has something to print with (below). A
  single note or page is always offered it: with no browser or WebView the page
  is drawn instead, after the question a single note's export has always asked.
- The dialog does not remember the last choices.

**The run.** One run goes over everything chosen, a file at a time, with one
progress: the bar, *n of m*, the name of the file in hand and **Stop**. On a
desktop it is a card in the window's bottom-right corner, which holds nothing —
you can keep writing while a long PDF is drawn — and on a phone or a tablet a
sheet at the bottom, which stays until the run ends or you stop it. Neither
changes size as the names and the counts go by. A
folder is counted first on a background thread, so the dialog never freezes on
a library of any size. Only one conversion runs at a time: asking for a second
says so and does nothing.

- **Stop** keeps what is finished, leaves no half file, and starts no next one.
  An engine running a page's print is stopped in a moment.
- A file that fails does not end the run. Two things do: a full disk and a
  print engine that went away; the run ends with what was done.
- On **Android the run goes on when you leave the app**, or turn the screen off,
  under a notification with *n of m*, the file in hand and **Stop**; another
  says how it went when it ends with Niman off screen. The first run asks for
  the permission to show notifications: without it the run goes on all the same,
  unseen. Android lets it work for six hours since Niman was last on screen, and
  then it pauses. Niman swiped away from the recent apps ends the run, and some
  phones close an app in the background to save battery
  ([what to turn on](platforms.md#android)).
- **A run with a PDF in it, or one file whose place the system asks for**, needs
  the screen, and **leaving the app pauses it**; so it is for every run on
  **iOS**, which gives about half a minute in the background. It holds between
  two files and goes on when you come back, as text recognition does. A print
  the pause cut short is tried again, not counted as failed. A zip or a book is
  one file, written by one background task: the pause holds it between two of
  its entries.
- If the app is closed, the finished files stay.
- The notes' unsaved edits are saved first: what is converted is the note as it
  stands. The index is told of the files written in the library as they are
  made.

**The report.** One file that worked says where it went, as a short message,
with **Show in file manager** on a desktop. Anything else ends in a report: how
many were converted and where, which were not and why in plain words, and what
a stop did not reach. **Retry** runs again for those alone, into the same folder
under the same names. A zip or a book that was made but left a note out is not
run again: nothing can be added to a finished archive.

## What each format is

A note made into a file, in any of these ways:

- **Markdown** — the note as it stands, under its own name (`Notes/it.md`
  becomes `it.md`).
- **HTML** — one self-contained page: the note as it reads — read as the
  app reads it, GitHub's Markdown and Niman's own, footnotes and callouts
  included — its pictures
  inside it as `data:` URIs, its formulas drawn as SVG, and a style that
  follows the reader's light or dark system. Nothing else is needed to
  open it — a mail attachment or a USB stick is enough. The picture
  types it can carry are PNG, JPEG, GIF, WebP, BMP and SVG (an SVG goes
  in as a `data:image/svg+xml` URI); a picture of another type stays as
  the note wrote it rather than breaking the page.
- **PDF** — the same page printed: on the paper picked in **Settings →
  Import, convert, export** (A4 unless another is), its paper style, its formulas and
  pictures in place. The machine prints it with its own browser — Edge on
  Windows, a Chromium-family browser on Linux (Chromium, Chrome, Brave,
  Vivaldi, Helium), the system WebView on Android, WebKit on a Mac or an
  iPhone, with nothing to install — so the text stays real: it can be
  selected, searched and copied. On a desktop that has
  none of those browsers the note is drawn instead: a picture of its
  pages, which cannot be selected. That is not what everyone asked for,
  so Niman says it *before* it starts drawing and lets you stop there,
  and says it again when the file is written. An engine that is there and
  cannot print — a browser that refuses, a print that times out — is not
  the same as no engine at all: the note is drawn anyway, and the message
  names the reason. The engine prints with a profile of its own, never
  the one your browser is using, so having Edge open does not stop the
  export. The drawn pages show the note's pictures too — the fallback
  reads and draws them, it does not leave them out — and their pages
  break between two lines, so a page never cuts one in half. A PDF export
  says it is running while it runs — the engine printing, or the pages
  being drawn one by one — and can be stopped from the same dialog: a
  long note is minutes of work, not a hang.
- **EPUB** — the note as a book, for an e-reader: the same page
  (`NoteHtml`) as XHTML, formulas as vectors, pictures inside the file (an
  SVG as an `images/img-N.svg` entry). A book carries the picture types
  EPUB itself does — PNG, JPEG, GIF, WebP and SVG — so a BMP is left out
  of it, though the HTML page still shows it. A book holds its pictures
  inside it, so a picture on the web (`![w](https://…)`) is downloaded
  when the book is written and carried in it, as the PDF's browser fetches
  it while printing — each address once, at most 60 pictures a book, each
  under 15 MB and 30 seconds. One that does not come (offline, not found,
  too large, not a picture, or of a type the book cannot carry), and a
  picture of a file the book cannot carry, is its description instead: the
  text, as a link to where the picture was when it was on the web. The
  note itself is never changed. The HTML page and the PDF keep a picture
  on the web as it is written.
  A `cover:` key in the note's frontmatter names a picture the book opens
  on. A wikilink out has nothing to point at, exactly as on a single HTML
  page.

  The book has a chapter per heading of the **shallowest level the note
  uses at least three times** — the rule the import of a
  [page that is a book](organization.md#a-page-that-is-a-book) reads
  chapters by. A note whose chapters are `#` keeps its `##` as sections
  inside them; a novel kept as one note — a `# Title`, then
  `## Chapter 1`, `## Chapter 2`, … — is a chapter per `##`, each opening
  on a page of its own and listed in the reader's contents by its
  heading. What comes before the first chapter (the title, a summary, the
  author's notes) is a page of its own, named after the note; the
  footnotes are at the end of the last chapter, and a footnote mark or a
  link to a heading of the note still lands where it points. A note with
  no level used three times is one chapter.

A task item prints as the box that marks it, the bullet off, so a
checklist reads as one in the HTML, the PDF and the EPUB — inside a kanban
board's columns and cards too.

A slides note has one more entry in its ⋮, which stays its own and is not
part of Convert: **Export slides as PDF**, one 16:9 page per slide and no
speaker notes, printed the same way as the PDF above (see
[slide notes](slides.md#export)).

A `todo` block (see
[a list of tasks in a note](tasks.md#a-list-of-tasks-in-a-note)) is printed as
the list it is **at the moment of the conversion** — ☐ and ☑ and the words of
each task, links by their labels — in the HTML, the PDF (printed or drawn) and
the EPUB, not as its source; a block with an error prints its error lines. In
a zip or a book the tasks are not at hand, and the block is printed as the code
it is on disk. A [`view` block](view-block.md#printing-and-exporting) is printed
the same way, as a table of the notes it shows then.

A kanban board exports as its board, in every format, while Kanban boards
are on in [Features](features.md) (off, it exports as its sections and
tasks). Each column is a section headed by its name and its number of
cards; each card is a box with its box, its title, its tags and `due:`
as chips, and its body. Links, footnotes and pictures in a card work as
in the rest of the note. Obsidian's settings footer is left out.

- **HTML** — the columns side by side, scrolling sideways; stacked on a
  narrow screen.
- **PDF** — a board prints on its paper on its side when its columns
  fit one row of it, each at least 60 mm wide — up to four on **A4
  landscape**, three on Letter, five on A3 — and standing up otherwise, as
  many to a row as fit (two on A4). A card is never split across two pages. Without a browser
  engine the board is drawn the same way, as pictures of the pages.
- **EPUB** — the columns one after another, since an e-reader's page is
  narrow.

A link to another note becomes the text it shows on a page exported on
its own — a wikilink highlighted, a Markdown link its own words — since
one page has nothing to point at; a link to a website stays a link.
Convert several notes, below, and their note-to-note links become links.

### A book's metadata

An EPUB takes its metadata from the frontmatter: the note's own for a
single note, `index.md`'s for a folder or the library made one book — the note the
book's author writes the metadata in, when the exported folder has one at
its root. When there is no `index.md`, or it carries no frontmatter, the
conversion asks first: the book would carry the folder's name and no author,
cover or series, and the dialog lets you stop and write the note before
going on. The keys are the usual ones, so a note written for another tool
reads the same here:

```
---
title: The book
author: [Ada Lovelace, Alan Turing]
language: en
series: Notes
series_index: 2
cover: cover.png
tags: [geometry, notes]
description: What the book is.
publisher: Niman Press
published: 2026-09-25
rights: Public domain
identifier: 978-3-16-148410-0
---
```

`title` and `language` override the export's own (the note's display name
and the app's language), `authors:` is read as `author:` and `lang:` as
`language:`, `identifier:` — or `isbn:` — is the book's identifier (an
ISBN is written `urn:isbn:` and its digits),
`tags` become the book's subjects, `cover:`
names the picture the book opens on, and `published:` — not `date:`,
which is the note's own — the book's date. The Markdown cheatsheet
carries the same example, under **EPUB metadata**.

A reader — Apple Books, Kobo, KOReader, Calibre — knows a book by its
identifier, and keeps the reading position and the highlights on it. Export
the same note or folder again and it is still **the same book**: with no
`identifier:` or `isbn:`, the identifier is made from the note's or the
folder's path in the library, so it is the same on every export (rename or
move the note and it is a new book). Two notes are two books.

## Several notes: files, a book, one PDF or a zip

A folder, the whole library or [marked rows](organization.md#the-tree) are
several notes, and **How** says what they become:

- **One file a note** — each note its own file, loose, in the format chosen:
  Markdown (the file's own bytes, not the note read and written back), HTML
  (a page with its pictures inside it), PDF (printed one at a time on the
  paper picked in Settings) or EPUB (a book of its own, one chapter a note).
  The subfolders stay as they are. Links between the notes converted point at
  the files they became — relative, with their heading anchors — for HTML and
  PDF; a link to a note outside the set, and an attachment, reads as on a
  single note's export. In an EPUB a link to another note stays text. Loose
  files are the notes only: attachments are not copied. A name already taken
  gets the next free one; nothing is overwritten.
- The **Manuscript** of a [project](projects.md#reading-and-converting-the-book)
  is converted as its book: its scenes, in its order.
- **One book** (EPUB only) — the folder or the selection as **one book**: every
  Markdown note is a chapter, in name order (below), with a table of contents —
  nested by folder: a folder is an entry with its chapters under it, and a
  folder's `00 …` note, the page a part opens on, is that entry — and links
  between the chapters. The pictures the chapters show travel inside the book,
  each one once; an attachment no chapter shows is left out. The book's
  metadata and cover are the `index.md` frontmatter at the exported folder's
  root, and that note is also the book's first chapter, after the cover page,
  wherever its name sorts: the page with the title and the contents opens the
  book. It is the way back from
  [converting a book into notes](organization.md#converting-a-book-into-notes):
  the converted folder's `index.md`, numbered chapters and pictures make the
  book again, with its metadata and cover. A selection's chapters follow the
  tree's name order.
- **One PDF** (PDF only, up to 500 notes) — the folder or the selection as **one
  document**, on the paper picked in Settings: a page of contents, then every
  Markdown note from a new page, in the same order as a book's chapters. The
  contents list the notes under their folders and link to them, without page
  numbers. A link from one note to another, to a heading or to a block leads
  there inside the document; an attachment, and a note outside the set, reads
  as on a single note's export. A Kanban board stands up like the other pages,
  its columns wrapping, instead of lying on its side.
- **One zip** — Markdown: the subtree as it is on disk, attachments included;
  HTML: every note a page at its own relative path, the other files copied
  beside it, a picture used by several notes stored once, a link between two
  notes of the set (or to any other file of the folder) relative, one to
  something outside the folder left as the note wrote it; PDF: every note **its
  own PDF** at its relative path, the other files beside them, links pointing
  at the other PDFs.

Loose files, one PDF of several notes and a zip of PDFs need something to print with, as a single note's
PDF does; where the machine has neither a browser nor a system WebView, **PDF**
is offered for one note or page only.

**The order** of a folder's contents, in every format, is by name, numbers
in numeric order, as the tree sorts names — folders and notes together:
capitals and small letters are not told apart, nor accents, and numbers go
by their value, so `Chapter 2` comes before `Chapter 10`. (The tree itself
lists folders before notes; a conversion does not, so that `01 Preface.md`,
`02 Part One/` and `03 Epilogue.md` read in that order.) In a book that is
the order of the chapters, the contents and the spine: a book you convert
into notes (and so number its chapters and parts) reads in order when you
convert it again, with `index.md` first.

Anything whose name starts with a dot (`.niman`, `.trash`, `.history`,
`.draft.md`) is not part of a conversion, folders and files alike: those
are the app's own corners, and the tree that lists a library does not
show them either. An empty folder is kept in the Markdown, HTML and PDF
zips; a book has no folders to keep, and a folder with no Markdown note
at all is refused there — there would be no chapter to read.

The zip is streamed while it is written, one entry at a time, so a
library of any size is converted without the whole of it ever being in memory.
A cancelled run removes the half-written zip — unless Windows has not
let go of the file yet, and then the app says so. A zip never overwrites the
last one: a second zip of the same folder, placed outside the app, is written as
`name (2).zip` beside it. A zip made from a selection is called `Selection.zip`.
The loose files of a selection get no folder of their own: they go straight
into the folder you picked, beside what is there. Notes picked from different
folders keep those folders inside it, from the deepest one that holds them all:
`Trips/Lisbon.md` and `Work/Plan.md` land in `Trips` and `Work`, joining a
folder of that name that is there already.

**A note that cannot be made does not end the run.** Loose files, and a
Markdown, HTML or PDF zip, leave out a note they cannot read, build or print,
and go on with the rest; the report lists what was left out and why; one PDF of several notes does the same. If not one
file could be written to a zip, it fails and no zip is left. A book is different:
a book missing a chapter is not that book, so an EPUB that cannot make one of
its chapters fails whole.

**One PDF is laid out whole** by the browser or the system's web view, which
holds it all in memory. So it is offered for up to 500 notes, and it stops when
their text passes 24 MB on Linux and Windows, or 6 MB where the system's web
view prints; the report then says to make a zip, which has no such limit.

## Books and web pages

A book (`.epub`) becomes a note a chapter, or one note; a web page becomes a
note, an EPUB or a PDF — see
[converting a book into notes](organization.md#converting-a-book-into-notes)
and [converting a web page into a note](organization.md#converting-a-web-page-into-a-note).
They can be converted with notes in the same run: a selection of marked rows
may hold several books and pages, and each is converted in turn, a page as a
page. Pages made EPUBs go up to four at once on a computer. A page made an EPUB or a PDF is converted into a note first, in memory: the
only file written is the finished one, where you asked for it. The one exception
is a PDF printed by a browser engine, which
[reads and writes files](organization.md#a-web-page-as-an-epub-or-a-pdf).

## Where it goes

- **Outside the app** — through the system's own dialog, as
  [below](#where-it-lands): the save dialog for one file, the folder picker for
  a zip or a book, and, for loose files, a folder picked once. The files of
  a selection are written straight into it, each under the first free name; for
  a whole folder, or the library, a new folder named after it is made there.
- **Into the library** — written into a folder of the open library, picked with
  Niman's own folder picker (the one **Move to…** uses, which can also make a
  folder that does not exist yet). It starts on the note's own folder; for a
  folder or a selection, on the folder that holds it — the top of the library
  for the library itself; for a book or page in the library, where it is. The
  files are ordinary files of the library, in the tree: no system dialog is
  opened, and the tree shows their folder when the run is over (the one folder
  they share, when there are several). As outside the app, a selection's
  files go straight into the folder picked, and only a whole folder, or the
  library, gets a new one there; a book cut into chapters has its own, named
  after the book.
- **Beside the originals** — each result next to its file, as above.

Into the library, a file never replaces one that is there: it takes the
library's own name for a copy, the first free of `name.pdf`, `name_1.pdf`,
`name_2.pdf` and so on (`Docs.zip`, `Docs_1.zip` for a folder's zip, and
`Docs.epub` for its book); the loose files of several notes are numbered
`name 2.pdf`, `name 3.pdf`. It is written whole under a hidden name first
and renamed when it is finished, so the library never sees half a file.

A folder can be converted **into itself** — pick the folder as the
destination. The zip being written is hidden while it grows and the walk
skips what is hidden, so it never holds itself; a zip or book left there by
an earlier run is a file of the folder like any other, and the next run
carries it. A note made Markdown into its own folder is a copy of it,
`name_1.md`.

It is the same on every platform: into the library is plain files; outside
the app is the system's dialog or picker, as the platforms differ in
[where it opens](platforms.md#where-an-exports-dialog-opens).

## Where it lands

Outside the app, the save dialog on the desktop, or the system picker on
Android, decides.
Where it opens is the library's choice (**Settings → Folders and paths →
Export folder**, #1286): wherever the system opens it — the home folder on
Linux, the last one used elsewhere — or **this library's folder**. On
Android the library's folder is the place the picker starts from when a
note is saved; a folder's zip is placed with the system's folder picker,
which takes no starting place. On a Mac and an iPhone the system chooses
(see [platforms](platforms.md#where-an-exports-dialog-opens)).
Niman says where it went when it is done — for a file written into the
library, by its path in the library — as a short message for one file, as the
report for more. The message goes away on its own after a few seconds; on a
wide window it also has a close button, and on desktop it offers **Show in
file manager** to open the folder with the file selected. Nothing waits for you
to press it.
