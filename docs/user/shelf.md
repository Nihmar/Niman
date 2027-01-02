# Books

**Books** is the place for a library's books: the EPUBs, PDFs and comics
in it, and the OPDS **catalogs** (a Calibre-Web, a Kavita, a Komga, a
Jellyfin library) a library can browse. It is one of the destinations of the
rail, and on a phone of [More](platforms.md#the-phones-bar) unless it is put
in the bar, between Journal and Study.

It shows all the library's books with their covers, the ones you are reading
first, with a search, filters and an order; and it browses the catalogs and
**downloads** their books into the library.

## Opening it

`Ctrl+5`, or the palette's **Go to: Books**. A library with no use for it can
hide it in **Settings → Navigation**; the key and the palette still reach it.

It follows the **PDF, EPUB and comic readers** switch of
[Features](features.md): with the readers off it is not there at all.

## The shape of it

- **On a computer, and on a tablet**, Books is a page in the pane, with its own
  column in the left island in place of the tree: a heading with a folder
  icon, the library's name and *your library* at its right, and under it
  **All**, **Reading**, **Unread** and **Read**, each with how many books it
  holds, and [**Duplicates**](#duplicates); then, under **Catalogs**, each catalog of the library with **Add
  catalog**. The library's own books are a collection of their own, next to
  the catalogs. With the catalogs off the heading is not there. A row shows
  exactly that — a read state clears the search and the other filters — and
  the page's title names the read state. The selected row is the one the page shows; when
  the filters in the page's header make another mix, no row is selected, and
  while a catalog is open its row is. The sidebar's toggle (`F9`) hides the
  column and pressing **Books** again does too; a tablet's column lies over
  the page and closes when a row is picked.
- **With the column hidden, or lying over the page**, the page's header has
  the read states as chips, with [**Duplicates**](#duplicates) after them, and a
  **Catalogs** button, which opens the list of
  catalogs (with **Add catalog**); a catalog opens on a page of its own.
- **On a phone**, there is no column: the library's page opens with a back
  arrow (from More, unless Books is in the bar), with the same **Catalogs**
  button in its title row, the library's heading over the read-state chips,
  and the filters that do not fit open from **Filters**. It is the same on a tablet held upright, where
  the column is there to lay over the page.

### In the library

The **Reading** row lists the books, comics and PDFs you have begun and not
finished, the latest first, each with its cover, its title, how far you
got and, for a book a catalog gave you, where it came from. A tap opens the file in its reader, and its **About the book** button the
book's [own page](#a-books-page).

The title is the one the book gives itself; a file that gives none, as many
PDFs do, shows its name. The cover is the book's own, the first page of a
comic or of a PDF, or a plain tile with the title. Niman starts reading the
books the first time you open Books, in the background, so in a large
library titles fill in little by little. Covers are kept on the device: they
are not in the library and do not sync.

Under the row are **all the books**, as a grid: the cover with its format and,
right under it, how far you got; the title, the author and your stars. More
load as you scroll; `Page Up` and `Page Down` go a screen at a time.
A tap opens the book's [own page](#a-books-page).

An EPUB says its chapters at the other corner of its cover: *52 ch.*, or, once
you are reading it, the one you are in and how many they are, *7 / 23*, as the
reader counts them. The place shows from the next time you move in the book. A
book you never opened may count a page with no text too; one with a single
chapter says nothing, and neither do PDFs and comics, which have pages.

A book you downloaded from a catalog says so under its author, in the accent
colour: *from* and the catalog's name, or only *from a catalog* once that
catalog has been taken off. A book you put in the folder yourself has no such
line.

**Search** finds books by title or author: every word you type has to be there,
in any order, and capitals and accents do not matter.

**Filters** narrow the grid, and work together:

- **Reading**, **Unread** and **Read**, each with how many there are, in the
  column or, where the column is not beside the page, as chips. A book is
  *Read* when its note says you finished it, whatever page it is at; *Reading*
  when you opened it and are not at its end; *Unread* otherwise.
- **EPUB**, **PDF** or **Comics**.
- **Rating**: rated, not rated, or a number of stars and more.
- **With a review** and **With highlights**, from the book's
  [companion note](organization.md#annotating-a-pdf-a-book-or-a-comic). A book
  with only [bookmarks](organization.md#bookmarks-in-a-book) has no highlights.
- **Origin**: *Any origin*, one of the catalogs a book was downloaded from, by
  name, or *In the folder only* for the books that came from no catalog. It is
  there while the library has a catalog.
- **Author** and **Series**, found by name in a list. A series shows its volumes
  in their order.

**Sort by** last read (the books you opened, the latest first, then the rest by
title), unread first, title, author, rating, year, date added or chapters.
**Unread first** has the books you have not read, then the ones you are
reading, then the ones you have read, each group by title. **Year** starts from
the latest, and a book that does not say one, as no PDF does here, comes after
the others. **Chapters** starts from the book with the most chapters, by the
number its cover shows: the reader's own count for a book you opened, its
file's (an EPUB's spine) for the others. PDFs, comics and EPUBs not read yet
have none and come after the others. The date added is the file's date of
creation; on Linux and Android, which do not report one, it is its last change
(see [platforms](platforms.md#date-created)).

**Ascending** and **Descending** are under the orders in the same menu: each
order starts the way round it says above (last read, rating, date added, year
and chapters newest or most first, title and author A–Z, unread first), and
the direction turns that order over. The books without what an order goes by —
no author, no year, no chapters, no stars, never opened — come last either way.

On a computer and on a tablet the filters are above the grid. On a tablet held
upright and on a phone the reading states are there, and **Filters** opens the
others. The filters go with the other pages of Books: they
stay while you visit a catalog, and start again with the app.

### A book's menu

A right click on a book, of the grid or of the **Reading** row, or holding it
on a touch screen, opens its menu; from the keyboard, `Shift+F10` or the menu
key on the book that has the focus. It has:

- **Open**, in the reader, **Read in incognito**, which
  [leaves your place in it as it is](organization.md#reading-in-incognito), and
  **About the book**, its [own page](#a-books-page).
- **Your rating**: tap a star to give it, or the one it has to take it away.
- **Mark as read** or **Mark as unread**, whichever applies. With
  **Annotations** off in [Features](features.md) neither this nor the stars are
  there.
- **Save a copy…**: the system's save dialog, with the file's own name. It
  opens where the library's exports do
  ([Export folder](platforms.md#where-an-exports-dialog-opens)). A very large
  book asks for a folder instead
  ([platforms](platforms.md#saving-a-copy-of-a-book)).
- **Edit details…**, on an EPUB: its title, its authors, its series and the
  rest, [written into the book](#editing-a-books-details).
- **Set cover…**, on an EPUB: a picture
  [written into the book](#setting-a-books-cover).
- **Select**, to do the same to several books.
- **Delete**: to the library's trash, as from the tree, with **Undo**. Books
  never deletes for good: with the trash off in the settings, **Delete** is
  disabled and says why.

### Several books at once

**Select** in a book's menu starts a selection with it; on a computer so does
`Ctrl+click` (`⌘+click` on a Mac), and `Shift+click` takes every book from the
last one to the one clicked. A tap then takes a book or lets it go. Each cover
shows a box, and those taken an outline; nothing on the page moves.

The bar at the foot of the page says how many they are and has **Select all**
(`Ctrl/⌘+A`) — every book under the search and the filters, those you have not
scrolled to as well —, the rating, **Mark as read**, **Mark as unread**, **Save
a copy…** and **Delete**. A right click on a book of the selection offers the
same.

- **Save a copy…** asks for a folder once. A copy never takes the place of a
  file that is there: it gets a number, `Dune_1.epub`.
- **Delete** asks once for all of them, and one **Undo** brings them back.
- What could not be done is said in one message (*Failed for 3 of 12 books*), and
  those books stay selected.

The selection ends when it has done what you asked, with its **×**, with `Esc`,
with the system's Back, and when you open something else. With another search or
filter it keeps the books that are still shown.

### A book's page

In the pane, where the library's page was, on a computer and on a tablet in
landscape, and on a page of its own on a phone and on a tablet held upright:

- **Open**, or **Continue reading** for a book you are in the middle of. **Read
  again from the start** forgets the place you were at, on this device and on
  the ones the library syncs with, and opens the book at its beginning; a book
  already open goes back to its start. The day you finished it stays. **Read in
  incognito** opens it and
  [leaves that place as it is](organization.md#reading-in-incognito). On a narrow
  page both are in the **⋮** menu.
- What the book says of itself: its authors, its series, the year, the
  publisher and the language. A PDF says only its title and its authors.
- Whether you have read it: *Read on* a day, *Reading* with how far you are, or
  *Unread*. **Mark as read** gives it today's date, for a book you read
  elsewhere or a PDF nobody reads to the end; **Mark as unread** takes the date
  away. Reaching the end of a book marks it too.
- **Your rating**, one to five stars. Tap the chosen star again to clear it.
- A **review**, written there. It is saved by itself, when you stop typing and
  when you leave. It is plain Markdown at the top of the book's
  [companion note](organization.md#annotating-a-pdf-a-book-or-a-comic), which
  **Open note** opens: change it in either place.
- The **description** in the book, for an EPUB and a CBZ comic that have one,
  under your review and apart from it. A long one shows its first lines, and
  **Show more** the rest.
- The book's [**bookmarks**](organization.md#bookmarks-in-a-book), then its
  **highlights and annotations**. A tap opens the book there.
- The author's name shows the author's other books.
- **Edit details…**, for an EPUB, changes [what it says of
  itself](#editing-a-books-details), and **Set cover…** gives it [another
  cover](#setting-a-books-cover). On a narrow page they are in the **⋮** menu.
  Both are greyed, with the reason, for a book that takes no change now.
- **Delete**, the last of the buttons, or of the **⋮** menu on a narrow page,
  moves the book to the library's trash as its [menu](#a-books-menu) does. If the
  book has a companion note, you are asked whether the note goes too. You are
  back where you opened the page from, with **Undo** there. With the trash off
  nothing goes, and the page says why.

The arrow at the top of the page goes back to where the book was opened from:
the library's books under the filters they had — an author's, a series', a
read state's. So do the **mouse's back button** on a computer, `Alt+←` (`⌘[` on
a Mac) and the back arrow of the title bar or the tab row; in a catalog they go
up one feed at a time. From the library's books they go on to the
[notes you looked at](editing.md#open-notes-and-tabs).

Stars, the date and the review are in the companion note and nowhere else, so
they sync with it and the [search](search.md) finds them. With **Annotations**
off in [Features](features.md) the page shows none of them, and the notes stay
as they are.

### Editing a book's details

**Edit details…**, in an EPUB's menu, on its page and in the **⋯** of the reader,
changes what the book says of itself. It is written into the file, so it goes wherever the file goes: other
readers, other devices, a sync. PDFs and comics have no such command.

- **Title**, which a book cannot be without.
- **Authors**, one field each. The **⋮** beside a name moves it up or down,
  removes it, and has **Sorted as**: how the name is filed, `Svevo, Italo`, for
  one the app would file otherwise. Translators, illustrators and the others who
  worked on the book are not listed here, and stay in it as they are.
- **Series** and its **number**, which can be `2.5`.
- **Year**. A book that had a whole date keeps it unless you change the year;
  then it has the year alone.
- **Publisher**.
- **Language**, as a code (`en`, `pt-BR`). A language's own name is taken too,
  and found as you type it.
- **Description**, as plain text. One with formatting is shown without it, and
  keeps it unless you change the text.
- **Subjects**: type one and press **Enter**; the **×** of one takes it out.

The authors, the series and the publishers your library already has are offered
as you type, so that a saga is spelled one way. Only what you pick is taken:
**Enter** keeps what you typed.

**Save** is there once something changed and nothing is wrong. Leaving with
changes asks first.

- **Only what you changed is written.** The rest of the book stays as it was,
  byte by byte, and so do its file name, the place you were reading at, the
  highlights, your stars and your review.
- **Its ISBN, or what else identifies it**, is shown at the end of the form and
  cannot be changed: the fonts some books scramble are read with it.
- **A book open in the reader** is read again and stays where it was.
- **The book as it was goes to the trash**, as with [a new
  cover](#setting-a-books-cover), and in a library that syncs the whole file is
  sent again.
- **The same books are left alone**: one protected by DRM, signed, damaged or
  read-only, and one whose [text you are
  editing](organization.md#editing-a-books-text) or that has a draft. The
  command is greyed, with the reason. Should the book become one of them while
  the form is open, the form says why, and what you typed stays in it.
- **Opened from outside a library** ([how that
  works](organization.md#a-book-opened-from-outside-a-library)), a book is known by its identifier and its title: a
  copy with another title is another book there, and starts from its beginning.

### Setting a book's cover

**Set cover…**, in an EPUB's menu, on its page and in the **⋯** of the reader,
writes a picture into the book itself, so the cover goes wherever the file goes: other readers, other devices, a sync.
A PDF's cover is its first page and a comic's one of its own, so they have no
such command.

The picture comes from:

- **Choose a picture…**: the system's picker. On iOS it shows your photos.
- **From the library…**: a picture kept in the library, chosen in its tree.
- **Paste a picture**: one copied, a screenshot, or a picture file copied.
- **Address of a picture**: an `http://` or `https://` address, and the
  download button beside it. What the site sends has to be a picture, of
  15 MB at most. The site is told nothing but the address you typed.

It is shown beside the cover the book has, and nothing is written until **Set
cover**. JPEG, PNG and GIF pictures go in as they are; a WebP, any other kind
the system can read, a photo turned on its side and a picture larger than
1600 × 2560 become a JPEG that fits in it, in the same proportions.

- **The old cover** goes out of the book, unless one of its pages shows it too.
- **A cover page**, when the book has one, shows the new picture. A book that
  has none is given none: the cover shows in Books and in other readers' lists,
  and the text starts where it did.
- **Everything else in the book stays as it was**, byte by byte, and so do the
  place you were reading at, the highlights and the notes.
- **The book as it was goes to the trash.** To go back, delete the book and
  restore the old one from there, which takes its own name again. With the
  trash off there is no way back, and the dialog says so.
- **In a library that syncs** the whole file is sent again.

A book protected by DRM, signed by its publisher, damaged or read-only is left
alone: the command is greyed, with the reason. So it is for one whose
[text you are editing](organization.md#editing-a-books-text), or that has a
draft: save it or discard it first.

## Duplicates

**Duplicates**, under the read states in the column, lists the books the library
has more than once. Where the column is not beside the page, as on a phone, it is
the last chip after the read states: swipe them to reach it.

There is a card for each book, with its files. It says why they are together:

- **Identical files**: the same content, whatever they are called. They come
  first.
- **Same identifier**: the files differ, and carry one ISBN or one other
  identifier.
- **Same title and author**: capitals, accents, punctuation and the way initials
  are spaced do not matter. An EPUB and a PDF of one book are together this way;
  a PDF that says nothing of itself counts by its file's name, when it has both
  the title and the author in it. Two volumes of a series, or two languages, are
  two books.

Only the first is certain. Each file shows what helps to choose: its folder, its
format, size and date, how far you got, your stars, whether it has a review or
highlights, how many notes name it and the catalog it came from. The **ⓘ** opens
its [page](#a-books-page).

Niman proposes to keep the one with highlights, a review or stars, or else the
one you have read the most of; pick another if you like.

- **Keep one** keeps the file picked. A question says which files go to the
  trash, and what does not come along. The links in your notes, tasks and Home,
  the note about the book with its stars, review and highlights, and the catalog
  it came from are pointed at the file you keep; only then do the others go to
  the trash, and one **Undo** brings everything back. Where you were reading goes
  to the file kept too, unless that one has a place of its own or is of another
  format. Between files that are not identical, a highlight or a bookmark may
  open at another point. When more than one of the files has a note of its own,
  all the notes stay, and the stars and the review shown are those of the first by
  path: the question says so. A book being edited, with changes not saved, stays.
- **Not duplicates** takes the group off the list, here and on the devices the
  library syncs with. Those groups are at the end of the page, each with a button
  to have it back.

Nothing is removed by itself, and never for good: with the library's trash off,
**Keep one** is not available.

The books come from what Niman has read of them: after you open Books for the
first time the page says how many it has yet to look into, and grows as it does.

## Catalogs

A catalog belongs to the **library**: its name, address and user travel with
the library through [sync](sync.md), so every device has it. Its
**password** belongs to the **device**: it is kept in the system's secure
storage, as the sync's password is, and never in the library or in a note.
On another device the catalog is there and asks for its password the first
time it is opened.

Catalogs follow their own switch in [Features](features.md), **Catalogs**
(under the readers): off, Books shows only the library's own books and
the palette has no **Add catalog**.

### Adding one

**Add catalog** is in the Books column or on the Catalogs page, in
**Settings → Catalogs**, and in
the command palette.

- **Address** of the catalog's root feed. With no scheme, `https://` is
  assumed; Niman never turns it into `http://` for you.
- **Name**, which defaults to the catalog's own title.
- **User** and **Password**, for a catalog that asks for them. Do not put
  them in the address: a user or password inside the address is refused. If
  the catalog says to leave the password empty (Standard Ebooks asks for the
  e-mail as the user and no password), leave it empty.
- **Try** reads the catalog and says what it found: *OPDS catalog "calibre-web".
  It asks for a user and password.* — or why it could not: the address is not
  a web address, the catalog refused the user and password, nothing is at the
  address, it answered with something that is not a catalog, or it could not
  be reached. **Add** tries the address too, if you have not, and keeps the
  catalog once it is found.

**OPDS 1.2 and 2.0.** Niman reads both: the older Atom feeds and the newer
JSON ones (OPDS 2.0). It tells them apart by what the catalog answers, and it
does not matter which you type. When a catalog offers both and its older root
says where the newer one is, Niman adds the newer one. It never guesses an
address: Komga, for one, serves the older feed at `/opds/v1.2/catalog` and the
newer at `/opds/v2/catalog` with no link between them, so type
`https://your-server/opds/v2/catalog` to use the newer. A catalog already in
the list is not changed.

**A catalog that signs in some other way** (OAuth, say) cannot be added:
*Try* says it asks for a sign-in this app does not speak. A catalog that asks
for a user name and password, whichever way it says so, is answered with them.

**Public catalogs.** Under the fields of **Add catalog** a short list of
catalogs that hold free, DRM-free books and ask for no account is offered:
Project Gutenberg (public-domain books in many languages), textos.info
(classics in Spanish) and Wolne Lektury (Polish literature and school
readings). Each is one tap on **Add**: Niman reads the catalog as it does
for an address you type, and adds it, named as in the list, or says why it
could not (the dialog stays open). After that it is a catalog like any
other: change its name, remove it. One the library already has says
*Added* in its place. The list is not shown when you change a catalog.

**`http://` addresses** are allowed, and warned about: the password and the
books travel unencrypted. That is fine on a home network or over a VPN.

**A certificate the device cannot verify** (a self-signed one, as a server at
home often has) is offered for trust exactly as the sync offers it: the
dialog shows the certificate's SHA-256 fingerprint, **Trust this certificate**
asks you to confirm it, and Niman then accepts that one certificate for that
server on this device and no other.

### Changing and removing

A catalog's **⋮** menu has **Edit** and **Remove**. In **Edit** a password
left empty keeps the one on the device; an address moved to another server
drops the old password, which is never sent to a server it was not typed for.
**Remove** takes the catalog out of the library on every device and its
password and trusted certificate off this one; books you already downloaded
stay.

### Browsing

Opening a catalog shows its feeds:

- A **trail** at the top of the page shows the feeds you walked; **Back**
  goes up one, and a step of the trail goes up to it.
- **Search** is there when the catalog offers one, and disabled when it does
  not. A new search replaces the last.
- The **facets** the server offers (sort orders, languages) are chips.
- A long feed loads its **next page** as the list reaches its end.
- Each book is a row with its picture, title, authors and formats, and a
  state: **Download**; **Downloading n%** with **Cancel**; **In the library**
  (a check, the words and **Open**, together in one rounded control);
  **Read online** for a comic the catalog serves only page by
  page; or **Protected by DRM** (Adobe or LCP) with the reason, which Niman
  cannot open, or *No format that Niman can open* for a book offered only as
  an AZW3, say.

A tap on a book opens its **page**: cover, the metadata the catalog gives,
the list of formats (EPUB chosen first; a format Niman cannot open is listed
and disabled, *does not open in Niman*), and the summary as the catalog words
it. The page sits **beside the list** on a tablet in landscape, **in place of
the list** (one step down the trail) on a computer, and **on a page of its
own** on a phone and on a tablet held upright.

### Downloading

**Download** puts the book in the library as a file like any other: it is
indexed, searched, read with its position, and it **syncs** with the rest of
the library.

- **Where.** In the library's **download folder**, one folder per author:
  `Books/Italo Svevo/Senilità.epub` (`Libri/…` in Italian, and so on). The
  folder is named in the language of the app the first time a book is
  downloaded and kept from then on; change it in **Settings → Catalogs →
  Download folder**. A book with no author goes in *Unknown author*. A name
  that is taken gets a number; the same book, byte for byte, is not
  downloaded twice.
- **Which format.** The one the book's page has chosen: EPUB first, then the
  first format Niman opens. Choose another on the book's page before
  **Download into the library**; a row downloads the first.
- **While it goes.** The book is written under a hidden name and put in its
  place only when it is whole, so the library, the search and the sync never
  see half a book. **Cancel** stops it and leaves nothing behind.
- **It goes on without the page.** Leave Books, close the page, turn the
  tablet or resize the window: the download is the library's, not the
  screen's. It stops when the library is closed.
- **When it fails**, a note says which book and why — no room left on the
  device, the library's folder cannot be written, the catalog asks for its
  password again, a certificate to trust, the catalog could not be reached
  (with **Retry**), or the catalog did not send a book — wherever you are in
  the app.
- **In the library.** The row, and the book's page, say so once it is there,
  on this device and on every device the library syncs to, with **Open**. An
  entry stays *In the library* only while its file does: delete it and the
  row offers **Download** again.
- **Open** closes the pages Books pushed over the app (on a phone) and
  opens the book in its reader.
- **DRM.** A protected book is shown and never downloaded; a format Niman
  does not open is listed and disabled.

If the catalog cannot be read the page says why, in plain words, and offers
what helps: **Enter password** when the catalog asks for one or refuses the
one this device holds, **Trust this certificate** for a certificate it cannot
verify, **Retry** when it could not be reached.

## Reading a comic without downloading it

A catalog that speaks **OPDS-PSE** (Kavita, Komga, Codex, LANraragi) serves a
comic page by page. Its page then has **Read online**, beside **Download** —
or alone, for a comic the catalog offers no file of — and the comic opens on
a page of its own over the app, on every platform, in the comic reader: the
same row, pages grid, full screen (Back leaves it first), zoom and look as for
a comic of the library, in the look kept on this device for comics read
outside a library. A comic already **In the library** is opened from there, as
before.

- **How the pages come.** With the catalog's own account and the certificate
  you trusted for it, three at a time, the page you are on first and the pages
  around it with it. Pages you have left far behind are not fetched. A page is
  asked for no wider than your screen shows it, a wider one when you zoom, for
  the servers that can send it smaller.
- **What is kept.** The pages fetched are kept in a cache on this device —
  never in the library, never synced — up to 256 MB, the least recently used
  going first. Turning back, or reading the comic again, fetches nothing, and
  a page kept shows with the network down, at whatever size it was fetched:
  after the window was resized or the phone turned, a page kept sharper serves
  a smaller screen, and a smaller one stays on a larger screen rather than
  give way to an error. Zooming in with the network down leaves the page as it
  is, and asks for the sharper picture again the next time. Pages are kept for
  the catalog and the account they were fetched with: changing the catalog's
  address, user, password or trusted certificate, or removing it, empties
  them.
- **When a page does not come** it says why where it should be — the catalog
  refused the account, asks for one, a certificate to trust, could not be
  reached, or sent something that is no picture — with **Retry**, and the rest
  of the comic reads on. A comic whose list of pages does not come says so,
  with **Retry**.
- **Your place** is kept on this device, under the catalog and the comic, with
  the choices you made for it; it opens at the page the server says you read
  last when you have none. **Download** the comic into the library and the
  place and the choices go with it (a place the library already has for the
  file stays); if it is open while it downloads, it goes on being kept in both.
- **It goes with what it reads from.** Close the library or open another,
  remove the catalog or turn the catalogs off, or let the sync bring another
  address or another user for the catalog, and the comic closes: what it read
  is not that catalog's any more. A new password or a new trusted certificate
  does not close it; it reads on with them. Opening a book of the library
  takes the comic away with the other pages of Books.
- What needs a file or a note — *Open in default app*, a link to a page,
  annotating, text recognition — is greyed, as for a comic opened from outside
  a library.

## Pictures

The pictures of the books are fetched as the rows are drawn, and only those:
a row scrolled past fetches nothing. They are kept in a cache folder of the
device, never in the library and never synced, bounded to 64 MiB (the least
recently used go first), and fetched with the catalog's own account. A book
with no picture, or one that cannot be read, shows a book's outline in its
place. Changing a catalog's address, user, password or trusted certificate,
or removing it, lets go of what was fetched with the old one.

## Platforms

Books is the same on Android, Linux, Windows, macOS and iOS; only its
shape follows the window, as above. The password is kept in each system's
own secure storage (see [platforms](platforms.md)).
