# Changelog

All notable changes to Niman, newest version first.

This file ships inside the build and feeds the in-app changelog (the
launch dialog after an update and the screen under Settings → Help and
info). Update it in the release commit, before the tag.

## [0.6.9] - 2027-01-02

A quicker **Keep one**, and a notification that does not keep you waiting.

**Projects are still under heavy development:** how they work may change in
future updates.

### Changed
- **Attachments** (#1697): **Keep one** is quicker for a file whose name is made of common words, where it could still take half a minute on a phone.
- **Debug log** (#1698): on Android, it says whether the **Keep Niman open** notification came up, and what may hide it.

### Fixed
- **Android** (#1698): the **Keep Niman open** notification asks to be shown as soon as Niman starts. Android could hold it back for ten seconds, and Niman opened again after a force stop seemed to have none.

## [0.6.8] - 2027-01-02

The books you have twice, and a desktop made for the pointer.

**Duplicates**, in Books, lists the books your library has more than once:
identical files, and the ones that look like one book by their identifier or by
their title and author, in different formats too. You choose which to keep, and
the others go to the trash.

On Linux, Windows and macOS, menus, dialogs and pickers are sized for the
pointer. Phones and tablets keep what they had.

**Projects are still under heavy development:** how they work may change in
future updates.

### Added
- **Books** (#1696): **Duplicates**, under the read states; on a phone it is the last chip of their row. **Keep one** asks first, and says what cannot pass to the book you keep. Links, notes, highlights and tasks follow it, and one **Undo** brings everything back. It needs the library's trash on.
- **Books** (#1696): **Not duplicates** takes a group off the list, here and on the devices you sync with.

### Changed
- **Attachments** (#1696): **Keep one** is quicker in a library with many saved web pages, where it could take minutes on a phone.
- **Desktop** (#1695): dialogs are panels and buttons are rectangles, as in the Settings window, and a new event opens beside its button.
- **Desktop** (#1695): the right-click menu in Notes puts opening first and shows the keys, with **New** and **Copy** as submenus on a file.
- **Desktop** (#1695): **Move** shows the tree of the folders, opened where the file is.
- **Desktop** (#1695): a bar under the note has the words, links, tasks and the saved state, and the switch **Source**, **WYSIWYG** and **Read**, which replaces the eye.
- **Desktop** (#1695): an empty pane lists what you can open with its keys, and the recent notes. A kanban board in a narrow pane keeps its columns side by side.
- **Settings** (#1695): on a computer, a value picked from a list is a drop-down field.

### Fixed
- **Settings** (#1694): `Esc` with a drop-down open closes the drop-down, not the whole window.
- **Editor** (#1694): in a table, the cells after a formula stay in their columns.
- **Journal** (#1694): the time of an event stays on one line.
- **Home** (#1694): the *Today's journal* tile shows the text of the entry, not its Markdown.
- **Notes** (#1694): *Pin to home widget* is offered on Android alone, the only platform that has it.

## [0.6.7] - 2027-01-02

A debug log that says how quick Niman feels.

**Projects are still under heavy development:** how they work may change in
future updates.

### Changed
- **Debug log** (#1692): every sheet, dialog, menu and page says how long it took to open and to close, by its name in the code and never by a text on it.
- **Debug log** (#1692): the times of the places, the notes and the search now end when the screen is drawn, and no longer when the drawing starts. They read higher than in earlier versions, and are not comparable with them.

## [0.6.6] - 2027-01-02

For the phones that close Niman while you are elsewhere.

**Projects are still under heavy development:** how they work may change in
future updates.

### Added
- **Android** (#1691): **Keep Niman open**, in *Settings → General*, off until you turn it on. A fixed notification asks Android not to close Niman in the background. It uses a little more battery, the sync still waits for Niman to be on screen, and a phone with a strict battery manager may close it all the same: the debug log says why.

## [0.6.5] - 2027-01-02

Less to wait for when Niman starts, and a new task one tap away.

**Projects are still under heavy development:** how they work may change in
future updates.

### Changed
- **Todo** (#1690): on a phone, **+** in Todo adds a task at once. Held, it opens the **New** sheet. In Home, Notes and the Journal it works as before.
- **Start** (#1689): Niman no longer checks its whole settings database before the first screen: it reads the settings alone, and checks the rest ten seconds later.
- **History** (#1689): opening a library no longer goes through every old version of every note, only those of the notes changed since. The first time after this update still goes through them all.
- **Debug log** (#1689): on Android, the log says why the system closed Niman the last three times. If your phone closes it in the background, that is the place to look.

## [0.6.4] - 2027-01-01

A phone's Niman closer to Android, a smaller download, and quicker typing.

On a phone the menus of a note and of a row are sheets, with the four actions
you use most at the head and **Delete** always in sight. Search is one bar, a
task is edited in a sheet, and on Android an open note follows the back
gesture. The Android download is about 17 MB smaller.

**Projects are still under heavy development:** how they work may change in
future updates.

### Changed
- **Phone** (#1687): the menus of a note and of a row in Notes are sheets, with **Delete** at the foot, and the search page is one bar with its tools in the **⋮** menu.
- **Android** (#1687): an open note shrinks under the finger during the back gesture, over the page it goes back to.
- **Todo** (#1687): deleting a task no longer asks first: the notice that follows has **Undo**. On a phone the due ranges are in sight over the list, and the editor is a sheet.
- **Journal** (#1687): the form of an event starts with its title.
- **Settings** (#1687): sizes are dragged in their row on a phone too, the brightness choices are side by side, and updates are one card with a progress bar.
- **Colours** (#1687): menus, sheets and cards wear the theme's accent, and Niman's muted words are easier to read. Rows and arrows are larger to touch, and a screen reader names the arrows that open a folder.
- **Editor** (#1683, #1684, #1685): typing, adding a line and moving the caret do less work, most of all in tables and in very long paragraphs, and a phone's keyboard comes up with less to redraw.
- **Preview** (#1684, #1685): an edit redraws only what it changed, and a long table opens sooner.
- **Android** (#1688): the download is about 17 MB smaller. A recording that is not a WAV is now read by Android itself before it is transcribed, no longer by FFmpeg, whose copy in Niman had a known security flaw (CVE-2026-8461).
- **Debug log** (#1688): every start says how long it took to show the first screen.

### Fixed
- **Home** (#1686): a date of another year no longer pushes a task out of a narrow tile.
- **Phone** (#1687): the bottom bar follows a change of language at once.
- **Journal** (#1687): two goals on the same day are both drawn.

## [0.6.3] - 2026-12-30

Books set the way you like to read them.

The **Aa** sheet of an EPUB now has four tabs, and the book stays in sight
above it while you change it: the text and its spacing, the paragraphs, the
page, the theme. A book can be **turned a page at a time** instead of scrolled,
and can have a look of its own, apart from the others.

Until you choose otherwise, your books look as they did; only the titles in
Literata are slightly lighter.

**Projects are still under heavy development:** how they work may change in
future updates.

### Added
- **Books** (#1681): an EPUB **one page at a time**, turned with a swipe, a tap at the sides, the wheel or the keys, and with **two pages** side by side where there is room. *Find* and reading aloud turn the pages too. There are no page numbers, and a selection stays within its page.
- **Books** (#1681): the space between lines, paragraphs, letters and words, the margins, the width of the column, the indent of the first line, justified text and, with Literata, the thickness of the text.
- **Books** (#1681): **hyphenation** by the rules of the book's language, for 31 languages.
- **Books** (#1681): *This book* or *All books* says what a change is for. A book's own look stays on this device and follows the file when it is renamed or moved in Niman.

### Fixed
- **Books** (#1681): the line you are reading stays at the top when the size of the text changes.
- **Linux** (#1682): Niman always closes when the system asks it to, within 15 seconds even if it has stopped answering.

## [0.6.2] - 2026-12-30

A faster sync, and many corrections to whiteboards and projects.

A WebDAV sync finds out what your server can do, and uses it: a folder you
rename is renamed there in one go, and files that are already the same on both
sides are not downloaded to find that out. A server that can do neither works
as before. The first sync after the update tests the server again by itself.

**Projects are still under heavy development:** how they work may change in
future updates.

### Changed
- **Sync** (#1679): the server's folders are looked at four at a time, so a sync with nothing to do ends sooner on every server.
- **Sync** (#1679): a renamed folder is one request in place of one or more a file, and an uploaded file is one request in place of two, where the server allows it.
- **Sync** (#1679): files both sides already hold are recognized by the server's checksum, where it keeps one. Nextcloud keeps it for the files sent from this version on.

### Fixed
- **Whiteboards** (#1678): a text saved from the **List** no longer overwrites what changed in the file meanwhile.
- **Whiteboards** (#1678): a card at a huge coordinate no longer freezes the app, and scrolling on a trackpad during a drag no longer collapses the zoom.
- **Whiteboards** (#1678): two cards with the same id are both drawn, are not shown as changed when versions are compared, and say why they cannot be edited.
- **Whiteboards** (#1678): *Outside the groups* puts a card in no group at all, and the colour menu ticks the colour the selected cards share.
- **Projects** (#1678): a project named like its Manuscript keeps its project note, and a chapter named while the Manuscript changes is not lost.
- **Projects** (#1678): in the book, reference links lead where their own scene says, and code is not rewritten as a footnote.
- **Projects** (#1678): a date that cannot be read is kept when its note is moved among the undated, a year too large is refused, and a month's name with a `+` no longer breaks its calendar.
- **Projects** (#1678): the timeline's zoom stops where a day is as wide as a card, a second project note shows in the column, and `type:` written with a capital is the same type everywhere.

## [0.6.1] - 2026-12-28

Many files renamed by rules, and long books that open sooner.

**Rename…** on marked rows shows every file with the name it has and the one
it gets, as you make the rules: clean up, dates, capitals, find and replace,
numbering, a template. Or write how you want one name, and Niman finds the
rules for the others. **Undo all** gives every file its name back, until the
dialog is closed.

**Projects are still under heavy development:** how they work may change in
future updates.

### Added
- **Rename…** (#1677): the marked files are renamed by rules or from an example, with the names shown before anything changes. The rules can be kept as a **recipe** in the library, two files of one name are numbered or left as they are, and the links follow.
- **Editor** (#1465): `/` at the start of an empty line opens a menu of what can be inserted — headings, lists, a table, a callout, a diagram — filtered as you type. **Insert → Callout** is new.
- **Diagrams** (#1585): builders for **mind maps**, **Gantt charts**, **timelines** and **state diagrams**, with a form and a drawing you can change.
- **Convert…** (#1457): several notes, a folder or the library as **one PDF**, with a page of contents and working links between the notes, up to 500 notes.
- **Bookmarks** (#1574, #1575): in **PDFs** and **comics** as in EPUBs; each is a tick on the progress track of a book or a comic, and the book's page lists them.
- **Home** (#1577): the **Activity** tile, with the week's tasks done, reading time and journal days. The days of **Study** come from the activity record, where it is on.
- **Statistics** (#1578): two goals, books in a year and minutes read a day, each off until you set it.

### Changed
- **Books** (#1674): a very long EPUB opens much sooner the first time, and is shown without holding the app.
- **Links** (#1676): renaming a note that many others link to takes less than half the time.
- **Library** (#1676): the first reading of a library is faster.
- **Import** (#1676): on a computer the web pages of a folder are converted up to four at once.

### Fixed
- **Books** (#1674): replacing in the whole of a book written just before it was opened no longer says that the book has changed.
- **PDF** (#1574): a highlight on a page not loaded yet is no longer drawn as a note of the page.

## [0.6.0] - 2026-12-26

Whiteboards, and projects for something big.

A **whiteboard** is a surface of cards — notes, short texts, pictures, files,
web pages — in groups and joined by arrows. It is a file of its own, in the
open JSON Canvas format that Obsidian also writes, and it is linked, searched
and synced as the notes are.

A **project** is a folder whose notes belong together: a novel, a course, a
research, a thesis, a piece of software, or a type of your own. Each kind of
note has its fields, and the project has an Overview, a timeline and, for what
is written to be read, a Manuscript. **Projects are under heavy development:**
how they work may still change in future updates.

The first start after the update reads the library again once, to find what the
index did not keep before.

### Added
- **Whiteboards** (#1646): *New whiteboard* makes a surface of cards with groups and arrows, worked by mouse, keyboard or touch; the **List** shows the same whiteboard as text, by group. Undo goes a gesture at a time, and there is a history as for a note.
- **Whiteboards** (#1646, #1649): a card is a link, so it follows a rename and shows in *Links to this note*; the search and the tags read the texts of the cards; a whiteboard is drawn in a note that embeds it, and exported as a picture or a PDF.
- **Whiteboards** (#1646, #1649): two devices' changes are merged card by card. A text changed on both is kept twice, and you choose which one stays.
- **Projects** (#1650, #1656, #1657, #1658): a **Projects** place, with *New project* and *Make this folder a project*; five types, **Novel**, **Course**, **Research**, **Software** and **Thesis**, and the types you make. The sheet of a note shows its fields and what names it.
- **Projects** (#1650): the **Manuscript** puts the scenes in order, and is read as one text or converted to EPUB, PDF, HTML or Markdown; the **timeline** shows what happens and what is told, on the real calendar or on an invented one; a **series** shares characters, places and calendars among its books.
- **Projects** (#1650, #1668): the **Overview** is changed in place, and the types and their fields in a screen of their own.
- **`view` block** (#1650, #1668): in any note, the notes a search finds, as a table, cards, columns or counts, made and changed in an editor.
- **Search** (#1650, #1659): numbers and dates are compared (`words:>1000`), `sort:` puts the results in order by a property, and `has:task` finds the notes with a task to do.
- **Links** (#1650): a wikilink in a property is a link like one in the text.
- **Pictures** (#1661): an **SVG** is drawn wherever Niman shows a picture.
- **Books** (#1662): *Read in incognito* leaves the saved place, the progress and the reading time of a book, a PDF or a comic as they were; bookmarks and highlights are saved.
- **Home** (#1665): decorations on holidays, by the language of the app; turn off all of them, the animation or a single day in **Settings → Look and reading → Holidays**.
- **Welcome** (#1660): six pages with drawings, on what the app does today.

### Changed
- **Performance** (#1664, #1666): long lists, chats of recordings, to-do files, large Kanban boards, long notes and pasted web pages no longer hold the app while they are read or changed.
- **Trash** (#1671, #1673): many files are deleted, brought back by Undo and restored from the trash together, not one by one.
- **Sync** (#1671, #1673): files deleted on another device go to the trash together, up to four files are deleted on the server at once, and files already alike on both sides are recorded together.
- **Convert…** (#1670): on Android a run goes on with the app in the background, with its progress and *Stop* in a notification; one that makes PDFs still waits for the app.
- **Convert…** (#1672): on a computer up to four web pages become EPUBs at once.
- **Formatting panel** (#1667): on a phone its sections are pages a swipe turns, what is on is plain to see, and a tablet shows the three side by side.
- **Dates** (#1663): the interface writes a day in the order of its language, as in Japanese, Chinese, Hungarian, Basque, Lithuanian, Latvian and Turkish.

### Fixed
- **Notes** (#1651, #1654, #1655): an edit saved while the app changes the same note — a rename that rewrites its links, a bookmark, a pin, *Replace all*, text added to it — is no longer lost.
- **Search** (#1656): a property's value is found whatever its case, in every alphabet.
- **Search** (#1673): a search made while the index is being written waits for it, instead of failing.
- **Formatting panel** (#1667): with the panel open on a phone, its tabs and its button keep their size and place.

## [0.5.8] - 2026-12-24

Every attachment in one place.

The **attachment manager** lists every file of a library that is not a note,
as a list or as a grid of thumbnails, with its size and the notes that use it.
It finds the files **nothing uses** and the ones that are there **more than
once**, and removes nothing by itself. Open it from the library's menu, from
**More** on a phone, from the palette (*Manage attachments*) or from
**Settings → Folders and paths**.

The **sync** does its heavy work in the background, so it no longer holds the
app while you type.

### Added
- **Attachments** (#1580, #1643): the attachment manager, with filters by kind, a search by name, three orders and the notes that use each file; open, rename, move, copy as wikilink, delete and, on the desktops, *Show in file manager*, on one file or, for moving and deleting, on several.
- **Attachments** (#1581, #1643): **Unused** lists the files no note, task, calendar, Home tile or note in the trash uses. A file whose name is only written in a text is listed apart, under **Check first**. Every file is checked again before it goes, and one Undo brings them back.
- **Attachments** (#1582, #1643): **Find duplicates** compares the files by their content. **Keep one** points every link at the copy you keep, then moves the others to the trash; one Undo brings back copies and links.
- **Tree and grid** (#1645): **Deselect files in folder** in the menu of a folder that has marked files, and in the header once every file of the folder is marked.

### Changed
- **Sync** (#1644): listing, comparing and planning a run happen on a background worker, and so do the reads of the app's settings database, so the text keeps up with the keys while a library syncs.
- **Tree and grid** (#1645): on a desktop the pane's header shows how many files are selected, with a ✕ that deselects them all, from the first box ticked or from two marked rows.

### Fixed
- **Links** (#1643): renaming or moving a note no longer splits the table cell that links to it with another text (`[[Note\|text]]`); renaming a heading no longer changes the label of a Markdown link.
- **Sync** (#1644): on a server that leaves hidden folders out of its listings, the activity, the Home and the reading places are synced again.
- **Tree and grid** (#1645): `Esc` deselects the files wherever the keyboard is, while the Notes pane is in view.
- **Keyboard** (#1645): coming back to the window, the arrows work in the tree and `Esc` in Books, as before leaving it.
- **Formatting panel** (#1645): `Esc` closes the panel and leaves the editor's selection as it was.

## [0.5.7] - 2026-12-24

Large selections, from marking to converting.

**Select all files in folder** marks every file of a folder and of the folders
inside it, from the folder's menu or from the bar of a selection. **Convert…**
opens and runs on thousands of files without slowing down as they grow, and
its progress keeps one size while the names and the counts go by.

The **books** can be ordered by their number of **chapters**, and every order
can be turned over with **Ascending** and **Descending**.

### Added
- **Tree and grid** (#1642): **Select all files in folder** in a folder's menu and in the bar of a selection marks every file in the folder, at any depth, and none of the folders; in the list the folder is the one of the last row marked, in the grid the one on screen.
- **Books** (#1642): **Chapters** among the orders, the most first, by the number the cover shows; **Ascending** and **Descending** in the same menu turn any order over, and the books without what it goes by (no author, no year, no chapters, no stars, never opened) come last either way.

### Changed
- **Convert…** (#1642): the progress has a fixed size, so it no longer changes width at every file; on a phone or a tablet it is a sheet at the bottom, which stays until the run ends or you stop it.
- **Convert…** (#1642): thousands of marked rows are read together instead of one at a time, and counting what is left no longer slows the run; a web page is made into its EPUB by one background worker, from the page to the finished book.
- **Menus** (#1642): *Delete* has the error colour in every menu: notes, decks and flashcards, tasks, bookmarks, themes, the diagram builder's rows, a table's rows and columns, and several rows at once.

### Fixed
- **Convert…** (#1642): a long list of files left out no longer fills the dialog with their names.
- **Tree** (#1642): choosing where to move a large selection no longer compares every folder with every marked row.

## [0.5.6] - 2026-12-23

Your year in the library, and a bookmark in every book.

**Statistics** is a new place: the week, month or year of what you did in a
library. Tasks done, journal days and books finished are counted from your
files, with their whole past; reading time, study and the cards you reviewed,
the words you wrote and the notes you created are recorded from the day you
say yes, as daily totals that sync with the library and keep no title, path or
text. The first opening asks what to record, and nothing is recorded until you
answer.

An **EPUB** keeps **bookmarks**: the paragraph at the top of the page, with a
ribbon beside it and a list in the contents panel. A bookmark lives in the
book's companion note, so it syncs and follows a rename of the book or an edit
of its chapter. **Renaming or moving a file** now also updates the pictures in
HTML and the files named in properties, and a book's companion note moves with
it.

The **diagram builder** reopens almost every flowchart and sequence: nested
groups, blocks, colours, boxes, activations, numbers and comments are edited
as a drawing and written back as Mermaid wrote them. A **web page or a single
note** is turned into its book in memory, writing only the finished file, and
the notes tree no longer re-reads itself as files arrive.

### Added
- **Statistics** (#1576): a new place, in the rail, under More on a phone and in the palette (*Go to: Statistics*), with **Week**, **Month** and **Year** views; tasks done, journal days and books finished counted from the files as far back as they go; reading time, study, cards reviewed, words written and notes created recorded from the day each is turned on; a calendar of the year and bars for each day, week or month; a screen-reader summary a month at a time; a first-opening question of what to record, with the switches in **Settings → Statistics** and a **Statistics** switch in **Features**.
- **Bookmarks in a book** (#1573): the bookmark button on an EPUB's row and `Ctrl/⌘+Shift+D` keep the paragraph at the top of the page, a ribbon beside it shows it, and pressing the button again removes it with **Undo**; the **Outline | Bookmarks** switch in the contents panel or the phone's sheet lists them with a filter and a menu to rename, copy the link or delete; a bookmark is a mark of the book's companion note (`bookmark=1`), follows a rename or move of the book and an edit of its text, and is off with *Annotations*.
- **Diagram builder** (#1584): reopens almost every flowchart and sequence — subgraphs, `style`, `classDef`, `class`, `:::`, `alt`, `opt`, `loop`, `par`, `critical`, `break`, `rect`, `box`, `activate`/`deactivate`, `autonumber`; colour on the bar and in the forms (none, eight ready, the diagram's classes, or any other); **Move up** / **Move down** in a row's menu; comments, `click`, links, titles, accessibility texts, directives and front matter kept as written rows; sequences draw actors, boxes, rects, activations and message numbers, in notes too.
- **Books** (#1641): an EPUB shows its chapters on its cover — *52 ch.*, or *7 / 23* once begun; `Page Up` and `Page Down` scroll the library's books from when the page opens; a count of four digits in the Books and Todo columns is whole.
- **Attachments and links** (#1579): renaming or moving a picture or file updates it where it is used in HTML (`<img src>`) and in a property (`cover:`, `ocr:`, list items), keeping quotes, brackets and the rest; a book's companion note follows the book when it is renamed or moved; an `annotates:` property follows too.

### Changed
- **Convert…** (#1548, #1305): a web page or a single note made into an EPUB or PDF is built in memory, with the finished file the only one written (a PDF printed by a browser engine or the system's web view still uses the system's temporary files).
- **Diagram builder** (#1584): a sequence's `%%` after a message is text, as Mermaid reads it, so a trailing comment that was hidden now shows; a comment at the end of another line goes on its own line when saved; what still cannot be written back unchanged opens as text with the line named.
- **Features** (#1576, #1634): *Statistics* is on in the *Everything*, *Writing* and *Tasks & journal* presets; *Annotations* off hides bookmarks too.
- **Sync** (#1576): the first sync after the update walks the server's folders once, to find the activity records older versions passed over.

### Fixed
- **Tree and index** (#1548): a file made by a conversion no longer makes the notes tree re-read itself (160–200 ms) and ask after every marked row; more than 32,766 marked rows no longer makes the lookup fail; a folder's new time no longer counts as a change of its rows.
- **Attachments** (#1579): a picture inside a link to the same file no longer makes the rewrite fail; `cover: assets/dune.jpg` is no longer read as another file with the same name; `map.png` is the file beside a note `map.png.md`; a link at the library's root keeps its `./`.
- **Statistics** (#1576): a file that cannot be read keeps the page's figures instead of hiding them.
- **Books** (#1639, #1641): a book given a new cover shows it even when the old cover was still being read.
- **Diagrams** (#1584): a subgraph inside another of the same name no longer freezes the app; a quoted group title is drawn as written; the colour dialog fits with a phone's keyboard up.

## [0.5.5] - 2026-12-23

A book put right, from cover to contents.

**An EPUB can now be corrected all at once.** *Replace in the book* lists
every place a word is found, chapter by chapter, and changes the ones you
choose; **Edit the contents** renames, moves, adds and removes the entries of
the contents list. Both are written into the book itself, and the book as it
was goes to the trash.

**Files are selected as in the system's file manager**, in the list and in the
grid. One habit changes: `Ctrl/⌘`+click on a note now selects it. To open it
in a new tab, use a middle click, a double click or `Ctrl`+`Enter`.

A **diagram** is edited on its drawing, with undo.

After the update the EPUBs you had opened are prepared again, so each one may
take a moment longer to open, once.

### Added
- **EPUB** (#1628):
  - **Replace in the book**, from the reader's find or the chapter editor: every hit with the words around it, each of which can be left out, with *Match case* and *Whole word*; the changes are reviewed and saved together. Tables and code are not searched;
  - **Edit the contents**, the pencil in the contents panel: rename, remove, move, nest, add an entry at the place you are reading, or take entries from the headings in the text;
  - **Edit details…** and **Set cover…** in the reader's menu too, and a cover from a picture of the library.
- **Diagram builder** (#1622):
  - undo and redo;
  - on the drawing: select steps, arrows, participants and messages, change their text in place, connect two steps by dragging the **+**, and a bar beside what is selected;
  - on a phone, a *Drawing / List* switch.
- **Notes list and grid** (#1627): `Shift`+click selects everything in between, `Ctrl/⌘`+click one more or one less, `Ctrl/⌘`+`Shift`+click adds a range, `Shift` with the arrows extends it, `Ctrl/⌘`+`A` takes everything and `Esc` lets it go. With a mouse or a keyboard, on a phone and a tablet too.
- **Books**:
  - **Delete** on a book's own page, with Undo (#1629);
  - *Sort by* → **Unread first** (#1626).

### Changed
- `Ctrl/⌘`+click on a note in the list or in the grid selects it instead of opening a new tab (#1627).
- **Convert…** from a selection writes the files into the folder you pick, no longer into a *Selection* folder inside it; nothing already there is overwritten (#1625).
- **Select all** in a book takes the chapter you are reading (#1633).

### Fixed
- **Readers**:
  - a right click on a selected passage keeps it selected, with **Copy** in the menu (#1630);
  - copied text keeps its lines, instead of running the paragraphs together (#1630);
  - a long passage is copied whole, not only the part around the page (#1633).
- **Books**: the mouse's back button, `Alt`+`←` and the back arrows go from a book's page up to the library's books, instead of to the last file opened (#1631).
- **Deleting a file** just after writing in its companion note asks about that note, which could be left behind (#1629).
- **Editing a chapter** (#1628, #1632): changes to footnotes are no longer refused or misplaced, and words in bold or italic made of several pieces are read as they are.

## [0.5.4] - 2026-12-23

Settings, in order.

**Settings** is in two groups that say what they apply to: **App**, for every
library, and **Library**, under the open library's name, for that one only.
There are fewer pages, each with more in it, and every row has the same
shape. Nothing is lost and nothing has to be set again: a setting that
changed page kept its value, and the search at the top finds it by its name.

The only page left as it was is **Navigation**.

### Added
- **The search in Settings** (#1620) finds every row and the areas too, also by the words people use for them: *dark* finds Themes, *backup* finds Sync. A result says where it is and what it is set to.
- **A row that cannot be used** (#1620) is greyed and says why.
- **Folders and paths** (#1620) says when a folder is still to be created, and when it cannot be used.
- Where a page mixes the two, each section says whether its settings stay on this device or go with the library (#1620).

### Changed
- **New pages in Settings** (#1620):
  - **General**: the language, closing to the tray, the updates;
  - **Help and info**: the commands, the Markdown guide, the tour, the changelog, the version and the diagnostics;
  - **Look and reading**, in the library's group, in place of Appearance;
  - **Journal and calendar**, with the reminders and the import and export of `.ics` files;
  - **Index and search**: the search inside PDFs and books, and the two ways of reading the notes again;
  - **Import, convert, export**.
- **Editor** (#1620) is in five sections instead of one long list, and *New notes and folders go to* is in **Folders and paths**.
- **Features** (#1620) says what each feature does, and the rows of a feature that is off leave Settings with it.
- **Flashcards** (#1620): a *leech* is now a **difficult** card.
- **The command palette** (#1620) opens a setting where it is, and lists each command once.

### Fixed
- **Check spelling** turned off stays off: it was on again at every launch (#1620).
- A re-index, and the import of a folder, of a Notion export or of an `.ics` file, go on when you leave the page that started them, and say how they ended (#1620).
- **Re-index now** cannot be started twice at once (#1620).
- A sync that starts no longer moves the rows of its page (#1620).
- On a tablet whose keyboard Niman had already seen, **Keyboard shortcuts** opens at once (#1620).
- The shortcuts and the toolbar pages can be read on a narrow screen and with large text (#1620).

## [0.5.3] - 2026-12-23

The note stays still.

The **properties panel** used to disappear once you scrolled past it and
come back when you returned, and the text jumped by its height each time —
on a short note, over and over. It now scrolls with the note, as its first
lines do, in both editors and in the read view.

### Added
- **Settings → Editor → Properties panel in source mode** (#1586): turned off, source mode shows the note's text alone, and the live editor and the read view keep the panel. It is on by default. Both panel settings can now be found by searching the settings.

### Changed
- **The note's ⋮ menu** (#1586) is in groups with a line between them: what is around the note, reading and writing, what it can become, its file, and *Delete*.

### Fixed
- The text no longer jumps up and down as the properties panel comes and goes, while scrolling or while writing in typewriter mode (#1586).
- **Command palette** (#1568): the arrow keys move from the entry you are on; they went back to the one under a mouse that was not moving.

## [0.5.2] - 2026-12-22

Your books, in your hands.

Every book in **Books** now has a menu, and several can be selected and
handled together: rated, marked as read, copied out or deleted. An EPUB can
be given **another cover** and have **its details edited** — title, authors,
series, year, publisher, language, description, subjects — and both are
written into the file itself, so they go wherever the book goes.

**Settings → Navigation** is one list in three sections, *In the bar*,
*Under More* and *Hidden*: where a place stands in the list is where you find
it on the phone. The **Home** can be arranged on a phone too, each tile
dragged and sized in place, at sizes of the phone's own.

While a book is on screen the panel at the right is the reader's, and on a
phone or a tablet a passage selected in a book or a PDF has a small bar of its
own, with the four colours one tap away.

After the update the EPUBs and the comics are read again once, for their year
and publisher; the notes are not. If several of your devices share a library,
update them all before you arrange the Home on the phone: an earlier version
that changes the Home drops the phone's sizes (nothing else is lost).

### Added
- **Books** (#1567):
  - a menu on every book (right click, or a long press): open it, its page, your rating, mark as read or unread, **Save a copy…**, **Edit details…** and **Set cover…** on an EPUB, **Select** and **Delete**, to the trash and with an Undo;
  - **several books at once**: *Select* in the menu, or `Ctrl/⌘+click` and `Shift+click`, then a rating, read or unread, copies into a folder, or one delete with one Undo; what could not be done is said, and stays selected;
  - **Set cover…** writes a picture into the EPUB, from a file, the clipboard or a web address; the rest of the book stays as it was, byte by byte, and the book as it was goes to the trash;
  - **Edit details…** writes the title, authors, series and number, year, publisher, language, description and subjects into the EPUB, only the ones you changed, and offers the authors, series and publishers the library already has;
  - a book's page shows its year, publisher, language and description, and the grid can be ordered by **Year**.
- **Readers** (#1567):
  - on a phone or a tablet, a bar over a selected passage in a book, a PDF or a scan's text: four colours, Annotate, Look up, Copy, Listen and **More**; on Android, More reaches the **other apps** that take a text, with a pin for the ones you use.
- **Home** (#1567): on a phone the tiles are moved and resized in place, half the page or all of it and one to four rows tall, by dragging or from each tile's menu.
- **Journal** (#1567): **Today's journal** in the launcher of an empty pane.
- **Library tree** (#1567): an icon for the folders, and one for each kind of file — notes, web pages, EPUBs, PDFs, comics, pictures, sounds, archives, tables, code and more — the same wherever a file is named.

### Changed
- **Settings → Navigation** (#1567) is one list with each place in it once, in three sections, with a preview of the phone's bar or of the rail; a feature that is off stands apart with a way to its switch. The bar no longer fills itself when a place is taken out of it. The first change you make may rearrange the rail once, since it follows the list.
- **Back** from the quick note opened from More returns to More (#1567).
- **The side panel** (#1567) leaves its column to the reader's contents or pages while a book, a PDF or a comic is on screen, and comes back as you left it with the next note.
- **A book's reading bar** (#1567) is right under its cover, in the grid.

### Fixed
- Deleting several files goes on past one that cannot be deleted, and says so when it could not run (#1567).
- A PDF that forbids copying hands its text to no other app (#1567).
- The strip over a journal entry fits a narrow pane (#1567).

## [0.5.1] - 2026-12-21

More, in the New sheet's shape.

On a phone, **More** is now a bottom sheet over the place on screen, drawn
like the **New** sheet: the places the bar leaves out and **Settings** as
tiles, the library's own rows — sync, switch library, import and convert,
the trash — as the smaller rows below. The library's name heads its rows,
the sync's state stays at the right, and the due count of Study sits under
its tile. Back or a tap outside closes the sheet; choosing a place opens it,
keeping More marked in the bar and bringing the sheet back when Back leaves
the page.

### Changed
- **Phone's More** (#1566): More is a bottom sheet, the shape of the New sheet, instead of a page of its own; Books and Study take the tiles with Settings, and the library reaches Sync, Switch library, Import and convert and Trash in the rows below, with the sync state at the right and the due count under Study. A tap outside or Back puts it away; Back from a place opened under More brings the sheet back over the place it came from.

## [0.5.0] - 2026-12-21

Places, Books and a new search.

The way you move about Niman is rebuilt around **places**. On a desktop or a
tablet one rail with names (Home, Notes, Todo, Journal, Books, Study) reaches
every part of the app, and each place has its own column and its own page; on
a phone a bar of four places and a **More** page does the same, with one +
for everything new. One "Search or run" box finds notes, tasks, commands and
settings in a single list.

**Books** is a place of its own: every EPUB, PDF and comic of the library as
a grid of covers, with a search, filters and an order, and a page for each
book where you give it stars, write a review and say you have read it. A
library can also browse **OPDS catalogs** (Calibre-Web, Kavita, Komga,
Project Gutenberg and others), download their books into the library, and
read a catalog's comics page by page without downloading them.

The **search** speaks one query language, shows the best passage of each
note, ranks what you most likely want first, finds other forms of a word and
Chinese, Japanese and Korean text, and can look inside PDFs and books. The
first start after the update reads every note again in the background to
build the new index; nothing in your notes is touched, and the library is
usable meanwhile.

Also new: the text of an EPUB can be edited a chapter at a time and saved
into the book, **Convert…** is the one way to turn notes, books and web pages
into other formats, many at a time, and a book's contents (and a PDF's) are a
panel beside the text.

### Added
- **Navigation** (#1563):
  - on a desktop or a tablet, one rail with names — Home, Notes, Todo, Journal, Books, Study — with the library's own item at its head (switch, sync, import, convert, close); pressing the place on screen shows or hides its column, and `F9` does it for the list;
  - each place has its column in the left island and its page in the pane: Todo's views, the Journal's month and entries with a day page, the Books' shelves, the Study's decks;
  - a place's menu on the rail (right click or long press) opens it, opens it **beside the notes** in a second pane, or hides it;
  - a "Search or run" box in the title bar with the history's back and forward arrows; the command palette finds notes, tasks, commands and settings in one list, and the Search column heads itself and closes back to the place it covered;
  - on a phone, a bar of four places and **More**, chosen in **Settings → Navigation**; More has the other places, the sync, the library, import, the trash and Settings, and a place opened from it is a page with its way back;
  - on a phone, one + that opens a **New** sheet, and a long press that makes what the place on screen makes (a task in Todo, an event on the day the Journal shows); a Search page with Notes, Tasks, Commands and Filters chips; the bar stays while a note is open and hides under the keyboard;
  - an empty library invites you to write or import, and the guided tour walks the new navigation.
- **Books** (#1530, #1540, #1543, #1545, #1546, #1552, #1565):
  - every EPUB, PDF and comic of the library as a grid: cover with its format, title, author, stars and how far you got, with a search by title or author, and filters (Reading, Unread, Read; format; rating; with a review; with highlights; origin; author; series) and an order (last read, title, author, rating, date added);
  - a **Reading** row of the books you have begun and not finished;
  - each book's own page: **Open** or **Continue reading**, **Mark as read / unread**, one to five stars, a review that saves itself into the book's companion note, its highlights and annotations (a tap opens the book there), and **Read again from the start**, also on the devices the library syncs with;
  - a book downloaded from a catalog says where it came from under its author, and the **Origin** filter finds the books of one catalog or the ones only in the folder;
  - Books offers itself once, when the library has its first book or a catalog is added, and follows the readers switch of **Features**.
- **Catalogs** (#1530, #1540, #1543, #1565):
  - **Add catalog** (in Books, **Settings → Library → Catalogs** and the palette) takes an OPDS 1.2 or 2.0 address, tries it, and says what it found or why it could not; a catalog's name and address sync with the library, its password stays in the device's secure storage, and a synced catalog asks for its password the first time it is opened;
  - Project Gutenberg, textos.info (Spanish) and Wolne Lektury (Polish) are one tap away under the fields of Add catalog;
  - browsing with a trail, a search, the catalog's own facets and the next page as the list scrolls;
  - downloading in the background into a folder per author under Books, going on if you leave the page; a failure is said wherever you are, with **Retry** when the network was the cause; a book already in the library shows a check and **Open**;
  - a comic that a catalog serves page by page (Kavita, Komga, or an OPDS 2.0 manifest) is read online, the page you are on first, with a place kept and the pages read kept on the device;
  - a **Catalogs** switch under the readers in **Features** turns them off.
- **Search** (#1531, #1541, #1560):
  - one query language in one box: words, `"phrases"`, `-word`, `OR`, `#tag`, `status:draft`, `in:`, `modified:`, `created:`, `has:link`, `type:` and `linksto:[[Note]]`, in any combination; recognised filters show as chips, a **Filters** menu writes them and **?** shows the grammar;
  - each result shows the part of the note that answers best and how many places match, and opens to the others;
  - a note whose whole title, file name or alias is the query goes first, then words close together, recent notes and linked notes; **Sort** by last modified or by name;
  - a word found nowhere is searched again inside words, from the index and without reading notes, and says so; **Did you mean…** offers the nearest word the notes hold when fewer than three results come back;
  - a word counts by where it stands (title, alias, heading, tag, text), and other forms of it are found in Italian, English, French, German, Spanish and Portuguese — `casa` finds `case`, `running` finds `runs` — with the notes holding the word itself first; phrases, `-words` and Replace stay exact;
  - Chinese, Japanese and Korean words are found inside a sentence written without spaces, from one character, in Search, Contains, the `[[` and Go to note panels and the unlinked mentions;
  - **Search in this folder**, the last 20 searches on the device, and saved searches in the library;
  - **Search inside PDFs and books** (a switch per library in Settings, off by default) reads the text of PDFs and EPUBs in the background and lists them under the notes as **In books**, each with its best passage; a hit opens the book at that place with the reader's find bar on the word. Scanned PDFs have no text to find, and comics are not read.
- **EPUB editing** (#1555): **Edit text** in a book's ⋮ sheet, or **Edit from here** on a selection, opens a chapter in the editor and saves it into the book itself, changing only the paragraphs you touched.
  - What is not saved yet stays on the device and survives closing the app; if the book changed meanwhile, the draft is applied to its new text.
  - **Save** lists every paragraph changed, before and after, each with its own Undo; the new book is written beside the old one and checked, and the old one goes to the trash.
  - Highlights, annotations, links and the reading position follow the text. A book with DRM, a signed one, or one that cannot be rewritten safely is refused, with the reason.
  - **Cancel** leaves with nothing changed or asks whether to discard, go on or keep the draft; previous and next change walk the chapters that have any.
- **Convert…** (#1547, #1548, #1549): one command in place of Export and the separate conversions of books and web pages. It asks the format, how (a file per note, one book, one zip) and where (outside the app, a library folder, beside the originals), each only when there is a choice.
  - Notes become HTML, PDF, EPUB or Markdown; a book becomes notes; a web page becomes a note, an EPUB or a PDF.
  - It is in the note's, row's, tab's and search hit's menus, the marked rows, the palette, Settings and the reader's sheet.
  - One progress with **Stop**; a file that fails does not stop the others, the report says which and why, and **Retry** runs those alone. Originals stay and nothing is overwritten.
  - On a phone, long press then **Select** marks several files; on a desktop, optional checkboxes at the end of the rows (**Settings → Appearance**, off by default) join the Ctrl and Shift marks.
- **Readers** (#1472, #1473, #1474, #1498, #1481, #1554):
  - find in a PDF, with the hits painted, and in an EPUB, searching the whole book with next, previous and a list grouped by chapter; a PDF's outline as a sheet and a page grid shared with comics;
  - how far through a file you are: a ring on its row in the tree, a check once finished, and **Continue reading** on Home;
  - a file's highlights gathered by chapter or page, to copy or to keep in its companion note;
  - **Page width** in the comics' look sheet — *Automatic*, *Custom* (400 to 1600 px) or *Whole window*, for one comic or all — which `Ctrl` and the wheel set too;
  - a long EPUB reopens fast, as its converted copy is kept on the device.
- **Pictures, audio and speech** (#1475, #1476, #1477, #1478, #1479, #1480):
  - rotate and crop a picture, saved as a copy or in place of the original, which goes to the trash;
  - OCR of an area of a picture, a PDF page or a comic page, offering the engine or language download when missing;
  - a transcript with a `[m:ss]` stamp on each paragraph, where a tap on a line seeks, and **Save the transcript as a note**;
  - a waveform to seek by, a playback speed, and trimming of WAV clips as a copy or in place;
  - read a book aloud on iOS, macOS, Windows and Linux, and read a note aloud from the ⋮ menu and the palette, in the language of its `lang:` property.
- **Editor** (#1464, #1466, #1468, #1469, #1470, #1471):
  - find and replace across line breaks, with `\n` in regular expression mode (Ctrl+Enter types a break in the fields);
  - **Insert template** into the open note, from the palette and the Insert menu, with `{{title}}`, `{{folder}}`, `{{selection}}` and the caret at `{{cursor}}`;
  - a **Markdown check** pane listing what tidy would change, with **Fix** and **Fix all**;
  - smart typography, a library setting off by default: quotes by language, `–`, `—` and `…`, never in code, maths, properties, links or HTML;
  - `lang:` picks the spelling dictionary of one note, with a **Language of this note** menu in the spelling pane (on Android the keyboard does the spelling);
  - a `goal:` property shows progress toward a word goal beside the word count.
- **Tags, links and history** (#1459, #1460, #1461, #1463, #1467):
  - rename or merge a tag across the library, from a tag's menu, the pencil beside an open tag, or the palette;
  - a renamed heading offers **Update links**, rewriting the links that point at it, when you close or leave the note;
  - **Unlinked mentions** under *Links to this note*, each with **Link it**;
  - library replace in *Contains* mode and with a regular expression, with a preview;
  - **Keep this version…** pins a version under a name so history never drops it, and any two versions can be compared.
- **Tree, tabs and trash** (#1449, #1450, #1451, #1452, #1453, #1454, #1455, #1456, #1458):
  - **Show in file manager** and **Open in default app** on folders, on the desktops;
  - **Copy path** and **Copy as wikilink** on a tree row, a tab and a search hit, which gain move, delete, duplicate, pin, reveal and open with, as marked rows gain **Export**, **Pin** and **Duplicate**;
  - **Reopen closed tab** (`Ctrl/Cmd+Shift+T`) brings back one of the last 20 closed tabs at its caret and scroll, and **Reveal in tree** is `Ctrl/Cmd+Shift+R`;
  - in the trash, several rows can be marked and restored or deleted together, with a name filter;
  - the right dock's panes are switched from a vertical rail of icons on its edge.
- **Kanban** (#1489): card limits (the count turns red, a move is never refused) and collapsed columns in the board note's properties; a board over a tag query (`query: #tag`), columns by a property, where moving a card rewrites that property in its note.
- **Flashcards** (#1483, #1484, #1485): statistics (streak, share remembered, due and reviewed per day); suspend, bury and leeches (a card that lapses 8 times, with an optional *Suspend leeches*); cards made from a book's highlights, one deck per book, from the highlight menu and the palette.
- **Journal and calendar** (#1486, #1491, #1551): a streak, *On this day* and a weekly review; `.ics` import and export in **Settings → Maintenance**; **Settings → Journal → Calendar → Open entries in a new tab** opens a calendar's entry in a tab of its own (off by default; a phone has no tabs).
- **Reminders and widgets** (#1487, #1488, #1490, #1495, #1496): reminders are topped up in the background on Android and iOS, so they keep coming without opening the app; the Todos widget can be filtered by project, context or tag, and a placed widget on Android is reconfigured in place; Todos, Note and Study widgets on iOS and macOS, and **Share to Niman** on iOS (both untried on a device; Mac widgets may not appear on an ad hoc signed build).
- **Sync** (#1493): a second backend, **Local folder** — a folder on this device, picked in **Settings → Sync** beside WebDAV.

### Changed
- **Books**: the Shelf of earlier builds is now the Books place, and a tap on a book in the grid opens its page rather than the reader (the Reading row still opens the reader at once).
- **Reader panels** (#1553, #1562): a book's contents are a panel beside the text instead of a menu over it, and so are a PDF's and a comic's pages. The panel marks where you are, filters by title and says where each entry begins; with the room missing, a mouse has it over the text and a phone has a sheet. While it is beside the text the notes' side panel gives way to it and comes back as it was left.
- **Comic reader**: a comic opened from outside a library or read from a catalog opens in a 700 px column instead of filling the window (#1554).
- **Tree**: the tree's footer is gone; its sort and List | Grid choice are in the column's header, and New, the sync and the trash are on the rail (#1563).
- **Shortcuts**: Typewriter mode moves to `Ctrl/Cmd+Shift+Y` to leave `Ctrl/Cmd+Shift+T` to Reopen closed tab; a key you rebound keeps winning (#1452).
- **Toasts**: on the desktops a message is 520 px wide, kept inside the window, so an export's *Show in file manager* no longer wraps on five lines (#1501).
- **Diagrams**: flowchart subgraph boxes grow until their titles fit, and edge labels find a place clear of the nodes (#1482).
- **Sync**: a full sync skips the remote folders that did not change, and on Linux the notes are written out when the session ends or the app is told to quit (#1492, #1494).

### Fixed
- **Library**: closing a library while it was being indexed could leave its index file open (the *file in use* error and the `library.db-journal` left behind on Windows); a close now waits for the indexing to stop (#1544).
- **Reading**: scrolling back in a book just opened no longer makes the page jump, in the read view and the editor alike (#1561); after a page further, the place kept is the one on screen, and after a jump to a chapter the progress line names that chapter (#1553, #1561).
- **Live view**: text in a table no longer runs over the next column (#1562); a paragraph, code, quote, table or HTML block inside a list item after a blank line stands on the item's column as in the read view, a `1. 1. 1.` list counts on past an item's own content, and inline code is monospace (#1497).
- **Search**: a result's passages hang under its title in a group with a rule at its left, instead of running into the next result's title (#1564).
- **Interface**: the chosen chip or segment, as the format in *Convert*, can be seen in a dialog in every theme (#1562).
- **Readers**: `Ctrl+F` in a book or a PDF puts the keyboard in the find field, and pressing it again selects the text; moving an open file with the contents panel showing no longer errors (#1562).
- **EPUB editor**: its bar fits at 360 px with large text (#1562).
- **Comic reader**: closing a comic with a page still loading no longer reports an error, and a page no longer goes blank while it is decoded at another size (#1530, #1554).
- **Sync settings**: on a phone the keyboard no longer hides the result of **Test connection** (#1530).

## [0.4.3] - 2026-12-10

The clock and the battery in the status bar's band.

In full screen the reader's clock and battery take the band the system's
status bar leaves — at the screen's top, where its icons were — rather
than sit in a line under it. The book starts below the band either way,
so showing or hiding them no longer moves the text.

### Fixed
- **EPUB and comic readers**: in full screen, the clock and the battery sit in the band the system's status bar leaves, at the screen's top, instead of under the room it kept; the book's text no longer moves when they are shown or hidden (#1414).

## [0.4.2] - 2026-12-10

Diagrams saved as pictures, and a roomier reader row.

A drawn Mermaid diagram can be saved as an SVG, PNG or JPG, outside the
app or into the library. On a tablet or a desktop, the row of a book or a
comic now shows the book's title, a progress track that spans the width,
and its buttons in groups. In full screen the clock sits at the top, and a
drag along the progress line moves through the chapter. Files the app
writes into the library show in the tree and the search at once.

### Added
- **Diagrams**: *Save as image*, beside Edit and Full screen, saves a drawn diagram as SVG, PNG or JPG, through the system's save dialog or into a library folder, named after the note and the diagram's number (#1426).
- **EPUB reader**: a horizontal drag along the progress line, or along the hairline while the controls are hidden, moves through the chapter it starts in (the whole book in the book's view) (#1423).

### Changed
- **EPUB and comic readers**: at 600 px and wider, the row has three zones. On the left, the book's title (from its metadata) over the progress. In the middle, a track as wide as the row allows, ending in the view dots. On the right, the buttons, grouped as reading, marking and the screen (#1448).
- **EPUB and comic readers**: in full screen the clock and the battery sit on a line at the top, and the text the reader is on stays where it is as that line comes and goes (#1423).
- **EPUB and comic readers**: a screen reader can adjust the progress line, and the comic's stream reports its page count (#1440).

### Fixed
- **Library**: a book or a web page converted into notes, an imported folder, an export into the library and a book added from outside show in the tree and the search at once, rather than at the next full scan. Their progress dialog stays up until they are indexed (#1424, #1429, #1430, #1431, #1432).
- **Comic reader**: the continuous stream no longer gets slower to scroll the further down a long comic the reader is (#1422). A stream in a pane collapsed to no width no longer lays out every page at once (#1439).
- **EPUB reader**: a mouse drag along the progress track in full screen no longer hides the row when the pointer drifts off it (#1437).
- **Diagrams**: a saved SVG keeps translucent colours (#1433). A saved picture is numbered as the note counts its diagrams (#1434). A save that fails says so, also when its tab was closed in the meantime (#1435). A large JPG no longer doubles its memory while it is encoded (#1436).

## [0.4.1] - 2026-12-04

The comic reader.

Comic archives — `.cbz`, `.cbr`, `.cb7` and `.cbt` — open in the note pane
the way a book does, with their own look, their place kept and synced, and
annotations on a page or on an area of it. A book in full screen can show
the time and the battery.

A **comic** is read one page at a time, turned sideways or downwards, left
to right or right to left, with two-page spreads; or as one continuous
stream at the note column's width, for webtoons and long strips. Each comic
takes the reader's own choice first, then what the comic says of itself
(a manga reads right to left, a webtoon as a stream), then the library's
look for comics. The progress line is a scrubber, a grid shows every page,
and full screen keeps a clock and the battery. A 7z or a solid RAR is read
once into a page cache on the device, so its pages turn as fast as a ZIP's.

**Annotations** work on comics too: the row annotates the page in view, and
a long press and drag (or a mouse drag) draws an area to annotate or link
to. The area's picture goes into the attachments folder and into the
comic's companion note, and an `area=` link outlines the area it points at.
A comic opened from outside Niman is read on a screen of its own, and *Add
to library* keeps its place and its look.

### Added
- **Comic reader** (#1420):
  - `.cbz` (ZIP), `.cbr` (RAR4 and RAR5), `.cb7` (7z) and `.cbt` (TAR), with `ComicInfo.xml` read, on every platform;
  - paged reading, horizontal or vertical, left to right or right to left, with two-page spreads (the cover alone, wide pages alone), or a continuous vertical stream;
  - zoom by pinch, double tap or Ctrl + wheel; turning by side-third taps, keys and the wheel; a scrubber on the progress line, a pages grid, and full screen with clock and battery;
  - a look of its own per library, a per-comic choice that syncs, and the comic's own hints (manga, webtoon, long strips); *Comic appearance* in Settings → Appearance;
  - the place kept like a PDF's (`page=`) and synced; the link suggester offers `page=` for a comic;
  - a 7z or a solid RAR read once into a disk page cache, pruned at 1 GiB or 100 comics; such an archive over 1 GiB, a protected archive or an empty one is refused;
  - annotations of a page or of an area of it, with the area's picture embedded in the companion note, marks drawn on the pages, and `area=` links that outline their area;
  - *Open with*, drops and shares from outside a library, read on the outside screen, and *Add to library* carrying the place and the choice.
- **EPUB reader**: Time in full screen and Battery in full screen, two switches of the books' look, put the clock and the battery above the progress hairline while a book is in full screen (#1418).

### Changed
- **Settings**: the readers switch is now "PDF, EPUB and comic readers", and turns the comic reader on and off with the others (#1420).

### Fixed
- **EPUB reader**: a Linux machine without a battery no longer shows an empty one in full screen (#1419).

## [0.4.0] - 2026-12-04

The format panel, the editor gaps and the diagram builder.

The editor closes the gap with Obsidian and Visual Studio Code, the
toolbar trades the keyboard for a format panel, and a Mermaid diagram is
made by filling a form. A book opened from outside Niman is read without a
library, the EPUB reader's chrome is one row, and every export asks where
its file goes.

The **format panel** takes the soft keyboard's place: the ¶ button at the
end of the toolbar hides the keyboard with the editor's connection kept,
so the note does not move, its caret and selection stay, and the same
button, a tap in the note or Back brings the keyboard back. Three tabs
follow the context menu — Format, Paragraph and Insert — and every one of
their commands is also a quick action of the toolbar row, ordered and
hidden in Settings. On the desktop the same tabs open as a popover under
the button, and `Ctrl+.` (`⌃.` on a Mac) opens and closes either.

**Moving, folding and finding**: Home and End stop at the wrapped row's
edge first, *Expand selection* climbs from the word to the note, and
folding, matching brackets, an overview ruler, Go to heading and Go to line
make a long note navigable. The line commands move, duplicate, delete and
transform lines; the find bar takes a regular expression; a table in source
mode is edited with Tab; a URL pasted over a selection becomes a link.
Every motion and deletion key can be rebound.

A Mermaid **diagram builder** asks the kind and writes its standard fence:
pie, flowchart and sequence are built from rows and a live preview drawn
by Niman's own engine, and a drawn diagram is reopened by its Edit button
— or refused, naming the line, when it holds what a draft cannot. The
**EPUB reader** gives its phone chrome one row and a book sheet, and a tap
on the text hides the controls, with full screen in two levels. An `.epub`
opened from outside is read on a screen of its own, its place kept on the
device. Exporting a note, a folder or the library asks whether the result
goes outside the app or into the library, and a web page converts to EPUB
or PDF as well as to Markdown.

### Added
- **Format panel** (#1413):
  - the toolbar's ¶ button puts it in the keyboard's place, keeping the editor's focus, caret and selection, and a tap in the note brings the keyboard back;
  - three tabs — Format (bold, italic, strikethrough, underline, highlight, inline code, superscript, subscript, inline math), Paragraph (Body and H1–H6 in one tap, lists, quote, outdent, indent) and Insert (link, image, embed a note, table, columns, diagram, Eisenhower matrix, code and math blocks, footnote, rule);
  - one catalogue with the toolbar, so every command is a quick action that Settings orders and hides, the 15 new ones starting hidden;
  - a 48 dp touch row in every state, the desktop's dense bar staying 32 px;
  - on the desktop the same tabs as a popover, and `Ctrl+.` (`⌃.`) in the palette and rebindable;
  - labels for a screen reader, on or off where a control toggles, and a panel that wraps and scrolls at large text instead of clipping;
  - no Image outside a library, in the panel, the toolbar and the menu alike.
- **Editor, against Obsidian and VS Code** (#1389):
  - *moving and selecting*: Home/End to the wrapped row's edge, Ctrl+↑/↓ by paragraph, Expand/Shrink selection, and word boundaries in Chinese, Japanese, Thai and other unspaced scripts (#1390, #1398, #1403);
  - *mouse and touch*: edge autoscroll, word and line drags and drag-and-drop of the selection, the platform magnifier and the iOS floating cursor (#1393, #1399);
  - *line commands*: move, duplicate, delete, insert above and below, select the line, and toggle comment, join lines, change case and sort lines (#1391, #1392);
  - *find*: regular expression, whole word, in the selection and preserve case (#1394);
  - *navigating*: Go to heading, Go to line, next and previous heading, the matching bracket and Go to matching bracket (#1395, #1405);
  - *folding*: list items, code and math blocks, callouts and quotes, Toggle fold / Fold all / Unfold all, remembered per note, and an edit that costs O(log folds) (#1396);
  - *an overview ruler* on the scrollbar with find matches, spelling errors, headings and the caret's line (#1402);
  - *tables in source mode*: Tab and Shift+Tab between cells, Tab past the last cell adds a row, and Format table pads the columns by display width (#1407);
  - *paste*: a URL over a selection becomes a link, and Convert HTML on paste is a setting (#1397);
  - *undo*: a closed note keeps its history for the session and gets it back when its file is unchanged (#1406);
  - *keys*: every motion, deletion and undo/redo key rebindable in Settings → Keyboard shortcuts (#1404).
- **Diagram builder** (#1415):
  - a Diagram command — Insert › Diagram, a toolbar button, Insert diagram… in the palette — opens the 22 kinds; a kind with a builder opens it, the others drop their starter with its first label selected;
  - the pie, flowchart and sequence builders edit rows, reorder them and draw a live preview from the text they write, on a phone page and in a desktop dialog that also shows the Mermaid;
  - Insert writes the fence as one undo step; a drawn diagram's Edit button, Edit diagram in the menu and the palette reopen it;
  - a diagram the draft cannot hold is refused with the line named and Edit as text offered, and Save never overwrites a fence that changed underneath — it offers to add the result below.
- **Books outside a library** (#1408): an `.epub` opened from Niman reads on its own screen — contents, progress, full screen, zoom, the Aa look, read aloud and Look up — with its position kept on the device, not synced; **Add to library** copies it in, carrying the position. On Android *Open with* reads and *Share* still converts.
- **Export destination** (#1388): a note, a folder and the library are exported either outside the app or into a folder of the open library, written whole under a hidden name and renamed; a web page converts to EPUB or PDF as well as to Markdown.
- **Settings → Export** starts **Export note…** and **Export library…**, and says a folder is exported from its row menu, alongside the PDF paper setting (#1411).

### Changed
- **EPUB reader**: the phone's bottom chrome is one row — Outline, progress, full screen, ⋯ — with the rest in a book sheet; a tap on the text hides the controls, and full screen keeps the system's bars out while the hairline and the read-aloud player stay reachable (#1414).
- **Toolbar**: a 48 dp touch row in every state, the desktop's dense bar unchanged at 32 px (#1413).
- **Palette**: Insert diagram… replaces the direct flowchart insert, and opens the kind picker (#1415).

### Fixed
- **Editor**: the caret in a live table cell stood a cell padding above its text (#1409).
- **Export**:
  - the banner no longer shows the folder in a library that is no longer open (#1388);
  - a progress dialog first built after a quick job has ended no longer listens to a disposed notifier (#1388);
  - the format choosers close their own dialog when started under the desktop settings window's nested navigator (#1412).

## [0.3.9] - 2026-11-30

Select a word while you read and see what it means. The dictionaries are
downloaded one language at a time and read on the device. This release
also fixes the editor's saving, undo, lists and caret, and the EPUB reader
and export.

**Look up** is offered for any selection:
- in a book, where it comes first on a phone's bar;
- in a PDF;
- in the OCR's Text pane;
- on a scan's recognized line;
- in the editor's context menu;
- with Ctrl+D (⌘D on a Mac).

On a phone the meaning opens in a sheet; on the desktop, in a panel under
the word. It shows the dictionary form of the word you read (*caminetti* →
*caminetto*), its senses with examples, its forms and the entries nearby.
*Annotate with the definition* puts the meaning in a note on the passage.

The dictionaries come from Wiktionary, one for each of the app's 37
languages. They are under **Settings → Dictionaries**, and a missing one
can be downloaded from the panel itself. Italian is 23 MB, English 72 MB.

Where a language has its own Wiktionary, the definitions are in that
language, with an English one for a word it lacks. No look-up ever goes
to the network.

### Added
- **Look up** (*Significato*): the meaning of a selected word in books, PDFs, the OCR Text pane, a scan's lines and the editor, as a sheet on a phone and a panel under the word on the desktop, with Ctrl/⌘+D (#1379, #1383, #1384, #1385)
- **Settings → Dictionaries**: a dictionary per language, downloaded, unpacked and indexed on the device, removable; a pack whose index cannot be built says so, with Retry (#1382)
- **Dictionaries**: built from Wiktionary (CC BY-SA 4.0, GFDL) for the app's 37 languages; the language is the book's, the PDF's (chosen in the panel and kept per file, synced with the reading positions) or the library's spelling language (#1380, #1381)

### Changed
- **Flowcharts**: subgraphs are laid out as Mermaid does, with a compound layered layout, instead of in one row (#1302)
- **EPUB export**: a folder's chapters follow the tree's order, and a picture from the web is downloaded into the book (#1308, #1309)
- **Undo** on phones and tablets; an undo brings back the selection, and a paste or a cut is a step of its own (#1336, #1338, #1339)

### Fixed
- **Saving**:
  - a note deleted or moved away with unsaved edits is no longer written back (#1321);
  - an outside edit during a save, or with history off, is no longer overwritten silently (#1333, #1361, #1362);
  - Windows waits for pending saves at shutdown (#1364);
  - a symlinked note stays a link (#1368);
  - a long-lined note keeps every line (#1320, #1369).
- **Encoding**:
  - a UTF-16 note opens and saves as UTF-16 (#1332);
  - a Windows-1252 note is no longer rewritten as UTF-8 silently (#1367);
  - a file outside a library keeps its BOM (#1334);
  - lone CRs survive a save (#1366).
- **Lists, Tab and Enter**: numbered lists renumber, and continuation lines, thematic breaks, task boxes and Tab inside code, maths and frontmatter behave (#1335, #1340–#1345, #1355).
- **Caret and input**:
  - word motion over emoji and long clusters;
  - Up/Down keep the column;
  - ⌘/⌥ arrows and ⌘⌫ on macOS and iOS;
  - right-to-left lines;
  - split surrogate pairs (#1346–#1354).
- **Find**: Replace all acts on the current query's matches and says when it stops (#1330, #1331, #1370).
- **Parsing and colouring**:
  - an unclosed `<?` or `<![CDATA[` no longer freezes the editor (#1322);
  - frontmatter and maths blocks are read as the editor shows them (#1323, #1324, #1371);
  - bare URLs keep their `#fragment` (#1325);
  - colouring follows quotes and fences (#1326–#1329, #1372, #1373).
- **EPUB**:
  - a nav in the spine, a self-closed `<title/>` and UTF-16 chapters no longer empty a book (#1303, #1304, #1312);
  - export runs off the UI isolate, keeps the book's identifier and gives a BMP a fallback (#1305, #1307, #1310);
  - highlights in a long book are quick (#1306);
  - the picture cache is pruned (#1311);
  - conversion fixes (#1313–#1316);
  - *Open with* on every platform (#1318).
- **Downloads**: cancelling a download (OCR, transcription, dictionaries) no longer leaves its partial file behind on Windows.

## [0.3.8] - 2026-11-20

A book kept as one note exports as a book of chapters, and a book whose
every line ends in a line break can be tidied into paragraphs.

**Export as EPUB** of a note now cuts it into chapters at its headings: at
the shallowest level that occurs at least three times, the same rule the
HTML import reads a book's chapters by. A novel kept as one note — `# Title`,
then `## Chapter 1`, `## Chapter 2` — gets a chapter per `##` and an entry
for each in the reader's contents; what comes before the first chapter is
a page of its own, and footnotes and links to headings follow the text to
its new file.

**Tidy the Markdown** has a new rule, off by default, that turns hard line
breaks into paragraphs: a book saved from Archive of Our Own writes every
line with a break at its end, so the rule that sets lines apart left it
untouched. Turn it on under Settings → Editor → Markdown rules.

### Added
- **Tidy**: a new rule, off by default, turns a paragraph's hard line breaks into paragraph breaks; a quote's and a list item's breaks stay (#1299)

### Changed
- **EPUB export**: a note's EPUB has a chapter per heading of its chapter level, not one chapter for the whole note; a note with no level used three times stays one chapter, as before (#1300)

## [0.3.7] - 2026-11-20

A web page saved as a file becomes a note, a book downloaded as HTML
becomes a book of notes, and the two rows under every note are gone.

Drop an `.html` file on Niman, share it to Niman on Android, or pick
**Library: Convert HTML to Markdown…**: the page's article comes in as a
note, with its title, its source and its pictures — local ones copied, web
ones downloaded. A book saved from Archive of Our Own, or any page long
enough to be one, is cut into a note per chapter with an `index.md` that
exports back to an EPUB. Importing a folder now converts the pages in it
too, and rewrites the links between them to point at the notes.

The *Links to this note* and *Tasks for this note* rows no longer take two
lines under each note: on a wide screen the status row counts them, and a
click opens the list; on a phone the note's ⋮ menu opens them, as before.
**Tidy the Markdown** now sets apart paragraphs pasted one per line, and
**New** from the Files view creates at the top of the library.

### Added
- **Import**: an HTML page becomes a note — its article, title, `source` and `author`, pictures copied or downloaded, links inside the page kept — from a drop, the tree's row menu, the palette, Settings → Maintenance, and Android's share and open (#1293)
- **Import**: an HTML book — Archive of Our Own first, any long page with repeating chapter headings — becomes one note per chapter or one note for the book, with its tags in `index.md` (#1294)
- **Import**: a folder's HTML pages are converted with the rest of the folder, their links rewritten to the notes and their pictures moved into attachments (#1295)
- **Tidy**: a new rule, on by default, sets a paragraph's lines apart as paragraphs; a quote's lines stay together, and code is never touched (#1291)

### Changed
- **Note view**: the *Links* and *Tasks* rows under the note are gone; on a wide screen two counters in the status row open the lists, on a phone the ⋮ menu does (#1296)
- **Files**: **New** from the Files view — the phone's button, the tree's footer, the tablet's rail — creates in the library's root instead of the open note's folder (#1290)
- **Web capture**: the HTML converter keeps definition lists, folding sections, highlights, sub- and superscripts, task boxes, code languages and footnotes (#1292)

### Fixed
- **Android**: the *Links* sheet of a note nothing links to spans the screen instead of a narrow column (#1296)

## [0.3.6] - 2026-11-16

A tablet gets a shell made for a thumb, a book can be read aloud and says
how much of it is left, and a PDF prints on the paper you pick.

On a tablet the rail labels its destinations, the note's own top row holds
**Edit | Read**, the formatting toolbar sits above the keyboard, and in
portrait the tree opens over the note and steps aside while you write. In
landscape a tapped task opens in a panel beside the Todo list. Books read
up to 250%, show how much is left of the chapter and of the book — and the
time it takes — and on Android are read aloud with the system's voice. A
long book no longer jumps when you scroll it before it has finished loading.

A PDF is printed on A0-A5, Letter, Legal or Tabloid (**Settings → Export**),
and a library can have its exports' dialog open in its own folder. On a
computer Niman no longer checks for updates itself: **Settings → Updates**
opens the release page, and you install the new version as you installed
this one. Android keeps its checks.

### Added
- **Tablet**: a wide shell redrawn for a thumb — a labelled rail, **Edit | Read** in the note's top row, the toolbar above the keyboard, the tree over the note in portrait, and a task panel beside the Todo list in landscape (#1266)
- **Books**: the text size goes up to 250% (#1274)
- **Books**: a line by the book's row shows how much is left of the chapter and of the book, and the reading time left (#1275)
- **Books**: read aloud on Android with the system's text-to-speech; the other platforms may get it later (#1276)
- **Export**: the PDF's paper is a setting, A4 by default, and a kanban board counts its columns on it (#1285)
- **Export**: a library can open its exports' save dialog in its own folder; on Android the picker starts there for a note (#1286)

### Changed
- **Updates**: on Linux, Windows and macOS the Updates area opens the release page instead of checking for and downloading new versions (#1270)
- **Todo**: a task's link opens the note in a tab of its own instead of replacing the one on show (#1268)

### Fixed
- **Read view**: a long book scrolled before it has loaded stays where you take it — no jumping, no drag or fling cut short — and a saved place or a heading asked for meanwhile gives way to your scroll, the keys included, but not to a tap
- **Links**: a link to a heading of a note already open lands on the heading, and a heading typed with its own `## ` completes as one level (#1268)
- **Export**: a folder's HTML and PDF zips link the files they copy, by wikilink or by a Markdown link naming the file (#1278, #1279)
- **Attachments**: a picture inserted or captured from the web is linked from the note's folder in a library that writes Markdown links, so other tools open it (#1282)

### Other
- The library session hands out its tree, the app's settings and the library's as objects of their own (#1258)

## [0.3.5] - 2026-11-11

A screenshot pastes into a note, a picture dropped twice is copied once,
and the code underneath is cut into files a person can read.

A picture alone on the clipboard — a capture of the Snipping Tool, a Mac
or Linux screenshot, an image a browser copied — now pastes into a note
the way a copied file does: kept as a PNG named for when it came, copied
into the attachments folder under its hash and embedded at the caret. When
text comes with it, as a spreadsheet's cells do, the text wins and pastes
as a table. A picture dropped again while its last drop was still copying
is no longer copied three times at once, which on Windows held a drop for
seconds.

The rest of this release changes nothing you can see. No file of the app
may now grow past 600 lines of code: a test fails one that does, and the
files already over it were split. The window, the note view and the
source editor — each once several thousand lines — are now a model and the
parts that draw it.

### Added
- **Editor**: a picture on the clipboard, with no file and no text beside it, is attached and embedded at the caret on Windows, Linux and macOS; Android and iOS already handed it over as a file (#1254)

### Fixed
- **Attachments**: the same file stored twice at once is copied once, so a picture dropped again mid-copy no longer waits on its own copies (#1254)

### Other
- A size gate fails any file in `lib/` over 600 code lines; the files above it were split, `shell.dart`, `note_view.dart` and `source_view.dart` among them (#100, #1256, #1257, #1261)
- SwiftPM's build folder is no longer tracked (#1252)

## [0.3.4] - 2026-11-03

Spreadsheet cells paste as a table, a file pasted or dropped on a note is
attached at the caret, and the Mac keeps its sync password for real.

Cells copied from a spreadsheet — or text that reads as CSV or TSV — paste
into a note as a Markdown table, with a **Paste as text** action that puts
back what was copied. A file copied in a file manager and pasted into a
note, or dropped on the window while a note is open, is copied into the
library's attachments folder under its content's hash and linked where the
caret was, in the library's link format: a picture or a recording embedded,
anything else linked under the name it came with. A file already in the
library is linked where it is. This works on Android, Linux, Windows, macOS
and iOS, iPad drag and drop included.

The keychain fix of 0.3.3 looked for the refusal's code where the plugin
does not put it, so a Mac build without the entitlement still lost its
password; the refusal is now recognized, on reads as well as writes, and
the password goes to the login keychain. A journal entry already filed under
a folder the date pattern names is opened instead of being made again as
`_1`.

### Added
- **Editor**: cells copied from a spreadsheet, or CSV and TSV text, paste as a Markdown table, with **Paste as text** to undo the conversion; inside a code block the text pastes as it is (#1248)
- **Editor**: a file pasted into a note is copied into the attachments folder and linked at the caret, on every platform (#1249)
- **Editor**: a file dropped on the window with a note open is attached and linked at the caret, while a note dropped beside it still opens; Android and iPad now take drops too (#1250)

### Fixed
- **Sync**: on a Mac without the keychain entitlement the refusal is recognized where the plugin reports it, so the password is kept in the login keychain instead of failing every save, and a refused read falls back there too (#1244)
- **Journal**: an entry already filed under a folder named by the date pattern is opened, not created again as `_1` (#1246)

## [0.3.3] - 2026-10-31

A journal entry filed under a folder spelled otherwise is found, and a Mac
sync keeps its password.

The journal's folder is taken as the library spells it: with the setting
saying `Journal/` and the library holding `journal/`, the entry that
exists is the one the Home's tile, the journal flow, the strip and the
calendar read, instead of a "nothing written" beside a file that is
there. On a Mac a build signed ad hoc has no keychain entitlement, and the
password now stays in the login keychain instead of failing every save; a
save that still cannot store it leaves the destination untouched and says
so.

### Fixed
- **Journal**: an entry is read where the folder's spelling put it — the Home's tile, the journal flow, the strip, the calendar and the settings screen find it under the spelling the library holds, instead of reporting it missing and filing a second one (#1246)
- **Sync**: on a Mac without the keychain entitlement the password is kept in the login keychain, and a password that cannot be stored leaves the destination as it was and reports the failure (#1244)

## [0.3.2] - 2026-10-28

Tasks and events repeat, and the tree holds only the rows on screen.

A task that carries a `rec:` rule no longer ends when it is ticked: its
line goes to `done.txt` and the next copy joins `todo.txt` with its due
date, threshold and reminder moved on, from the Todo tab, a note's task,
the Home tile or the home-screen widget. A calendar event written with the
same rule shows on every day the rule reaches, in the day card, the dock,
the month's dot and search, without writing those days out; **Skip**
leaves one occurrence out, and **Edit** and **Delete** ask whether they
mean this event, this and the following ones or all of them, writing
`except:` and `until:` into `calendar.txt` rather than a hidden state. The
rule shows in words on a task's row and on every occurrence, and a rule
Niman cannot read is underlined instead of doing nothing.

The tree reads and draws a window of rows around the viewport instead of
every row ever scrolled past: a folder of a million notes held 3.6 MB
after a scroll to its end, against some 700 MB before. A note's scan keeps
only the blocks that are drawn, a picture is decoded at the size it is
drawn, and the caches that can be rebuilt are emptied when the system asks
for memory or the app goes to the background.

### Added
- **Tasks**: a `rec:` rule — every N days, weeks, months, years or business days, on chosen weekdays, or on the Nth or last weekday of the month — and completing the task leaves its next copy, counted from the due date for a strict `rec:+…` and from the completion day otherwise (#1153, #1188, #1189)
- **Tasks**: a **Repeat** row in the task dialog with a Custom editor, the rule in words beside the due date and in the home-screen widget, and a wavy underline under a `rec:` that cannot be read (#1189)
- **Journal**: a repeating event shows on every occurrence — the day card, the dock, **Events today** and the month's dot — and search lists its line once with the rule in words (#1190)
- **Journal**: **Repeat** and **Ends** rows on the event form, a **Day** row that moves the event or one occurrence, and **Skip**, **Edit** and **Delete** for this event, this and following, or all events (#1191)
- **Editor**: a `rec:`, `until:` or `except:` that cannot be read gets a wavy underline (#1189, #1190)

### Changed
- **Reminders**: a repeating event's reminders cover the next two weeks and are renewed at every run; Android keeps fewer pending alarms than the system's cap, so the soonest ones are the ones scheduled (#1192, #1228)
- **Performance**: the note tree draws the rows around the viewport and reads a name-ordered page as a seek, so a folder of a million notes costs megabytes instead of hundreds (#1200, #1229, #1230)
- **Performance**: a note's scan keeps only what is drawn, a long note keeps no whole-note join, the scanner packs its blocks in typed arrays, the read view scans once, a picture is decoded at the size it is drawn, and the rebuildable caches are emptied on memory pressure and in the background (#1194–#1200, #1202)
- **iOS**: container paths are read as POSIX on every host (#1216)

### Fixed
- **Journal**: the event form keeps the end and the presets true when its Day moves, follows a rule picked from the menu, opens Edit all on the series' first day, keeps the series' day of month on this and following, moves the series with a new day, keeps an event's reminder, replaces every `rec:`/`until:` token, is keyed on what it edits, and drops a picker's answer once it is gone (#1218–#1222, #1224–#1227)
- **Journal**: no journal strip in Zen (#1217)
- **Tasks**: Move to tasks leaves the next copy of a ticked recurring item (#1223)
- **Tree**: the order survives a clear, a stale or failed page read does not pull the tree back or reach the zone, and a drag copies its marks when it starts (#1231–#1234)
- **Markdown**: a wide block's extra is not handed to a fence that fits (#1235)
- **Read view**: the pane scans when the editor's shared scan fails (#1236)
- **Preview**: the decode width probe is laid out again when its ratio or fallback changes (#1237)
- **Spell check**: switching it off releases the engines and the verdicts (#1202)
- **Library**: the reindex keeps the tags and links the writer kept (#1202)

## [0.3.1] - 2026-10-26

An Eisenhower matrix is one command, an annotation keeps its passage
through a tidy, and a task item prints as its box wherever it is.

The Tools sheet writes an Eisenhower matrix: urgent against important,
as a real Markdown table whose labels are the app's language, so the
table tools work on it and every export reads it. Tidying a note no
longer folds an annotation's link back onto its quote, so a highlight
keeps the passage it marks, and the notes an older tidy already broke
are read too. A task item on a board or in a card's body prints as its
box rather than a box and a bullet, as a task on a note's page does.

### Added
- **Editor**: Insert Eisenhower matrix from the Tools sheet, the Insert menu and sheet, the palette and the app menu, written as a GFM table in the active language (#1139)

### Changed
- **Tools sheet**: a greyed tool says why it cannot run, the matrix's being that the note is not open in the editor (#1139)

### Fixed
- **Tidy**: an annotation's link back stays on its own line, and a quote an older tidy folded it onto is read again (#1183)
- **Export**: a task item prints as its box on a board and in a card's body too, without the bullet (#1186)

## [0.3.0] - 2026-10-23

Niman comes to the Mac and the iPhone, a note can be a kanban board, and
tasks and notes link both ways.

macOS and iOS join Android, Linux and Windows, in preview: a Mac gets its
own title bar beside the traffic lights, the menu bar's commands, a menu bar
extra, ⌘ keys and a disk image in the release; an iPhone or an iPad keeps
its libraries in the Files app and has reminders, the system's spell
checker, PDF export and a sync that finishes once the app is left. A note
can be a kanban board, with its columns and cards kept as Markdown, edited
by hand on a desktop and with Move to… on a phone, and exported as the
board it is. A task can link a note with `[[`: the note lists the tasks
that link it, a new task can be made from it, its checkbox items can move
to the tasks, and a `todo` block in it draws the tasks it asks for.

### Added
- **macOS**: the app, in preview — title bar, menu bar commands, menu bar extra, ⌘ keys, the × hiding to the Dock, notes opened from Finder, reminders, spell check, PDF export, OCR and a disk image in the release
- **iOS and iPadOS**: the app, in preview — libraries in the Files app, quick actions, reminders, spell check, PDF export, OCR, Paste as Markdown, background sync and capture
- **Kanban**: a note kind that is a board of columns and cards, on desktop and phone, exported to HTML, PDF and EPUB as a board (#1165–#1170)
- **Tasks**: a link to a note in a task, completed by `[[`, kept up to date on a rename or a move, shown as a chip (#1152)
- **Tasks**: a note lists the tasks that link it, under the note, in the side panel and in its ⋮ menu; New task from a note; Move to tasks for its checkbox items; a `todo` block that draws a list of tasks (#1152)
- **Workspace**: `+` opens a new tab with a launcher, and a header over the tree names the library and the folder (#1133, #1134)
- **Android**: runs on Android 11 (#1178)

### Changed
- **Tablet**: the tab row carries the panels' toggles and back/forward (#1134)
- **Notes**: on a wide window the links and tasks headers under the note step aside while the side panel is open

### Fixed
- **Windows**: closing to the tray hands the foreground to the window below, so other programs take clicks again
- **Live editor**: a space typed in a table cell is one space wide (#1160)
- **Sync**: a write landing between an upload and its listing stays a conflict (#1162)
- **Windows**: Edge runs without the compatibility layer (#1176)
- **Workspace**: notes gone from disk leave the history; Back from a new tab closes it (#1134)
- **Kanban**: Add a card sits under the column's title and takes the typing at the first click

## [0.2.9] - 2026-10-21

A settings database that lost pages no longer stops the sync.

Niman keeps its settings, the known libraries and the sync state in one
small database. When a disk or a copying tool zeroed pages of it, the file
still opened and failed at the first query that reached one, so the sync
failed every minute and never ran. The app now checks the file as it opens
it and, if sqlite calls it unreadable, sets it aside as `niman.db.corrupt-`
plus the date and starts a new one: the libraries and the sync destination
have to be set again, and nothing is deleted.

### Fixed
- **Settings**: a damaged settings database is set aside and replaced instead of failing every query, the sync's included

## [0.2.8] - 2026-10-21

An EPUB book converts into notes, a note's history takes far less room, and
the app stops touching files on its own thread.

A book opened in the reader, selected in the tree, found in the palette,
dropped on the window or shared into Niman can be converted into a folder
of notes, one per chapter, with its pictures and links carried over; the
conversion asks first and can be cancelled at any step. A note's history is
kept as objects named by their content and packed into deltas off the
save's path, so a long history costs a fraction of the disk it did. No
file call runs on the UI isolate any more, a note is never read beside a
write of it, and the tree re-reads only the folders a change moved rows in.

### Added
- **EPUB**: convert a book into notes from the reader, the tree, the palette, Settings, a drop or a share (#1138, #1151)
- **Diagnostics**: an exported log names its build and its device, and every action's log line says what the app holds (#1135, #1144)

### Changed
- **History**: versions are objects named by their content, listed by a log, packed into deltas and collected off the save's path (#1148)
- **Android**: a release ships arm64-v8a alone (#1146)
- **Performance**: the tree warms its paged statement and re-reads only the folders a change moved rows in; a long note opens on a scan of its top; the frontmatter panel reads its YAML once per block (#1132, #1135)
- **Links**: a Markdown link's `#fragment` is percent-decoded like its path (#1151)

### Fixed
- **Saving**: a note is never read beside a write of it, a reindex stays out of the next save, and a save waits for the read it cancelled (#1132, #1137)
- **Editor**: a long note opened over one still read on is read on too (#1132)
- **Live editor**: a table's + handles follow it when the note scrolls
- **I/O**: no synchronous file call on the UI isolate (#1143)
- **Sync**: a watcher batch's probe finishes before the next batch's begins (#1147)
- **Build**: a build from a tree with uncommitted changes says `-dirty`, and `niman.bat` refuses an unknown apk flavor (#1147)

## [0.2.7] - 2026-10-20

Niman runs on Android 14, and a link to a heading of the same note lands
there.

The Android app now installs from Android 14 (API 34) up, where it needed
Android 15 before; nothing it does required the newer version. A Ctrl+click
on a link to a heading of the note you are in moves the view to the heading
and keeps it there, and a note opened after another shows its own outline.

### Changed
- **Android 14**: the minimum is now Android 14 (API 34), down from Android 15 (#1131)

### Fixed
- **Links**: a Ctrl+click on a link to a heading of the same note — `[[#heading]]`, with an alias, `[[Note#heading]]`, `[text](#heading)` or a reference link — jumps to the heading instead of putting the caret back on the link (#1129)
- **Outline**: a note opened after another shows its own outline, and a big note's outline is there without an edit first (#1129)
- **Features**: a feature's row in Settings → Library → Features uses the compact desktop switch like every other (#1130)

## [0.2.6] - 2026-10-20

A library can turn features off, and the desktop draws its controls for a
pointer.

Settings → Library → Features is a switchboard of the library's features,
with presets for writing, plain notes, or tasks and journal. A feature
switched off is hidden everywhere — commands, menus, Home, the dock,
settings, search — and stops its background work, but nothing is deleted,
moved or rewritten: a note of its kind opens as plain Markdown, and turning
it back on is the whole undo. On a desktop, switches, drop-downs, icon
buttons, checkboxes, sliders, fields and list rows are now sized for a
mouse, like the app's menus already were.

### Added
- **Features** (#1109): a per-library switchboard under Settings → Library, with presets (Everything, Writing, Notes only, Tasks and journal) and dependencies shown as *Needs …*; a library introduces it once, and a new library asks *What is this library for?*. Off cancels its reminders (with Undo) and its downloads, Android widgets show it off, and PDF/EPUB with their readers off offer *Open in default app*. Kept in `.niman/settings.json`, only when it differs from the default

### Changed
- **Drop-downs** open the app's compact menu, with the current entry checked, in the EPUB look sheet and every other choice in the app (#1119, #1123)
- **Switches** are compact on desktop, and a switch row flips from anywhere on it (#1125)
- **Icon buttons, checkboxes, sliders, fields and list rows** are compact on desktop (#1127)

### Fixed
- **Diagrams**: a blank line in a Mermaid fence no longer makes the note endlessly tall in the live editor (#1120)

## [0.2.5] - 2026-10-19

A faster sync, and the app's own saves recognised by their bytes.

The sync's transfers leave the app's own thread: a worker downloads and
uploads a few files at a time, so a library of many small attachments no
longer waits a round trip per file, and a large file moves at the speed
the connection allows. A file that does not exist here yet is written
straight under its own name, with no temp file renamed over it — the
pattern an antivirus watching for ransomware flags — and a download cut
short by a crash is found again at the next sync, put in the trash, and
fetched whole.

### Changed
- **Sync is faster** (#1107): the transfers run on a worker, up to four at a time, with the downloaded chunks gathered before they are hashed and written; the log reports the bytes moved and the time spent scanning, hashing and transferring
- **Sync writes a new file under its own name** (#1107): no temp and no rename for a file this device does not have yet — up to 16 MiB it is received whole first, larger files stream in; a file another program creates at the same path meanwhile is left as it is. A download a crash interrupted is checked at the next sync: kept if whole, otherwise moved to the trash and downloaded again, never uploaded

### Fixed
- **Save**: when the file's time drifts but its size is the app's last write, the bytes decide — the app's own text is no longer kept as an outside version or announced as another program's (#1055)
- **Editor**: the desktop scrollbar takes its own clicks and drags instead of moving the caret and selecting text (#1106)
- **Diagrams**: a full-screen diagram keeps its size and pans to every edge, so a long or wide one can be read on a phone (#1110)
- **Tables**: a narrow table's columns are fitted by their widest words, so a long paragraph no longer squeezes a short column to a few letters, in the editor and in the read view (#1108)

## [0.2.4] - 2026-10-17

The app's own saves are not another program's.

A save remembers the file it wrote, and the next save compares the note
against it. On Android that comparison read the attributes of the file the
write had replaced, from the storage layer's lookup cache, so every second
save of an open note kept the text before it as an outside change and said
"Another program changed this note". The stamp now comes from the file the
write itself left.

### Fixed
- **Save**: a save stamps the file it wrote, not the one it replaced — the app's own text is no longer kept as an outside version or announced as another program's, on Android where every second save of an open note did it (#1055)

## [0.2.3] - 2026-10-17

The tree and the editor, a little steadier.

A row's menu can duplicate the file beside itself, and a right click on a
link that leaves the library offers to open or copy it. A whole-copy edit
keeps the selection its batch began with, so a Select all followed by a
paste, a keystroke or an Android Backspace replaces the note instead of the
platform's window; a save no longer announces the app's own write as
another program's; and the + menu's entries fit a phone's screen.

### Added
- **Duplicate in a file's row menu** (#1100), in the tree or the grid: copies the file beside itself under a free name (`note.md` → `note_1.md`), bytes and all, saving the open notes first
- **A right click on an external link** (#1099) in the editor offers **Open link** and **Copy link** — the URL Ctrl+click opens, and the URL on the clipboard

### Fixed
- **Editor**: a whole-copy edit keeps the selection its batch began with, so Select all then a paste, a keystroke or a Backspace replaces the note rather than the platform's window (#1097)
- **Save**: a write the app itself made later is not read as another program's version and announced as one (#1055)
- **The + menu**: its rows are slimmer, so its first entry — Today's journal — fits a phone's screen without a scroll

## [0.2.2] - 2026-10-16

A faster, steadier read.

Search, the index and the tree bound their cost: a folder is read once a
revision and a page at a time as the list scrolls, a query stops where it
should, and the first index says where it is while it runs. Saves keep the
file's own line endings, byte order mark and the version another program
wrote — a failed write is held and retried, and a note changed on disk is
adopted cleanly. The Todo gains sections and filters, a list item's links
follow, and a link pasted into a field stays a paste.

### Added
- **The Todo, in sections** (#1003): the list groups by its sort key with a folded state per device, gains a Done section and the filters in its bar, and the Android widget draws the same sections and re-pushes them when the day turns (#1018)
- **A folder's menu makes the kinds in that folder** (#997), beside the plain note and folder
- **A search hit opens at its match** (#1045), selected and shown, with the find bar marking the rest
- **Contains search streams** its hits and progress and can be stopped (#1038), with a pending query's list marked stale and a queued one superseded before it runs
- **The index says where it is** (#1068): the tree footer, Search, Tags and Links show that the notes are still being read, and the first index reports its progress once the library is ready
- **A link in a list item follows from the row** (#1094): a Markdown link, a bare address and a wikilink open as they do in the read view, while a tap elsewhere still edits the item

### Changed
- **The tree** (#1064, #1065, #1066, #1069, #1070, #1071, #1072): a folder is read once a revision and a page at a time as the list scrolls; names are ordered from an index, without case or accents and numbers by value; expanded folders follow a rename, a move and a delete; pinned notes come through a partial index; OCR sidecars nest in linear time; the row menu opens from the keyboard, the Move dialog filters, and a drag at the edge scrolls and opens folders
- **Search and Go to note** (#1037, #1039, #1043, #1044): the field filter seeks the key and value indexes and reads 500 notes a page with the real count; short word prefixes use a prefix index; ranking is bounded and full words rank over all matches; a new result set starts at the top and Enter opens the first hit; Go to note finds names, aliases and titles through the stem and trigram indexes instead of a scan
- **Saves and the note on disk** (#1054, #1055, #1056, #1057, #1058, #1059, #1060, #1061): a note is saved with the line ending and byte order mark its file had; the disk stamp comes from the read and the write, not a statSync on the UI isolate; the autosave debounce has a ceiling; a failed save is seen, held and retried; a save keeps the version another program wrote before it overwrites it; a note changed on disk is adopted by every open editor, and a failed load says why and can be retried
- **Tabs and the workspace** (#1074, #1075, #1076, #1077, #1078, #1081, #1082, #1083): each pane's preview toggle follows its own note; a tab keeps its scroll when its editor is torn down; the memento stores the line at the top, not pixels; the workspace is bound to its library, so the last write at close or switch is kept; a phone keeps at most 30 notes open with a lazy open-notes sheet; Ctrl+Tab and Ctrl+W act on the pinned chip
- **Links, on a rename or a read** (#1035, #1036, #1040, #1041): a rewrite runs off the op chain with progress; one `[[` read is in flight with the newest ask behind it, and resolution is batched by chunks; a referrer is read a slice at a time up to its first mention; suggestions rank the exact name first and cut the candidates in stem order
- **Undo, the editor and the read** (#1046, #1048, #1050, #1052, #1053, #1079): history is bounded by text and keeps only the lines an edit changed; a pause, a new word and a bracket pair bound a typing step; consecutive deletes are one step; the spell check's memory is bounded; only the quotes that hold a fence line are followed, and hidden kept-alive slots are not laid out
- **The index and the library** (#1062, #1063, #1067, #1073): a renamed or moved folder's rows are carried to its new path in place; a paired move asks for no resync; a known library opens from its index and reconciles behind it; the periodic rescan runs one at a time, paced by its own duration
- **The Todo, its bar and its widget** (#1015, #1024, #1027): the filter pill holds its width at any count; the widget reader skips an entry of a kind it does not know; a multi-row drag over an open note is visibly refused

### Fixed
- **Capture** (#1093): a link pasted into a text field in the shell stays a paste — the field takes it, and only a paste nothing took opens the web capture dialog
- **Tree**: marked rows move together, report in past tense what they moved, save once and take one drop at a time (#996, #1012)
- **Dock**: a pane asked for outside the dock gets its own sheet, not the tags one (#1011); the pane tab strip scrolls by wheel and by drag (#1000); the status row leaves outline and spelling to the panel (#1002)
- **Links**: Ctrl+click on an embed follows the file on disk before the index (#994, #1010)
- **Menus**: the kind table reads its labels in the current language (#1013)
- **Todo**: a failed swipe-delete brings the row back (#1006); a section header counts the rows under it after a cap (#1007); a row menu left open across a publish writes nothing by a stale line (#1009); the filter strip's tail shrinks instead of overflowing (#1022); the widget's error tone rides the payload's theme (#1008)
- **Editor**: Enter carries a quote on and an empty nested item goes back a level (#1049); the word count counts the text's words, not the Markdown syntax (#1051)
- **Palette**: Enter waits for the search of the typed text instead of opening a stale note row (#1034)

## [0.2.1] - 2026-10-15

Flashcards, links, and the rest of the desktop.

A note can be a **deck of flashcards**: its tables, `::` lines and
highlights are cards, studied with spaced repetition, while the note
stays plain Markdown. Links gain **heading paths and block ids**, a muted
style for a link to nothing, **Links to this note** and a **preview** on
hover. The desktop audit is finished — marking several tree rows, naming
in the tree, the Todo for mouse and keyboard, spelling and properties in
the dock — and a phone turned to landscape stays a phone.

### Added
- **Flashcards** (#533): a note with `type: flashcard` is a deck — every table row, every `question :: answer` line and every `==highlight==` cloze is a card, studied with spaced repetition (Again, Hard, Good, Easy). **New flashcards** and **Make flashcards…** make one; **Study** lists the decks by their `deck:` place and filters them by tag; the review opens as a tab on a desktop and takes the screen on a phone. When each card comes back is kept in `.niman/review.json`, merged card by card on sync. **Settings → Study** sets the new cards per day, the Home gains a **Study** tile and Android a **Niman Study** widget
- **Heading paths and block links** (#844, #845): `[[Note#Part#Details]]` tells a repeated heading apart by its parent, and `[[Note#^id]]` points at the block that ends with ` ^id`. The suggester offers both, and searches every note's headings after `[[##` and its ids after `[[^^`; a move or rename keeps the whole fragment
- **Dead links drawn muted** (#847) in live, source and the read view, in every palette; creating a dead link's note makes the folders its path names
- **Links to this note** (#842): the notes that link here, each with the line that does — under the note, in the dock's Links pane, or a sheet from the note's menu on a phone
- **Link preview** (#846): the pointer resting on a link in the read view, or Ctrl/⌘ held over one in the editor, shows the target in a card, scrolled to its heading or block; a long press does it on a phone's read view. **Settings → Editor → Preview links** turns it off
- **Update links after rename or move** (#848): **automatic**, **ask** or **never**, a library setting
- **New notes and folders go to** (#850): one setting — the library's root or the open note's folder — for every way of making one
- **The tree, for the mouse and the keyboard** (#712): `Shift`+click and `Shift`+arrows mark several rows, to move or delete together with one Undo; typing a name jumps to it; `Ctrl+Enter` opens in a new tab; a new note or folder is named in place in the tree; **Reveal in tree** is a command
- **A ☰ menu in the title bar** (#712) lists every command by group, with its keys, and a tab's right click offers Close others, Close to the right, Close all, Reveal in tree, Copy path, Rename…, History and Export…
- **A version from History opens as a tab** beside the note (#712), and a restore closes it with Undo
- **Spelling and properties in the dock** (#712): the spelling review is a dock pane that rechecks after each edit, and the properties panel edits values, dates, list items, new keys and the type in place
- **The Todo, for the mouse and the keyboard** (#712): click to select, double click, `Enter` or `F2` to edit, `Space` to check, `Delete` to delete, a right-click menu for due date and priority, and a quick-add field with token completion
- **On a desktop** (#712): `Ctrl`+wheel zooms a note or a book; templates are picked by typing; an export's progress is a card in the corner with Cancel; a search hit has a right-click menu and the arrows walk the hits; the sync status is a pop-up at its icon; a Home tile's ⚙ opens an inspector beside the grid; a settings drop-down opens under its field
- **The Android update shows its progress** (#900), with a Cancel that stops it, and asks for *Install unknown apps* before the installer

### Changed
- **A phone is a phone in landscape too** (#849): the shape follows the device, not the window's width, so a turned phone keeps the phone's layout with more room for the note
- **Every desktop popup menu uses compact rows** (#938)

### Fixed
- **Links**: a link to the open note's own heading jumps in place on Windows (#865); a dead relative link proposes the right path (#860); a rename that leaves links alone drops their stale edges (#856); a move rewrites only the links that named what moved, and titles, `%23` and escaped pipes survive it (#917–#920); the open notes are saved before a rewrite writes them (#913); block ids — a heading's id is not its text, an id line is not a block (#912–#915); schemes without `//`, touching links, reference definitions and backslash wiki paths read right (#970–#973); a dead link gets its edge when its note is made (#974); a long name no longer overflows a library-wide row (#874); the preview never cuts a character in half (#863)
- **Editor**: the caret stays fully visible at the bottom of a note; a list item nests under the one above it; the docked spelling pass stops when the note is edited under it, keeps Ignore and never fixes text it did not see (#907, #908, #958)
- **Flashcards**: line cards' answers, the deck's refresh, and the progress's cost on index writes and moves (#964–#968)
- **Properties**: a flow list's quoting, the year picker, the caret's place and an existing key (#959–#962)
- **Update**: an installer that fails to start says so, a late Cancel still stops, a missing permission is told (#905, #911, #914)
- **Shell**: the compare tab gives its pane back to what opens over it (#906, #975–#978); the side panel is reachable on a window too narrow to dock it; the note tab bar keeps its buttons beside the compare chip (#927); the list/grid switch clips to its outline
- **Tasks**: Tomorrow and Next week step calendar days across a DST change (#957); the keyboard selection stays in view (#909, #910)
- **Tree and files**: stale marks are dropped and the selected row stays in view in the quick pick (#979, #980); a note is filed in the folder actually made (#904); a direct copy's temp file is deleted reliably (#992); an unreadable state file is left alone (#955, #956)
- **Lists**: the add field keeps the focus, and takes it when a list opens on a desktop
- **Shortcuts**: a key shared by two commands names both and frees both (#963)
- **Export**: a trailing block id is hidden and the block gets an id (#928); an embed's escaped pipe reads right (#932)
- **Android widgets**: each widget instance has its own rows (#969)

## [0.2.0] - 2026-10-12

Polish, Calendar, Grid and Columns.

A wide window gets the polish of a desktop: Home and Todo open as tabs
beside the note, search lives in the sidebar, the choices a pointer aims
at are menus, and the screens that were sheets are floating windows.
`calendar.txt`, the plain-text calendar, is read and written — a day's
events beside its tasks, Add event and Add task on the day, reminders on
the tasks' own alarms, and events that merge on sync. The Files pane gains
a file manager's grid beside the tree, the tree sorts the ways an index
can and renames in place, and a note can set its blocks in side-by-side
columns.

### Added
- **`calendar.txt`, read** (#730): a plain-text calendar at the library root, its events under a day in the dock's journal pane and the phone's day card, above the tasks due, with the day's goals — the week's, the month's, the year's — over them and a second, amber dot on days that hold an event. Tapping an event on a phone opens its sheet — Edit, Delete, Open in `calendar.txt` — where a window goes straight to the file
- **Add event, and Add task on a day** (#730): the form asks a start time (the next whole hour until it is changed) and an optional end, the text with the `+`, `@` and `#` tokens a tap away, **Remind me** with its lead time, and shows the line exactly as it will be written — the writer's own answer. It is inline under the calendar in the dock and a sheet on a phone; **Add task** opens the task dialog with the day as its due date, and an empty day offers **New journal** beside the two
- **An event's own reminder** (#730): the line's `rem:16:30` feeds the same alarms `todo.txt`'s reminders do — one wanted set over both files — so moving or deleting an event takes its reminder with it, and tapping the notification opens the journal on that day. **Settings → Journal → Calendar → Event times** reads a time as the file writes it (`9-12`) or as a clock (`09:00–12:00`)
- **An Events today tile on the Home** (#730), the day's goals over its events; and a lone `+project` or `@context` in search answers from the events, the goals and the open tasks, not the notes alone
- **`calendar.txt` merges on sync** (#730): day lines pair by their date, their events merge as a set, and two devices that each add an event to one day keep both, nothing asked
- **A folder grid** (#727): the Files pane's second shape, a file manager's grid of one folder's children, switched in place with **List | Grid** at the tree's foot. Tiles drawn from the index alone — an icon by kind, the name, the date the folder is sorted by, a pin for a pinned note and the scanner icon for an OCR sidecar — with breadcrumbs to walk up, a keyboard walk of its own, and the grid's own folder starting from the tree's selection and following a rename. The choice is this device's
- **Note columns** (#729): two or more blocks on one row, written as Pandoc's and Quarto's fenced divs (`:::: columns`, `::: {.column width="40%"}`) — side by side in the read view and in live, each column windowed on its own, folded to and from its opener, and inserted from the formatting toolbar, the menus and the command palette. The index, the outline and Tidy read them, and the HTML, PDF and EPUB exports lay them out
- **A file dragged from the tree into a note becomes a link** (#704) — or an embed, for a picture or an audio file — written where the pointer let go, in the library's own format
- **After `![[` the suggester offers the attachments** (#705), subfolders included, then the notes, and writes the file with its extension
- **Settings → Navigation → Opens on** (#706): the destination a library opens on, any shown one but Settings and the quick note; a hidden start falls back to Files and the row says so
- **Renaming a tree row happens in place** on a desktop (#707), and the tree sorts by **name, modified, created or size**, folders first (#726)
- **A Sepia palette** (#724): warm paper by day, a dimmed brown at night
- **A voice note's recording locks** by holding the microphone and sliding up (#737), and an audio clip's ⋮ menu copies its transcription or its comment (#839)
- **Delete with notes** (#717): deleting a PDF or a book asks, in the same question, to take the notes written about it along, and one Undo (or the trash) brings the file and them back together
- **The Markdown punctuation pairs by its own rule** (#718): `*`, `_` and `"` close themselves as the brackets do, and a star after a word, in code or in maths, opens nothing (#762)
- **A long press picks a list row up** on a phone, with a 48 dp handle that leaves the row where it stood (#719)
- **F4 and Shift+F4** step the search hits, and `Ctrl+Shift+F` focuses the field (#712)

### Changed
- **The wide window, polished** (#712): Home and Todo open as pinned tabs in the focused pane with the tree and the dock staying; Search replaces the tree in the sidebar, its query and hits kept across a switch; the tags are a collapsible tree under it; a pointer's choices are a menu that grows from the control that opened it; a toolbar that does not fit overflows into a menu; tooltips name the key bound now. A note opened from the Home brings Files forward (#709)
- **A desktop's screens are floating windows** (#712): the trash, the history pages, the sync conflict and its settings, the cheatsheet; the count, OCR, quantity and model sheets are dialogs on a wide window; and a desktop's snackbar is a floating toast, not a bar across the window
- **A desktop types a reminder's time**, where a phone keeps the clock dial (#712); and deleting into the trash asks nothing — Undo is the way back — while a permanent delete still asks (#712)
- **The tree footer's New menu offers today's journal entry and Capture web page**, as the phone's + does (#712), and the dock offers to make an empty journal day under the calendar, without a dialog (#712)
- **The title bar** puts the sidebar toggle over the rail's glyphs and the library's name over the panel's edge (#708), and the wide chrome's insets are 4 px everywhere (#749)
- **The tree footer's menus run the tree's dense rows** (#747); the resize dividers are grabbed over the islands' edges, not only in the 4 px gap (#786); the pinned tabs wear the note tabs' own rectangle (#712)
- **The cheatsheet opened from Settings is a page in its column** (#772), the floating window for everywhere else

### Fixed
- **Android**: a reminder tapped while the app is closed opens its note again (#756); a share relaunched from Recents is not replayed, and a second alike share is taken (#757); the launching intent is handled once per task (#721); select all and delete take one pass (#753); the keyboard brings the selection it opened for into view (#728)
- **Editor**: Backspace takes both stars or quotes only of a pair it wrote (#761); a selection that happens to equal the platform's whole window deletes only itself (#758); Shift+Up on a long selection no longer jumps to the note's top (#764); a viewport that shrinks no longer scrolls back to the old caret, and only the keyboard the editor asked for scrolls to its caret (#765); a save asked during one answers for its own text (#723); Ctrl after a drag shows the hand for what is under the mouse (#787); a format on at the caret shows as on in the overflow menu (#788); an audio note is never tidied, from the menu, the palette or the keys (#840)
- **Sync**: a folder renamed on another device carries this device's Home actions, Home and widgets (#713, #774); a save during a resolution's upload fails as moved, not stuck (#763); the Resolved confirmation outlives its window (#773); an upload sends what its row describes (#723)
- **Lists**: a drag that scrolled out from under itself cannot freeze the app (#720); a drop below the last row makes the last root item, and picking up an edge row scrolls nothing (#777); the 48 dp handle leaves the row as it was (#778)
- **Audio**: ending a recording brings its turn into view, and a new turn reaches the bottom for a reader who had scrolled up (#735, #767); a hold released before the recording starts records nothing (#766)
- **The wide layout**: Home or Todo stays on screen when the window crosses to wide (#770); Windows' minimum width counts the frame, keeping the wide layout (#771); clicking a note tab leaves the search sidebar in place (#769); the history pages name the note under a custom title bar (#783); the tags tree follows the index instead of its first read (#779); a book closed in full screen gives the screen back without rebuilding the shell (#784); the words/contains switch keeps its place when Clear appears (#782)
- **Grid and panes** (#727): the grid keeps the folder it shows through a rename and starts from the tree's selection, the root is no row to select, an empty folder keeps the keys and its way up, and a read the grid has moved on from does not pull it back; a click on a note opens it with the caret in it, and a caret asked of another note leaves this one
- **Tree, index and files**: a save that changes a note's title, date or pin redraws the tree (#760); a file an open view holds is renamed, moved or deleted after the view lets go (#833); a save keeps the note's creation time on Windows (#759); a renamed attachment keeps its own extension; a folder's delete question offers no impossible choice and remembers the last answer (#717)
- **Annotations**: a delete carries every companion of the file, indexed or fresh, in the annotations folder or beside it (#775), and an up-to-date annotations folder is not read again (#776)
- **Performance**: scrolling a note whose bulk is a table no longer stutters in live and preview (#722), and a save that moved nothing in the tree no longer flattens it (#751)
- **Journal**: **Add task** opens over the calendar screen it was called from; the phone's Add event sheet keeps its head below the status bar and scrolls instead of climbing over it; an off-stage pane takes its copy buttons with it, instead of leaving the live pane's painted over the preview's; the dock lets an empty day's pick go when another day opens or the month turns (#788)

## [0.1.9] - 2026-10-09

A Home, slides, and back and forward.

Each library gets a **Home**: a page of tiles for what you come back to
every day — today's journal entry, the tasks due, the notes changed last,
and buttons that make a note just so — on a grid on a wide window and in
a column on a phone, the same on every device. A note can be a
**presentation**: its slides split by `---`, presented full screen or with
a presenter view, exported as a PDF. The mouse's side buttons and
`Alt+←` / `Alt+→` go back and forward through the notes you looked at,
and the navigation's destinations can be ordered and hidden.

### Added
- **Home** (#535): a destination of the navigation (`Ctrl/⌘+6`) with tiles — Actions, Today's journal, Tasks due, Recently modified, Pinned, Journal calendar, Top tags, Random note, Saved search. Edit it in place on the grid, or as a list on a phone; it is kept in `.niman/home.json` and travels with sync tile by tile, or stays on one device (**Only on this device**)
- **Home actions**: buttons for a new note (from a template, in a folder, its name and fields set in advance or asked for, with the values the library already uses offered), a task, a note to open, today's journal entry, a captured page — every one in the command palette too
- **Slides** (#534): a note with `type: slides` is a presentation — slides split by `---`, speaker notes after `Note:`. **New ▸ Slides**, a slide view with thumbnails (a swipe on a phone), **Present** (`F5`) full screen with the screen kept on, the **presenter view** (`Alt+F5`) with the next slide, the notes and the time, `B` to black out, `O` for the overview, and **Export slides as PDF**, one 16:9 sheet each
- **Back and forward through the notes shown** (#700): the mouse's side buttons on Linux and Windows, `Alt+←` / `Alt+→` everywhere (remappable, in the palette). One history for the window; a note closed since opens again in a tab of its own, one deleted since is skipped
- **Settings → Navigation** (#536): order the phone's bottom bar and the desktop's rail, and hide the destinations you do not use — per library, or on this device alone

### Changed
- **The outline button leaves the row under the note** where the side panel has room for its own outline
- **The rail is narrower**: its icons sit as far from the panel as from the window's edge
- **The fold arrows stand off** the line numbers and the text by 2 px each side

### Fixed
- **A note made during a long index opens at once**, instead of after the whole scan — 30 s on a phone's first index of a library holding a very large note (#697)
- **The first tab lines up with the panel under it** on a desktop, with the tree shown and hidden
- **The OCR engine that does not load on a Windows PC is shown as failed** instead of downloaded, so recognition says so instead of failing at every start (#607)
- **A Markdown link with no target goes nowhere** when tapped, instead of offering to create a note named nothing (#674)

## [0.1.8] - 2026-10-08

The web, saved as notes.

Niman saves a web page as a note — the article in clean Markdown, without
the menu, the banners and the footer, its pictures in the attachments
folder — from the desktop's dialog, a link pasted or dropped on the window,
or the browser's Share on a phone. A passage shared from the browser joins
a note as a quote, and one copied pastes as Markdown. Around it, highlights
in four colours on a PDF or a book, a book read in full screen and zoomed
by a pinch, and a wide window whose parts float as rounded islands.

### Added
- **Capture web page** (#531): the command palette or `Ctrl/⌘+Shift+W`, a link pasted where no text field takes it, or a link dropped on the window. The dialog says each step as it goes, then shows the note it will be — title, folder, tags (`#web` to start with), a preview, the pictures to download, the frontmatter and what was removed from the page. A page that builds its text with scripts is run in a browser and read again; one that cannot be had says why
- **Share → Niman from the browser** on a phone: a page opens the **Save to Niman** sheet and is saved in the background, with a notification that says how it goes (**Open**, **Show folder**, **Cancel**); a passage shared with its link opens the **Quote** tab, appended to the note on screen, another one picked, or a new note. **New ▸ Capture web page** opens the same sheet inside the app
- **Paste as Markdown**: a passage copied in the browser goes into the note as Markdown, linked to its page — `Ctrl/⌘+Shift+V`, the command palette, or the editor's menu on a phone; **Undo** puts the plain text back
- **The web captures folder** in Settings → Folders and paths (`Clippings` to start with): where a captured page or quote kept as a new note goes, instead of whatever folder the tree had selected
- **Highlights on a PDF or a book** (#626): **Highlight** in the selection's menu, in green, blue, pink or yellow — the colour last chosen. A tap on a highlight changes its colour, copies it or its link, removes it, or **Annotate**s it, which turns it into an annotation in place. A highlight is a quote in the notes whose link carries its colour
- **A book in full screen** (#621): a button on its row, Esc or Back to leave
- **A book's text zooms** by a pinch and the zoom keys, as a note's does (#538)
- **Tidy joins a paragraph wrapped over several lines** into one, outside lists too — the **Join wrapped paragraphs** rule, switchable off in Settings → Editor → Markdown rules
- **A recent journal entry's right click** in the side panel opens the menu its row opens in the tree (#619)

### Changed
- **The wide layout's parts float as rounded islands**: the tree, the panes and the side panel, apart from the window's edges and from each other, instead of edge to edge between 1 px lines

### Fixed
- **Down moves from a soft wrap at any text size**, instead of sticking at a size off 100 % (#620)
- **Home from inside a line's marker** — a heading's hashes, the indentation, a bullet — goes to the line start at the first press
- **A note with Windows line endings keeps them** when it is tidied
- **A language download started from the search** in Text recognition keeps the search
- **A picture added on Windows no longer hangs the app** when the file system's rename never returns (#103)

## [0.1.7] - 2026-10-07

Text from a scan.

Niman reads the text of a scanned PDF or a picture — a contract, a
whiteboard, a receipt, a book page — on the device, and writes it into a
note next to the file, so search finds the scan by its words. The text sits
beside its scan, and each recognized line is a place on the page you can
annotate. Around it, flowcharts that draw their subgraphs and styles, an
EPUB's cover back, and a sync that one refused file no longer stops.

### Added
- **Recognize text** in a scanned PDF or a picture (#532): from the row under the file, its ⋮ menu, the tree's context menu or the command palette. You choose the language, a second one, and for a PDF all pages, the one on screen or a range; a PDF that already has text says so. It runs in the background, one file at a time, with its progress under the file and a strip on a phone, and ends in a message with **Open text** (a notification when you are elsewhere). Nothing is sent anywhere
- **The text note**, `<name>.ocr.md` beside the file: a real note, one section per page, that search indexes and you correct by hand. Recognizing pages again replaces only theirs, and keeps your corrections on the others
- **The text beside its scan**: a **Text** pane on a wide window, a **Scan | Text** switch on a phone, a picture's text in a sheet with **Copy** as soon as it is read on a phone. In the tree the text note sits under its file, and a file being read wears a ring with its progress
- **The recognized lines on the scan**: tap or click a line on the PDF to select it, then **Annotate**, **Copy** or **Copy link to this place**. Lines joined or split by hand say they lost their place, and **Recognize p. N again** reads that page alone
- **Settings › Text recognition**: the engine, Fast or Best models, the default language and a second one, and the languages on the device, with 123 more to download. The engine and the languages are downloaded the first time they are needed, each checked against a pinned SHA-256; nothing ships in the package
- **Flowcharts draw `style`, `classDef`, `class` and `:::`** (#598): fill, outline and text colour of nodes and subgraphs

### Changed
- **The sync goes on past a file the server refuses** (#617): an upload the server drops while it answers the rest — typically past a size limit, nginx's `client_max_body_size` — fails that file alone, listed with its size and the likely reason, instead of stopping every run as offline

### Fixed
- **An EPUB's cover and pictures show again**, instead of `![](epub-picture:0)` (#616)
- **Flowcharts whose edges name a subgraph** join its box and stack, instead of spreading into a strip thousands of pixels wide (#598); the full-screen button keeps the block's corner
- **A wikilink's alias shows in live mode**, as in the read view (#613)
- **An inline HTML comment shows nothing** in the read view
- **Text recognition**: a job waits for a language the settings page is downloading (#603); a re-run finds its note when the file's name holds `:` or `"` (#604); a cancel during the download frees the queue at once (#605); a language deleted outside the app is downloaded again (#606); the language and date of a text note follow the latest recognition (#609); the Recognize text sheet opens without rescanning every file (#610); the "Text recognized" message goes away on its own

## [0.1.6] - 2026-10-07

Diagrams, drawn in the app.

A ` ```mermaid ` block is now drawn in the read view and in live, by an
engine written in Dart — no web view, the same picture on Android, Linux
and Windows. Underneath, a note is read by a Markdown parser of Niman's
own, held to the one GitHub uses: lists, quotes, tables and footnotes read
the same in the editor, the read view, the index and the export. Around
them, zoom for the note's text, notes and folders that move by dragging,
and a round of fixes to the caret and the keyboard.

### Added
- **Mermaid diagrams and mind maps** (#530): flowchart, mind map, sequence, pie, class, state, entity-relationship, Gantt, timeline, user journey, git graph, kanban, quadrant chart, xy chart, Sankey, block, packet, radar, treemap, requirement, C4 and architecture. A click on a diagram in live shows its source; in the read view a tap leaves the view as it is, and the full-screen button opens it. A diagram that cannot be read shows its source. Diagrams travel to HTML and EPUB as pictures
- **Convert list to mind map**, in the command palette and the editor's Tools sheet
- **Zoom the note's text** (#538): `Ctrl+=`, `Ctrl+-` and `Ctrl+0` on the desktop (on every keyboard layout and on the numpad, #577), *Zoom in* / *Zoom out* / *Reset zoom* in the palette, and a pinch with two fingers or on a trackpad. It moves the note text size in Settings, so the size is kept
- **Drag a note or a folder in the tree to move it** (#567): with the mouse straight away, on Android after a long press. A drop on a folder moves into it, on a note into the note's folder, below the rows into the library root; links follow, as with *Move*
- **A code block's copy button**, in the read view and in live (#541)
- **First day of the week** in Settings → Appearance (#566): the system's — its region's, not its language's (#578) — or Monday, Saturday or Sunday for the library. Every calendar follows it
- **A Markdown rule that joins an item's wrapped lines** (#549): a list item's paragraph written over several lines is tidied onto one; a hard break stays a break, and prose outside a list is never reflowed

### Changed
- **A note is read as GitHub reads it**: one parser for the editor, the read view, the index and the export, held to cmark-gfm. Lists, quotes, tables, tabs, footnotes and lazy lines that used to read one way in the editor and another in the read view now agree
- **A `$` touching a number is a currency sign**, not the edge of a formula: `20$ + 0,10$/Kg` stays prose, as does `$5 and $10`
- **The column width reads as a percentage** in Settings → Editor: 100% is the shipped column, from 70% to 200% in steps of 5%. The settings file still stores pixels, so a width set before keeps its place
- **Large notes export and index faster**: footnotes are numbered by lookup (#582), and a heading no longer costs a whole parse (#581)

### Fixed
- **The note takes the keys back** when its window, or the app, comes back from another one (#539)
- **Android: Select all selects the whole note** (#540)
- **A mouse click lands where it went down**, in typewriter mode too (#544)
- **Shift+click extends the selection** to the click (#546)
- **Home goes to a list item's content first**, then to the line's start (#545)
- **Home and Ctrl+arrows treat `#`, `-`, `*` and `>` as text inside a code block** (#579)
- **Ctrl+Left at a line's head, and Ctrl+Right at its end, keep to the line** (#528)
- **A drop on a pinned row no longer moves the item to the library root** (#574)
- **A live task's box sits on its row** when the text opens with a mark
- **A closed library never reopens its settings file** behind it

## [0.1.5] - 2026-10-01

A rename takes what pointed at it.

Renaming or moving a note or a folder now rewrites the links other notes
hold to it — wikilinks, Markdown links, embedded pictures and clips — each
in the form it was written in, and carries the settings and the home-screen
widgets that named it. Around it, a round of fixes from using the app on a
phone and in the tray: pickers that no longer raise the keyboard, a link
panel that answers a tap, an update check that only checks, and a window in
the tray that stops drawing.

**The first launch rebuilds each library's index once**, so that the
pictures and clips a note embeds are found by a rename: a large library
takes a moment longer to open the first time.

### Added
- **A renamed or moved note rewrites the links that point at it** (#507). Wikilinks by path and Markdown links follow the new path, a wikilink by name follows a rename, and `![[…]]` / `![…](…)` embeds follow the same way, so a renamed attachments folder keeps its pictures. Each link keeps its form — a relative Markdown link stays relative, a rooted one rooted — and a link that still finds the note as written is left alone. Open notes are saved before the rename and re-read after it; a note that will not save stops the rename
- **A renamed or moved note carries the settings that name it** (#506): the quick note, the list, template, attachments and annotations folders, the journal's folder and template, and an Android home-screen note widget

### Changed
- **Check for updates only checks** (#524). It says whether a newer release is out, and a **Download** row under it turns on when one is; nothing is fetched until it is pressed. The update banner's button says **Download**
- **A window hidden to the tray draws nothing** (#512): the caret's blink stops while the window is hidden or minimized, and only the focused note blinks at all
- **The caret is as tall as its line** (#509), a trailing space included, and the typewriter light with it
- **A live task box shows the hand under the mouse** (#505)
- **The properties panel keeps room over it** (#501), apart from the day strip, the find bar and the note's own row

### Fixed
- **Android: a date or time picker never raises the keyboard** (#504): the field behind it lets go of the focus, the calendar and the clock open in their own modes, and a tablet uses the system pickers rather than the desktop's in-place panel with its typed time
- **Android: the wikilink panel answers a tap**, with rows a finger can hit, and its footer names keys only once a physical keyboard has been used
- **Android: the update banner clears the status bar** instead of sitting under it (#524)
- **Android: the beta installs next to the official app**: the widgets' signature permission is named after each build's own application ID
- **Typewriter mode no longer bounces a short note** under the properties panel (#522): with typewriter on, the panel follows the caret's line, not the scroll
- **An export banner goes away on its own** (#508), with a close button on a wide window, as do the other snackbars that carry an action
- **Windows: Show in file manager selects a file whose path has a space** (#510)
- **A PDF engine that fails prints with a profile of its own, and says so** (#500), instead of falling back to a picture of the pages without a word

## [0.1.4] - 2026-09-29

Say what the note carries.

A note's frontmatter is a panel above it now — one row per key, a chip
naming its type, **Add a property** at hand, the raw YAML a toggle away —
in the read view and in the live editor, closed until it is opened and
out of the way while the note is read. Links and templates learned to
explain themselves: `[[` lists the notes and the headings while you type,
a link that points at nothing can make its own note, and a template's
mistake is marked with its fix a tap away. Under all of it, the 187
commits merged since v0.1.3 — about 21,000 lines under `lib/` — were read
three times over: the review's findings, forty in the third pass alone,
are fixed and verified, each with the test that failed before it.

### Added
- **A note's frontmatter is a panel above it, in both surfaces** (#157). One row per key — the key, the value and a small chip naming the type (text, number, date, boolean, list) — with `×` to take one out and **Add a property** always at hand, the raw YAML behind a toggle in the header. A `date:` field is picked in the platform's own calendar and written back as the `YYYY-MM-DD` the parser reads as a date. The panel is the note's head: it opens closed, steps aside while the note is scrolled past its frontmatter, and comes back as you left it — and a library that wants none turns it off in *Settings → Editor → Properties panel*. One edit per change, one `.md` file, one undo step
- **`[[` offers what it can link to** (#475). A panel lists the notes whose name matches what is typed and, once one is named, that note's own headings, with a keyboard walking the list and the page and chapter forms a book answers to. It stays out of fenced code, inline code and maths, closes with the text it was opened on, and a name holding `#`, `|` or `]]` is inserted as a link that reads back whole
- **A link that points at nothing can make its note** (#477). Ctrl+click on a dead `[[…]]` — long-press on a phone — creates it where the library puts new notes and opens it, instead of leaving a link nobody can follow
- **A template's mistakes are marked, and the fix is one tap away** (#71). The `{{…}}` commands are read by the engine that fills them: an unclosed pair, a command that is not one, a `{{date:…}}` pattern that will not render — each is marked in the source with what it should be, and taking the fix is one tap. A `}}` with nothing open is text, not a mistake
- **A tick carries down the branch** (#326). Ticking a list item ticks the tasks nested under it — one undo step for the whole cascade — and unticking a parent leaves its children as they are
- **The source editor's face is a setting** (#259). Monospace by default, Sans Serif and Serif for anyone who reads code-shaped text better in them, per library, applied to the source pane and the template hints both
- **A self-signed destination is trusted once, by fingerprint** (#454). Sync refuses a certificate it cannot verify, names the host and shows the SHA-256 it found; trusting it remembers *that* certificate for *that* destination and no other, and a revocation is one tap in the same place

### Changed
- **A keystroke costs the rows it touched.** A live table measures a revision once rather than every word of it, a caret move lays out its own rows and not the whole table (#494), a markdown line indents four spaces only where a definition can start, and the wikilink panel's headings come from the index rather than a read and an outline per key
- **Opening a note does not wait for the dictionary** (#453): the spell checker's words load off the frame, so the first frame of a note is the note
- **A note's bytes are judged once** (#496), and the installer's digest is hashed off the UI isolate (#495), so a hundred-megabyte download does not stop the app for its check

### Fixed
- **A frontmatter edit leaves the block exactly as it was written.** A value ending in `:`, a list item holding a comma, a multi-line value, an indented entry, an `&anchor` with its alias and a trailing comment all come back as they went in; a quoted key no longer gains a duplicate; a list is rewritten item by item, so the ones nobody touched keep their own YAML; and the type read on the fast path agrees with the full parse
- **Sync can neither lose an edit nor hang.** A weak ETag is never sent as `If-Match`, so a write can no longer overwrite the change made during the run; a stalled body times out instead of holding the run, and cannot throw out of it; a merge the guard stops leaves no `.niman-tmp-sync-*` behind; the merge is offered only once both sides were read (#365); and a state file that does not parse is a conflict, not a takeover (#336)
- **A reminder is shown once per task and moment**, and one whose notification failed is retried rather than recorded as shown
- **Windows: the caption buttons stop answering where the title bar is gone**, so a click on an app-bar action no longer closes or maximizes the window below 600 px; a case-only rename keeps its case, a reserved device name is prefixed and every platform resolves what it wrote; and a rename batch reads its gone rows once, not once per pair
- **A file's bytes are read the way they were written.** A note that is not UTF-8 opens as its own characters everywhere instead of gaining U+FFFD, and a note the editor refuses as binary is no longer rewritten by Replace All
- **No write leaves litter.** A failed export keeps no partial archive (#347), the folder export walk does not follow symbolic links (#390), the copy that stands in for a hung rename lands on a temp of its own (#369), the temp files a killed write left are swept when the library opens (#379), and a rename in a case-sensitive folder never takes another note's place
- **A link resolves from the note it is written in.** A relative Markdown link with `..` or a leading slash is followed again (#491), and an embed target outside the library resolves to nothing instead of outside (#385)
- **A damaged index is rebuilt in place** rather than forgotten, its connection is closed when the first query fails for any reason, and a rename keeps a note's aliases and its search title
- **The editor's panels and marks sit on the text they belong to**: no link panel inside code or maths, the panel closes with the text it was opened on (#494), a wrapped row's handles, hints and typewriter light follow the caret's piece, a wide table's caret is drawn on the row it is in, and a checkbox tap no longer settles a scan an edit still owed (#387)
- **An update cannot install half a file**: a cut-off download keeps no installer name and a silent body fails (#495), and the artifact is verified against the release's own digest (#384)
- **A Notion export is refused before it expands**, its entries are inflated in chunks that stop at the budget, and an entry with no content is skipped rather than written as an empty note (#382)
- **Templates count honestly**: a counter is reserved once its name is known and given back when a creation fails — a cancelled name dialog burns nothing (#359's round) — `+1d` is a calendar day across a daylight-saving change (#359), and a `}}` with nothing open is reported as the text it is, so LaTeX and JSON in a template stop being mistakes
- **A failed replace says so** (#357), and the replace summary counts notes by each language's own plural rule
- **A reading position is not dropped for a book whose file has not arrived yet** (#367)
- **The strings the UI still wrote in English speak all 36 other languages** (#381, #498): the properties panel, the source font and the certificate dialogs were English copies in every locale, ten failure snackbars were English everywhere but Italian, the wikilink panel and the template checker wrote English in the code, and three languages counted 21 as `1 …`. Fourteen keys nothing read are gone from the contract and every locale
- **The docs name the sections that exist**: the settings areas the journal, the history and the changelog point at are the ones on screen

## [0.1.3] - 2026-09-27

Say what a frame costs.

A slow frame on a large note now says where its time went — the edit
path, the build, the layout and the paint, per view and per pane — so
the next round is spent on the part the log blames instead of on the
one it guesses. And three reports became fixes: the crash on the first
launch after an update, a to-do token suggestion that ignored the
click, and saves that stopped when the folder the app was started from
was gone.

### Changed
- **Opening a library warms the index connection while the rest of the open runs.** The tree's first frame used to spend its whole ~50 ms on the index's first query — the one that opens the sqlite file, its schema and its FTS table. The connection is now asked for at the very start of the open, so the warm-up's ~160 ms of device log overlaps the open itself instead of its tail, on the connection's own isolate, and reports itself as `index warm-up: N ms`
- **A slow frame is followed by the parts of it.** The debug log (*Settings → Diagnostics and info*) puts a line beside `[frames] slow frame` for each view that spent the frame — the editor's `[edit] keystroke frame: edit …, build …, layout …, paint …` and the read pane's `[read] read pane frame: …` — the frame's own number and the view's line adding up to the split, and what is left over being the shell's. Only the frames that miss their budget are written, and a view whose line has no edit in it is a frame nobody typed into

### Fixed
- **The first launch after an update no longer crashes.** The welcome gate, the update notice and the session each opened their own connection to `niman.db` and migrated it at once on the first run after an update: one added a column, another's `ALTER` came out as `duplicate column name` (the phone's crash reports). One connection is handed out now, the upgrade runs under the file's write lock in a single transaction with the version stamped inside it, and a step that throws rolls the whole migration back instead of leaving the file half stepped through
- **A `+project`, `@context` or `#tag` suggestion inserts when it is clicked**, on the desktop: the platform unfocused the field on the pointer *down*, and the rebuild that followed took the suggestion away before the pointer *up* could fire
- **A save no longer needs the folder the app was started from.** With the app started from the folder the release bundle lives in — and that folder replaced by a build while it ran — every write failed with `PathNotFoundException: Getting current working directory failed`, a crash report written into the open library per failure. The temporary name is cut from the path it is given now, and the platform style is asked for once, explicitly

## [0.1.2] - 2026-09-27

Let's go to the mall!

The list note learned to be a shopping list — a quantity per item, the
same file, and a switch in the note's ⋮ that goes both ways — and its
rows delete themselves now, with an Undo, while the list follows what
you add.

### Added
- **A shopping list is a list note turned.** *⋮ → Shopping list* on an open list note, *⋮ → Checklist* to come back: only the frontmatter's `type` changes, so the file, its name and its lines stay what they were and a round trip loses nothing. Every row carries a `×N` pill — a tap edits just the quantity, and the in-place edit shows the name and the number side by side — the add row has its own quantity chip with a stepper and quick counts, and a typed `latte x2` is read as quantity 2. The quantity is part of the item's text (`- [ ] Latte ×2`, whole numbers, and one is never written: `- [ ] Pane`), so the note stays plain Markdown. The home-screen widget shows a shopping list with its quantities
- **A row can be deleted.** The trash at the end of every row removes the item and its sub-items at once, and the snackbar's Undo puts the whole block back. The trash keeps its place while the row is being edited, so nothing moves under the thumb already on the row
- **An item's text scrolls when it is longer than its row**, as a note's name already does in the tree and the title bar

### Changed
- **Adding an item scrolls the list to it.** The add field sits under the viewport's foot, so a new row used to land out of sight until you scrolled by hand

## [0.1.1] - 2026-09-26

Show me around.

A fresh install opens on the app itself: what Niman is, one question
about Markdown that decides how the first library writes, and a guided
tour that points at the real controls, one step at a time.

### Added
- **A welcome on the first run.** Nine pages on what Niman is — notes as files, the three ways to write one, links and templates, search, export and import, tasks and sync, and what this device adds — and then one question: *Have you written Markdown before?* The answer only decides how your first library starts, and Settings → Editor has the switches whenever you change your mind. The deck is shown once, and opens read-only again from Settings → About (*What Niman can do*) or the palette
- **A guided tour, pointing at the real controls.** The tree, the create menu, the note and its tabs, the three editor modes, the toolbar, the navigation and the dock: each step dims the app, spotlights the control it talks about and says what it is for. A step whose control is not on this screen — no dock on a phone, no source switch in a live-only library — is skipped rather than pointing at nothing, and the last step hands over to the Markdown cheatsheet. Offered once by the welcome, resumable where it stopped, and always there from Settings → About (*Take the tour*) or the palette
- **A library this device opens for the first time takes its two editors from the answer.** *Never* starts in the live editor with the Markdown source not offered, *A little* starts live with both, *All the time* (or a skipped question) is today's source default — never overwriting a library's own choice, and only until you change it in Settings → Editor

## [0.1.0] - 2026-09-26

Notes in, notes out.

Your notes leave as files anyone can open — Markdown, a page of their
own, a print-ready PDF, a whole book as EPUB — and arrive from wherever
they were: a Notion export, an Obsidian vault, another app's share menu.
And underneath, the library learned to walk a million notes without
holding them all at once.

### Added
- **A note as a PDF.** *Export → PDF* prints the note through the machine's own browser — Edge on Windows, a Chromium-family browser on Linux, the system WebView on Android — so its text stays selectable and searchable: A4, pictures and formulas in place. Where no browser is, Niman says so before it starts and draws the pages itself instead, a picture of them that still holds the note's pictures, and the drawing can be stopped
- **A note, a folder, the library as EPUB.** A book out of Markdown: a cover and metadata from the frontmatter, a chapter per note anchored to `index.md`, the math typeset, a working dialog with a stop button
- **A Notion export, imported.** Notion's *Markdown & CSV* zip lands as a new folder of the library — the page ids off every file name, the links between pages rewritten to the names they now have, pictures and attachments kept, the database `.csv`s and the hidden files dropped. From *Settings → Maintenance → Import Notion export*, from sharing the zip to Niman on Android, or from dropping it on the desktop window
- **An Obsidian vault, opened.** Pick the vault folder when opening a library and Obsidian's own syntax reads as it stands: `[[wikilinks]]` and their `|aliases`, `[[folder/note]]` paths, `![[image.png]]` embeds resolving their attachment by name, frontmatter and `#tags`
- **Sharing into Niman on Android.** Another app's share menu offers it now: text lands at the end of the quick note — or waits for the choose/create screen when none is set — a `.md` is imported into the library and opened, and a Notion export is imported
- **The Markdown tidy's rules are yours to choose.** *Settings → Editor* lists what the tidy fixes, each on or off
- **The right dock resizes** by dragging its edge, and **desktop tree rows** are drawn compactly with a menu made for the pointer

### Changed
- **A full scan reconciles one directory at a time.** First open, re-index and the periodic rescan no longer hold every index row, the whole disk walk and every changed note in memory at once: the peak is the largest folder, not the library. At a million notes the old scan took about a gigabyte to itself; the rescan of an untouched library now takes none of it

### Fixed
- **The in-app update installs the official app again.** 0.0.10's release page carried the testing build beside the official APK, and the updater took the testing one — a different application ID, which installs *beside* the app that asked — so Android auto-update is fixed by not publishing it (and by refusing a `-testing` name in the updater itself)
- A heading typed at the end of a note no longer hangs the editor on a phone
- An inline formula with spaces in its source reveals its `$…$` instead of staying stuck
- The touch handles and their menu no longer flash at a stale place; a revealed mark starts on the note's margin
- A re-index closes the tabs of the notes it really pruned, and leaves a renamed note's tab open
- Ctrl+F and Ctrl+H work in the single-file editor
- A live table's row no longer wraps off its columns

## [0.0.9] - 2026-09-25

A homegrown editor, and a lot more to play with.

The source editor, the live (WYSIWYG) editor and the read view are one widget of Niman's own now — and around it, the round that reads books and PDFs, annotates them, keeps a journal, and lets you wear colors of your own.

### Added
- **Books, read in the app.** An EPUB opens in the note pane on every platform and reads like a note — its headings, emphasis, lists, quotes, tables and pictures in Niman's typography — with an **Outline** of its table of contents. A PDF and a picture open there too, paged and zoomed, and the row under a PDF or a book copies a link to the place being read
- **A book or a PDF opens where you left it.** Its page, or its chapter and the line in it, is kept for the library and syncs with it, so a book put down on the phone opens on the desktop where the phone stopped
- **Annotate a passage.** Selecting one in a book or a PDF opens a sheet; saving writes a section into a companion note that quotes it and links back to the place. The file shows where it was annotated — tap a mark to open its annotation
- **Links into a book or a PDF**: a link opens the file at the page or the chapter it names, instead of where you left it
- **A journal:** one note a day, made the first time you open that day, from a folder, a name and a template you set, with a month calendar, a strip over an entry for the day before and after, the tasks due on the day, and quick actions for today's entry
- **Themes of your own:** a Themes page where you make one from any shipped palette or a random hue, edit its colors with the whole app wearing them as they move, duplicate, rename and delete it, and export or import it as a `.json` file. Niman, Catppuccin, Solarized and Gruvbox ship beside the system's own colors
- **One Markdown surface.** The source editor, the live (WYSIWYG) editor and the read view are one widget, written for the app: the note on disk is the same text whichever you write in, and switching modes no longer moves the page. The size cap the old WYSIWYG had is gone
- **Callouts (`> [!note]`) and `==highlight==`** are read in every mode
- **Tables, edited as tables** in live mode: rows and columns added, moved, aligned, sorted and deleted from a cell's own menu, and Tab from cell to cell
- **Insert a table and a checkbox list** from the toolbar and the context menu; the context menu is grouped by what you are doing — links, Format, Paragraph, Insert, the clipboard
- **An in-app Markdown cheatsheet**: every construct Niman reads, each written beside how a note shows it, to copy or insert
- **Titles that scroll** when they are too long for their room — a tree row, a tab, the window title, the phone's note bar
- **Forget a library**, the one open included, from its row's menu — the folder, its notes and its settings stay where they are

### Changed
- **The template commands** (`{{date}}`, `{{ask}}`, …) are coloured in the template folder, in a color of their own in the theme
- **`todo.txt` and `done.txt`** open in the editor coloured as task lists: priority, dates, projects, contexts and `key:value` tags, with a completed task struck through. The colors are the theme's, under *Task lists (todo.txt)*
- **The changelog's bullets** are drawn as the Markdown they are written in, in the update dialog and under Settings → About
- **Settings → Commands** says it is the palette's reference, and the keys it shows follow Keyboard shortcuts
- **The task dialog** on a window with the room picks the due date and the reminder in place, under their rows, and its description wraps and grows downward
- **A note edited and closed has its Markdown tidied** (a library setting, on by default)
- **A task's reminder warns where it is set**, not only in the Todo tab's banner, and the warning follows the switches the system shows — background usage, and the notification permission even before the first reminder
- **The search index keeps the words of a note**, not a copy of its text, so it no longer grows with the notes
- **Library settings sync** by merging key by key, template counters keep the highest number, and the personal dictionary merges word by word; how a library looks on screen stays on each device

### Fixed
- **Huge notes open and stay editable:** the load runs off the UI isolate, a keystroke costs what it changed rather than the note, the read pane shows the top while the rest is scanned, and a pinned note is edited at its head instead of loading whole
- A note's word count is built again after a reload from disk
- A first library open waits for the tree, not for every note
- The watcher leaves a note to the indexer its writer scheduled
- The read view keeps no room for the editor's line numbers when the numbers are off
- Brackets are typed in pairs, in both editors
- The Windows tray menu wears the app's theme, and opens again after one is dismissed

## [0.0.8] - 2026-09-20

**Updates over 0.0.7 normally.** The signing key from 0.0.7 carries on, so this installs over it, and the app database migrates itself: the open notes, the shortcuts, the pins and the tray choice land where they belong.

### Added
- **Tabs, panes, and a workspace that remembers.** The desktop keeps every open note in tabs — one pane, then two, split from a tab or opened beside with a middle or double click — and tabs drag to reorder, move between panes, or drop to split. Phones get the same model as an open-notes switcher. Which notes were open, and where each one was left, is kept per device and restored on return
- **The command palette.** One search for commands and notes: find a note by name, run a command, pin the commands used most so they wait at the top. The phone's palette stands apart from the library search, and a Commands page in Settings lists what the palette can run and when
- **Keyboard shortcuts of your own.** Change, clear and restore shortcuts; the map lives on the device, both editors hear it, and a remapped key runs once. The palette's search finds a command by its keys too
- **Zen mode and typewriter mode.** Zen clears the desktop down to the note, preview included; typewriter mode keeps the line being written in the middle of the screen, set per library from the note's menu
- **A right dock** with the note's outline, tags and history, keeping its state as it moves beside the note
- **Close to tray, and a tray menu worth having.** The window's × hides Niman to the tray on the desktops, where the reminders keep firing
- **One Niman per desktop session.** A second launch reaches the running one instead of opening another
- **Drop files on the window.** Markdown files and folders dropped on Niman land in the library; `.md` files open in Niman from the file manager, and a file passed on launch opens, even outside any library
- **Tidy the Markdown**: the editor rewrites the note's Markdown clean — spacing, list marks, heading style — the same in both editors
- The palette answers with settings too: its search reaches the app's own settings
- Settings opens as a floating window on a wide window, and the library switcher floats too, with **Close library**

### Changed
- The rail is 48 px and icons only, with its way out at the foot
- A note is a centred column, on by default; list notes, voice notes and the Todo list keep to it, and a window showing one thing wears a slim title bar
- Settings is two columns on a wide window, every row stacking label, description and control
- A note wears one row above it, with the note menu at its end; the formatting actions live on right-click in both editors
- No keys named where there is no keyboard to press them: the phone's labels say what they do instead

### Fixed
- **Starts on a clean Windows**: the bundle carries the Visual C++ runtime it needs
- A note whose list items wrap opens as a note again, instead of choking on its own wrapping
- A section break reads as a line in the WYSIWYG, not a box of hyphens
- `Ctrl+Z` on a note just opened no longer empties it
- The buffer is never saved over a file that did not load, and a file that is not text says so instead of opening as one
- In the palette the pointer selects, and a chosen key beats the formatting; on Linux the tray menu appears
- A drop that brings nothing says so, and leaves a trace
- Tapping a todo on the home-screen widget completes it again, and the testing build finds its placed widgets
- The spellcheck panel opens at once on any note, and the overdue reminder line reads true on a desktop
- A full sync waits out a backoff and names a stuck file, and a 207 that says "not there" is not taken for a file
- The "+" dialog reads on a dark theme

## [0.0.7] - 2026-09-18

- **Reinstall once, on Android.** Every release until now was signed with a throwaway key that changed from build to build, so Android refused to update over it. There is a real signing key now and every release from here on updates normally — but this one has to be uninstalled and installed again by hand. Your notes live in your library folder and are not touched by it; copy anything you keep elsewhere first

### Added
- **Windows draws the app's own title bar**, the way Linux already did: the sidebar toggle and the window buttons sit in one row with the note's name, and the space in the middle is where the note tabs will go
- **Count a list**: the editor toolbar's new **Tools** button turns a list into a checklist of totals — a page of `Alessandro - cappuccino, brioche` becomes `- [ ] cappuccino: 2`, ready to tick off at the counter. It shows which list it is about to count and exactly what it would write before writing it, reads each row the way you tell it to, and run again after the list changes it replaces what it wrote rather than adding a second block — keeping the totals you had already ticked. Both editors, same result
- Enter carries a list on in the source editor: the next line starts with the same marker, a numbered list counts on, a task item gives you a fresh empty box, and Enter on an item you have not typed anything into ends the list. The WYSIWYG always did this
- The trash can empty itself: a library can be told how many days a deletion may sit before it goes for good, checked when the library opens. Off in a fresh library, and off whenever the setting cannot be read — it is permission to delete notes permanently
- Settings search: type a word and the matching rows come back with the area they live in
- A note's row menu on desktop can show the file in the file manager, or hand the `.md` to whatever your system opens Markdown with
- An Android testing build that installs beside the normal app — its own application ID, "Niman (Testing)" on the launcher — release-equivalent, with update management switched off

### Changed
- **A note opens as a page, not a tab.** On a phone the tab bar no longer sits under the note: back is the app bar's arrow and it lands on the tab the note was opened from, and the bar carries the note's folder under its title
- **Settings is a home of areas** — Appearance, Editor, Updates, Folders and paths, Sync, Trash and history, Diagnostics and info — each opening its own screen, with the app's own settings separated from the library's and the library named
- The tree's long-press menu opens with the row it acts on — icon, name, and the folder it sits in — instead of being a list of verbs with no subject, and its entries are grouped
- Moving a note asks with the same folder picker the settings use: a real list, a **New folder** button, and a mark on what is selected, instead of a dropdown opening over a dialog
- The new-item button's actions name what they do and where they land, and the trash is a plain list like every other screen, with **Empty** in the app bar — disabled, not missing, when there is nothing to empty
- Todo token chips wear their kind's colour, so projects, contexts and tags are apart at a glance, instead of a colour per name
- Deleting a note into the trash offers **Undo**
- Icons are outline throughout; a filled one now means a state is on
- The switch between the source editor and the WYSIWYG says which one it would take you to, and is not offered in preview, where there is no editor on screen

### Fixed
- **Pasting in the WYSIWYG editor closed the app on Windows.** `Ctrl+V` took it down outright; it now pastes, and falls back to plain text when the clipboard's formatted version cannot be read
- **The right-click menu in the source editor did nothing.** Cut, copy, paste and select all were all silently dropped — and, because every attempt left the editor without the cursor, `Ctrl+A` afterwards selected nothing and `Ctrl+C` copied a single line
- `Ctrl+←` and `Ctrl+→` jump a word and `Ctrl+Shift+←`/`→` select one, the way they do everywhere else on Windows and Linux. Before, selecting a word from the keyboard was not possible at all
- Copying from the WYSIWYG editor keeps the Markdown: a bulleted item copies as `- item`, a heading keeps its `#`, and the last item of a list no longer loses its bullet. Pasting Markdown back in brings the structure with it, and pasting a page from a browser still arrives formatted
- The WYSIWYG editor's right-click menu opens where you clicked instead of halfway across the window
- **Editing a note in the WYSIWYG no longer rewrites its lists.** A task list with blank lines between its items kept its boxes — they were being written back as plain bullets, and the tick went with them — a spaced-out list kept its spacing, a numbered list kept its numbers and the number it starts at, and a nested list kept its nesting
- A task list with blank lines between its items shows its boxes in the preview too
- Closing the app on Linux ended in a crash on NVIDIA, where a C exit handler unwound into the EGL driver
- Sync on Windows stalled on the third attachment of every run; the attachment is copied in rather than renamed, which is a workaround and marked as one
- The folder settings could create the folder you asked for inside a folder that was not there — `assets/attachments` instead of `attachments`
- Setting the quick note anywhere but the settings screen left every other surface unaware of it
- A library's settings changed somewhere else are re-read instead of going stale
- The find button keeps the keyboard up instead of closing it and reopening it a frame later
- Text that stayed in English whatever language the app was in: the editor's status row, the trash, the tree's row menu, the new-item button's tooltip
- The search mode row fits a phone's width; the new-item button's label cannot run past the screen edge; two settings search results no longer share one identity; the desktop editor header keeps its actions at the right edge

### Other
- `shell.dart` and `note_view.dart` split into focused files, and the settings screen with them
- Background file jobs are counted while in flight, so one that hangs says so in the log instead of leaving a silent gap

## [0.0.6] - 2026-09-16

### Added
- WebDAV sync: point a library at a folder on your server and it keeps in step, by hand or on its own — automatic triggers with backoff, a queue that survives going offline and restarting, per-library credentials in the keychain, and a status panel listing whatever a run could not settle. Servers without ETags or preconditions work in a compatible mode, and one reached through a reverse proxy that mounts it under a path prefix works too. A run that would delete many files asks first, and deletions land in the trash rather than disappearing
- Note history: every note keeps its recent versions in `.history/` inside the library, grouped by day with the lines added and removed against the note as it is now. A version opens as a diff — side by side on a wide screen, stacked on a phone — and restores whole, or in part by picking single changes, with what it replaces kept as a version so a restore is itself undoable
- Conflicts merge instead of asking: when both sides changed a note, edits in different places land together, and only real overlaps open a screen where each one is settled by choosing this device's lines, the server's, or both
- On-device transcription of voice notes: **Transcribe** in a clip's menu runs a Whisper model locally and writes the text into the clip's description, asking first whether it replaces what is written there or goes below it. Models are downloaded and kept per device, never in the library, and nothing leaves the device. Available on Android and on Windows and Linux desktops
- A personal dictionary per library: right-click a word the spell-checker flagged and add it, and it stops being flagged in that library
- Clicking a link to a note that does not exist offers to create it, at the folder you choose in Settings → Editor

### Changed
- **The Android build is 64-bit only.** Devices with a 32-bit-only processor cannot install this version or update to it
- A todo reminder's notification now wears the app's mark instead of a generic alarm clock
- Voice recording can be paused and resumed, and saving a clip no longer stutters the interface
- Opening a library upgrades its database (schema 22). A `.history/` folder appears inside libraries from this version on; it holds the note versions and is never synced

### Fixed
- Inserting a large image no longer freezes the app while the file is read
- Wrong words in several older translations (Icelandic, Belarusian, Bulgarian, Greek, Basque, Lithuanian, Slovak, Albanian, Serbian), and strings that had stayed in English in every language
- The launcher's long-press menu was missing **New voice note**, which the in-app button and `Ctrl+Shift+A` both offered
- Playing a voice note's clip on Windows, where the file's path was put together with mixed separators and the player could not open it

## [0.0.5] - 2026-09-15

### Added
- Android auto-update opens the system package installer for the downloaded APK (FileProvider share, `REQUEST_INSTALL_PACKAGES` declared); the download alone was all 0.0.4 did

## [0.0.4] - 2026-09-15

### Added
- Auto-update from GitHub Releases (off by default): a quiet check shortly after launch and then every 6 hours, a shell banner offering the download, and a manual "Check for updates" row in Settings → Updates that downloads immediately; Windows launches the installer, Linux fetches the installed variant into Downloads, Android saves the APK (the system-installer step is next)

### Fixed
- Release APK without network: the INTERNET permission lived only in the debug manifest, so the update check (and WebDAV sync) failed on release builds

## [0.0.3] - 2026-09-14

### Added
- Home-screen widgets on Android: a todos widget (the open tasks, up to 100 rows, tap a row to toggle it, "+" opens the app with the add field focused) and a notes widget for your pinned notes, both wearing the app's palette
- Voice notes as a chat (`type: audio` notes): vocals on the left, written notes on the right; record or import audio as content-addressed files under the attachments folder, with a description per vocal and rename support
- 34 new UI languages (Dutch, Swedish, Norwegian, Danish, Basque, Catalan, Galician, Polish, Czech, Finnish, Romanian, Hungarian, Croatian, Slovak, Slovenian, Estonian, Latvian, Lithuanian, Bulgarian, Ukrainian, Belarusian, Serbian, Bosnian, Macedonian, Albanian, Greek, Icelandic, Turkish, French, German, Spanish, Portuguese, Chinese, Japanese, Hindi)
- `{{counter:name}}` template counters, kept per library, and `{{cursor}}` to land the caret in a created note

### Changed
- The preview shows a skeleton placeholder while its first parse is in flight, and the editor subtree survives preview switches
- Note rows scroll to the delete action on short screens; notes are picked with the system file picker

### Fixed
- App freeze on empty wikilink forms in the preview

### Other
- New `docs/` tree with user and contributor documentation
- The debug log export includes the device logcat; widget decisions are logged to a durable native file

## [0.0.2] - 2026-09-12

### Added
- The Niman theme, built from the logo palette, as the default on fresh installs
- Frame logging now attributes the frames after a tab switch to that switch (#48)

### Changed
- The preview parses each block inline when it builds, instead of the whole note at once
- The outline finds headings without tokenizing the document
- A big note opens without waiting for its stats, and a tab switch no longer rebuilds the tab bodies

### Fixed
- Preview parse parity, inline math wrapping, and keeping panes alive; the math glue reads its one-character text safely and glues punctuation to the formula
- The pre-search hint is centred and padded

## [0.0.1] - 2026-09-11

### Added
- The first release of Niman: plain `.md` files on disk as the source of truth, with the database as a rebuildable index
- Markdown with tables, task lists, footnotes, strikethrough and code highlighting; math (`$…$` / `$$…$$`, KaTeX); wikilinks and standard links
- Source editor and WYSIWYG editor, switchable; images copied into the library on insert
- Spellcheck on every platform
- Libraries as plain folders with self-contained settings; trash, history, templates, frontmatter, tags
- Full-text search (SQLite FTS5); themes (day/night/system × palettes) and adaptive layout
- Task reminders on Android
