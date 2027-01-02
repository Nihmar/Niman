# Organization: trash, history, frontmatter, tags

## Trash

Deletes go to `.trash/` (soft delete) or remove the file permanently
(hard delete), depending on the library's `trashEnabled` setting
(default true).

**The Trash screen.** It opens from the trash item at the foot of the
rail (on a phone, the **Trash** row of More) and from *Settings → Trash and
history → Open the trash*. Each item shows its name, the folder it was deleted
from (*was at …*, or *was in the library root*) and the day it went.
**Restore** puts it back where it was; **Delete permanently** removes it
for good, after asking; **Empty** (tooltip **Empty trash**) deletes
everything in `.trash/` for good, after asking. A row at the foot of the
screen shows the auto-empty wait and opens that setting. You can still
restore by hand by moving the file back out of `.trash/`.

**Several at once.** A field over the list (*Filter by name*) keeps the
items whose name, or the folder they were deleted from, has what you type.
Mark rows to act on them together (#1456): `Ctrl`/`⌘`+click marks or unmarks
one, `Shift`+click marks the rows from the last marked, and a long press
marks one — on a phone too, where a tap then marks the next. A bar over the
list says how many (*Selected: N*) and offers **Restore** and **Delete
permanently** — which asks once for them all — or lets the marks go. One
row that fails does not stop the others: it is told at the end. A filter
that hides a marked row lets it go, so nothing out of sight is acted on;
**Empty** still empties the whole trash, whatever the filter.

Deleting a file that notes were written about — a PDF's annotations, a
scan's recognized text — asks about them on the delete's own question:
**Delete only the file**, or **Also delete the N notes about it**. The
answer you picked last is the one emphasised next time; the first time
it is the one that takes them along. Taken, they are trash items of
their own and the snackbar's **Undo** brings the file and them back
together; left, they stay where they are. Should one of the notes
refuse to go, the others still do, the **Undo** still brings back
everything that went, and the failure is reported after it. A folder
offers the same — **Delete** or **Also delete the N notes about it** —
for the companions living outside it (its files' sidecars and any
companions inside go with the folder itself), and a file with nothing
written about it deletes without a question, as it always did.

Companions are found through the index and, so one written a moment ago
is still counted, by reading the annotations folder where Niman writes
them: only the notes the index does not know — or holds an older row
for — are opened, so a folder the index is up to date with costs one
listing and nothing more. A note opened there answers for itself in
place of what the index held for it; the file's companions elsewhere
still count.

On a desktop the trash opens as a floating window over the note, so the
tree and the open note stay where they are; on a phone it is a page.
Every feature is on every platform, only the shape of it differs
(`platforms.md`).

**Emptying it on its own.** *Settings → Trash and history → Auto-empty
trash* is **Never** until you set it: pick a wait (**7 days**, **30
days**, **90 days**, **180 days** or **365 days**) and every deletion
that has sat in `.trash/` longer than that is deleted for good the next
time the library opens. The row is disabled while the trash is off. It
happens quietly and there is no undo, which is why nothing is deleted
until you choose a wait. Only what Niman put in the trash is counted — a
file you moved into `.trash/` yourself carries no deletion date and is
left where it is. **Empty trash**, by hand, is not that: it takes
everything in `.trash/`, yours included.

## History

Niman keeps past versions of every note under `.history/`, so an edit
you regret can be undone.

**When a version is kept.** A version is the text a save is about to
replace — never a copy of what is already on screen:

- when you start editing a note (the note as it was before you touched
  it);
- while you write, at most once every few minutes
  (`historyIntervalMinutes`, default 5);
- right before a restore, before a library-wide replace, and (with sync)
  before a download overwrites the note;
- when a save is about to overwrite a version of the note that another
  program wrote since the editor last read or wrote it (*changed outside
  Niman*), whatever the interval.

A version identical to the newest one is not kept twice, and an empty
note (one just created) has nothing to keep. Autosave runs
every half second, so without the interval ten versions would last five
seconds.

**How many.** The last `historyVersions` versions per note (default 10;
0 keeps none). Older ones are dropped as new ones arrive. Both settings
live in **Settings → Trash and history** and in `.niman/settings.json`;
out-of-range values in a hand-edited file read back as the defaults.

**Keep a version by name.** The note's ⋮ menu has **Keep this version…**
(#1467): it asks for a name, saves the open notes, and keeps the note's text
as it is now under that name — in the history page it carries its name, and
**Stop keeping** in its row's menu lets it go. A kept version is not one of
the last `historyVersions`: rotation never drops it, so it stays as long as
you want it (it is the note's own text, a few percent of a copy when the
note changes little). If a version already holds that very text, it is the
one named, and no copy is made; a name in use becomes `name 2`. A kept
version follows its note when it is renamed or moved.

**Compare two versions.** The compare button (two arrows, above the list) of
the history page — and of the dock's **History** pane, which also names the
versions you kept — lets you pick two versions of the list and opens what
changed from the older to the newer, as the same diff the version page
shows against the current note. Nothing is written from there: to go back to
a version, open it and restore it.

**A whiteboard's versions.** A [whiteboard](whiteboard.md) has a history as a
note has. Its version page draws the version you chose, to move and to zoom
with no way to change it, and *Changes* says what became of each card and each
arrow in words: added, removed, moved, resized, its text before and after. It
goes back whole: there are no single changes to take, as a note has. A version
that is no JSON Canvas is shown as its text. A whiteboard that cannot be read
has **History** beside the reason, the way back to one that can.

**Browse and restore.** Long-press a note in the tree (right-click on
desktop) or open the note's ⋮ menu and pick **History**. Versions are
listed newest first, grouped by day, each with why it was kept and how
many lines differ from the note as it is now (`+` added since, `−`
gone since) — the same comparison the version opens on. Open one to see what changed against
the current note (removed lines in red, added in green; tap a folded
row to show the unchanged lines) or to read its whole text. **Restore
this version** keeps the current text as a version first, then puts the
old one back — the snackbar's **Undo** swaps them again. When the note is
open with edits you typed after the history was opened, the editor shows the
restored version as one change of its own: **Undo** in the editor (`Ctrl+Z`)
brings your edits back, and the restore is not written over by the editor's
next save.

On a desktop with room for the dock, **History** on the note on screen
opens the dock's **History** pane instead, and a version there opens
beside it as a tab of the pane, `note.md — 3 Oct 14:02`, with the same
Changes / Version switch and **Restore** (#712): the note's own tabs and
the dock stay where they are, a note tab shows the note again and the
version's tab brings it back. A restore closes that tab and offers
**Undo**. **All versions**, at the foot of the pane, and **History** on
any other note open the history page.

**Following the note.** Renaming or moving a note (or its folder) moves
its history too, and rewrites the links other notes hold to it: a wikilink
written by path and a Markdown link follow the new path, and a wikilink
written by name follows a rename. Each link keeps the form it was written
in — a Markdown link relative to its note stays relative, so the note still
reads right in any other Markdown tool — and a link that still finds the
note as written, such as one naming only the end of its path, is left
alone. (The library can ask first, or leave the links as written: **Settings →
Editor → Update links after rename or move**, see [links](links.md).) Open
notes are saved before the rename, and re-read after it. Embedded attachments (`![[…]]` and
`![…](…)`) follow the same way, so a renamed attachments folder keeps the
pictures and clips that cited it. The settings that name a note or a folder
follow it the same way — the quick note, the list, template, attachments
and annotations folders, and the journal's own folder and template — and so
does a home-screen note widget on Android, so a renamed folder keeps
whatever pointed inside it. A note in the trash keeps
its history until the trash is emptied or the item deleted for good; a hard
delete (trash off) removes it at once.

**On disk.** `.history/<path>.log` lists a note's versions (time, reason,
size, hash), and `.history/.objects/` holds their content, compressed,
each kept once however many notes or versions share it. Older versions
are stored as the difference from the one after them, so twenty
sessions of edits to a long note take a few percent of twenty copies.
Keeping a version adds nothing a save has to wait for on the disk: the
note is written as before, and a version a crash interrupts is simply
missing from the list. The tidying — compressing, storing differences,
removing what no note's history names any more — runs in the background
after an editing session and when a library opens. A history kept by an
older Niman (`<path>.v<n>` files) moves to this form the first time it is
used, nothing lost. The folder is never indexed, searched, or synced.

## Frontmatter

A note may open with a YAML block:

```markdown
---
title: My note
tags: [work, urgent]
date: 2026-09-01
pinned: true
aliases: [My alias]
---
```

The block opens on the note's first line, which is exactly `---`, and closes
at the next line that is `---` or `...`, within its first 1 024 lines. A
note that starts with `---` and has no such line is not frontmatter: the
`---` is a horizontal rule and the rest is the note, drawn and exported. A
`---` at the start of a quote, a list item or a callout is a rule too.

Any key is stored and filterable (`status:draft` or `status = draft` in search). Keys the app
acts on: `title`, `tags`, `date`, `pinned`, `aliases`, `type` (`list`
shows the checklist, `shopping-list` the same with a quantity per item,
`audio` shows the recordings, `slides` shows a deck, `kanban` shows a
board, `flashcard` a deck of cards to review: see
[flashcards](flashcards.md)). Everything else is your own vocabulary —
stored, searchable, but driving nothing.

`pinned: true` notes appear in the tree's pinned section.

**Both editors and the read pane show the block as fields, above the
note.** Each puts the frontmatter at the top as one row per key — the
key in a left column, the value, and a small chip naming the type (text,
number, date, boolean, list): a text line, a number, a date, a tick for
`true`/`false`, a chip per list item. The `×` on a row takes one out, and
**Add a property** is always at hand — it is the panel's one action, so it
stays whether the rows are showing or not. A **Raw YAML** toggle in the header
shows the same block as written. It is one panel everywhere, so the surfaces
cannot drift.

The panel is the note's *head*, and it behaves like one. It opens **closed**:
one row with the handle and **Add a property**, the fields a tap away on the
handle. It scrolls with the note, as its first lines do: read on and it goes
off the top, go back to the start and it is there as you left it. It never
shows or hides by itself, so the text under it stays where it is. A library
that would rather have no panel at all turns it off in **Settings › Editor ›
Properties panel**; off, a note is its own text in both surfaces. **Properties
panel in source mode**, under it, turned off keeps the panel in the live editor
and the read pane and leaves source mode to the text alone.

A date is picked, not typed: a `date:` field opens the platform's own calendar,
and the file gets back the `YYYY-MM-DD` the parser reads as a date.

On a desktop the panel edits in place, with no dialog (#712): a click on a
value turns it into a field — `Enter` or a click elsewhere keeps it, `Esc`
leaves it — a date opens a calendar under itself (a year picked in it leaves the
calendar open for the day), a list's **+** takes one
item in a field of its own, **Add field** asks for the key in a row and then
opens its value — or, for a key the note already has, opens that field and
changes nothing — and the type chip at the row's end is a menu that turns the
field into another type (a list's items joined into one value, a value made
the one item of a list). A phone keeps the dialog; there too, a key the note
already has opens that field's own editor instead of being written over, and a
key the panel cannot show (a nested block) is refused in the dialog. A key
that is in the note with nothing after it (`title:`) counts as not there: adding
it fills it in.

In every surface the file is the only copy: an edit rewrites that key's line
and leaves the rest of the block — comments, quoting, the other keys — exactly
where it was, and it saves and undoes like any other edit. The rewritten line
keeps the indentation, the `&anchor` an `*alias` points at and the comment
that follows its value (or, for a value that goes on over several lines, the
one after the key), and a key that is added joins the others at their
indentation. A comment on an item of a list that is rewritten goes with it. The fields are a second way into the same file, not a second file.

A value is shown as it is written (`1.10` stays `1.10`), and a value saved
unchanged writes nothing. A list's items are edited as a comma-separated line
in YAML's own spelling: `"Doe, J", x` is two items, the quotes keeping the
comma inside the first, and an item left alone keeps the YAML it had — `1` a
number, `"1"` text. A list holding anything a chip cannot show (a nested
mapping, an empty item) has no row and is edited in the raw YAML.

A block that does not parse shows no field rows at all: the panel says why and
shows the raw YAML, which is left as written — nothing the panel draws rewrites
a note it cannot read. A note with no frontmatter shows no panel. Keys whose
value is a nested mapping are left to the raw YAML, and the fields the panel
draws are text, number, date, `true`/`false` and lists.

## Tags

Two places, both searchable:

- Frontmatter `tags` (list or string).
- Inline `#tags` in the note body.

A [whiteboard](whiteboard.md) has the `#tags` written in its text cards.

Search a single tag with `#tag` (see [search](search.md)).

The tag list is behind Search's tag button. On a wide window it is a
collapsible tree in the sidebar: `#work/meetings` sits under `#work`, and
opening a tag lists its notes under it, each with the count the tag
itself carries. A phone keeps the two-level list — every tag, then the
tag's notes with a Back arrow.

A tag's characters are letters and digits — any script's, so `#città` and
`#идея` are one tag each — plus `-`, `_` and `/`. The frontmatter and the note
body are read the same way, so the same tag written either way is one tag.
A `#` inside a web address (`https://example.com/#top`) is part of the
address, not a tag, and so is a `$` there, not a formula.

### Renaming or merging a tag

A long press (or a right click) on a tag in the tag list offers **Rename
tag**; the pencil beside a tag's name, once its notes are open, does the same,
and so does the palette's **Rename tag**, which asks which tag first. The
dialog asks for the new name and says how many notes will be rewritten before
anything is touched: the tag's notes come from the tag index, with no scan of
the library.

The tag and every tag nested under it follow: renaming `work` to `job` takes
`#work/plans` to `#job/plans`. In each note the frontmatter `tags:` and every
inline `#tag` are rewritten, and nothing else in the note moves: the list's
style, its quotes and comments stay, a `#work` inside a code span, a code
block or a link address is left alone, and the line endings are kept. In a
whiteboard only the texts of the cards are rewritten.

When the new name is a tag already, the dialog says so and the button reads
**Merge**: the notes of both carry the one tag afterwards. In a note's
frontmatter `tags:` an entry that would repeat a tag the list holds is taken
out (`[work, job]` merged into `job` is `[job]`; a block list loses the line,
a flow list the entry and its comma). In the text a `#tag` that becomes one
the note already writes stays as written (`#job and #job`): prose is not
edited to remove a repeat, and the tag list counts the tag once. A name may
hold letters, digits, `_` and `-`, with `/` between its parts.

The notes are written the way a rename's rewrite of links writes them: each
keeps the text it had as a *Replace* version in its [history](#history), so a
rename is undone note by note, the index and the sync follow, and the notes
open in an editor have their unsaved edits saved first and show the new text
afterwards. A note that cannot be written is counted in the message that ends
the rename and left as it was; the others go on.

## The tree

The tree — the left column on a wide window, the Notes page on a phone —
shows one row per note and folder, **folders first**. The sort control, the
double chevron in the column's header (in the Notes app bar on a phone),
opens what it is ordered by:
**Name**, **Last modified**, **Date created** or **Size**, and the way:
**Ascending** or **Descending**. Choosing an order keeps the way that is
on; the two entries under the divider turn it over, and the chevron tips
with it. Name is A→Z, or Z→A descending; the times run oldest first and
newest first; size counts bytes and smallest first and largest first — a
folder's own size is 0, and the folders keep the lead whichever field is
chosen. Ties fall back to the name. The order and the way are one setting
of this device, kept like the tree's width (see [settings](settings.md#library-settings-kept-on-this-device)).

Each row has an icon, in one column for the folders and the files of the
same level. A folder has a chevron before it, and its icon opens with it. A
file's icon says what it is: a Markdown note, plain text, the task list
(`todo.txt`, `done.txt`) or the events (`calendar.txt`), a web page, an EPUB,
a PDF, a comic, a picture, a sound, a video, an archive, a table (CSV and
spreadsheets), code or data (JSON, YAML, XML and the like), a document, a
presentation, or a plain file for anything else. The same icons mark a file
in the command palette, the open notes, the list of tabs and the rest of the
places that name one.

On a wide window a header tops the notes column, on a desktop and on a
tablet: the place's name — **Notes** — with the sort control and the
list/grid pair at its right. The library's name is on the rail, with the
library's menu behind it; **New**, the sync's state and the trash are on
the rail too, so the column has no footer. Under the tree are only the
lines that say the notes are being read and the sync is running.

The folders you have open stay open: they are kept with the library's open
notes on this device, so a restart or a switch of library finds the tree as
you left it, with the folders above the open note open. Renaming or moving
a folder keeps what was open under it open; deleting it forgets them.

Windows, macOS and iOS report a file's creation time and the index records
it, and a save keeps it: editing an old note does not make it new. Linux and Android
do not offer one through the file API the app uses, so **Date created** is
the modification time there — the order above it (see
[platforms](platforms.md#date-created)).

A click on a folder's row takes the keyboard — the pane is where the walk
goes on from — and the arrows then walk the rows: `Home`/`End` and
`PgUp`/`PgDn` jump, `Enter` opens the note (or opens the folder) the
cursor is on, `←` closes an open folder or steps out to the row that holds
it, `→` opens a closed one or steps into the rows under it, `F2` renames
and `Delete` deletes the row the cursor is on, and the menu key or
`Shift`+`F10` opens its menu (the one a right click opens), anchored at the
row. A click on a note is a note
to write in: it opens and the caret goes into it, and the pane keeps no
keys a note would need — on a desktop, where the keyboard is always there
(a phone's is the **Keyboard on open** setting's). A modified key is left
to the app's own shortcuts — `Alt`+`←`/`→` walk the notes' history and
`Ctrl`+`Shift`+`PgUp`/`PgDn` the journal — so the walk never shadows one.

The tree also takes (#712): `Ctrl`+`Enter` opens the note under the cursor in
a new tab, and typing a name jumps to the next row that starts with it.

**Several rows at once**, with a mouse and a keyboard, are selected as in the
system's file manager, in the list and in the grid alike (`⌘` stands for
`Ctrl` on a Mac):

- **`Shift`+click** selects the rows from the one you picked first to the one
  clicked, in the order they are on screen, in place of what was selected.
  Another `Shift`+click starts from the same row, so it can shorten the range
  or turn it the other way. A folder that is folded counts as its own row
  alone.
- **`Ctrl`+click** takes one row more, or lets it go, and opens nothing. With
  nothing selected yet, the open note or the folder you clicked before — the
  row that is highlighted — is one of the two; a folder is not when the row
  clicked is inside it.
- **`Ctrl`+`Shift`+click** adds a range to what is selected.
- **`Shift`+the arrows**, `Home`, `End`, `PgUp` and `PgDn` do as `Shift`+click
  from the keyboard, **`Ctrl`+`A`** takes every row on screen (every tile of
  the folder, in the grid), and `Space` takes the cursor's row or lets it go.
- **`Esc`**, a plain click on a row, which opens it, or a click on the empty
  space lets them all go — as does a row leaving the tree, a folder folded
  over it, or, in the grid, another folder shown. `Esc` does it wherever the
  keyboard is, a note's text included, while the list is on screen; what is
  open over it or holds the keyboard — a dialog, a menu, a name being edited,
  the find bar, Zen — takes the key first.
- With **several rows marked**, the header of the pane says **Selected: N**
  with the **Deselect all** button (✕) and the button for the files of the
  folder, both as in the selection below. It lies over the pane's own
  header, and nothing below it moves.

While rows are selected this way the open note is highlighted only if it is
one of them. A note still opens in a new tab with a middle click, a double
click, `Ctrl`+`Enter` or its menu. A pinned note's copy above the tree is not
selected: `Ctrl`+click on it opens a new tab.

A right click on a
marked row opens their menu — *Selected: N*, **Pin** (the marked
Markdown notes; **Unpin** when they all are), **Convert…** (everything
marked, from anywhere in the tree: notes, folders, books and web pages, in
one [Convert](export.md#convert) dialog and one run — a format for each
kind, one file a note, a book or a zip), **Move…** into one folder, **Rename…** by
[rules](#renaming-many-files-by-rules), **Duplicate** (the marked files,
each beside itself; a folder is not copied), **Delete** — and `Delete`
with the cursor on a marked row, or on one you just let go of, deletes the
marked ones; on a row the cursor was moved to it deletes that row alone, and
the marks let go. Into the trash, one **Undo**
brings them all back. (A file's own notes stay where they are in that case:
the question about them is asked for one file at a time.) The same rows can
be marked with the selection below, by any hand on any screen; on a phone or a
tablet with a mouse or a keyboard, the clicks and keys above start it.

**Selecting several rows (#1549).** A long press on a row opens its menu, and
**Select** — the first entry, on a note and on a folder, in the list and in
the grid — marks that row and starts the selection. A folder's menu also has
**Select all files in folder**, which marks every file in it and in the folders
inside it, and none of the folders. While files of the folder are marked, at any
depth, the menu also has **Deselect files in folder**, which lets those go and
leaves every other mark, marked folders included. A right click opens the
same menu on a desktop, so a touch screen there starts it too. The pinned
block's copies of a note are not markable, and their menu has no **Select**:
select the note's own row.

While it is on:

- **A tap marks or unmarks** a row, and opens nothing; a long press marks it
  too (it leaves a marked row marked), and does not open the row's menu —
  the menu's entries are the bar's. Holding a row and moving still drags it,
  and the marked rows with it (#996). A folder is marked by its row and
  still unfolds by its arrow; in the grid, where a folder has no arrow, a
  folder's tile shows a small **Open** arrow in its corner that enters it,
  and a tap on the tile marks it. Unmarking the last row leaves the
  selection. A mouse's click does as a tap, and with `Shift` or `Ctrl` as
  above: a range starts from the last row marked.
- Every row shows a check box at its right end (`check_box` marked, the
  outline when not) in a slot of its own, so the names do not move but for
  the room they have; a marked row has the selected background too, and a
  screen reader hears the row as checked. A pinned note's copy has none.
- The top bar says **Selected: N** with the **Deselect all** button (✕) and,
  at its other end, **Select all files in folder**: in the list the folder is
  the one of the last row marked, or that row when it is a folder; in the grid
  it is the one on screen. A folder marked before is let go of, so that what you
  do next is done to its files. Once every file of the folder is marked, the
  same button is **Deselect files in folder**, with an icon of its own, and lets
  them go. A long press marks here, so on a phone this button is the way to let
  a folder's files go. The bar is in the place and at
  the height of the Notes bar, and the bottom bar — **Convert…**, **Move…**,
  **Rename…**, **Pin**/**Unpin**, **Duplicate**, **Delete**, the desktop menu's actions
  and the same code — takes the place of the navigation bar, at its height.
  What does not apply to what is marked (nothing to pin among folders, no file
  to duplicate) is grey where it stands, not left out. The **+** button leaves
  while the selection is on. On a tablet, or a window wide enough for the
  tree beside the note, there is no bottom navigation: the header lies over
  the column's own header and the bar stands at the column's foot, taking its
  height from the list above it. In
  every layout the list does not move under a thumb as the selection starts
  or ends.
- An action that is carried out ends the selection — a conversion ends it as
  its run **starts**, the dialog confirmed and its questions answered, not
  when the run is over: on a desktop that goes on under its card for minutes. A
  dialog turned back from — the folder to move into, the formats of a
  conversion — leaves it where it is.
- The system's **Back** leaves the selection first, before anything else
  Back does. So do the ✕ and `Esc`; the selection also ends when you
  switch to another place, and when a note is opened any other
  way (the search, a link, the palette).
- The marks are one set for the list and for the grid: switching between
  them keeps the selection. A mark under a folder you fold **stays** — the
  count says so — unlike the desktop's own marks above, which a folded
  folder lets go of. A row deleted or moved away is let go of in both.

**Checkboxes always visible (desktops).** **Settings → Look and reading →
Checkboxes always visible** (off by default, kept on this device) puts a check
box at the end of every row of the Notes list, in a slot of its own, and of
every tile of the grid. A click on the box marks or unmarks the row; a plain
click on the row opens the note as ever and **keeps** the marks (with the
setting off, a plain click lets them go). The keys and clicks above mark here
too, a range starting from the last box ticked, and only what is ticked is
marked: `Ctrl`+click does not add the open note. From the first box ticked the
header of the pane says **Selected: N**, with the ✕ that lets the marks go; so
do `Esc`, a click on the empty space, and a folder folded over them. The bar
of actions at the foot stays the selection's: **Select** or **Select all files
in folder** starts it. A right click on a marked row opens the marked rows'
menu when several are marked; when one is, it is the row's own menu, and the
marks stay. The grid's tiles do the same: a box in the corner marks, a right
click or the menu key on one of several marked tiles opens their menu, and
`Delete` with the cursor on one of them deletes them all (a click on a box
brings the cursor to its row or tile); on any other tile the menu is its own, the
marks standing, and `Delete` is that tile's alone and lets them go. A mark
made in the grid under a folder that is folded in the list stays while the
grid holds the pane, and goes when the list is back, so nothing is deleted out
of sight. A phone and a tablet do not offer the setting: they have the selection, which shows the same boxes while it is
on.

**Reveal in tree**, in the palette and the View
menu, shows the note on screen as the tree's row and gives the tree the
keyboard; its key is `Ctrl`+`Shift`+`R` (`⇧⌘R` on a Mac) — `Ctrl`+`Shift`+`E`,
the usual one, is the editor's inline code — and Settings → Keyboard
shortcuts can change it.

### The grid

The Notes pane has a second shape: a **grid** of one folder's children,
as a file manager's main pane shows them. The **List | Grid** pair in the
column's header, beside the sort control, switches in place — the icon of the
view that is on is filled. On a phone, where the app bar has no room for
the pair, the switch rides at the top of the sort menu. The view is
remembered on this device, like the sort order.

Each tile is its icon, its name on up to two lines and the date of the
field the folder is sorted by: the modified day, or the created day when
**Date created** is the order in force — **Name** and **Size** show the
modified day. A pinned note wears a pin in its own folder; a text
recognition sidecar follows its file, dimmed with the scanner icon.
Nothing is read from disk to draw a tile — there are no thumbnails, so a
picture wears its outline icon and a large folder costs the index alone.
`index.md` is an ordinary note, as everywhere else.

A tap opens a note or enters a folder; a middle click opens a note in a tab
of its own. The breadcrumb above the tiles shows
the way from the library — `Library › Projects › Niman`; **Up** (also
`Backspace` or `Alt+Up`) leaves for the parent, and a crumb goes straight
to its folder. At the library's root Up is disabled, not hidden; a narrow
pane folds the middle crumbs into a `…` that opens them as a menu.

Nothing else changes: the row menu (long press, right-click) is the same
one, a drag moves a tile onto another tile or a crumb as a row does, and
a rename on Linux and Windows lays the tree's own field over the tile.
A click on a folder's tile takes the keyboard, as a folder's row does; a
click on a note's opens it with the caret in it. The walk is the tree's
own: the arrows, `Home`/`End` and `PgUp`/`PgDn` move the cursor, `Enter`
opens or enters, `F2` renames and `Delete` deletes the tile the cursor is
on. Several tiles are selected as [several rows](#the-tree) are, by the same
clicks and keys. Any other modified key stays the app's here too.

Entering a folder writes the move through to the tree: the folder is
selected and opened there, so switching back to the list finds it. The
grid's own folder lives while the library is open, not in a file: every
switch to the grid starts from the tree's selection — the folder
selected, or the folder the selected note sits in — and the grid keeps
that folder while it is the pane on screen.

## Where new notes and folders go

One library setting, **Settings → Folders and paths → New notes and folders go to**
(`newItemLocation`, see [settings](settings.md)), decides where a new note
or folder is made when nothing else names the place:

- **Library root** — at the top level of the library.
- **Folder of the open note** (the default) — next to the note on screen;
  with no note open, at the library root. On a phone the open note is the
  one selected in the tree; a folder selected instead counts as none.

It is the same rule for **New note**, **New folder**, **New slides** and
**New voice note** (the command palette, the tray and the keyboard
shortcuts), the quick note's **create** button, a note from a
[template](templates.md), the note a dead
[link](links.md) creates, a text file shared into Niman and imported as a
note (with no note open, which is how a share usually arrives, it lands
at the root), and a Home [action](home.md#actions) that names no folder.
Changing the setting moves all of them at once.

What does not ask the rule, because it already says where:

- The Notes view's own **New** — the phone's **New** sheet, the rail's
  **New** on a desktop and on a tablet: what it
  makes (a note, a folder, a voice note, slides, flashcards, a kanban
  board, a whiteboard, a note from a template) goes in the **library root**, whatever
  note is open or selected in the tree.
  The view shows the whole library, so its New starts at the top of it;
  to make something inside a folder, use that folder's menu (below).
- **New note here**, **New from template here** and **New folder here**
  in a folder's context menu (first in it; on a file with a mouse, under
  **New ▸**), and the tree's and the grid's right-click
  menus on empty space: the note or folder goes in that folder (the
  library root, for the empty space of the tree). The same menus offer
  **New voice note here**, **New slides here**, **New flashcards here**
  **New Kanban board here** (#997) and **New whiteboard here**: the kind is
  made right there
  instead of where the setting says, with the content it always starts
  from. The list note, the journal and a capture keep folders of their
  own, so none of them is on a folder's menu.
- **Search in this folder** (#1462), in the same menu and in the grid's menu
  on empty space inside a folder, opens Search with `in:<folder> ` in the box
  (see [search](search.md#search-in-a-folder)); it is not a way to make
  anything, and it follows the Search feature.
- **Make this folder a project**, in the same menu, gives the folder a
  [project note](projects.md#a-new-project); nothing in it is moved.
- A link that names a path (`[[Sub/Foo]]`), a template whose frontmatter
  names its `folder`, a Home action's own folder, and the folder picked in
  a capture.
- The kinds that keep a folder of their own: the [journal](journal.md),
  **New list note** (`listNoteFolder`) and a page or a quote captured as a
  new note, which goes in the web captures folder (`captureFolder`,
  `Clippings` by default; see [web capture](web-capture.md)).
- Attachments pasted or dropped on a note, and the text note a
  [recognition](text-recognition.md) writes (always beside its file).

## Renaming a note or a folder

On Linux and Windows a rename happens in the tree, as in a file manager:
**Rename** in a row's right-click menu, `F2` on the selected row, or
*Rename* in the command palette and the note's ⋮ menu (which show the
note's row first) turn the row's name into a field, the name selected
without its extension — `note` of `note.md`, a folder's whole name.
`Enter` or a click elsewhere renames, `Esc` puts the name back, and an
empty or unchanged name changes nothing. A name that cannot be used — one
another file of the folder already has, or a character the file system
refuses — leaves the field open and says why under it. A file keeps its
extension: a PDF renamed is still a PDF. With the tree hidden, and on a
phone, the rename asks for the name in a dialog. `F2` can be changed under
Settings → Keyboard shortcuts.

A new note or folder is named the same way (#712): **New note** and **New
folder** — from the tree's menus, the **New** button, `Ctrl+N` or the
palette — add a row where it will be, under its folder or at the top of
the tree, with *New note* or *New folder* selected in a field. `Enter` or
a click elsewhere makes it with that name (and opens a note), `Esc` gives
it up and nothing is made. With the tree hidden or showing the grid, and
on a phone, the name is asked in a dialog.

### Renaming many files by rules

**Rename…** on [marked rows](#the-tree) opens *Rename with rules*: a dialog, or
a page on a phone, with the rules on one side and every file on the other, the
name it has and the one the rules give it, its new words in colour. Nothing is
renamed until **Rename** is pressed. The extension is never touched.

**The rules** are applied from the top down, each on the name the one before
left. Each can be turned off, moved up or down and taken out, and there can be
several of a kind:

| Rule | What it does |
|------|--------------|
| **Clean up** | Underscores become spaces, extra spaces go, and so do the `(1)` of a copy and, if asked, the accents |
| **Date** | Finds the date in the name (`12-03-2024`, `2024_03_12`, `20240312`; the day comes before the month) and writes it as chosen, at the start, at the end or where it is — or takes it out. A name without one is left as it is |
| **Capitals** | First letter, each word, none or all |
| **Find and replace** | Plain text, capitals ignored unless **Match case** is on, or a regular expression, whose groups are `$1`, `$2`… in the replacement. An expression that is not complete waits; one that takes too long is said to and nothing is renamed by it |
| **Numbering** | The files as they are listed, from a number, with as many digits as chosen |
| **Template** | A text with `{name}`, `{date}`, `{author}`, `{folder}` and `{number}` in it, the same words in every language. `{date}` is the name's date or, when it has none, the note's own; `{author}` the note's or the book's. A word the file has nothing for goes, with the dash or the brackets round it |

**A recipe** is rules to start from: **Date first**, **Numbered in order**,
**Author first**, and yours — **Save as a recipe** keeps the rules under a name,
in the library, so every device has them; the bin beside it deletes one.

**From an example** needs no rules: write how you want *one* name, in its row,
and Niman finds the rules that give it and shows what they make of the others.
When one is not as you meant, the pencil on its row (or **Another example**)
makes it an example too, and the rules are found again for all. **Edit the
rules** takes them to the list above. When no rule gives a name, it says so and
the name is that file's alone.

- The box at a row's start leaves that file out.
- **If two files would have the same name** — or one has it already, in the same
  folder — the second gets a 2, a 3… or keeps the name it had, as chosen; its
  row says which.
- The links to the files follow, as they do for one: under *Ask*, one question
  is put for all of them. The foot says how many there are.
- **Stop** ends it after the file being renamed. A file that cannot be renamed
  does not stop the others, and the foot says how many could not.
- **Undo all**, at the foot once it is done, gives every file its name back,
  and the links with it. It is there until the dialog is closed.

## Moving a note or a folder

Long-press a row in the tree (right-click on desktop, or the menu key or
`Shift`+`F10` on the row the keyboard's cursor is on) and pick **Move**.
The dialog lists the library root and every folder, the
same way the folder settings ask for a folder — and, like them, it has a
**New folder** button, so a note can be moved somewhere that does not
exist yet without leaving the dialog. A field at the top filters the list
as you type (any part of the path, case ignored): `↑`/`↓` move the choice
through what is left and `Enter` takes it. A folder is never offered
itself or anything inside it as a target.

With a mouse the folders are the tree they are: the arrow before a folder
opens it, and so do `→` and `←` while nothing is typed; a double click on a
folder takes it. While the filter has text the matches are listed by their
path. On a phone or a tablet every folder is listed by its path, one radio
each.

Or drag the row: with the mouse on the desktop, or on a phone by holding
the row and then moving the finger (held and let go without moving, the
hold opens the row's menu as before). Let go on a folder and it moves into
that folder; on a note — pinned rows included — into that note's folder;
on the empty space below the rows, into the library root. The pinned
block's heading takes no drop. The row under the pointer lights up where
a drop would move something — a folder dropped on itself or inside itself,
or anything dropped where it already is, stays put. It is the same move as
the menu's: links follow, open notes are saved first.

A drag reaches what is out of sight (#1071): held within a row or two of the
top or bottom edge of the tree (or of the folder grid), the list scrolls,
faster the closer to the edge, and stops when the pointer moves back; and
a drag that rests for about half a second on a closed folder in the tree
opens it, so a target inside is one drop away. A folder opened that way
closes again if the drop lands anywhere but in it, and stays open if it
lands in it or under it.

Rows marked together (see below) are dragged together, too (#996): drag
any one of them and every marked row moves, each on its own — a marked
folder carries its contents, and a path inside another marked folder is
not moved twice. The card under the pointer says how many rows are on
their way. Dragging an unmarked row still moves that row alone.

A move of several rows (by a drop, or by the marked rows' **Move…**) says
at the end how many rows moved and how many could not — a row that fails
does not stop the others — and writes the open notes once for all of them.
A drop made while another is still moving waits for it.

## Duplicating a file

**Duplicate** in a file's row menu — the tree or the grid, right-click or
long press — copies the file beside itself under a free name: `note.md`
becomes `note_1.md`, and the copy appears in the tree at once. The bytes
are copied as they are, so a picture, a PDF or an audio file duplicates
whole rather than being re-encoded; a folder is not offered the action,
its tree being a copy of its own. The open notes are saved first, so the
copy holds what is on screen rather than the last autosave.

## Copying a note's path or link

**Copy path** in a row's menu — a file or a folder, in the tree or the
grid — puts its path in the library (`Projects/Plan.md`) on the clipboard.
**Copy as wikilink**, on a note, puts the link to it: `[[Plan]]`, or the
shortest tail of its path that names it alone (`[[Projects/Plan]]`) when
another note shares the name, as the `[[` suggester would write it. The
same two are in the menu of a search result (long press, or right-click)
and, for the wikilink, in a tab's menu. They are on every platform.

In the menu a right click opens, the two are under **Copy ▸**. That menu puts
what is done most first, with its key beside it — opening, then **Rename**
(`F2`), **Duplicate**, **Move** and **Delete** (`Delete`) — and **Select**
last.

## Opening a note outside Niman

A note is also a file, and sometimes you want it where Niman is not: to
attach it to a mail, to drag it somewhere, to open it in another editor.
Long-press a note in the tree (right-click on desktop) and pick:

- **Show in file manager** — opens the note's folder with the note
  itself selected (a folder is shown selected in its own parent, the
  same way). On Windows that is Explorer; on macOS it is Finder;
  on Linux it is whichever file manager answers the freedesktop
  interface (Nautilus, Dolphin, Nemo, Thunar, …), falling back to just
  opening the folder when none does.
- **Open in default app** — hands the `.md` to whatever application the
  system opens Markdown with, or to the default text editor when
  nothing claims `.md`.

**Show in file manager** is desktop only (Linux, Windows and macOS):
Android has no file manager to select a path in. **Open in default app**
is on the desktops and on Android. **Show in file manager** appears on
folders as well as on notes. **Open in default app** on a folder, on the
desktops, opens the folder itself in the file manager, showing what is in
it, where **Show in file manager** shows it selected in its parent; Android
has no such entry for a folder (see [platforms](platforms.md#android)).
Neither
changes the note or moves anything: if the file is not on disk, or the
system refuses to open it, Niman says so and the note stays exactly as it
was.

### Files that are not notes

[Attachments](attachments.md) lists them all, with their size and the notes that
use them. The tree also shows the files that are not text — the images and audio
clips in the attachments folder, a PDF or an e-book dropped into the
library.

- **Pictures** (PNG, JPEG, GIF, WebP, BMP, SVG) and **PDFs** open in the note
  pane, on every platform: a picture fitted to the pane, zoomed with a
  pinch or the mouse wheel and dragged around; a PDF page after page,
  zoomed the same way. The row under them names the file and, on
  the desktops and Android, offers **Open in default app**.
- **SVG drawings** are drawn wherever a picture is: in a note, on a
  whiteboard, in a project, in the grid of the attachments, in a PDF. They are
  drawn for the size they are seen at, so a small one stays sharp when it is
  large. A style sheet inside the file is read, by element, class or id, and
  of a colour written for light and dark the light one is used. Four things
  are not drawn: an arrowhead written as a *marker*, a fill made of a
  *pattern*, a blur or another *filter*, and text written as HTML with nothing
  beside it for the programs that cannot show it. A picture an SVG only points
  to, on the web or on the disk, is left out: nothing is fetched. A file that
  would draw more than 200,000 shapes, or weighs over 32 MB, keeps its name
  instead.
- **Rotating and cropping a picture** (#1480): a picture of the library has a
  **Rotate and crop** button on its row. It opens the picture with a frame
  over it: drag a corner to size the frame, or its inside to move it (what is
  outside is dimmed), turn the picture a quarter at a time to the left or the
  right (a turn starts the frame over, whole), **Reset** puts the frame back.
  **Save as a copy** writes the result beside the original under the first
  free name (`photo_1.png`), the original untouched; **Replace the original**
  — offered when the library keeps a trash — writes it under the original's
  own name, so every link to it stays, and puts the old picture in the trash
  first. A PNG, a JPEG and a BMP are written in their own format; a GIF or a
  WebP is written as a PNG, so its copy is `photo.png` and it cannot be
  replaced. A photo's own orientation is applied. Both buttons wait for an
  edit. A picture outside any library has no button, and neither has an SVG,
  which is not made of pixels; its text is not recognized either. It is the same on every
  platform.
- The row under a PDF has a **link** button, and a book has *Copy the
  link to this place* (on its row on a tablet and a desktop, in its **⋯**
  sheet on a phone): it copies a link
  to the place being read, to paste into a note (see
  [links](links.md#links-into-a-pdf-or-a-book)).
- **Finding, contents and pages in a PDF** (#1472): three buttons on the
  PDF's row. **Find** (`Ctrl+F`, `⌘+F` on a Mac) opens a bar over the pages:
  type, and every hit in the PDF is marked on its page, the one you are on
  in a stronger colour, counted as `3 / 12` while the pages are still being
  searched; **Enter** or the arrows go to the next and the previous hit,
  and the close button puts the bar and the marks away. The field takes the
  keyboard as the bar opens, and `Ctrl+F` again, with the bar open, brings
  it back to the field with its text selected. **Outline** shows
  the PDF's own contents, indented by depth, each with its page, in the same
  panel as [a book's](#the-contents-of-a-book-or-a-pdf), and the PDF's
  [bookmarks](#bookmarks-in-a-book) with them. For a PDF without an outline it
  opens the bookmarks, and is off where there are none to have.
  **Pages** shows every page as a thumbnail, the page you are on outlined
  (the same grid as a comic's), a click going to it, in the same panel as the
  contents: see [the panel](#the-contents-of-a-book-or-a-pdf). A scanned PDF
  has no text to find until it is [recognized](text-recognition.md).
- **A book reopens fast** (#1481): the first opening converts it, and the
  converted book is kept in Niman's cache on the device — not in the library,
  and never synced — with its pictures, so opening it again is quick. The
  cache keeps the books last read, up to 512 MB, and is rebuilt from the
  book whenever it is not there; a book changed on disk is converted again.
- **A PDF or a book opens where you left it**: its page, or its chapter
  and the line in it, is kept for the library in `.niman/reading.json`
  and syncs with it, so a book put down on the phone opens on the
  desktop where the phone stopped. Only reading moves it: opening a
  book and closing it again changes nothing. A file moved or renamed in
  Niman, or a folder holding it, keeps its place. A long book shows its
  start while the rest of it is read; if you scroll it before then, it
  stays where you took it instead of jumping to where you left it, and the
  page is not pulled back from under your finger, the wheel or the keys.
  A tap or a click that does not scroll it moves nothing.
- **How far you have read** (#1473) is kept with the place, and shown on the
  file's row in the tree: a small ring filled to how far, a check once the
  file is read through, nothing for a file never read. A PDF and a comic count
  the page reached over their pages; a book counts its text, as its
  progress line does. A file read before this was kept shows no ring until
  it is read again. The Home's *Continue reading* tile lists the latest
  ([home](home.md)). The folder grid does not show it.
- **To look at a book without losing your place**, read it
  [in incognito](#reading-in-incognito).
- **A PDF on screen can be renamed, moved or deleted** like any other
  file, on every platform — Windows included, which refuses to move a
  file a program still has open. The PDF lets go of its file first (the
  pane goes blank for a moment), and after a rename or a move it opens
  again at the new place; a deleted PDF closes its tab. The same goes
  for a folder holding an open PDF and for a voice-note clip being
  played (it stops); and the sync can replace, move or trash a PDF that
  is open.
- **EPUB books** open in the note pane too, on every platform, and read
  like a note, in the note column. The book's own styles are not used —
  its headings, emphasis, lists, quotes, tables and pictures are, in
  Niman's typography. The **Outline** button on the book's row shows
  [its contents](#the-contents-of-a-book-or-a-pdf); a link inside the book
  jumps within it, a web link opens in the browser.
- Books have **a look of their own**, apart from the notes: **Aa** (on
  the book's row on a tablet and a desktop, in its **⋯** sheet on a
  phone) opens it, and so does Settings → Look and reading →
  **Book appearance**, on the same values. **Theme** is any of the app's
  themes, your own included, or *Same as the app*; **Brightness** is
  light, dark, the system's, or the app's; the **font** is Literata (a
  typeface made for reading on screen, shipped with Niman, the same on
  every platform), the system's serif, the app's own sans serif, or
  monospace; **Text size** shows on the book as the slider moves, from
  80% to 250% — larger than a note goes, for a phone held at arm's
  length or a reader who needs it bigger. Every
  choice applies at once to every book of the library, and is kept per
  library on this device, like the note text size. A fresh library reads
  its books in Literata, in the app's colours. The sheet leaves the book in
  sight above it, so each change is seen as it is made, and is in four tabs:
  - **Text**: the font, its size and its **thickness** (Literata only: the
    others have a regular and a bold, and nothing between), and the space
    between letters and between words;
  - **Paragraphs**: the space between lines and between paragraphs, the
    **indent of the first line** (not after a title, nor in lists, quotes and
    tables, as in a printed book), **justified text** and **hyphenation**;
  - **Page**: whether the book is a continuous scroll or
    [**one page at a time**](#a-book-a-page-at-a-time), its margins, and the
    width of the column of text, which follows the notes' until it is set;
  - **Theme**: the theme, the brightness, and the time and the battery in full
    screen.

  *Reset this tab* puts a tab back as it was shipped, and leaves the others.
- **Hyphenation** divides words at the end of a line by the rules of the
  language the book says it is in. It is there for Albanian, Basque,
  Belarusian, Bosnian, Bulgarian, Catalan, Croatian, Danish, Dutch, English,
  Estonian, Finnish, French, Galician, German, Greek, Icelandic, Italian,
  Latin, Lithuanian, Norwegian, Polish, Portuguese, Russian, Serbian, Slovak,
  Slovenian, Spanish, Swedish, Turkish and Ukrainian; for a book in another
  language, or that names none, the switch is off and says so. What you copy,
  look up or annotate has no hyphens in it.
- **One book apart from the others**: at the top of the sheet, *This book* or
  *All books* says what a change is for. With *This book*, only what you
  change is the book's own; the rest goes on following all the books. *Use the
  values of all books* takes its choices away. The theme, the brightness, the
  time and the battery are always of all the books. A book's own look stays on
  this device — a size chosen on a phone is no size for a desktop — and follows
  the file when it is renamed or moved in Niman. Zooming a book that has a size
  of its own changes that size alone.
- <a id="a-book-a-page-at-a-time"></a>**A book a page at a time**: with *One
  page at a time* in **Aa → Page**, the book is turned instead of scrolled.
  Turn it with a swipe, a tap on the left or the right third of the page (on a
  desktop, a click on its margins), the mouse wheel, the arrows, the page keys
  or the space bar; a tap in the middle is the one that shows and hides the
  controls. No line is cut at the foot of a page, a chapter starts on a new
  one, and a title is never left alone at the bottom. On a window or a tablet
  wide enough, **two pages** are side by side, unless you switch that off.
  Contents, bookmarks, links and highlights work as they do in a book that is
  scrolled, *Find* turns to the page with the word, and a voice reading aloud
  turns the pages as it goes. Two things differ: a selection stays within its
  page, and there are no page numbers — how many pages a book has depends on
  the size of the window and of the text, so the progress line goes on saying
  how far you are.
- **Zooming a book's text** works as it does in a note, on the same
  **Text size** the sheet sets: pinch the book with two fingers (or a
  laptop's trackpad) — spread them to zoom in, bring them together to
  zoom out — turn the mouse wheel with `Ctrl` held, or press `Ctrl/⌘+=`, `Ctrl/⌘+-` and `Ctrl/⌘+0` (back to the
  normal size), in full screen too; the palette's *Zoom in*, *Zoom out*
  and *Reset zoom* do the same while a book is on screen. The size is
  kept like a pick in the sheet, and stays between 80% and 250%; a note's
  own text size is left alone, and still stops at 180%.
- **The book's row**, under it, carries what is used while reading, in
  that order. On a phone it is one row, a thumb high: **Outline**, how far
  you have read, the [**bookmark**](#bookmarks-in-a-book), **full screen**,
  and **⋯**, which opens a sheet naming
  the book — *Read aloud* (Android), *Annotate* and the look (**Aa**),
  then *Copy the link to this place* and *Convert…*, then what changes the
  book — *Edit text*, [*Edit details…*](shelf.md#editing-a-books-details) and
  [*Set cover…*](shelf.md#setting-a-books-cover) — and *Open in
  default app*. The book's name is in the bar above. On a tablet and a
  desktop the row has three parts: the book's title (as the book gives it,
  else its file's name) over how far you have read; the progress track,
  across all the room the buttons leave; and the buttons, at the right end
  in three groups — Outline, Aa and read aloud; the bookmark, annotate and the
  link; full screen and **⋯**, which keeps converting, what changes the book and the
  default app. An entry
  that cannot run yet (the book still opening, a book outside a library)
  is greyed, not left out, so nothing moves under a thumb. A book that cannot
  be changed says why under each of the three.
- **Finding words in a book** (#1498): *Find* (the magnifier on the row, *Find*
  in the **⋯** sheet on a phone, or `Ctrl+F`, `⌘+F` on a Mac) opens a bar over
  the book, the same as a PDF's. Type, and every hit in the whole book —
  not only the chapter on screen — is marked in the text, the one you are on
  in another colour, counted as `3 / 12`; **Enter** or the arrows go to the
  next and the previous hit (round from the last to the first), and the book
  scrolls to it. The first hit is the one at or below where you are reading.
  The field takes the keyboard as the bar opens (not when a hit of the
  [library search](search.md) opens the book on it), and `Ctrl+F` or *Find*
  again, with the bar open, brings it back to the field with its text
  selected.
  The list button shows every hit under the chapter it is in, each with the
  words around it, and a tap goes to it; the close button, or **Esc**, puts
  the bar and the marks away. The words are those of the headings,
  paragraphs, list items, quotes and footnotes, as the book shows them, case
  apart (code and tables are not searched); a search keeps the first 5000 hits and
  says so with a `+`. A long book is read and searched off the screen, so
  typing never waits on it. It is the same on every platform.
  *Replace in the book* — a button of the bar, or at the top of the list of
  hits where the bar is narrow — [replaces the
  words](#replacing-words-in-the-whole-book) in a book that can be edited.
- **How far you have read**: a line in the book's row says it, in one of
  three views a tap (or `Enter` on it) moves between — the dots beside
  it say which: the **chapter** and how far into it (`Chapter I · 62%`),
  the **book** and which chapter of how many (`38% of the book · chapter
  4 of 38`, its track ticked where every chapter starts), or the **time
  left** to the chapter's end and to the book's (`Chapter ≈ 11 min ·
  Book ≈ 5 h 40 min`). On a phone it fills the row between Outline and
  full screen, the words over a thin track, and a long chapter title is
  shortened before the percentage is; on a tablet and a desktop it sits
  under the book's title with its track across the row (a narrow window
  shortens the title first), and a pointer resting on it shows the three
  at once. It follows the
  reading as the book scrolls, and moves at once on a jump — the
  contents, a link. It is measured in characters, from the top of the
  view, so a long paragraph weighs what it holds; the time is the words
  left at about 250 a minute. The view picked is kept per library with
  the books' look, so the next book opens on it.
- **Moving fast through a chapter**: drag along the line's track — in the
  row, or along the thin line at the bottom while the controls are
  hidden — and the book follows the finger through the chapter, from its
  start to its end (never into the next one). In the book's view the drag
  goes through the whole book instead. A tap still does what it did: the
  next view, or the controls. A screen reader finds the line adjustable: it
  says how far in a percentage, and its increase and decrease actions go a
  tenth of the chapter (or of the book, in the book's view) forward or back.
- **Hiding the controls**: on a phone or a tablet, a tap on the book's
  text — not on a link, a mark or a picture, and not one that clears a
  selection or stops the page moving — hides Niman's bars: the book takes
  the whole window, the phone's own status bar (its time and battery)
  stays, and a thin line at the bottom says how far you have read. A tap
  on the text or on that line, or **Back**, brings the bars back. The
  line you are reading stays where it was on the screen.
- **Full screen**: the full-screen button on the book's row reads it over
  the whole screen — the window goes full screen on the desktop, and the
  system bars step aside on Android — with the controls hidden: only the
  book and the thin line, plus the clock and the battery when they are on
  (next). A tap on the text or the line shows the row
  over the bottom of the book, without moving the text; the next tap, or
  scrolling, hides it again. With a mouse, the row shows while the
  pointer is at the bottom of the screen; with the keyboard, `Tab`
  reaches the line and `Enter` shows the row. The row's full-screen
  button, **Esc** on the desktop or **Back** on Android leaves full
  screen, the book still where you were reading.
- **The clock and the battery**: full screen has no system status bar, so
  the book can carry the time of day and the battery level in its place.
  Each has its own switch — **Time in full screen** and **Battery in full
  screen** — in **Settings → Look and reading** under the books' look, and in
  the **Aa** sheet while a book is open, so the change shows at once. The
  two sit in a small line at the top, where the status bar was, the clock
  at one end and the battery at the other, and keep up as the book is
  read; the bottom is left to the progress line alone. The text you are
  reading stays where it was as the line comes or goes. A device without
  a battery, or one that cannot read it, shows none.
- **Reading a book aloud** (on every platform, with the system's voices —
  see [platforms](platforms.md#reading-a-book-aloud)): *Read aloud* (in the
  book's **⋯** sheet on a phone, a speaker on its row on a tablet) reads
  from the paragraph at the top of the view, and
  *Read aloud from here*, in the menu of a passage selected (**Listen**, in
  the bar on a phone or a tablet), from that paragraph. The voice is the device's own text-to-speech, in the book's
  language (the device's when the book names none); with no voice
  installed for it, Niman says so and, where the system has a settings page
  for them (Android), offers it to install one, or the default voice. While it reads, a player takes the
  row's place, and stays on screen when the controls are hidden: where
  the voice is, how far into the chapter along its top edge, then stop,
  the paragraph before and after, play and pause, the
  speed (0.5× to 2×, a tap moves to the next) and a sheet for the voice,
  each with a sample. The sentence spoken is marked and the book follows
  it; scroll away by hand and the voice goes on, **Back to the voice**
  bringing the view back. What is read is the text — headings,
  paragraphs, list items, quotes; pictures, rules, code and footnote
  marks are skipped, a link reads as its words. A pause keeps the
  sentence, and play says it again; a chapter's end goes on into the
  next, the book's end stops. On Android it goes on with the screen off and
  Niman in the background, under a notification with the lock screen's
  controls; a call, another app's audio or headphones unplugged pause it, and
  it does not resume by itself. On the other platforms it reads while Niman
  is in front. The place kept is the one spoken. Closing the book, or
  swiping Niman away, stops it.
- **Anything else** (an audio clip, an archive that is not a comic) does not go
  in the editor: the pane says the file is not a text note, and on
  the desktops and Android offers **Open in default app** right there.
- **With the readers off** ([Features](features.md)), a PDF, a book or a
  [comic](#comics) is not shown either: the pane names the file and offers
  **Open in default app**, on every platform. Pictures are still shown.

### The contents of a book or a PDF

**Outline**, on the row under a book or a PDF, shows its table of contents.

- Where the reader has the room (from about 780 pixels of its own width) it is
  a **panel beside the text**, on a desktop and on a tablet. It stays open
  while you read: the chapter you are in is marked, and the list follows it,
  except while the pointer is over the list. Each entry says where it begins —
  how far into the book, or the page of a PDF. The button, or the panel's close
  button, puts it away; the next book you open has it as you left it, until
  Niman is closed.
- **It takes the place of the notes' [side panel](editing.md)**, which has
  nothing to say of a book. On a wide window with one pane, while a book, a
  PDF or a comic is on screen the column at the right is the reader's: where
  you keep the side panel open, a book opens with its contents there, as an
  **island of its own** with the side panel's height, gap and corners. The
  side panel's button and `Ctrl+Shift+B` show and hide the reader's panel, and
  putting it away leaves the text the whole width. Back on a note, the side
  panel is as you left it.
- A comic, or a PDF without contents, does not open its pages by itself: the
  same button shows them.
- In full screen, for a book opened from outside any library, and in each pane
  of a split window (every book with its own) there is no column to share: the
  panel is a strip of the pane, with a line between it and the text, and the
  side panel stays as it was.
- Where there is less room, with a mouse it opens **over the text**, and goes
  once you pick an entry, click the text or press **Esc**.
- On a phone, and on a tablet without the room, it is a **sheet** from the
  bottom, opened at the chapter you are reading.
- The [bookmarks](#bookmarks-in-a-book) of a book or a PDF are behind the same
  button: the **Outline | Bookmarks** switch at the top goes from the ones to
  the others.
- **Filter titles** leaves the entries with what you type in their title,
  whatever the case and the accents.
- **From the keyboard**: opened on a desktop, the filter has the keys. The
  arrows move over the entries, **Enter** goes to the one they are on, and
  **Esc** clears the filter, then goes back to the text.

A PDF without a table of contents opens at its bookmarks; outside a library,
where it has none, the button is greyed. An EPUB without one
opens an empty panel that offers to [give it
some](#editing-a-books-contents-list); where the book cannot be edited, its
button is greyed too.

**Pages**, on the row of a PDF and of a [comic](#comics), is the other thing
the same panel shows: every page as a thumbnail, built as it comes into view.

- It has the shapes the contents have: **beside** the page where there is
  room, over it with a mouse where there is not, a sheet on a phone. Beside,
  it stays open while you read: the page you are on is outlined, and the grid
  follows it when it leaves the view, except while the pointer is over the
  grid. A click goes to the page; **Esc** and the panel's close button do what
  they do for the contents.
- The two buttons share the panel: pressing the other one **swaps** what it
  shows, pressing the one that is lit **closes** it, and each is lit while its
  part shows. The next file opened has the panel as you left it, with the part
  it was left on if the file has it.

### Comics

A comic archive — **`.cbz`** (ZIP), **`.cbr`** (RAR), **`.cb7`** (7z) or
**`.cbt`** (TAR) — opens in the note pane on every platform, its pages
shown as pictures. The format is told by what the file holds, not by its
name: a `.cbr` that is really a ZIP opens all the same. The pages are the
archive's pictures (JPEG, PNG, GIF, WebP, BMP), in the order of their
names with numbers counted as numbers (`p2` before `p10`); a
`ComicInfo.xml` in the archive is read for what it says about the comic.
A protected (password) archive, one with no pictures, or one too large to
read safely is refused with a message.

- **Two ways to read**: **one page at a time**, turned sideways or up and
  down, or a **continuous stream**, the pages one under the other in a
  column [as wide as you want](#the-width-of-a-comics-pages), as a webtoon
  is read. Pages turned sideways go
  **left to right** or **right to left**, as a manga is read.
- **Turning pages**: swipe, or tap the side thirds of the page — the
  forward third is the right one left to right and the left one right to
  left; up and down, the top third goes back and the bottom one forward.
  The middle third shows and hides the controls, as a book's text does.
  The arrow keys (they follow the direction), `Page Up`/`Page Down`,
  `Space` and `Shift+Space`, `Home` and `End` turn them too, and so does
  the mouse wheel.
- **Zooming a page**: pinch it, double-tap where to zoom (again to come
  back), or turn the wheel with `Ctrl` held. A zoomed page is dragged
  around and turns only once its edge is reached; the next page opens
  whole. In the stream the zoom is the whole stream's: a pinch widens it
  past the screen, and `Ctrl` and the wheel set
  [the width of its pages](#the-width-of-a-comics-pages) first.
- **Two pages side by side**: on a wide window (wider than tall) the pages
  can be shown in pairs, as a printed comic is opened — mirrored right to
  left. The cover stands alone, and so does a page drawn across two (one
  wider than tall, or marked as a double page in `ComicInfo.xml`), the
  pairing starting again after it.
- **The comic's row**, under it: on a phone the **pages** grid, how far you
  have read, the [**bookmark**](#bookmarks-in-a-book), **full screen** and **⋯**
  (*Bookmarks*, *Annotate*, the look, the link, *Open in default app*); on a
  tablet and a desktop the comic's name over how far you have read, the track
  across the row, and at its end buttons for the pages, the bookmarks, the
  look, the bookmark, annotating, the link and full screen. **How far** reads `Page 12 of 48 · 25%` (`Pages 12–13 of
  180 · 7%` for a pair), and its track is the comic's scrubber: tap or
  drag along it to go to a page. Right to left it fills from the right.
- **The pages grid** shows every page small, the one being read outlined;
  click one to go there. It is [the reader's panel](#the-contents-of-a-book-or-a-pdf)
  — beside the page where there is room, and it stays open while you read —
  and the **pages** button is lit while it shows.
- **Annotating** a page, or an area drawn on it, works as for a book; the
  note gets a picture of what you annotated — see
  [annotating a comic](#annotating-a-pdf-a-book-or-a-comic). With a mouse,
  a drag on a page therefore draws an area rather than turning it: the
  mouse turns pages by the wheel, the keys, a click on a side and the
  scrubber.
- **Full screen** and **hiding the controls** work as for a book, on a
  black ground, with the clock and the battery when they are switched on.
- **A comic opens where you left it**: its page — in the stream, how far
  down the page — kept for the library in `.niman/reading.json` like a
  book's, and synced with it.
- **The comics' look** is their own, apart from the books': the look
  button on the comic's row (in its **⋯** sheet on a phone) opens it, and
  so does Settings → Look and reading → **Comic appearance**. At the top,
  **Applies to** says what a change touches:
  - **All comics in this library**: theme and brightness, how the pages
    are read (one at a time or the stream), how wide the stream's pages are,
    how they turn (sideways or up and down), the direction, two pages side by side (never, on a wide
    window, always), the cover alone, and the clock and the battery in
    full screen. A fresh library reads one page at a time, sideways, left
    to right, in pairs on a wide window.
  - **This comic**: the same reading choices for this comic only — a
    manga read right to left, a webtoon in the stream, in a library whose
    other comics are read otherwise. They are kept with the comic's place
    and synced with it. **Use the library's look** forgets them.
  A control that does not apply stays in its place, greyed: the direction
  when the pages turn up and down or in the stream, the pairs in the
  stream, the width when the pages are read one at a time.
- **What a comic says of itself** is followed when you have chosen nothing
  for it: a `ComicInfo.xml` that calls it a manga reads it right to left,
  one that calls it a webtoon reads it in the stream, and so does a comic
  whose pages are long strips (much taller than wide). The look sheet says
  when it did so. A choice of yours for the comic comes first, then what
  the comic says, then the library's look.
- **Large archives** open without being read whole. A ZIP or a TAR reads
  each page when it is shown. A 7z archive, and a RAR packed as one
  "solid" block, can only be read from the start: the first opening reads
  it through once, in the background, and keeps its pages in Niman's
  cache, so later pages and later openings are quick. Such an archive over
  1 GB is refused. The cache keeps the 100 comics last read, up to 1 GB.

#### The width of a comic's pages

In the continuous stream, **Page width** in the look sheet says how wide the
pages are, for this comic or for all of them:

- **Automatic**: the column of your notes in a library — *Column width* in
  Settings → Editor, the whole pane when the readable line length is off — and
  a column of 700 px for a comic opened from outside a library or read from a
  catalog.
- **Custom**: the width on the slider, from 400 to 1600 px. The comic follows
  the slider behind the sheet.
- **Whole window**: from edge to edge.

With a mouse, `Ctrl` and the wheel over the comic set the same width, for this
comic, without opening the sheet; past the window's width they zoom, and the
zoom is not kept. A width is in pixels and not a share of the window, so it
means the same on every device the library is synced with: a screen narrower
than it — a phone held upright — is simply filled, and the column shows when
there is room for it, on a tablet or with the phone on its side. The point you
are reading stays where it is when the width changes or the device is turned.
Beside the pages there is the comics' background, black in full screen, and
scrolling or tapping there does what it does on a page.

Read one at a time or in pairs, the pages are already whole in the window, so
the control is greyed: zoom a page instead.

### Reading in incognito

A PDF, a book or a comic can be read **in incognito**: whatever you do in it,
where you left it stays as it was. Leaf through a book you are in the middle
of, show it to somebody or look something up in it, and opened again it is at
the page you had really reached.

- **What does not change**: where you left it, how far you have read (the ring
  in the tree), whether it is finished, and its place in *Continue reading*.
  Reaching the last page does not mark it read, and the time is not counted in
  the [statistics](statistics.md).
- **What is saved as ever**: annotations, highlights and bookmarks, and the
  choices of the look.
- **To open one so**: **Read in incognito** in the file's menu in the tree or
  the grid, in a book's menu in [Books](shelf.md#a-books-menu) and on its page.
- **To turn it on in an open one**: **Read in incognito** in the **⋯** sheet of
  a book or a comic; for a PDF, the crossed-out eye in its row of buttons.
- **It shows while it is on**: a strip over the page says *Incognito* and has
  the way out; in full screen a small crossed-out eye stays in the corner.
- **Turning it off** where you had moved asks where to go on from: **back to
  the saved place**, or **from here**, which then becomes the saved place.
- **It ends with the book**: when its tab is closed, when a phone goes back to
  its list, when the library or the app is closed. It is never remembered:
  opened again, a file is read normally. On a computer the note opened next
  gets a tab of its own instead of taking the book's.
- **Read again from the start** is a normal reading, and ends it too.

It works on every platform, and for a book or a comic
[outside any library](#a-book-opened-from-outside-a-library) or
[read from a catalog](#a-comic-read-from-a-catalog) too, until its screen is
closed.

### The bar over a selection

On a phone or a tablet, a passage selected in a book, in a PDF or in the text
read from a scan has a small bar beside it — above the words, or below them
where there is no room above:

- **four dots**, one for each colour: a tap highlights the passage in that
  colour, and that is all. The ring marks the one last chosen. Beside them,
  **Annotate**;
- **Look up**, **Copy**, **Listen** — a book is read aloud from there — and
  **More**.

What a file cannot do is not there: a book or a PDF opened from outside a
library has no colours and no *Annotate*, and only a book is read aloud.

**More** opens a sheet with the rest: *Copy link to this place*, *Share*,
*Select all*, *Edit from here* where a book can be edited, and then, on
Android, **Other apps**: the installed apps that take a text, such as a
translator. Tap one to hand it the passage. The **pin** at the end of an app's
row keeps it on the first sheet, above *Other apps*; it is remembered on this
device. On an iPhone or an iPad the sheet ends with the system's own *Look Up*
and *Search Web* instead (see
[platforms](platforms.md#the-bar-over-a-selection)). Closing the sheet leaves
the passage selected.

With a mouse, the same commands are in the selection's right-click menu. The
click keeps a passage selected when it lands on it, or between its lines and
paragraphs; elsewhere it lets it go.

A passage over several paragraphs is copied with each on a line of its own, and
the cells of a table's row with a tab between them.

**Select all** (`Ctrl`+`A`, `Cmd`+`A` on a Mac) in a book takes the chapter: the
one of the passage selected or of the click, or the one at the top of the page
when the selection is out of sight. A passage that runs over two chapters takes
both. A chapter is a part of the book's file, the one the progress line counts;
in a book that is all one part, it is the whole book. In the text read from a
scan, *Select all* takes all of it. Copying, annotating and the other commands
take the whole of what is selected, the part you have not scrolled to as well.

### Annotating a PDF, a book or a comic

Annotations are one of the [Features](features.md), and need the readers: switched off, there is no annotating or highlighting, and the companion notes stay.

A PDF or a book is annotated in a note of its own, its **companion
note**, without leaving the file:

- In a book, **select a passage** — long-press a word and drag the
  handles on a phone; drag with the mouse on desktop, where a double
  click selects a word and a triple click a paragraph — and pick
  **Annotate** in its menu; the same menu copies the text, or a link to
  the passage (with a thumb, in
  [the selection's bar](#the-bar-over-a-selection), behind **More**).
  **Annotate** on the book's row
  (in its **⋯** sheet on a phone) annotates the passage selected, or
  the paragraph at the top of the view when nothing is.
- In a PDF, **select a passage** and pick **Annotate** in its menu. The
  **annotate** button on the PDF's row annotates the passage selected,
  or the page being read when nothing is — a scanned PDF has no text to
  select.

- In a comic, the **annotate** button on its row (in its **⋯** sheet on a
  phone) annotates the page being read; with two pages on screen it asks
  which. To annotate **just a part** of a page, draw an area on it: on a
  touchscreen, **press and hold** on the page, then drag to size the area;
  with a mouse, **drag** on the page (when the page is zoomed a plain drag
  moves it, so hold `Shift` to draw). The area shows with a handle at each
  corner to adjust it, and a small menu: **Annotate**, or **Copy link to
  this area**. Tap away from it, or press `Esc`, to drop it. It works the
  same in the stream.

A sheet (a dialog on a wide window) shows the place and the passage and
takes your comment, which may stay empty. A comic's sheet shows the
picture that goes into the note instead of a passage. **Save** writes it and leaves
you where you were; the message that says so offers **Open note**, which
opens the companion at the annotation.

Companion notes are ordinary notes, deleted on their own; deleting the
file they annotate offers to take them along — see [trash](#trash).

Each annotation is a section of the companion: a heading naming the
place, the passage quoted with a link back to it, and your comment:

```markdown
## Dune, p. 34

> The spice must flow.
> — [[Books/Dune.pdf#page=34&chars=120-180|Dune, p. 34]]

Remember this.
```

The link goes back to the passage (see [links](links.md#links-into-a-pdf-or-a-book)),
so you can go back and forth between the file and the note. The note's
outline is the list of its annotations.

A comic's annotation has no passage: it is headed `Page 12`, and carries
a **picture** instead — the area you drew cropped from the page's own
pixels, or the whole page for the row's button, at most 1600 pixels on its
long side. The picture is saved as a JPEG in the library's attachments
folder, named for the comic, the page and a few characters of its hash
(`Orion 01 - p12 - 4f3a.jpg`; the same picture is one file), and the note
embeds it above the link back, which carries the area as percents of the
page (`area=` — see [links](links.md#links-into-a-pdf-or-a-book)):

```markdown
## Page 12

![[Attachments/Orion 01 - p12 - 4f3a.jpg]]

[[Comics/Orion 01.cbz#page=12&area=52,27,96,50|Page 12]]

Remember this.
```

A library that writes Markdown links gets `![](../Attachments/Orion%2001%20-%20p12%20-%204f3a.jpg)`,
written from the note's folder like any other attached picture, and a
Markdown link back. If the picture cannot be made or saved, the annotation
is saved without it, and the message says so; if the note cannot be written,
the picture is removed again.

The file shows where it was annotated. In a comic, an annotated area has a
dashed yellow outline over the page, and a page with annotations a small
yellow badge counting them in its top corner; tap either to open the
annotation (a sheet asks which when several share it). The marks follow
the zoom. In a book, the annotated
paragraph is tinted as a highlighter marks it, with a dotted underline —
a note is behind it; in a PDF, the passage is, and a page annotated as a
whole wears a note button at its top right corner. **Tap a mark** to open
its annotation in the companion note; where several mark the same place,
a sheet asks which. The marks are read from the companion notes: edit or
delete an annotation there, and the file follows.

### Bookmarks in a book

A bookmark is a place to come back to, for an EPUB (#1573), a PDF or a comic
(#1574) in a library.

- **The bookmark button**, on the book's row, keeps the paragraph at the top
  of the page; so does `Ctrl/⌘+Shift+D`. A small ribbon beside the paragraph
  shows it. In a PDF the first line on screen is kept, with a ribbon at the
  page's edge; in a scanned PDF and in a comic, the page, and of two pages side
  by side the first. While a bookmark is on screen the button is filled, and pressing it
  takes that bookmark away; the message that says so has **Undo**. With several
  on screen, the first goes.
- **The list** is with the book's contents: **Outline**, then **Bookmarks** in
  the switch at the top of the panel, or of the sheet on a phone. A book that
  has no contents opens at its bookmarks. Each says its name, the first words
  of its paragraph, its chapter and how far into the book it is; pick one to go
  there. The filter looks in the names and in those words.
- **On a tablet and a desktop** a book's and a comic's progress track has a small
  tick for each bookmark, those of the chapter while the track is the chapter's.
  A tap near one goes to it. A PDF has no such track.
- **The book's page** in [Books](shelf.md) lists its bookmarks over its
  highlights; a tap opens the book there.
- **A bookmark's menu** — the **⋮** at the end of its row, a right click, a
  long press — has **Rename**, **Copy link to this place** and **Delete**. A
  bookmark is named after its chapter until you rename it; in a comic, in a
  scanned PDF and in a PDF without an outline it is *Page 12*.
- **A PDF's list** is behind its **Outline** button, as a book's; a PDF without
  an outline opens at its bookmarks. **A comic's** has a button of its own
  beside the pages, in the **⋯** sheet on a phone. The list says the page.

A bookmark is kept in the book's companion note, made if there is none, as a
highlight is, with `bookmark=1` in its link and its name as the link's text:

```markdown
> Marta counted the crates one by one. One was
> — [[Books/Archipelago.epub#chapter=ch02.xhtml&line=41&chars=0-44&bookmark=1|Grandfather's charts]]
```

So it syncs with the note, is still there after the book is renamed or moved
in Niman, and follows its paragraph when you [edit the book's
text](#editing-a-books-text) in Niman; if the paragraph is gone, it is at the
nearest one left. *Gather highlights*, the flashcards made from a book and the
*With highlights* filter of [Books](shelf.md) do not count bookmarks.

With *Annotations* off in [Features](features.md) there are no bookmarks, and
the notes stay. For a book, a PDF or a comic opened from outside a library the button is greyed,
and says that the book has to be added to one.

### Highlighting a PDF or a book

To mark a passage without writing about it, **select it** and pick
**Highlight** in its menu, which takes the colour last chosen, yellow to
start — or, with a thumb, one of the four colours in
[the selection's bar](#the-bar-over-a-selection). It is drawn at once; there
is nothing to fill in.

**Tap a highlight** for its menu: its four colours — yellow, green,
blue, pink, the current one marked — **Annotate**, which asks for a
comment and turns it into an annotation where it is, **Copy**, **Copy
link to this place**, and **Remove highlight**. A colour picked is the
one the next highlight takes. Where a highlight and an annotation cover
the same words, the annotation is drawn over it and a tap asks which.

A highlight is kept in the companion note too, after the annotations
written before it: the passage quoted and its link, no heading and no
comment, its colour in the link —

```markdown
> The spice must flow.
> — [[Books/Dune.pdf#page=34&chars=120-180&highlight=green|Dune, p. 34]]
```

— so it syncs with the note, and deleting the quote there removes the
highlight from the file. The colour last chosen is the library's
`highlightColour` setting (see [settings](settings.md)).

**Gather highlights** (#1474) puts a file's highlights and annotations in one
list: the button on a PDF's row (a quotation mark), *Gather highlights* in a
book's **⋯** sheet. A dialog shows them as Markdown — one heading for each
chapter of the book's contents or entry of the PDF's outline (a page of its
own where a PDF has none), under it every passage in the order of the file,
with its link back and the comment of an annotation. **Copy** takes it to
the clipboard; **Keep in the annotation note** writes it as a section of the
companion note, between two `<!-- niman:gathered -->` comments, and writes
it again in the same place when you gather again — what you wrote around it
is left alone. Its links go back to marks that are already in the note, so
the file is not marked twice for them. A file with no companion gets one.
To export it, export the companion note ([export](export.md)).

A companion is a plain note that names its file in its frontmatter,
`annotates: "[[Books/Dune.pdf]]"` — not by its name or its folder: it can
live anywhere and be renamed, and you can write one by hand. When the file
is renamed or moved in Niman the property follows it, as the links do. The first
annotation of a file that has none makes one in the **annotations folder**
(Settings → Folders and paths, `Annotations` by default), named after the
file: `Dune - Annotation.md`. Later ones are added at its end. A file with
several companions gets its annotations in the first, by path.

The companion also keeps what you think of the file (#1524), from its page in
[Books](shelf.md#a-books-page) or written by hand, in plain text:

- `rating: 4` in its frontmatter, whole stars from 1 to 5;
- `finished: 2026-12-02` in its frontmatter, the day you read it through.
  Niman writes it when a reader reaches the end of a book, a comic or a PDF
  of the library. It is written once, when the reader gets there, so a file
  opened where it was already finished is left alone; delete the line to
  make it unread again. Nothing is written while annotating is off in
  **Settings → Features**;
- the **review**: the text at the top of the note, before the first
  annotation or highlight. New annotations go after it.

They are ordinary frontmatter and text: they sync with the note, and the
search finds them as it finds any frontmatter field (`rating = 5`).

Nothing is written to a PDF, a picture or a comic, ever — it is never
reported as saved, because there is nothing of it in the editor to save. An
EPUB is the exception: [its text can be edited](#editing-a-books-text), and
the book is written when you save; and it can be given
[another cover](shelf.md#setting-a-books-cover), [other
details](shelf.md#editing-a-books-details) — title, authors, series, year and
the rest — and [another contents list](#editing-a-books-contents-list). A picture, a PDF or a book is shown, not
edited as a note, so the editor's controls are not offered around it: no editor/preview switch, and its ⋮ menu (on a phone) keeps
the file's own actions — rename, move, delete — without the outline,
tags, typewriter, **Tidy Markdown**, cheatsheet or history. The palette
leaves those commands out too.

### Looking up a word

**Look up** shows what a selection means, from a dictionary downloaded in
**Settings → Dictionaries** (see [settings](settings.md#dictionaries)); nothing
is sent anywhere. It is offered for every selection — a word, a phrase, a
sentence — in a book, in a PDF, in the text read from a scan and in the note
editor:

- With a thumb it is the first command under the colours, in
  [the selection's bar](#the-bar-over-a-selection) of a book, of a PDF and of
  a scan's text.
- With a mouse it is **first** in the menu of a book's selection, and after
  Annotate in a PDF's; in a PDF outside any library as well,
  where only annotating the passage with the definition is missing.
- On a line of a scan's recognized text, picked on the PDF, it is first in the
  line's menu and opens with the line's words as chips over the meaning (see
  [text recognition](text-recognition.md#looking-up-a-word-on-a-line)).
- In the note editor it is in the word's group of the context menu, for the
  selection or the word at the caret, in the library's first spelling
  language (see [editing](editing.md#editors)); greyed where there is no
  word. A note has no passage to annotate, so *Annotate with the definition*
  is greyed there.
- On a desktop, `Ctrl+D` (`⌘D` on a Mac) looks up the selection without the
  menu; the menu writes it beside the entry, and Settings → Keyboard shortcuts
  lists it under *Reading books and PDFs* and *In the editor*. It is the
  readers' own key, not a command of the palette: it needs the selection of
  the pane you are in, and it is left alone when you have given `Ctrl+D` to a
  command of the app — in the editor, to a formatting action as well.

The whole selection is looked up first, since a dictionary has entries such as
*a priori*; failing that, its first word. A form finds its lemma: *caminetti*
finds *caminetto*, and the panel says "From *caminetti*, plural".

On a phone the meaning opens in a sheet at half the height of the screen,
dragged higher to read more. On a desktop it is a panel under the selection,
never over the line you are reading — above it only where there is no room
below — that closes with `Esc` or a click anywhere outside it. It shows:

- the **headword** and the form that led to it, and the **language** as a chip
  that opens the list of languages (those with a dictionary first);
- the **senses**, numbered, by part of speech — qualifier, definition, examples
  in italics — then the word's **forms**. A form that is also a headword, or is
  of two lemmas, shows each entry one after the other; a Serbo-Croatian word
  written in two scripts is shown once and names the other spelling. A section
  that is itself an inflected form says "plural of *camino*", and *camino* looks
  itself up in the panel, with a button to go back;
- under the entries, the **nearby entries** of the dictionary, which look
  themselves up too;
- at the foot, the dictionary and its licence, **Copy** (the definition as
  plain text: headword, part of speech, numbered senses) and **Annotate with the
  definition**, which opens the usual annotation sheet for the passage with the
  definition written in as the comment, for you to keep or change. Where the
  file cannot be annotated — outside a library, or with annotations off — that
  icon is greyed.

When the dictionary has nothing under the selection, the panel offers the
nearest entries (*Did you mean*), which look themselves up. When there is no
dictionary for the language, it offers that language's dictionary with its size
and downloads it there; the word is looked up when it is ready — or, if none is
on offer yet, says so and leaves the language to change. A dictionary that is
there and cannot be used says why, with a link to Settings → Dictionaries.

The **language** is the book's own (`dc:language`). A PDF does not say what
language it is in, so the first spelling language of the library is used —
the app's language when there is none — until you change it with the chip; the
choice is **kept for that file**, in the library's reading positions, so it
syncs with the place you stopped at. A PDF outside a library keeps it until you
close it. The text of a scan is looked up in the library's first spelling
language. Niman never guesses a language from the text: the chip is always
there, because a book in one language quotes another.

## Opening a file outside any library

Not every text file belongs in a library: a project's README, a draft
from another app, a downloaded article. On Linux, Windows and macOS,
**Open file** (`Ctrl+Shift+O`, or *Note: Open file…* in the command
palette) opens one on its own, with Niman's editor and nothing else. The
screen that opens a library offers the same button, so no library is
needed at all. Double-clicking a `.md` file in the file manager does the
same once Niman is its app (see [platforms](platforms.md)), and so does
`niman <file>` on the command line.

**Open file** filters to the text files the editor opens — `.md`,
`.markdown` and `.txt`, the same three a drop takes. What a library calls
a **note** is narrower: a note is a `.md`. A `.txt` picked from outside a
library opens on its own like any other file, and one already inside a
library is a row the editor opens, but no note is made of it: an import
copies a folder's Markdown and leaves its `.txt` files where they are,
and an export carries one alongside the pages instead of writing it as
one.

The file gets the editor, both of them, and the preview. It gets none of
what a library adds:

- **Saved where it is**, as it is. Nothing is written beside it. It is read
  and written as a note is — a byte order mark, `CRLF` line endings and a
  UTF-16 encoding come back as they were, and a file that is not UTF-8 opens
  as Windows-1252 with a message ([editing](editing.md)).
- **Not indexed**: search, tags and *Links to this note* never see it.
- **No history, no sync, no trash.**
- **Links shown, not followed** into a library. Its frontmatter is text:
  a `type:` in it draws no list.
- **No image button**: there is no attachments folder to copy an image
  into. Images next to the file still show in the preview.

It opens over whatever was showing, with a thin bar naming the file and
the folder it sits in. Opening another adds a tab (`Ctrl+Tab` between
them, `Ctrl+W` closes one), and closing the last, or going back, lands
where you were. If another program changes the file while it is open,
the change comes in — it is told by the file's size and time, and by its
bytes when the file was written a moment before — unless you have unsaved
edits of your own; those win. As everywhere in Niman, edits save on their own after a pause.

A file inside the library you have open is one of its notes, and opens
as one, with its history and its links. Opening it on its own would put
two editors on one file.

On Android a picked file arrives as a copy that cannot be saved back, so
this is not offered there yet.

## Dropping files on the window

On Linux, Windows and macOS, files and folders dragged from the file
manager onto Niman's window are taken in, over whichever screen is
showing. On
Linux a frame around the window says so while you drag; on Windows the
drop lands without it, for the reason
[platforms](platforms.md#windows) gives.

- **A text file** (`.md`, `.markdown`, `.txt`) opens the way
  [Open file](#opening-a-file-outside-any-library) opens one: as its
  note when it is inside the open library, on its own otherwise. Drop
  several and each opens, in a tab of its own.
- **A folder of the open library** is shown in the tree, with the
  folders above it opened on the way.
- **A folder from anywhere else** is offered for import, and the offer
  says what it will make: its Markdown files copied and, when it has web
  pages, those converted into notes. See
  [Importing a folder](#importing-a-folder). The folder you dropped is
  left exactly as it was.
- **A Notion export** (the `.zip` of *Export → Markdown & CSV*) is
  imported: see [Importing a Notion export](#importing-a-notion-export).
- **A book** (`.epub`) is offered for conversion into notes while a
  library is open: see
  [Converting a book into notes](#converting-a-book-into-notes). With no
  library open it is read on a screen of its own instead: see
  [A book opened from outside a library](#a-book-opened-from-outside-a-library).
- **A web page** (`.html`, `.htm`, `.xhtml`) opens a dialog with three
  choices: **Convert** makes a note of it (see
  [Converting a web page into a note](#converting-a-web-page-into-a-note)),
  **Attach** does what a drop of any other file does (next item), and
  **Attach and convert** does the attaching, then the converting. With no
  note open to take it — or a note outside the library — the two
  that attach stay in the dialog, greyed, with the reason under them.
  Drop several pages at once and the one dialog lists them all; the folder
  is asked once and each is converted in turn. With no library open, a
  page is left alone and a message names it.
- **With no library open**, a dropped folder opens as the library, the
  way *Open existing* would open it.
- **Anything else** — a PDF, a picture, an archive — is **attached to
  the note on screen**: copied into the library's attachments folder and
  linked where the note's caret is, as a [pasted file](editing.md#copy-and-paste)
  is. With no note open to take it (or a note outside the library), it
  is left alone, and a message names it.

On Android (split screen, a freeform window, Samsung DeX, ChromeOS) and
on an iPad (Split View, Slide Over, Stage Manager), files dragged from
another app onto Niman are taken the same way: copied first, since the
other app hands over their content rather than a path, then attached to
the note on screen — or, for a web page, asked about as above. A drag that
carries only text is not taken there: a passage selected in a browser is
text, and a page saved as a file is told from it by being only itself.

## A book opened from outside a library

A book another app hands to Niman is read, not turned into notes. That is
what *Open with* does in a file manager on Android, Linux, Windows and
macOS, and *Open in* from Files on iOS; so does `niman <book>` on the
command line, and a book dropped on the window when no library is open.
Niman is offered for books there, never made the default app for them.
(A book dropped while a library is open, and one *shared* to Niman on
Android, are
[offered for conversion](#converting-a-book-into-notes) instead.)

- **A book inside the open library** opens in the note pane, as a click
  on it in the tree does, with everything a library's book has.
- **Any other book** opens on a screen of its own over whatever was
  showing, as a file
  [outside any library](#opening-a-file-outside-any-library) does, with the
  book's name in a thin bar. **Back** closes it, after leaving full screen
  if the book is in it. With no library open it is the same screen, over
  the one that opens a library: no library is needed at all. One book is
  on it at a time: opening another replaces it.
- **It is read as a library's book is**: the contents, links within the
  book, zoom, the line that says how far you have read, full screen, look
  up (see [Looking up a word](#looking-up-a-word)) and, on Android, [reading it aloud](platforms.md#reading-a-book-aloud). The
  readers switch of the [Features](features.md) is not asked here: a library
  has the switch, and this book is in none, so it is read whatever the open
  library says.
- **Where you left it** is kept on this device, in a file of Niman's own
  folder, never in a library and never synced. The book is told by its own
  identifier and title, not by its path, so another copy of it opens at the
  same place, and the new copy Android makes in its cache at each opening
  does too. The last 200 books are kept. [In incognito](#reading-in-incognito)
  it stays as it was.
- **Its look is its own**: the **Aa** button opens the same sheet, and the
  choices are kept on this device for the books read this way. The first
  time, the look is the one that showed when the book opened — the open
  library's, or the default. **Settings → Look and reading → Book appearance** is
  the library's and is left as it was.
- **No annotations, no highlights, no link to a place.** They need a note
  beside the book and a link by its place in the library, and a book
  outside one has neither: those buttons are greyed.
- **Add to library**, in the screen's bar, brings them. It is there
  whenever a library is open and its readers are on (with them off the
  library would not read the book). It asks the folder — the library's own
  folder picker, on the attachments folder to start with, which can also
  make a new one — and copies the book there under its name, or under the
  first free one (`Dune_1.epub`); if the same book is already at that
  name, it is used and nothing is copied again. The place you had reached
  goes with it, so the book opens where you were reading, now in the
  library's pane, and the screen closes. The file you opened is left where
  it is; a copy Android made for the opening is deleted, as it is when the
  screen closes. If the copy fails (no space, a folder that cannot be
  written), a message says so and the screen stays as it was.
- **Convert…**, in the book's **⋯** sheet, is there when a library is
  open: the screen closes and [the question](#converting-a-book-into-notes)
  is asked. With no library open the entry is greyed.

### A comic opened from outside a library

A comic is opened from outside the same way — *Open with*, *Open in*,
`niman <comic>`, a comic dropped on the window — and read the same way:
inside the open library in the note pane, any other on a screen of its
own, with no library needed. It is never offered for conversion, since
its pages are pictures; a comic dropped while a library is open is read
too. Where you left it, and the reading choices made for it (**This
comic** in the look sheet), are kept on this device and told by the
comic's pages, not its path, so another copy opens at the same page. The
look's **All comics** there means the comics read this way, on this
device. There are no annotations or links to a page until **Add to
library** copies it in — under its own name and extension — taking its
place and its choices with it.

### A comic read from a catalog

A catalog that serves a comic **page by page** (Kavita, Komga and the other
servers of OPDS-PSE; see [Books](shelf.md#reading-a-comic-without-downloading-it))
lets you read it without downloading the file. It reads on a screen of its
own, over the app, as a comic opened from outside a library does: in the look
kept on this device for those comics, with the same row, full screen and
pages grid, and **Back** leaves full screen before it leaves the screen.
Where you left it and the choices you made for it are kept on this device,
under the catalog and the comic — not in the library, not synced. With none
kept, it opens at the page the server says you read last.
[In incognito](#reading-in-incognito) nothing of it changes on this device; but
some servers take note by themselves of the pages they are asked for, and Niman
cannot keep them from it.

Nothing that needs a file or a note is there, as for a comic outside a
library: no *Open in default app*, no link to a page, no annotating, no text
recognition (the buttons stay in their place, greyed). **Download** the comic
into the library and it has them all, opening where you were reading online.

## Editing a book's text

An EPUB of a library can be edited, a chapter at a time, as a note is:
**⋮ → Edit text**, or **Edit from here** in the menu of a selected
passage, which opens the chapter with the cursor there.

At the top of the editor:

- **Read | Edit** goes back to the book, at the place you were writing, and
  keeps your changes as a draft on this device.
- **Cancel** leaves the editor too. With nothing changed it leaves at once.
  With changes it asks what becomes of them: **Keep draft and leave**,
  **Discard**, or **Continue editing**. On a phone the **✕** before the
  pill is the Cancel, to keep the bar short. **Esc**, and Back on a phone,
  only leave and keep the draft: they never discard anything.
- **Save** opens the review of the changes first (see
  [below](#saving-into-the-book)); it is greyed while nothing is changed.
- **Previous change** and **Next change** (arrows beside what is said of the
  changes in a wide window, in the toolbar in a narrower one and on a phone,
  where the toolbar scrolls) take the cursor to the paragraph you changed
  before or after the one you are in, and past the last of a chapter into
  the next chapter that has changes, in the book's order, round to the
  first. They are greyed while nothing is changed. If all that is left is
  paragraphs you took out, there is nothing in the text to go to, and the
  editor says so.

- The chapter is the live editor in the books' look. Bold, italic, a
  heading, a quote, undo and redo, find and replace. **Enter** starts a
  new paragraph (in a book a single line break is only a space);
  **Shift+Enter** — on a phone **⋮ → Line break in the paragraph** — a
  line break inside it. **Backspace** at the start of a paragraph joins it
  to the one before. The contents and the previous and next chapter are in
  the editor's ⋮ menu; the contents open as they do in
  [the reader](#the-contents-of-a-book-or-a-pdf).
- What cannot be written back faithfully — a table with merged cells, a
  formula, a picture the book does not have — shows in its place, tinted,
  with a lock that says why, and cannot be changed by typing, pasting,
  replacing or undoing.
- The words you changed are marked in green.
- **Until you save**, your changes are a draft on this device: they
  survive closing the app, are never synced and never go in the library's
  folder. The book shows *N paragraphs to save* with **Continue** and
  **Discard**. If the book changed meanwhile (a sync), the draft is applied
  again where your paragraphs are unchanged, and the rest is kept and shown
  to you — copy it from there — never dropped. Moving or renaming the book
  takes the draft along; deleting the book deletes it.
- A book that cannot be edited keeps the command greyed with the reason:
  protected by DRM, signed by its publisher, a file that cannot be
  rewritten safely, or a book opened from outside any library (**Add to
  library** first).

### Replacing words in the whole book

**Replace in the book** changes a word, or a few, everywhere they are in the
book. It opens from the bar of *Find* in the reader (on a phone, from the top
of its list of hits), on the words you were looking for; with `Ctrl+H` or
`Ctrl+Alt+F` in the reader (`⌥⌘F` on a Mac); and from the editor's **⋮** menu.
It is a panel beside the book, or a page on a phone.

- Every hit in the book is listed, with its chapter and the words around it:
  the ones that go struck through, the ones that come underlined. All are
  ticked. Take the tick off the ones to leave as they are, or use the box
  above the list to tick all or none.
- *Match case* and *Whole word* narrow the search. There is no limit to how
  many hits it finds, as there is in the reader's *Find*.
- It searches the headings, paragraphs, list items, quotes and footnotes, of
  the book as you have edited it, saved or not. **Tables and code are not
  searched.** A footnote keeps its number: only its words are replaced.
- A hit in text that cannot be edited is in the list, greyed, with a lock and
  the reason.
- **Nothing changes until you press *Replace the N chosen*.** Then the new
  words are in your changes, marked as any other, and the editor is open on
  the first one: **Save** shows them in the [review](#saving-into-the-book)
  and writes the book once. In the editor, one undo takes back what was
  replaced in that chapter.
- A replaced word keeps the look of the first letter it replaces: bold stays
  bold. A hit is left as it was, and the app says how many and why, when
  nothing would be left of its paragraph or of a link, or when the words
  cannot be written there.

### Saving into the book

**Save** opens the review first: every paragraph changed in the whole book,
as it was and as it will be, with the words that differ marked. Each has an
**Undo**. Under them it says what else the save does.

- **The book itself is written again.** Only the paragraphs you touched
  change in it: the rest of the chapter, the styles, the fonts, the pictures
  and the other files stay as they were, byte by byte. The new book is
  checked against the old one before it takes its place; if anything is
  wrong, nothing is changed and your draft stays.
- **The book as it was goes to the trash**, once for each save, and can be
  restored from there. With the trash off there is no way back, and the
  review asks you to say so before it saves.
- **Your highlights, annotations and links follow the text**, and so does
  the place you were reading at. Where you changed the words of a highlighted
  passage, the quote in your note becomes the new words, unless you had
  edited that quote yourself. A passage you deleted keeps its highlight in
  the note, and the review lists it: it has no place in the book any more.
  If a note could not be written, the book says so, with **Try again**.
- **A paragraph that cannot be written** into the book is shown with the
  reason and **Go to the paragraph**; the book is saved once it is put
  right. A chapter cannot be left empty, and a footnote can be neither added
  nor removed while the text still cites it.
- **In a library that syncs**, the whole file is sent again. A book edited on
  two devices before they sync is a conflict between two files, as for any
  attachment: the two texts are not merged.

## Editing a book's contents list

The **pencil** at the head of [a book's
contents](#the-contents-of-a-book-or-a-pdf) — **Edit the contents** — changes
the list itself, in a dialog, or on a page of its own on a phone.

- **A tap on a title** changes it where it stands: **Enter** keeps it, **Esc**
  takes it back. An empty title is not kept.
- **The handle** before a title drags the entry, with what is nested in it.
- **Outdent** and **Indent** change how deep it is nested, with what is
  nested in it. They are greyed where the entry can go no further.
- **Remove** takes the entry out. What was nested in it stays, one level up.
- On a phone, and with large text, these are in the **⋮** of the row, with
  **Move up** and **Move down**.
- **Undo** takes the changes back, one at a time.

Under the list:

- **Add an entry here** puts one at the place you are reading, titled as the
  heading there or as the first words of the paragraph, and lets you type
  another title.
- **Find the headings in the text…** lists the headings of every chapter that
  the contents do not have. Take the tick from those you do not want; the
  others go in where they are read, nested as their headings are.

New entries say **From the text** until you save. An entry with a crossed-out
eye is one the book has and readers do not show, because it has no title or
opens nothing: it stays unless you remove it.

**Save to the book** writes the list into the EPUB.

- **Removing an entry does not remove the chapter**, and the order the
  chapters are read in does not change. The text, your highlights, the links
  and your place in the book stay as they are.
- A book may have **two lists**, one for newer readers and one for older
  ones. Both are written and say the same. If they did not, the dialog says
  so, and you can save without changing anything else to make them. A list for
  older readers that is in a file with errors in it is left as it is.
- An entry inside a chapter needs a mark in the text to open at. When there is
  none Niman adds one, which does not show. In a chapter that cannot be marked
  the entry opens at the start, and the dialog says so.
- **The book as it was goes to the trash**, as with every change of a book.
  With the trash off there is no way back, and the dialog says so.
- If the book changed meanwhile, on another device say, nothing is written:
  the dialog says so and goes on from the book as it is now, with what you
  did. Save again.

The pencil is greyed, with the reason, for a book that is protected or signed,
one opened from outside any library, and one whose text is being edited or has
a draft not saved yet. A PDF does not have it.

The [keys](shortcuts.md#keyboard-desktop) do all of it too.

## Converting a book into notes

A book in EPUB is read in the note pane like a note, and it can also
become notes of the library: editable, searchable, linkable, and exportable to another tool.
**Convert…** is in the book's own **⋯** sheet in the reader, in the
tree's menu on an `.epub` row and in the menu of marked rows, in the palette
(*Convert a book…*, which converts the book on screen or the one selected, and
otherwise asks for a file), in *Settings → Import, convert, export* (a book outside
the library), on the row of a
[book opened from outside a library](#a-book-opened-from-outside-a-library),
and it is what dropping a book on the window while a library is open, and
sharing one to Niman on Android, do. The book itself is left where it is.
Converting needs a library: with none open, a message says so. See
[platforms](platforms.md) for what each system offers.

The dialog says what the book will make, and asks two things:

- **One note per chapter** (the default for a book of several) or **one
  note** of the whole book.
- **Into** which folder: the one the book is in, when it is in the library,
  otherwise the top of the library; any other can be picked.

**One note per chapter** makes a folder named after the book (`Dune`, or
`Dune 2` when that is taken):

- **The chapters.** Each one is a note named after its entry in the
  book's contents, numbered so the tree lists them in reading order:
  `01 Arrakis.md`, `02 Muad'Dib.md`. A chapter's own sections stay
  headings inside its note.
- **Parts.** A book in parts gets a folder a part, its chapters in it:
  `02 Book Two/03 The Storm.md`. A part's own page — its title, an
  epigraph — is the folder's first note, `00 Book Two.md`. A part that is
  one long file with its chapters inside it is split at the chapters all
  the same.
- **The opening.** What comes before the first chapter (a title page, a
  dedication) is a note of its own, `00 Front matter.md`.
- **`index.md`.** It carries the book's details as frontmatter (title,
  author, language, publisher, date, ISBN, series, description, subjects
  as tags, cover), then the cover and the contents as links to the notes.
  These are the keys a folder's [EPUB export](export.md) reads, so the
  folder exports back to a book with its metadata.
- **Pictures.** They are copied into the book folder's attachments folder
  (`assets`), each picture once, and the notes point at them there:
  the folder can be moved, and exports back as a book, with its pictures.
- **Links within the book.** They point at the note they land in, at its
  heading when they land on one; links to the web stay as they were.

**One note** is the whole book in a single note beside the folder's
others, its pictures in the library's attachments folder.

The conversion runs in the background. A progress dialog shows each
picture and note being written, and **Cancel** stops it with nothing left
in the library. When it is done, the tree shows the new folder and
`index.md` opens (or the one note does). The book itself stays where it
was; a shared book's copy is deleted.

**Not converted:**

- a book whose text is protected (DRM), which says so;
- a file that is not an EPUB;
- a book that would expand past what the app can take in, refused before
  it is unpacked, as a Notion export is — or whose text is in a single
  file of more than 32 MiB (a novel's is about one), which a phone could
  not hold once read.

Formulas come in as TeX where the book draws them as images with their
TeX attached. Formulas written as MathML alone are left out, as the
reader leaves them out.

## Converting a web page into a note

A web page saved as a file — `.html`, `.htm` or `.xhtml`, what a
browser's *Save page as* writes — can become a note of the library:
editable, searchable, linkable. **Convert…** is in the tree's
menu on such a row and in the menu of marked rows, in the palette
(*Convert a web page…*, which converts the page on screen or the one
selected, and otherwise asks for a file), in *Settings → Import, convert, export*
(**Convert a web page…**, for a file outside the library), and it is what
the **Convert** choice of a [drop on the window](#dropping-files-on-the-window)
does, and what sharing a page to Niman, or opening it with Niman, does
on Android.

The dialog names the file and asks what it becomes — **Markdown note** (the
default), **EPUB** or **PDF**, see
[A web page as an EPUB or a PDF](#a-web-page-as-an-epub-or-a-pdf) — and, for
a note, **Into** which folder — the one the page is in, when it is in the
library, otherwise the top of the library; any other can be picked — and,
for a page that is a [book](#a-page-that-is-a-book), how to cut it. The note is named after
the page's title — the article's own, without the site's name a `<title>`
often adds; with no article, the `<title>`, else the page's `og:title`,
else its first heading, else the file's name — and numbered like any new
note when that name is taken.

What the note holds:

- **The article, not the page.** As [web capture](web-capture.md) does, it
  keeps the article and leaves the menus, the banners and the footer out.
  A page where none can be told — a list, a table, a page of a few
  lines — is kept whole instead, everything between its `<body>` tags.
- **Frontmatter.** `source` is the page's own address, when it says one
  (its canonical link, else `og:url`); `imported` is the day of the
  conversion; `author` is there when the page names one (its author
  `<meta>` or a link marked as the author's). The title is the note's
  first heading.
- **Pictures.** A picture beside the file (a browser's `Page_files`
  folder) is copied into the library's attachments folder; one that is
  on the web is downloaded there; one written into the page itself
  (`data:`) is decoded and written there. Each picture is kept once, named
  by what it is, the way a pasted picture is, and the note shows it like
  any attachment. A picture that cannot be had keeps its web address; a
  local one that is missing is left out.
- **Links.** A link to the web stays as it is. A link to another local
  file stays as it was written — unless the page is converted as part of a
  [folder](#importing-a-folder), where a link to another page of the folder
  points at the note it became. A link inside the page (`#section`)
  points at the heading it lands in. A `javascript:` link, and the like,
  is text, not a link.

The conversion runs in the background, with a progress dialog and
**Cancel**, which leaves the library as it was. When it is done, the tree
shows the note's folder and the note opens. The page itself stays where it
was; a shared page's copy is deleted.

**Not converted:**

- a file of more than 32 MiB;
- a page whose text encoding Niman cannot read — it reads UTF-8,
  UTF-16, ASCII, Latin-1 and Windows-1252, told by the file's byte-order
  mark or its `<meta charset>` — which says so;
- a file that cannot be read.

The limits on pictures are the web capture's: at most 60 downloaded for a
page, each under 15 MB; the ones past it keep their web address.

### A web page as an EPUB or a PDF

Choose **EPUB** or **PDF** in the dialog and the page becomes that file
instead of a note — no note is left in the library. The page is converted as
above, but in memory, and the note it made is
made as a note's own [EPUB or PDF](export.md#what-each-format-is) is: the same page,
the same paper (**Settings → Import, convert, export**), the same browser engine for the PDF —
and, on a desktop with none, the same warning that the pages would be a
picture — and the same working dialog with its stop.

Nothing is written but the finished file: the pictures, the note and the EPUB are
made in memory. Only a PDF printed by a browser engine or by the system's web
view needs more, because those read a page from a file and write a file: one page,
with its pictures inside it, and the PDF are then in a folder of the system's
temporary files, removed when the export ends, whether it was written, stopped or
failed. A PDF whose pages are drawn as pictures needs neither.

- **Where it goes** is asked in the same dialog, as for any
  [conversion](export.md#where-it-goes): **Outside the app**, with the
  system's save dialog, **Into the library**, in a folder you pick — the
  page's own folder to start with — under the first free name (`Dune
  review.epub`, then `Dune review_1.epub`), or **Beside the originals**.
- **A page that is a book** is not cut into notes for a file: it is one
  note, and the EPUB takes its chapters from the note's headings, as for
  [a note](export.md#what-each-format-is). The choice of how to cut it is not
  asked.
- **Several pages** dropped at once are each converted in turn, in one run
  with one progress: into the library folder you pick, or, outside the app,
  into a folder picked once — straight into it, with no folder made for them,
  and over nothing that is there. **Stop** keeps the ones finished and starts
  no more; the report lists the ones that failed, with **Retry**.

### A page that is a book

A long page that is a book — a fanfiction downloaded from the Archive of
Our Own, a novel saved from another site — becomes a folder of notes, as
an [EPUB](#converting-a-book-into-notes) does. Niman reads the page before
it asks, and for a book the dialog names it, its authors and the chapters
it found, and asks:

- **One note per chapter** (the default for a book of several) or **one
  note** of the whole book;
- **Into** which folder, as for any page.

A page is a book when it is an **AO3 download**, which Niman knows by its
shape (the preface, the chapters and the link to the work on the
Archive), or when **its headings say so**: the shallowest heading level
that occurs at least three times sets off the chapters, the page has at
least 20,000 characters of text, and the chapters are long — the median
one at least 2,000 characters — so that a long article with a few short
sections stays an article. Any other page is converted as a page, as
above. The page is taken whole, not reduced to its article: the preface
with the work's details would not survive it. A line ended by a `<br>` is a
paragraph of its own, as an AO3 download writes them.

**One note per chapter** makes a folder named after the book (`The Cure`,
or `The Cure 2` when that is taken):

- **The chapters.** One note a chapter, in reading order, numbered:
  `01 Chapter 1.md`. A chapter whose heading has a title of its own after
  the number is named after it — `Chapter 3: The Storm` is
  `03 The Storm.md` — and its note starts with the heading whole. What
  comes before the first chapter (other than an AO3 work's preface) is
  `00 Front matter.md`. A chapter's sections stay headings inside it.
- **`index.md`.** The book's details as frontmatter, the title, the
  authors, and the contents as links to the notes. A page with no
  profile says its title, author, language and the address it was saved
  from (`source`), and `imported`, the day of the conversion. The
  frontmatter uses the keys a folder's [EPUB export](export.md) reads
  (`title`, `author`, `language`, `published`, `series`, `series_index`,
  `description`, `tags`), so the folder exports back to a book.
- **Pictures** beside the page, on the web or written into it are kept as
  for a page, in the book folder's attachments folder (`assets`), and the
  notes point at them there.
- **Links within the book** point at the note they land in, at the
  nearest heading above where they land; links to the web stay.

**One note** is the whole book in a single note beside the folder's
others, its details in its frontmatter and its chapters under their own
`##` headings, its pictures in the library's attachments folder.

**An AO3 work** says all about itself, and the notes keep it:

- The frontmatter of `index.md` (and of the one note) has `title`;
  `author`, a list; `language`; `published`; `series` and `series_index`
  when the work is in one; `description`, the summary as plain text;
  `tags`, the Additional Tags; `source`, the work's address;
  `imported`; the lists `fandom`, `rating`, `warnings`, `category`,
  `relationships` and `characters`; and, when they are given,
  `completed` and `words`. A work in progress gets new chapters:
  `imported` says whether to download it again.
- The body of `index.md` is the summary and the work's notes, quoted, and
  the works related to it, then the contents.
- A chapter's own notes are quoted at the top of its note, its end notes
  at the bottom, and the line "See the end of the chapter for notes" is
  dropped: the notes are where it points. The work's end notes close the
  last chapter.
- A work of one chapter has no chapter heading: its folder holds one note,
  and **One note** is the default.
- Left out: the "Preface" and "Afterword" headings the Archive adds, the
  link to the work and the invitation to comment, the list of tags (it is
  the frontmatter), and an empty list of works inspired by this one.

A drop or a share of several pages at once converts each as a page, and
asks nothing about books: convert a book on its own to cut it into
chapters.

## Importing a folder

A folder outside the library — a site saved for offline reading, another
app's HTML export, a pile of Markdown — becomes a folder of notes. It starts
from a **drop on the window** (Linux, Windows and macOS; see
[Dropping files on the window](#dropping-files-on-the-window)) and from
*Settings → Import, convert, export → Import a folder*, which picks the folder on every
platform ([platforms](platforms.md) says how on Android
and iOS). The offer names the folder and says what it will make — "its
Markdown files (12) are copied and its web pages (30) converted into
notes" — and nothing is touched until you accept. The folder you chose is
left exactly as it was.

What comes in lands in a new folder of the library named after the one
chosen (`Site`, or `Site 2` when that is taken), with the layout it had:

- **Markdown files** (`.md`, `.markdown`) are copied as they are, but for
  their links to a page (next but one).
- **Web pages** (`.html`, `.htm`, `.xhtml`) are each converted into a note,
  as [a page converted on its own](#converting-a-web-page-into-a-note) is:
  the article, else the whole body; its frontmatter, its pictures and its
  links as described there. The note is named after the page's **file**, not
  its title — `site/a/b.html` is `a/b.md` — so the links between pages map
  one to one and two pages never take one name. A page whose note would
  take a name already taken in its folder (`b.html` beside `b.md`, or beside
  `b.htm`) is numbered, `b_2.md`; the Markdown file keeps its own. A page
  that is a book is converted as a page here, not cut into chapters.
- **Links between the files** are rewritten to the notes they became: from a
  page or from a Markdown file, a relative link to another page of the
  folder — `../x.html`, `x.html#section`, `./x.html`, written with
  `%20` or a backslash, with a query, or to a folder whose `index.html` it
  is — points at the note, relative to the note it is in, and at its
  **heading** when it ends in `#id` (the heading the `id` is under; a link
  to an `id` the page does not have goes to the note). They are Markdown
  links whatever the library's link type, which decides only how a picture
  is embedded. A link to the web, and a link to a file that is not imported
  (a PDF, a picture, a stylesheet), stays as it was written. A link inside
  a Markdown file to another Markdown file is already right and is left
  alone.
- **Pictures.** The pictures a page shows — those beside it (a browser's
  `<Page>_files` folder), written into it (`data:`) and on the web — are
  kept as for a single page, in the library's attachments folder, each once
  by what it is, whichever pages show it. Web pictures are downloaded under
  the web capture's limits (each under 15 MB, at most 60 for a page) and
  500 for the whole import; the ones past them keep their web address. A
  picture a Markdown file shows is not copied.
- **Not imported:** the browser's `<Page>_files` folders (a page's own
  files: its frames and its ads are not notes), stylesheets, scripts and
  every other file, and hidden folders such as `.git` or `.obsidian`.

The import runs in the background with a progress dialog (files done of the
total) and **Cancel**, which leaves the library as it was: everything is
written aside and moved in at the end. When it is done, the tree shows the
new folder. A page that cannot be read or converted — a text encoding Niman
does not read, a file over 32 MiB — is left out, and the message says how
many files were; the links to it stay as they were written.

A folder far beyond what a notes app should hold — more than 100 000
notes and pages, more than 1 GiB of them, or more than a million entries to
look through — is refused before anything is converted.

## Importing a Notion export

Notion's **Export → Markdown & CSV** downloads a zip of pages. *Settings
→ Import, convert, export → Import Notion export* picks that zip, and so does sharing
it to Niman on Android or dropping it on the window on the desktop. The
pages land in a new folder of the library named after the export: the
page id goes from every name (`Roadmap 4a1b…​.md` is `Roadmap.md`), each
page keeps its children in a folder of its own, and the links between
pages are rewritten to the names they now have — so the result is a
browsable, linked part of the library, not a pile of renamed files.
Images and other attachments come along. What Notion exports for itself
does not: the `.csv` of a database view, and hidden folders. The zip
itself stays where it was (a share's copy is deleted with the share). An
export that would expand past what the app can take in — a zip bomb, or a
workspace far larger than a notes app should hold — is refused before it
is unpacked, rather than taking the app down with it.

## An Obsidian vault

A vault is **opened, not imported**: pick the vault folder when opening a
library, and Obsidian's syntax reads the same way there — `[[wikilinks]]`
with `|aliases`, `[[folder/note]]` paths, `![[image.png]]` embeds finding
their attachment by bare name, frontmatter, `#tags`. The vault's hidden
folders (`.obsidian/`, `.trash/`) stay out of the tree, and everything
else in it that is not Markdown is kept as a file.

## Folders, quick note, list notes, voice notes

- Notes live in plain folders inside the library.
- **Quick note:** one tap target for scratch text. On a phone it is not a
  place of the bar, or under More, unless you put it there ([Settings →
  Navigation](settings.md#navigation)): it opens from **New**, the launcher shortcut,
  the widget and the command, as a page that Back leaves. Defaults to
  `Quick note.md` at the library root; `quickNotePath` overrides it, and
  the note its **create** button makes goes where
  [new notes go](#where-new-notes-and-folders-go). Text
  shared into Niman from another app lands at its end
  ([platforms](platforms.md)), and the note opens. With Quick note switched
  off in [Features](features.md), shared text becomes a new note instead.
- **List notes:** created under `listNoteFolder` (default `Lists`) and
  shown as a checklist: tick, nest, drag, edit, delete, add. A list note
  can be turned into a **shopping list** (a quantity per item) from its
  ⋮ menu, and back. See [list notes](lists.md).
- **Voice notes:** made with **Voice note** in the phone's **New** sheet, or
  **New voice note here** in a folder's right-click menu; a note with
  `type: audio` frontmatter shows a chat
  instead of the editor — vocals on the left, written notes on the
  right. Record (or attach) appends a vocal; clips are plain audio
  files under the attachments folder
  (`attachmentsFolder`, default `assets`), content-addressed like images
  and linked in the library's link format (`![[…]]` for wikilink
  libraries, `![](…)` for Markdown ones), so they travel with the
  library. Each vocal carries a title and a description: the `> …`
  blockquote lines right above its embed are the title, the ones right
  under it the description (a quote run sitting between two vocals stays
  the description of the upper one). A vocal without a title reads as
  `Recording 1`, `Recording 2`, … Each vocal bubble has a round
  play/pause button, a progress track you can tap or drag to seek, and
  the elapsed and total time (WAV lengths are read from the file before
  playing; other formats show theirs once played). A WAV clip — what the
  app records — shows its **waveform** (#1478) in place of the plain track:
  bars as loud as the clip is along its length, the part played in the
  accent colour, tapped or dragged to seek; the other formats keep the plain
  track, for the app has no decoder for them on every platform. The chip at
  the middle of the time row is the **playback speed**: each tap goes to the
  next of 1×, 1.25×, 1.5×, 2×, 0.5×, 0.75×, for every clip of the note, the
  one playing included, until the note is closed. **Trim** (#1478), in the
  ⋮ menu, cuts a WAV clip to the stretch you pick: two handles over its
  waveform, then **Save as a copy** adds the trimmed clip to the note right
  under the original, or **Replace the original** (offered when the library
  keeps a trash) writes it under the original's name — the clip in the note
  stays — with the old one in the trash under its own name; the player and the
  waveform show the new clip. The samples are copied, not re-encoded. Another
  format has the entry greyed, saying why: the app cuts WAV, the format it
  records. Its ⋮ menu — also
  opened by a long press or a right click — edits the title and the
  description, copies the description (a transcript or a hand-written
  comment) to the clipboard, renames the audio file (updating its link)
  and deletes the vocal. Written notes are sent from the field at the
  bottom as
  plain lines (right bubbles); tap one to edit it, long-press or
  right-click it to delete it. The round button beside the field is the
  microphone while the field is empty and becomes send as soon as you
  type; the paperclip inside the field attaches an audio file. The
  microphone is the messengers' too: **hold** it and the recording starts
  under the finger, **slide up** past a thumb's width to lock it so the
  finger can go free — the bar shows the lock — and let go before that to
  stop and save, the way a hold is sent; the bar says *Slide up to lock*
  while the hold is live, and keeps the lock showing once the finger is
  off. Let go before the microphone is ready (the first recording can take
  a moment, and Android may ask for the permission mid-hold) and the
  recording is thrown away as soon as it starts: nothing was said. A
  **tap** keeps the start/stop toggle it always had. While
  recording, the field shows a red bar with the elapsed time, a pause
  button (the clock holds and the dot breathes until you resume) and a
  discard button, and the round button stops and saves; the bar reads
  `Saving…` until the new vocal is in the note, and the chat comes to it
  as it lands — the new bubble is brought into view, so its play button
  and ⋮ menu are in reach at once (a scroll you make yourself is left
  alone). Recording
  writes WAV (PCM 16-bit: playable on Android, Linux and Windows with no
  extra codec); attaching keeps the file's own format (`.mp3`, `.m4a`,
  `.ogg`, `.opus`, `.aac`, `.flac`, …). On Linux recording needs
  `pulseaudio-utils` and `ffmpeg` installed.
- **Slide notes:** a note with `type: slides` frontmatter is a deck: one
  slide per `---`, speaker notes after `Note:`, presented full screen
  (`F5`) or in the presenter view, and exported as a PDF of 16:9 slides.
  See [slide notes](slides.md).
- **Kanban boards:** a note with `type: kanban` frontmatter is a board: a
  `##` heading per column, a list item per card. See
  [kanban boards](kanban.md).
- **Whiteboards:** not a note but a `.canvas` file: cards, groups and arrows on
  a free surface. See [whiteboards](whiteboard.md).
- **Templates:** live under `templateFolder` (default `Templates`).
  See [templates](templates.md).

## Transcribing a voice note

Transcription is one of the [Features](features.md), and needs Audio notes: switched off, there is no *Transcribe*, and no model is downloaded.

A recording can be written down on the device, with nothing uploaded:
open the vocal's ⋮ menu (a long press or a right click) and pick
**Transcribe**. Whisper runs locally, and the text is written into the
vocal's **description** — the `> ` lines right after its embed. An empty
description is filled; over one already there, you choose first whether to
**replace** it or **add below**, and the snackbar's **Undo** puts the
previous description back. The transcript is **one line a segment, a blank
line between them, each stamped with where it starts** (`[1:05] Words said.`, `[1:02:05]` in a long
clip) (#1477): a tap on a line plays the clip from there (starting it, or
resuming it), and the line being played is marked while it plays. The times
are ordinary text in the description, kept and synced with it, so they can be
edited or deleted by hand; a description from before, or one with no stamp,
is shown as the text it is. Transcription runs in a queue, one recording at
a time, and each bubble shows its progress; closing the note does not stop
it, and the text lands when a view of the note takes it.
**Save the transcript as a note** (#1477), in the clip's ⋮ menu, writes
`<audio note> - Transcript.md` beside the audio note: the clip embedded at
its top, then the timed lines, each a paragraph of its own. The clip's
description gains a link to that note. It is a copy — it is not kept in
step with the description, and playing from its lines is not offered. If the
note is already there you are asked before it is replaced; it is never
written over silently.

The first time, Niman asks which **model** to use and downloads it once.
The models stay in the app's storage on this device — never in the library,
never synced. **Settings → Transcription** holds the model and
the **language** spoken in your recordings (naming it beats letting whisper
detect it, and *Same as the app* follows the app's language). Tiny, base,
small, medium and large are offered, from fastest-and-least-accurate to
most-accurate-and-hungry, and a downloaded model can be deleted there to
free its space. A phone does not offer large, and marks medium as slow
there.

A WAV recording transcribes on every platform. A recording in another
format (m4a, mp3, AAC…) transcribes on Android and on a Mac (a clip is
converted first) but not on Linux and Windows, where the menu says so under
**Transcribe**; convert it to WAV with a tool of your own first.

## Exporting

A note, a folder or the whole library can be written out as plain files:
Markdown, or HTML pages that need nothing else to open. See
[export](export.md).
