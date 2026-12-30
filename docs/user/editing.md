# Editing

## Editors

Each library writes in one editor (`editorKind`, kept per library on
each device): `source` (default) or `wysiwyg`. The settings
screen can offer source, WYSIWYG, or both (`enabledEditors`); the note's
status row switches only when both are enabled.

A library the device opens for the first time takes its two from the
welcome's Markdown question (#266): *Never* starts in `wysiwyg` with the
source not offered, *A little* starts in `wysiwyg` with both, *All the
time* (or a skipped question) is the `source` default above. Settings →
Editor changes either whenever, and the answer is never applied twice.

Both are one surface, Niman's own, in two modes: the note's text is the
same Markdown either way, and only how it is drawn differs. The read view
(the preview) is the same engine again, with nothing to edit.

- **Source editor**: the Markdown as written, with Niman's incremental
  tokenizer for highlighting. Line numbers and indent width (2–8, default
  2) are per-library settings.
- **Source editor font**: the source pane is set in a **monospace** face —
  `monospace`, with `Consolas` / `DejaVu Sans Mono` / `Roboto Mono` as
  fallbacks — because the source is read as text: its markers, its indents and
  its columns. **Settings → Editor → Source editor font** offers **Monospace**
  (the default), **Sans serif** and **Serif** (`sourceFont`); the read view and
  `live` keep the note's own face whatever is chosen, so switching panes never
  changes the note's face. The line numbers use the same face at the same size,
  dimmed, and the gutter measures a digit in it, so they line up with the
  characters they count whichever face is chosen.
- **Editing, in both modes**: Enter carries a list on, **Tab and Shift+Tab
  indent and outdent** (the note keeps the focus; on a list item they nest
  and un-nest it, see *Indenting a list item* below), PageUp/PageDown page, and
  on a phone a **long press selects a word**, with handles to adjust it and a
  toolbar to cut, copy, paste or select all; a **magnifier** follows the
  finger while it drags a handle, or a long press on to more words, so the
  character under it can be seen (Android and iOS); on an iPhone, holding
  the space bar turns the keyboard into a trackpad, with a **floating
  caret** that moves the caret over the text, and Android's keyboard moves
  the caret the same way with a swipe on its space bar. Both have the find and replace
  bar, the spelling underline and its panel, the context menu, Ctrl+click on
  links, folding, typewriter mode and Zen.
- **WYSIWYG editor** (called *live* elsewhere in this guide, as in *live
  mode*): the note drawn as it reads — the Markdown stays the
  note's text, and only where the caret is does it show as written. Headings
  are set at their size; bold, italic,
  strikethrough, `==highlight==`, underline (`<u>`) and superscript (`<sup>`) are drawn as
  such, and so is a format inside another (`<u>**x**</u>` is bold and
  underlined); a wikilink with an alias, `[[note|alias]]`, shows its alias,
  coloured and underlined, as the read view does; list items get their bullet, number or checkbox — a click or a
  tap on the checkbox ticks it, one undo step, without moving the caret (in
  the read view too, where the tick is saved like any edit). With **Tick
  nested checkboxes** on (Settings → Editor, per library, on by default),
  ticking an item also ticks the tasks nested under it, at any depth, as the
  same undo step; clearing the parent leaves the children as they are. A
  sublist is one column in per level, as the read view draws it, and a
  line that goes on an item — its wrapped rows, and the lines written
  under it, a paragraph, a code block, a quote, a table or HTML after a blank
  line too — starts under the item's text, and a numbered list goes on
  counting past an item's paragraphs and sublists; inline code is monospace,
  as in the read view. On the caret's line the marks
  are written out and the text stays where it was: marks wider than their
  column, like a task's `- [ ] ` or a `10. `, hang into the margin
  instead. A quote gets its bar — a callout its box, icon and title — and what is inside it — a heading, a
  list, a code block — is drawn as it is outside; `---` a rule; a code
  block (and an HTML block) its box, in monospace, the code coloured by the
  language its fence names; a table its grid, which stays a grid while
  you write in it, as Obsidian's does: only the word the caret is in
  shows its marks, the delimiter row never shows, the caret goes from
  cell to cell rather than onto the pipes, and Backspace or Delete stop at
  the cell's edge. Footnote and link definitions take no room
  where they are written: the note ends with its footnotes, as in the read
  view, and a tap on one puts the caret in its definition. A footnote
  holds the lines that follow its own without a blank line, and the lines
  indented four spaces under it, blank lines between them included — more
  paragraphs, a list, code. The read view is
  the same page: a blank line is as tall in both, and flipping between
  them leaves the text where it was. Columns, bullets,
  checkboxes and numbers grow with the note text size. Display formulas (`$$…$$`) and inline ones
  (`$…$`) are typeset — a `$` touching a number from outside is a
  currency sign, not a formula's edge (`20$ + 0,10$/Kg`, `$5 and $10`),
  and `\$` is always a dollar — and
  images and `![[embeds]]` are drawn under their line. Put the caret in a word
  and its syntax appears; put it in a formula block and the block's source
  appears — so everything stays editable as text.
- **Any size**: every mode opens a note of any size, novel-length ones
  included; the note is scanned as it is drawn rather than converted up
  front, so there is no wait to open it and no cap on any surface.

### Open notes and tabs

On the desktop the notes you have open are tabs in the title bar,
starting where the file tree ends.

On a wide window the tree, the notes and the side panel are each a
rounded island on the color of the title bar and the rail, with a thin
margin of it around and between them; the margin between two islands is
what drags to make one wider. Split panes share one island, divided by
their own line. The left island holds the column of the place on screen —
the notes' tree, the task views, the journal's month, the Books', the search
— and is the same island whichever it is. A phone keeps its screens edge to edge, turned to
landscape as well: it is the same layout with more width for the note.

A name too long for its room — a tree row, a tab, the window title, or
the phone's note bar — does not stop at an ellipsis: it scrolls itself to
reveal the rest, rests a moment, and comes back. A system set to reduce
motion keeps the ellipsis instead.

- **A click** on a note in the tree shows it in the tab you are on. A
  note that is already open is shown in its tab rather than opened twice.
  A **double click** opens it alongside instead, and the note the first
  click replaced comes back in its tab. A note that leaves its tab is
  remembered where it was left: it opens again at the same place,
  whichever way it comes back (a click, back, the palette), and after a
  restart. The place is the line at the top of the view you were in, the
  editor or the preview, so another window width, text size or note
  column lands on the same line. Renaming or moving an open note keeps its tab, its place and
  its undo.
- **A middle click** on a note in the tree, or the tree's right-click **Open
  in new tab**, opens a note alongside. `Ctrl+click` selects the row
  ([organization](organization.md#the-tree)).
- **The + after the tabs** opens a **new tab** with no note in it, and
  the launcher in its place: **New note**, **New from template**,
  **Today's journal** (with the [Journal](journal.md) feature on), **Go to
  note**, and the notes you looked at last. The note you open next —
  from the launcher, the tree, the search or a link — fills that tab. A
  pane holds one new tab: **+** again shows the one it has, and a new
  tab dragged to a pane that has one stays where it is. A pane with
  nothing open shows the same launcher. On a tablet the system Back
  closes a new tab as it closes a note's.
- **Switching** is by the tab, by `Ctrl+Tab` / `Ctrl+Shift+Tab`, or by
  the **▾** list, which shows every tab with its folder when the row is
  too full. With Home or Todo pinned over the notes, `Ctrl+Tab` goes on
  to the first note tab (`Ctrl+Shift+Tab` to the last), and `Ctrl+W`
  closes the pinned page, not a note under it. A row too full to fit
  scrolls: with the mouse wheel over it, or by swiping along it with a
  finger; a thin bar under it shows where you are.
- **Back and forward** go through the notes you looked at, in the order
  you looked at them, as a browser goes through pages: the mouse's side
  buttons, `Alt+←` / `Alt+→` (`⌘[` / `⌘]` on a Mac; remappable, and in the
  palette), or — on a tablet — the arrows at the start of the tab row. One
  history for the window, whichever pane showed the note. A note you
  closed since opens again in the place of the tab you are on, at the line
  where you left it, and adds no tab; one deleted since is skipped. From
  a new tab, or a pane with nothing open, Back first shows the note you
  just left. On a page inside [Books](shelf.md#a-books-page) Back first
  goes up to the library's books.
- **Dragging a tab** along its row reorders it; a line shows where it
  will land. A finger holds the tab a moment first, so a swipe along the
  row scrolls it instead. Dropped on the other pane's row or body it moves there,
  keeping everything, undo included. With the window not split, dropping
  it on a pane's right or bottom quarter splits the window with that tab
  — the shaded half shows what you are about to get.
- **Closing** is by the tab's **×**, a middle click, or `Ctrl+W`. The tab
  to the right takes its place. A tab's right-click menu also closes the
  **others**, those **to the right**, or **all** of the pane's.
- **Reopening.** A tab closed by mistake comes back: **Reopen closed tab**
  in the tab's menu and in the command palette brings back the last one
  closed, in the pane it was in and where the note was left (caret and
  scroll), and each further use the one before it. The last twenty are
  kept, and survive a restart. A note that is gone from disk since is
  skipped, and so is one open again by another way. A tab closed because
  its note was deleted is not kept, nor one the phone closed to stay
  within its open notes. Its key is `Ctrl/⌘+Shift+T`, the browsers' own
  (typewriter mode had it and has `Ctrl/⌘+Shift+Y` now; a key you gave to
  another command stays yours, and so does the one you gave typewriter
  mode). On a phone, where the tabs are the
  open-notes switcher, the palette's command does the same.
- **The tab's note.** The same menu has **Reveal in tree** and, after it,
  everything the tree row's menu does to a note, from the same list (#1454):
  **Pin**, **History**, **Convert…**, **Show in file manager**, **Open in
  default app**, **Copy path** (the library path), **Copy as wikilink**
  (`[[Name]]`, in the shortest form that names the note alone, as the `[[`
  suggester writes it), **Rename…**, **Move…**, **Duplicate** and **Delete**,
  and the others a note of its kind has there (a quick note, a pin to the
  home screen, the text of a scan). What the tree's menu makes new beside
  the row, and its *Open in new tab* and *Open to the side*, are not in the
  tab's: the tab is the open note (#712, #1451).
- **An orange dot** in place of the **×** means the note has edits not
  written yet. They are written a moment later, as always.

**Two panes.** The window splits in two, and each half holds its own
tabs.

- **To split,** use `Ctrl+\` (right, with the note on screen), a tab's
  right-click **Split right** / **Split down**, or the tree's
  right-click **Open to the side**.
- **Splitting with a tab** moves that tab into the new pane. A pane with
  only that tab keeps it, and the new pane opens empty for the next note.
- **Split right,** the title bar's row of tabs divides exactly where the
  panes do. **Split down,** the lower pane carries its tabs at its top.
- **Focus.** A click inside a pane gives it the focus: the tree opens
  there, and the tree shows that pane's note.
- **Moving.** A tab's **Move to the other pane** moves it, keeping
  everything, undo included; so does dragging it onto the other pane.
- **Unsplitting.** Closing a pane's last tab puts the window back
  together, and the divider drags.
- **One place per note.** A note is open in one place only: opening it
  again takes you to the pane and tab it is in.

**The side panel.** On a wide window a panel on the right shows the note's **Outline**, its **Tags**, its **Links**, its
**Tasks**, its **Spelling** or its
**History**, one at a time, switched by a rail of icons on its right edge
(a tooltip names each pane). The rail shows every pane at once, at any
width of the panel, and takes about 40 px of it; the panel's header keeps
the pane's name and the **×**. The panel shown over the note on a narrower
window, and on a tablet, has the same rail.

- **Outline** lists the headings, and a click takes the caret to one.
- **Tags** lists the note's tags; a click lists the other notes with
  that tag, which open from there.
- **Links** lists the notes that link to this one, each with the line it
  says the link on, and opens one on a click (see
  [links](links.md#links-to-this-note)).
- **Tasks** lists the tasks that link this note, open ones by due date and
  Done folded, and ticks, opens or adds one (see
  [tasks](tasks.md#tasks-for-this-note)). It is there while the Todo feature
  is on.
- **Spelling** lists the note's misspellings, each with its suggestions
  (see [Spellcheck](#spellcheck)).
- **History** lists the kept versions, newest first, and opens the
  history screen to compare or restore.

It follows the note in the focused pane, and changes as the note is
edited. The panel's button in the note's row, its **×**, or
`Ctrl+Shift+B` shows and hides it. Whether it is open, and which of the
panes it shows, is remembered with the tabs. The note's **⋮** menu has
Outline, Tags, Links to this note and Tasks for this note too: they open the
panel where it docks, and a sheet on a phone. On a wide window the status
row also counts the notes and the open tasks that link the note — two small
icons with a number each, before the word count — and a click on one opens
its pane. Wherever the wide layout can show the
panel — beside the note, or over it on a narrower window — the note's
outline and its spelling review live there, and the row under the note
leaves both their buttons out; a phone keeps them, and there they open
the outline and the spelling review as sheets.

With 1000 px or more the panel docks beside the note. On a narrower wide
window — half of a 1080p screen, say — the button stays in its place in
the note's row and the panel opens **over the note** instead, on the
right edge, under the note's row of buttons, the note below it under a
scrim and not moving or resizing. The row, and so the panel's button,
stays where it was, filled while the panel is open; that button,
`Ctrl+Shift+B`, the **Side panel** command of the palette, the panel's
**×**, `Esc` or a click outside it shut it, and so does opening a note
from its Tags or Links pane. It is not
remembered: the window starts, and is resized, with the panel shut over
the note, while the docked state you left (open or shut) comes back as
soon as the window has room again.

While a PDF, a book or a comic is on screen in a window with one pane, the
side panel gives its column to the reader's own panel (the contents or the
pages): the side panel's button and `Ctrl+Shift+B` show and hide that one,
and the button is greyed for a file that has neither. The panes that are not
about a note, such as the journal's calendar, open as a page or a sheet
meanwhile. The side panel is back, as you left it, with the next note. With
the window split, the side panel stays as it is. A
[whiteboard](whiteboard.md) and a [project](projects.md)'s own pages (its
Overview and timeline, the Manuscript, a calendar) open with the panel shut in a
window with one pane, to have the room: the button and the shortcut open it
there, and the next note, or the page's own Markdown, has it as you left it. See
[the reader's panel](organization.md#the-contents-of-a-book-or-a-pdf).

Each tab keeps its own way of showing its note: the source editor or the
WYSIWYG one, the preview or not. A note opens in the editor the library
last used on this device (`editorKind`); **Settings → Editor** has a
switch for **Markdown source** and one for **WYSIWYG**, to offer both or
only one (the last one on cannot be switched off). The last few tabs you looked at keep everything
behind them, undo included. Older ones come back to where you left them
(caret, selection, scroll), and their undo history comes back too as long
as the note is the same as when you left it (see *Undo and redo*). A very
long note keeps its editor only while it is on screen.

**On a phone** (upright or turned: one note on one screen, never panes or
tabs) the notes you open stay open after you go back to the
tree. The note bar and the Notes bar show how many there are. Tapping
that count opens the list of open notes: the one on screen is marked,
and each note has its folder, the orange dot while it has unsaved
edits, and a close. From the list you can switch to a note, close one
(the next open note takes its place, or the tree once none are left),
close them all, or start a new note. Each note comes back where you
left it, and the notes left open are still in the list after the app
restarts.

Selecting a folder in the tree leaves the note on screen, and the tree
follows the tab you pick. Renaming or moving a note, or a folder with
open notes in it, carries their tabs along, and deleting closes them.
The tabs are remembered per library on this device: opening the library
again brings them back, and a phone never inherits a desktop's tabs.

### Readable line length

A note's text keeps to a centred column instead of running the full
width of the window: on a wide screen a line of prose stays a line you
can read. It is on by default, and **Settings → Editor** turns it off
(*Readable line length*) or sets how wide the text runs
(*Column width*, 100% unless changed, anything from 70% to 200% in steps
of 5%). 100% is 700 px, about 80 characters of prose at the default text
size.

The same column holds in both editors and in the preview, so switching
editors does not move the text sideways. The source editor's row
numbers sit in the margin, just left of the text. The toolbar, the find
bar and the status row keep to the column too; their backgrounds still
span the pane, and so does the scrollbar, and the mouse wheel scrolls
from the margins as well.

A window narrower than the column simply is the column. That is why a
phone never shows a margin, and the reason the setting exists on
Android as well: on a tablet, or a phone in landscape, it starts to
count.

### Right-to-left text

Each line of the source editor takes the direction of its first strong
character, not the app's language: a line that starts with Hebrew or
Arabic is laid out from the right, a line of any other script from the
left, and a line with no letter yet (a number, a bare marker, an empty
line) follows the editor. Markers do not decide it — `## שלום` is a
right-to-left heading — and a note can mix both, a line at a time.

On a right-to-left line `←` and `→` (and `Ctrl+←` / `Ctrl+→`, `⌥←` /
`⌥→`) move the caret the way they point on screen, so `→` goes to the
right whichever way the characters run. What stays logical is what a run
of the other direction inside the line does: a Latin word in a Hebrew
line is still crossed by the line's keys, not its own, so inside it `→`
moves backwards through the word. Home and End, selection by dragging
and by double click, and deleting are unchanged. A list marker, a quote
bar and the indentation stay on the left of the line; only its text is
laid out from the right.

### Zen mode

On Linux, Windows and macOS, `F11` (`⌃⌘F` on a Mac, where `F11` shows the
desktop; or *View: Enter Zen mode* in the command
palette) leaves the note and nothing else: the rail, the tree, the
tabs, the side panel, the note's toolbar row, its status row, the
row numbers and a journal entry's day strip all go, and the note fills
the window edge to edge, its
island's margin and rounded corners with them. A thin bar at the top
keeps the note's name, the
button that leaves Zen, and the window's own buttons, so the window can
still be moved and found in the taskbar. The caret is a little thicker,
now that nothing frames it.

The window is maximized on the way in, and put back on the way out —
unless it was maximized already, in which case it stays so. The taskbar
stays visible: this is a writing mode, not a fullscreen.

- **Leaving.** `Esc`, `F11` (`⌃⌘F` on a Mac) again, or the bar's button.
  `Esc` goes to the nearest thing first: a find bar closes, a selection
  collapses, a dialog or the palette shuts, and the next `Esc` leaves Zen.
- **The preview** stays yours: a note read rather than written can be
  read in Zen in its preview. The note shows its editor or its preview,
  as its tab says, and the eye in Zen's bar (or *Show preview* / *Show
  editor* in the palette) flips between them.
- **Split panes.** Zen shows the pane you were in; the other waits
  behind it, notes, undo and all, and comes back on the way out.
- **Moving between notes.** `Ctrl+Tab`, `Ctrl+O` and the palette work
  as usual, and the bar follows the note on screen. Closing the last
  note, or going to another place of the rail, leaves Zen.
- **What stays out.** The toggles for what Zen hides (the sidebar, the
  side panel, the splits) are left out of the palette
  while Zen is on, rather than changing something you cannot see.

Zen is not remembered: a restart, or another library, opens without
it. It is the desktop's alone — a phone is one note on one screen
already. `F11` can be changed under Settings → Keyboard shortcuts, like
every other.

### Typewriter mode

With typewriter mode on, the line you are writing stays in the middle
of the editor, and the note moves under it instead of the caret
wandering down the screen. It works in both editors, on every platform,
and changes nothing in the text: it is only a way of scrolling.

- **What moves the note.** Anything that moves the caret: typing onto a
  new row, the arrow keys, a click or a tap, a find landing on its
  match. A long paragraph is followed row by row, not line by line.
- **What doesn't.** The mouse wheel, the scrollbar and a swipe scroll
  freely, to read around; the next move of the caret brings its row
  back to the middle.
- **The ends.** The editor keeps half a screen of room below the last
  line, so the end of a note reaches the middle too. At the start there
  is nothing above, so the first lines are written where they stand
  until the note is long enough to move.

It is a setting of the library (**Settings → Editor → Typewriter
mode**), off unless you turn it on. `Ctrl+Shift+Y` (`⇧⌘Y` on a Mac) or *Editor: Turn
typewriter mode on* in the command palette switch it from anywhere
(it had `Ctrl/⌘+Shift+T` before the reopened tab took it), and
on the desktop a button in the note's status row shows it and switches
it. The phone's status row has no room for one more button: there the
note's ⋮ menu has *Turn typewriter mode on/off*, as do the setting and
the commands on the Search page.

It is independent of [Zen mode](#zen-mode): either can be on without
the other, and entering or leaving Zen leaves typewriter mode as it
was. In Zen the status row is hidden, so the key and the palette are
the way to it.

### Expand and shrink the selection

*Expand selection* (`Shift+Alt+→`; `⌃⇧⌘→` on a Mac) selects one step more
of the note around the caret or the selection, and *Shrink selection*
(`Shift+Alt+←`; `⌃⇧⌘←`) takes the last step back. Each press goes to the
smallest of these that holds what is selected and is more than it:

1. the word;
2. the text of an emphasis, a link or a code span, then the whole
   construct, markers included (inside `**bold *it* more**`: `it`,
   `*it*`, `bold *it* more`, `**bold *it* more**`);
3. in a table, the cell;
4. the sentence;
5. the line's text, past its list marker, quote mark or heading hashes, and
   the whole line;
6. the block: a paragraph, a list item, a quote, a table; in a fenced code
   block, the code between the fences, then the block with them;
7. the list item with its sub-items, the item it is in, up to the whole
   list; the quote it is in, up to the outermost one;
8. the heading section the block is in, then the section of the heading
   above it, and so on up;
9. the whole note.

A step that selects what is selected already, or less, is skipped, so a
paragraph of one line goes from the line to the section at once. Shrink
walks back through the steps Expand took, to the caret or the selection
it began with; it does nothing once the selection was moved by anything
else, or the note changed.

A sentence ends at `.`, `!`, `?` or `…` — and at the Chinese and Japanese
full stops — when a space or the end of the line follows, closing quotes and
brackets included (`He said "no."`). A stop inside a number (`3.14`) or a
name (`file.md`) ends nothing. An abbreviation (`e.g. this`) is not told
from the end of a sentence: it ends one, and the next press goes on to
the line. A sentence is looked for within its line.

The steps are read from the note's blocks the pane already holds, so a long
note costs only the line, list, quote or section being measured. Both
commands are in the command palette (*Expand selection*, *Shrink
selection*), which is how a phone or tablet without a keyboard reaches them,
and their keys can be changed under Settings → Keyboard shortcuts. They work
in both editors, the source editor and the WYSIWYG one (`live`), on every
platform; a note a kind's own view shows instead of its text takes neither.

### Find and replace

The find bar searches the note a line at a time, without making a copy of
it, so a very long note can have it open: the matches arrive in a moment
after you stop typing the query. **Replace** swaps the current match and
moves on, keeping the matches it already found; **Replace all** replaces
every match in the note — however many — as one undo step and leaves the caret
where it was in the text (moved by the replacements before it) instead of
taking it to the first match. The bar lists at most 100 000 matches and counts
no further, but Replace all goes on to the end of the note. The matches are
always those of the query in the bar: pressing Next, Replace or Replace all
right after changing the query, on a note long enough that its matches arrive
a moment late, searches again first rather than acting on the old ones.

What the bar does and does not do: a query is matched letter by letter,
ignoring case, unless one of the options beside it says otherwise. On a phone
the options have a row of their own under the query.

**Line breaks.** The query and the replacement are fields of one line that
grow to up to four as a line break is pasted into them, or written with
`Ctrl+Enter` (`⌘↩` on a Mac) — Enter itself still goes to the next match, or
replaces. A query with a line break in it finds its text across the lines,
whatever the note ends its lines with (`\n` and `\r\n` notes alike), and so
does a regular expression that has `\n` or `\r` in it (`a\nb`, `\n\n+`; `^` and
`$` are the line's, as before). A replacement with a line break splits the
line. Such a query is read over a window of lines — the note is still never
joined whole — and a match is found when it is shorter than half a window
(about half a million characters) or when the note is no longer than a
window; a match that runs to the end of the window is read again in a longer
one, up to 8 million characters, one step at a time between frames: past that
a match that still runs to the end of the window is not reported, however the
pattern is written (`x\n[\s\S]*` on a huge note finds nothing, where it wants
the whole note). Replace goes on to the next match as it did, but reads the note again
instead of keeping the matches it had.

**Options.** Each is a button on the bar and a key while the bar has the focus
(`Alt+…`, `⌥⌘…` on a Mac). Match case, whole word, regular expression and
preserve case are remembered on the device, per library, as the writer left
them; *in selection* is not, as it is a range of one note.

- **Match case** (`Alt+C`): `a` and `A` are different letters.
- **Whole word** (`Alt+W`): a match is not part of a longer word — a word is a
  run of letters, digits and `_`, with their accents, as the caret's word
  motions read it (and, in Chinese, Japanese or Thai, as the platform cuts
  it into words). `cat` is not found in `concat` or `cats`, and is in `(cat)`.
  A match that itself begins or ends with something that is not a word
  character (`(cat)`, `-x`) is not held to the side it does so on. It
  combines with a regular expression.
- **Regular expression** (`Alt+R`): the query is a Dart regular expression
  (`\d+`, `(?<year>\d{4})`, `^`, `\p{L}+`), read one line at a time — the
  note is never joined, so `^` and `$` are those of each line — unless it has
  `\n` or `\r` in it, which reads it over a window of lines (see *Line breaks*
  above). Case follows *match case*. A pattern that
  is not valid colours the query and says *Invalid pattern* in place of the
  count (the tooltip on it says why); nothing is found and nothing is
  replaced. A pattern that matches nothing (`^`, `$`, `a*`) is a match
  too, so replacing `^` with `> ` quotes every line. The replacement may name
  the match's groups: `$1`…`$99`, `$<name>`, `$0` or `$&` for the whole match,
  and `$$` for a dollar sign; one that names nothing is written as it stands.
  Without the option the replacement is plain text, `$` included. A very long
  note is searched in turns, so the app stays usable, but a pattern that backtracks
  badly (`(a+)+b`) can still make one line slow: a regular expression cannot be
  interrupted while it runs.
- **In selection** (`Alt+L`): the search is held to a range of the note. With
  several lines selected as the bar opens, that selection is the range; with
  the bar open, select some text and turn the option on. The range is shown
  behind the matches, and follows the edits made in the note — the
  replacements included: text written at either edge of it is inside it. A match
  has to lie wholly inside; the lines after the last one are not touched even by
  `^`. Turning the option off, or closing the bar, lets go of the range. With
  nothing selected the option stays off.
- **Preserve case** (`Alt+P`, on the replacement row): a replacement takes the
  case of the match it replaces — all capitals gives all capitals, all lower
  case gives all lower case, a capital first letter gives a capital first
  letter (`Word` → `Replacement`, `WORD` → `REPLACEMENT`, `word` →
  `replacement`). A mixed match (`wORD`) leaves the replacement as written.
  With a regular expression, the groups are put in first.

### Overview ruler

On a desktop the editor's scrollbar carries an overview ruler: thin marks along
its track, so that what is not on screen can be seen from the scrollbar. Three
lanes side by side — the **headings** on the left, the **find bar's matches**
in the middle (the one the bar is on is stronger and taller), the **spelling
errors** on the right — and the line the **caret** is on across all three. A
click on the track scrolls as it always did; the marks take no click of their
own.

A mark stands where scrolling to its line would put the scrollbar's thumb: the
line's top over the height of the whole note, the same heights the scroll view
makes its extent of, so tall headings and long wrapped paragraphs are placed
as they are drawn. A section folded away takes no room on the ruler and marks
its heading's place. The ruler is drawn again only when something it marks
changes, and what it draws is the track's height in pixel rows, however many
matches, errors or lines the note has, so it costs a huge note nothing.

The headings and the spelling are read a moment after you stop typing, not on
every keystroke, and with no limit on the note's size or the number of marks.
The headings come from the outline the editor already holds. The spelling is
read by a pass over every line of the note, in the background, a few hundred
lines between two frames, and begun again from the top after the next edit; the
marks of the last complete pass stay until the new one is through. It keeps the
lines it flags in a fixed-size map, so a note full of errors costs no more than
one with a single error. On a very long note the pass takes a while, so the
spelling marks arrive after the headings and the matches.

There is no ruler on a phone or a tablet, which have no scrollbar to carry
it, and none while the note fits the pane.

**There is no minimap.** VS Code's minimap draws the note's text in miniature
down the side; on prose that is an unreadable texture of wrapped paragraphs,
and a note is navigated by its headings, which the ruler marks and the outline
lists. So the ruler's heading marks are the map, and no minimap is added.

### Copy and paste

The clipboard carries Markdown on both editors, so copying the same text
from either gives the same thing: a bulleted item copies as `- item`, a
heading keeps its `#`, bold keeps its `**`. Pasting Markdown into the
WYSIWYG editor brings the structure back rather than the characters.

Pasting a styled page from a browser still arrives as formatted text —
the HTML is used when the clipboard carries it. In the source editor,
**Paste as Markdown** (`Ctrl/⌘+Shift+V`, or the editor's menu) turns a
browser's copy into Markdown, linked to the page it came from (see
[web capture](web-capture.md#paste-as-markdown)).

Cells copied from a spreadsheet (Excel, LibreOffice Calc, Numbers, Google
Sheets) paste as a **Markdown table**, on lines of their own, the first
row its header. So do the lines of a CSV file, separated by commas or
semicolons, when every line has the same number of cells. A snackbar says
so, and its **Paste as text** takes the table paste back — undoes it — and
puts the clipboard's text in its place, so the undo history holds the plain
paste alone. Text that is not a clean table, a single row, a paste into a
code block, and a copy of more than 2 MB (a spreadsheet's copy does not reach
that) stay text; the text is refused as a table at the first line that is not
shaped like one, so a long article costs a paste nothing extra. On every
platform.

A URL — `http(s)`, `ftp`, `mailto:`, `tel:`, `file:` and the like — pasted
over a **line of selected text** makes the text a link to it:
`[the docs](https://example.com)`, one undo step. A snackbar says so, and
its **Paste as text** puts the URL there instead, as `Ctrl/⌘+V` always did.
The link is always the Markdown one, whatever the library's link format:
a wikilink has no place for an address. Brackets that nothing balances in
the text are escaped, and an address with a space or an unbalanced
parenthesis is written between `<…>`. Nothing changes in code, with no
selection, over several lines, over text that is a URL itself, over text
that holds a link already, or for a clipboard that is more than one URL.
`Ctrl/⌘+K` over the same selection, with a URL on the clipboard, writes the
link directly rather than leaving `(...)` to fill in; so does the toolbar's
link button. On every platform.

With **Settings → Editor → Convert HTML on paste** on (off by default), a
plain paste of text copied from a web page goes in as Markdown, with a
snackbar whose **Undo** puts the plain text back, and `Ctrl/⌘+Shift+V`
pastes the plain text (see [web capture](web-capture.md#convert-html-on-paste)).

Files copied in a file manager — Finder, Explorer, Nautilus, Dolphin, the
Files app — and pasted into a note are **attached**: each is copied into
the library's [attachments folder](settings.md) and linked where the
caret is, one undo step, in the library's link format. A picture or an
audio file is embedded, anything else linked, and the link reads as the
file's own name (the copy is named by its content, so the same file is
never stored twice). A file already in the library is linked where it
is. A file that cannot be copied in is named in a message. On Android and
iOS, where an app hands over its content rather than a path, Niman copies
it first and then attaches it the same way.

A **picture** on the clipboard — a screenshot copied by the Snipping Tool,
`⌘+Ctrl+Shift+4` or a Linux screenshot tool, an image a browser's *Copy
image* copied — is attached the same way, as a PNG named for when it was
pasted (`pasted-image-2026-11-03-170509.png`). Only when the clipboard
holds no text beside it: cells copied from a spreadsheet come with a
picture of themselves, and they paste as the table above. On every
platform.

### Selecting with the mouse

With the mouse, a drag over the text selects it, and a `Shift+click`
extends the selection from where it began. A **double click** takes the
word under it and a **triple click** the line, and dragging on from either
one extends the selection by whole words or whole lines: the end that moves
snaps to the word or line under the pointer, in the direction of the drag,
and the first word or line stays selected.

Chinese, Japanese, Thai, Lao, Khmer and Myanmar are written without spaces,
and a word there is cut by the platform's dictionary, only over the run of
that script around the caret: `我们今天去北京` is walked as `我们`, `今天`,
`去`, `北京` by `Ctrl+←` / `Ctrl+→`, selected by a double click or a long
press, and deleted by *Delete word*. Where the platform has no dictionary
(or has not answered yet) a Chinese character is a word of its own, a run of
hiragana or of katakana is one, and the other scripts are one word as they
always were. Latin, Cyrillic, Hangul and every other script that spaces its
words are unchanged, and so is a Latin word typed against Chinese: `abc我`
is two words (see [platforms](platforms.md#words-in-chinese-japanese-and-thai)).

A drag held above or below the note scrolls it, faster the further the
pointer is out, and the selection follows, so text beyond the screen can
be reached without letting go. It stops when the pointer comes back
inside or the button is released. A drag that began on the scrollbar is the
scrollbar's, and a finger's drag scrolls the note instead of selecting.

A selection moves by dragging it: press on the selected text, drag, and a
caret shows where it would land; letting go there moves the text, as one
step of undo. Hold `Ctrl` (`⌥` on a Mac) as you let go to copy it
instead. Letting go on the selection itself does nothing, `Esc` calls the
drag off, and a click on the selection that does not move places the caret
as any click does. The same in source and in live mode, and the note
scrolls at its edges as it does for a selecting drag.

On Linux, Windows and macOS, and on an iPad with a mouse or a trackpad.
Touch keeps its handles.

### Undo and redo

Undo goes back one step at a time, and a step is what a writer would call
one thing done rather than one key pressed. Typing is a step, and so is a
run of Backspace or Delete in one direction: a held Backspace is undone with
one `Ctrl/⌘+Z`, not one character per press.

Undo and redo are the first two buttons of the editor's toolbar on every
platform — the only way to undo on a phone or a tablet with no keyboard — and
are greyed, in their place, when there is nothing to undo or redo. On a phone
they are also at the end of the overflow of the toolbar over a selection, once
there is something to undo or redo. They are not
among the buttons Settings → Editor can hide or reorder. Undo puts the
selection back as it was before the step — the word a bold was applied to is
selected again, and the caret goes back where a forward Delete began — and redo
as it was after it.

A step ends when you:

- stop for about a second;
- start a new word — the word you type after a space is a step of its own,
  so undo takes words back one at a time;
- press Enter, or move the caret — also when the keyboard moves it;
- change from typing to deleting, or from Backspace to Delete;
- paste or cut: a paste, a cut and an edit a command makes — a link inserted,
  a format applied — are steps of their own, never joined to the typing or the
  deleting next to them.

On a keyboard that composes — an on-screen keyboard's word suggestions, an
input method for Chinese, Japanese or Korean — the word being composed is one
step however many times the keyboard rewrites it as you type.

A bracket or quote that closes itself belongs to the step of what you type
inside it: `(like this)` is undone whole, and typing the closing `)` over the
one the editor wrote does not end the step.

Each open note keeps its last 200 steps, as long as the text they hold fits
in about 32 MB; past that the oldest go first, and the latest step always
stays. A change over a long stretch of the note keeps only what it changed:
Replace All one piece per match, Tidy the lines that differ, a format command
the words it touched rather than their line, and a long deletion — the whole
note selected and deleted — the note's own text where it stands, not a copy.

A note you close keeps its undo history for the rest of the session, in memory
only and never written anywhere: close its tab, let it fall out of the tabs the
app keeps open, or switch library, and open it again, and Undo goes back past
the reopen. It comes back only when the note is exactly the text you left, so
a note changed on disk in the meantime (by another program, or a sync)
starts with an empty history. Renaming or moving the note, or its folder,
carries the history to its new place; deleting it drops it. All the closed
notes together keep up to about 64 MB of undo text, the one closed longest ago
going first; quitting the app forgets it all.

A note undone back to the text on the disk is the saved text: it is not marked
unsaved and is not written again, and an outside change to it is adopted as it
is for any saved note.

**A note that changes while it is open** — another program wrote it, or a sync
brought a newer version — takes the change where you are: your caret, your
place and your Undo stay, and Undo takes back what *you* wrote, never the
other's text. With edits not saved yet, both stay when they are in different
words, even in one paragraph. Where both changed the same words your text wins,
and the other version is kept in the note's
[history](organization.md#history), with a notice. A note over about a million
characters keeps your edits and does not merge.

Synced with [the Niman server](server.md#write-together), a note open in two
places is written together, letter by letter, with the other's cursor in it; a
note shared with you to read opens for reading only.

### Opening and saving a note

**A note that does not open.** The pane says why in one line — the file is no
longer on the disk, Niman is not allowed to read it, or another program is
using it at the moment — and offers **Retry**. The note is also tried again by
itself the next time something asks the editor to look at the file again (the
app coming back to the front, a sync that touched it), so a read that failed
for a moment does not need a trip to another note and back. A file that is not
text at all is an attachment, and says so instead.

**When a note is saved.** About half a second after the last change (a couple
of seconds for a note over 2 MB, five over 16 MB), when the editor loses the
focus, and when the app goes to the background or the window is hidden. A
writer who never pauses that long is not left unsaved: the first change not
yet saved is written at most five seconds later (twenty over 2 MB, thirty over
16 MB), however the typing goes after it, so a crash or a flat battery costs a
few seconds of writing and not a session.

**A save that fails.** A full disk, a card that was pulled out, a program
holding the file: the status row reads **Could not save · retry** instead of
*Unsaved*, a message says so once, and Niman tries again after 2, 5 and 15
seconds — a tap on the status text tries at once, and so does the next change.
Nothing is thrown away meanwhile. If the note is switched away from or its tab
is closed while the write is still running or has failed, its text is kept by
the app: the note stays marked as unsaved, the write is retried, and quitting
waits for it (or asks, if it still cannot be written) instead of leaving with
the last edits lost. A write that fails for a note that is no longer on screen
is said as it is for the one that is: a message names the note (*Could not save
"name"*), once for the run of failures. If you open that note again meanwhile, it opens with
those edits in it, as unsaved changes of its own — not with the older text the
disk still has — and the held write is dropped, so nothing old is ever written
over what you type next. A note
you come back to while its own write is still running is read after that write
has landed, so it opens with the text you left, not the older text the write was
about to replace.

**A note changed by another program.** When a sync client, Niman's own sync or
another program rewrites a note that is open, every open note whose text you
have not changed — the tabs behind the one on screen too — shows the new file
at once. A note with edits of yours keeps them: your text wins and is saved
over the file — but before it is, the version the other program wrote is kept
in the note's [history](organization.md) (*changed outside Niman*), and a
message says so. That holds with history turned off too: the other program's
version is then the one entry such a note has. The comparison is of the file with the one the editor last
read or wrote **and** with the one Niman's own writer last left, so nothing is
kept or announced when the other writer was the app itself (a second editor,
Replace all, an outgoing write) or when nobody touched it at all. When the
file's size and time match neither, its bytes are compared with what Niman
last wrote: a file that only shows another time (Android's storage does not
always report the one the write left) is still Niman's own and is not
announced. A file's time is only as fine as the file system's clock — two
seconds on FAT, a few milliseconds elsewhere — so a program that rewrites the
same number of bytes within that tick of the last write leaves the same size
and time: when the file was last written that recently, its bytes are checked
too, and such a change is seen like any other. The file is looked at again just before a save replaces it, so a
program that rewrites a very long note while Niman is still writing its slices
is kept in the history and announced the same way.

**A note deleted while it is open.** Deleting a note (or a folder holding it)
from the tree first saves what an open editor had not saved yet, so the trash
holds the latest text and Undo brings back everything you typed, and then
nothing is written back to the old path. A note that cannot be saved stops the
delete: a message names it and it stays where it is. If
another program, a sync or a move takes the file away while you are typing,
Niman does not create it again behind your back: the status row reads *Not on
disk · save again*, a message says so, and your text stays in the editor.
Tapping the status (or saving again) writes the note afresh at the same place.
A note you close while it is in that state is written back, so closing it never
loses the text.

**Line endings and the byte order mark.** The editor works with plain lines,
but the file keeps what it had: a note with Windows (`CRLF`) line endings is
saved with them, and a note that began with a UTF-8 byte order mark is saved
with it, so changing one character of a note changes one character of the
file — a version-control diff or a sync merge sees that character and not
every line. A note that mixes endings is saved with the one most of its lines
had (a tie goes to `LF`), so every line ends alike afterwards; a note of lone
`CR` lines, as the oldest Mac programs wrote, stays that way. In a note whose
lines end with `LF` or `CRLF`, a lone `CR` is a character of its line and is
kept where it is, and `CR CR LF` is one line ending after a `CR` — neither is
turned into a line break.

**Links to a note.** A note that is a symbolic link is saved through the link:
the link stays a link and the file it points to holds the new text. A note
that has other hard links is saved as a new file under its own name, so the
other names keep the old text — it becomes a separate copy.

**UTF-16 and UTF-32 notes.** A file that begins with a UTF-16 or UTF-32 byte
order mark — what Windows Notepad's *Unicode* writes — opens as the text it
holds, in any script, and is saved in the same encoding with its mark, so a
one-character change is a one-character change of the file, and an emptied
note keeps its mark, its history and its place in the search. Only the mark
tells such a file apart: a UTF-16 file without one is not recognised as text,
and neither is one cut in the middle of a character (an odd number of bytes).
A note that is not valid UTF-8 — an old Latin-1 file, say — is read with
every byte outside UTF-8 as the Windows-1252 character it most likely is, so
no accent is lost, and it is saved as UTF-8: the file's encoding changes, its
words do not. A message says so when the note opens, before you type anything.

## Markdown support

Tables, task lists, footnotes, strikethrough, `==highlight==` (a marker's
yellow, the same in every theme), callouts, fenced code blocks with
syntax highlighting — and, in the read view and in live mode, a **copy**
button at a code block's top right that puts its code on the clipboard;
down a block taller than the screen it stays at the top of the part you
see. Math via `$…$` and `$$…$$` (KaTeX); a line that starts with `$$`
and closes it on the same line, then goes on with text (`$$x$$ tail`), is a
paragraph with the formula in it, while one that opens with `$$` and does not
close it starts a block that runs to the next `$$` line. Links: standard
Markdown links plus `[[wikilinks]]` (see [links](links.md)).

The read view reads a note as GitHub does — GitHub Flavored Markdown, as
`cmark-gfm` reads it — with Niman's own syntax added to it: what is inside
a quote or a list item is read as a note of its own, so a list in a quote
is a list and a quote, a heading or a code block on an item's line is one
in the item; a paragraph written under an item after a blank line stands
at the item's indent; `- [ ]` with nothing after it is an empty task; a
link's destination may sit on the line after its `[label]:`; `\*` and
`&amp;` read as `*` and `&`; a footnote is cited by its number, raised.
The WYSIWYG editor reads the note the same way: the backslash of an
escape is hidden as any mark is (`\$5` shows `$5`), a footnote citation
shows its label raised, and a callout's title is drawn with its own
formatting, in both.

**Callouts**, as Obsidian writes them: a quote whose first line is
`[!type]`, with a title of its own after it or the type's as its title.

```markdown
> [!tip] A title of its own
> What it says.

> [!warning]- Folded until opened
> Hidden at first.
```

The read view and the WYSIWYG editor draw a box in the type's colour,
with its icon and title on top. The types Obsidian ships have their own
colour and icon — note, abstract (summary, tldr), info, todo, tip (hint,
important), success (check, done), question (help, faq), warning
(caution, attention), failure (fail, missing), danger (error), bug,
example, quote (cite) — and any other word is drawn as a note. A `-`
after the type folds the callout in the read view until its title is
tapped, a `+` makes it foldable and open; the editor always shows what
it says, to be written in. With the caret on the title line its
`[!type]` shows as written.

The **Markdown cheatsheet** shows every construct Niman reads, each as it
is written beside how a note shows it — headings, emphasis, highlight,
underline and super/subscript, lists and checkbox lists, quotes and
callouts, links and links to notes, images and embeds, tags, code, math,
tables, columns, footnotes, rules, frontmatter, EPUB metadata and template
placeholders. Open it
from the note's ⋮ menu, *Editor: Markdown cheatsheet* in the palette, or
Settings, next to the changelog. Every example can be copied; opened from
a note, it can also be inserted at the caret — one line where the caret
is, several on lines of their own. On a phone an example's source and its
look are stacked, and the cheatsheet is a page. On a desktop it is a
floating window that stays open, so several examples can be inserted one
after another without reopening it; the keyboard stays with the window,
so Esc still closes it after an insert. Opened from Settings, it is a page
in the Settings window's right column, with a back arrow.

One thing to know when a note came from somewhere else: **a list marker has
to start a line.** `- c)` written inside a sentence — after a formula, or
wherever the text happened to wrap — is a hyphen and a letter, not an item,
and no renderer can turn it into one. Put it on a line of its own and it
becomes an item; a blank line is not needed, because a list can interrupt a
paragraph. Indentation is what makes a sublist: a marker under an item's own
text is that item's child, one at the same column is its sibling.

**Tidy the Markdown** — the note's ⋮ menu, or *Editor: Tidy the
Markdown* in the palette — puts a note's own text in order without
changing what it says:

- a list item wrapped over several lines is written back on one, its
  lines joined with a space (a line ending in a hard break keeps it, and
  an item's second paragraph stays a paragraph of its own); with that
  rule off, a line that continues an item is indented to the item's text
  instead, so a wrapped item stays one item;
- each line of a paragraph — a note's own, a footnote's — becomes a
  paragraph of its own, a blank line before it: text pasted with its
  paragraphs one per line, no blank line between them, reads as it was
  written instead of running together. Only a plain line break is set
  apart: a line ending in a hard break (two spaces, or a backslash)
  keeps the line under it, unless the rule below is on. A quote's lines
  stay together, a list item's are the list's, and code, tables, math,
  HTML, frontmatter and headings keep their lines. A line that would read as something else after a
  blank line — `2001. A year`, which goes on with a paragraph but would
  open a list on its own — stays where it was. This is the **Split lines
  into paragraphs** rule, and it wins over the next one: turn it off in
  **Markdown rules** to have your paragraphs joined instead;
- with **Turn hard line breaks into paragraphs** on — it is off until
  you turn it on in **Markdown rules** — a line under a hard break
  becomes a paragraph of its own too, and the break goes. It is for a
  book saved as a web page, whose paragraphs came as line breaks and now
  end in two spaces each; elsewhere a hard break is a line break you
  asked for, in a poem or an address, and stays. A quote's and a list
  item's breaks always stay;
- a paragraph wrapped over several lines — a quote's, and with the rule
  above off a note's own and a footnote's — is written back on one, its
  lines joined with a single space; the editor wraps it on screen. Only
  a plain line break is joined: a line ending in a hard break (two spaces, or a backslash)
  keeps it, a blank line still ends the paragraph, and a line that
  starts something else — a heading, a list item, a quote, a rule, a
  fence, a table — stays on its own line. So does an annotation's line
  back to the passage it quotes, `— [[…]]`: a companion note tidied keeps
  annotating its file (#1183). Headings (an underlined one
  included), code, tables, math, HTML, frontmatter and link definitions
  keep their lines. This is the **Join wrapped paragraphs** rule: turn it
  off too in **Markdown rules** to keep your paragraphs wrapped as you
  wrote them;
- a heading gets one space after its hashes;
- runs of blank lines become one, and the trailing ones go;
- spaces left at the end of a line go, except the ones that mean a line
  break;
- a list comes back tight: no blank lines between its items, one space
  after each marker (five or more start an indented code block inside
  the item, and stay), and a task box written `[ ]` or `[x]` whatever
  case it was (a link such as `[x](…)` or `[](…)` is a link, not a box,
  and is left alone);
- a fenced code block gets its closing fence when the note forgot one.
  The fence goes at the end of the note: an unclosed block already runs
  to the end for every Markdown reader, so the note reads exactly as it
  did. If the code was meant to stop sooner, everything after it showing
  as code is the sign, and moving the fence up is yours to do.
  A language written the Pandoc way loses its braces and its dot
  (`{.dart}` becomes `dart`). Any other language is left as written,
  punctuation included: `c++`, `c#` and `objective-c` are names;
- the note ends with a single newline.

Beyond setting a paragraph's lines apart or joining them it never
reflows your prose — no
rewrapping at a width, the words and the inline marks byte for byte —
and never touches what it cannot read:
tables, math, frontmatter and HTML come back byte for byte, and so does
the code inside a fence — only its two fence lines are read. Tidying
twice changes nothing the second time. The note is saved first, so what
is tidied is the note as it stands. A note written with Windows line
endings keeps them when it is tidied on close.

It also runs by itself: a note you edited is tidied when it is closed.
That is a setting of the library (**Settings → Editor → Tidy the
Markdown on close**, on by default), so every device writes the
library's notes the same way. **Markdown rules**, right below it, picks
which of the rules above run; notes over 4 MB are left as they are. A
voice note is never tidied: its body is the clip document, not prose. The
command is not offered on it — not in its ⋮, not in the command palette
or on a key bound to it — and the on-close tidy leaves it as it is.

**The Markdown check** shows what the tidy would change, before it does. It
is the dock's **Tidy the Markdown** pane (a tab of the right panel,
with the other panes of the open note), and *Editor: Tidy the Markdown*'s
sibling in the command palette — **Markdown check** — opens it as a sheet
where the window has no room for the panel, a phone's. It lists the places
of the open note the rules above write differently, each with its line, the
line as it is struck through and the line as the tidy writes it. A click on a
place takes the caret to its line; **Fix** writes that place alone and
leaves the others; **Fix all** writes the whole tidy. Each is one undo step
of the note, kept in its own line endings, and the list follows the note as it
is edited, a moment after the typing stops. It checks with the library's own
**Markdown rules**, on a background isolate, and a note of more than 20 000
lines is not checked there — the Tidy command still tidies it, whole. A
place is what the tidy changes in one stretch of lines, not one rule: the
rules are branches of one pass, so the pane lists changes, not rule names.

The **checkbox list** button (beside the bulleted and numbered lists)
makes the selected lines — or the caret's — tasks: a bulleted item gains
its box, a numbered one keeps its number, a plain line becomes `- [ ] `.
Pressed on lines that are all tasks already, it takes the boxes off and
leaves their text. Blank lines in a selection are left alone, and the
whole change is one undo step. On a task line the button reads as on.

The other buttons that mark lines toggle the same way, from the toolbar,
the editor's menu and the keys. The **bulleted list**, the **numbered list**
and the **quote** put their mark on each selected line, and pressed on lines
that all have it already they take it off again, so a button that reads as
on takes its mark away. A numbered item pressed with the bullet button
swaps its number for a bullet, a task its box for nothing, and a bulleted
item pressed with the numbered one swaps in a number (a task keeps its box);
a quote adds one level only to lines that have none and takes one level off
at a time. The marks go behind a line's own indent and quote marks, and blank
lines among several lines are left alone. **Bold**, **italic**, **strike** and
the other wrapping buttons work on the text the same way: with the selection
wrapped in their marks — inside it or right outside it — or the caret in a
wrapped word, they take the marks off instead of adding another pair. A
selection counted in asterisks is read as Markdown reads them: `**a**` is bold
and not italic, so Italic over it wraps it again, and `***a***` is both.

The **table** button writes an empty table — two columns, a header and
one row — on lines of its own, with the caret in its first header cell:
it takes the place of a blank line the caret is on, goes above a line
the caret is at the start of, and below one the caret is anywhere else
in, with a blank line kept from the text around it. One undo step takes
it away. Rows and columns are added from the table itself in live mode.

A table row is split at its pipes before anything inside it is read, as
GitHub reads it: a `|` in a formula or a code span is written `\|`, so
`$a\|b$` is one cell and `$a|b$` is two.

Formatting toolbar buttons apply to whichever editor is active, and so
do the formatting keys — `Ctrl+B`, `Ctrl+I`, `Ctrl+K` and the rest, all
changeable in Settings → Keyboard shortcuts → Formatting (see
[shortcuts](shortcuts.md)).

On the desktop the toolbar and the note's own controls share **one row**
above the note, in both editors. The formatting is on the left, grouped
(text, lines, insertions) with a thin divider between groups, and the
note's **⋮** menu — what is around the note, reading and writing, what the
note can become, its file, *Delete* last, a line between one and the next —
is at the right end, next to the list or voice-note switch when the note
has one. On a list note the same menu carries the **Shopping list** entry, and on a
shopping list the **Checklist** one, which is how the two are turned
into each other (see [list notes](lists.md)). The row
keeps to the note's column, so its first button sits over the start of
the text. It stays when there is nothing to format, in the preview or on
a list note, so the ⋮ is always in the same place. The note's name is
in the window's title. A note that opens with frontmatter shows its
fields above the first line of the note as well, in both editors and in
the read view: closed to one row until you open it, and away while the
note is scrolled past its head (see [frontmatter](organization.md)).

On a phone the toolbar rides the keyboard — 48 dp tall, with a **¶** button at
its end that opens the [format panel](#the-format-panel) — and the ⋮
in the note's bar offers the same actions. A tablet does the same
(#1266): the row above the note keeps the note's own controls — its
**Edit | Read** pair and its ⋮ — and the toolbar comes under the note
while you write in it, a keyboard on screen or not, where the thumbs are. Opening the keyboard — a tap
or a selection — takes the pane's bottom with it, and the note comes up
just enough to keep what the keyboard was raised for above it: the whole
selection where it fits, the caret's end where it does not. A selection
already in view is left where it is, and so is a scroll you started
yourself.

The same formatting is also on the **context menu**: right-click in the
editor (long-press on a phone). It is grouped by what you are doing, as
Obsidian's is:

- **Open link** and **Copy link** when the click lands on a Markdown
  link whose target leaves the library (`https://…`, `mailto:…`): the
  same URL Ctrl+click opens, and the URL on the clipboard;
- **Move to tasks** on a checkbox line (`- [ ]` / `- [x]`), or on a selection
  of them — the item becomes a task and leaves the note (see
  [Move to tasks](tasks.md#move-to-tasks)). On a phone it is the first
  entry of the bar; where the item has sub-items it is greyed, with the
  reason as its tooltip on a desktop and as a message when tapped on a phone,
  and on a line that is no checkbox item it is not there;
- the word's group: the spelling's suggestions for a misspelled word and
  **Look up**, which shows what the selection — or, with none, the word at the
  caret — means, from a dictionary downloaded in **Settings → Dictionaries**
  (see [looking up a word](organization.md#looking-up-a-word)). The panel
  opens under the word on a desktop, with `Ctrl+D` (`⌘D` on a Mac) written
  beside the entry, and as a sheet on a phone, where the entry follows the
  clipboard's in the selection bar. With no word to look up — the caret on a
  blank line, a selection of spaces — it is greyed, with its reason as its
  tooltip on a desktop and as a message when tapped on a phone. The language is
  the library's first spelling language (see
  [spellcheck](#spellcheck)), else the app's. A note has no passage to
  annotate, so **Annotate with the definition** is greyed in the panel there;
  **Copy** works. A table's **Row ›**, **Column ›** and sorts on a table's
  cell come next;
- **Paste as Markdown**: what was copied from a web page, as Markdown
  linked to its page (see
  [web capture](web-capture.md#paste-as-markdown));
- **Add link** (`[[…]]`) and **Add external link** (`[…](https://)`);
- **Format ›** — bold, italic, strikethrough, highlight, underline, superscript,
  subscript, code — **Paragraph ›** — headings 1 to 6, **Body** (the
  heading taken off), bulleted, numbered and checkbox lists, quote — and
  **Insert ›** — footnote, table, Eisenhower matrix, callout, columns, diagram,
  [view of the notes](view-block.md), a template, horizontal rule, code block, math block, image;
- the clipboard last: Cut, Copy, Paste, Select all. What cannot run now
  (Cut with nothing selected) stays in its place, greyed out, so nothing
  moves under the pointer.

On the desktop a submenu opens beside its row as the mouse comes onto
it, and closes as it moves to another; on a phone the groups sit in the selection bar's overflow and
open as a sheet. What is on at the caret reads as on, as on the toolbar
— the heading level the line has, the format the word is in.
**Insert › Footnote** cites the next free number at the caret and
writes its definition under the paragraph, the caret on it to write the
note. **Insert › Callout** starts a [callout](#markdown-support) of the `note`
type, the caret in its text; the type is changed by writing another word.

**The `/` menu** is the same without the mouse: type `/` at the start of an empty
line and the entries of **Paragraph** and **Insert** open at the caret, in both
editors and on every platform. What you type after the `/` filters them, accents
and capitals aside: by the entry's name (`/tab`) and by its English word whatever
the app's language (`/quote`, `/ordered list`). `↑` and `↓` choose, `Enter` or
`Tab` inserts, and so does a tap or a click; the `/` and the words after it are
removed. `Esc` closes the menu and leaves the text, and the menu stays closed on
that line until its `/` is deleted. It closes by itself when nothing matches, so
a path such as `/usr/share` is typed as ever, and it does not open in code, in
maths or in the frontmatter.

Enter inside a list carries the list on, in both editors: the next line
starts with the same marker, a numbered list counts on (keeping the
zeros of `01.`, which goes on as `02.`), and a task item gives you a
fresh empty box. Enter in the middle of a numbered list renumbers, in
the same step, the items after the new one that counted on from the
item you were on (`1.` `2.` `3.` becomes `1.` `2.` `3.` `4.`); a list
numbered any other way, `1.` `1.` `1.` or by hand, is left as written.
Enter on an item you have not typed anything into —
`- [ ]` with the box and no text included, with or without the space
after it — ends the list instead, the usual second Enter. On an empty
item that is nested, Enter first takes it back one level, as Shift+Tab
does, and only at the margin removes the marker. A rule written with
spaces, `- - -` or `* * *`, is a rule and not a list: Enter after it adds
nothing. Enter on a line that goes on an item's text — indented to where
the text starts, under `- ` two spaces, under `10. ` four — starts the next
line at that indent, so a long item stays one item; a line at the margin
(a lazy continuation) gets the plain line break. Inside a fenced code
block, a math block or the frontmatter it does nothing: a dash there is a
dash.

Enter in a quote or a callout starts the next line with the same `>`
marks, and a list inside the quote goes on behind them: `> - milk` and
Enter gives `> - `, `> > x` gives `> > `, and the first line of a callout,
`> [!note]`, gives `> ` for its body. Enter on a line with nothing after
its marks, `> `, takes them off and leaves the quote; on an empty list
item in a quote it takes the marker, and the next Enter the quote. The
marks are carried as you wrote them: `>- milk` goes on as `>- `. Enter
and Tab read the line the same way, behind the `>`.

Brackets come in pairs, in both editors and on every platform: `(`
writes `()`, `[` writes `[]` and `{` writes `{}`, with the caret between
them, so `[[` opens a whole wikilink. The closing bracket is added only
before a space, a closing bracket or the end of the line; before a word
and after a backslash (`\(` starts inline math) a bracket is just
itself. Typing the closing bracket where the pair put one steps over it,
Backspace between an empty pair removes both, and a bracket typed over
a selection wraps it.

The punctuation a Markdown note is written with pairs too, each by its
own rule (#718). `*` writes one star and closes it: the second star
typed where it stands steps over, so `**bold**` and `***bold italic***`
are typed straight through, three and three. A space after a star makes
it a literal one — `* ` at the start of a line opens a list item, and
`a * b` stays a multiplication. After a word a star is only itself:
`2*3` stays a product, and a star typed after `this` in `make *this
bold` closes the emphasis. `_` opens only when no word stands
before it, so `snake_case` and a closing `word_` are what they are. The
quotes `"`, `'`, `«»` and `“”` open when no word stands before them
either: after a word a quote closes one already spoken, like the
apostrophe in `don't`. A star or a quote already in the note does not
count as a closing character, so typing `*` in front of `"quote"` or
`(` in front of `*emph*` writes just that character. Backspace takes both
stars or both quotes only when the closing one was written by the pair:
between the two closing stars of an existing `**bold**`, or inside `''`,
it takes one. `<`, `>` and the backtick do not pair at all —
`a < b` is a comparison, an autolink has its own `>`, and a fence is
three backticks.

In code and maths — a fenced or indented code block, an inline code
span, a `$$` block or inline `$…$` — none of that punctuation pairs, nor
wraps a selection: `*` in `char *p` writes one star, `$a * b$` stays a
product and a quote is just a quote. The brackets `()`, `[]` and `{}`
still pair there, as everywhere else: code and formulas are written
with them. A code span counts once both of its backticks are written;
while only the opening one is, the text after it is not code yet.

### The format panel

Every formatting command is one tap away in the **format panel** (#1413), so
a heading, a list or a table does not go through a dialog or a menu.

On a phone or a tablet the toolbar ends with a **¶** button that swaps the
soft keyboard for the panel. The panel is as tall as the keyboard was, so
the note does not move when one takes the other's place, and the note keeps
its focus, its caret and its selection the whole time: the keyboard is put
away, not closed. With a keyboard that has no height to copy — a floating or
split one, a hardware keyboard — the panel opens at a default height, about
four tenths of the window. On a tablet the tree stays out of the way while the
panel is up, as it does with the keyboard.

The panel has three sections, which follow the groups of the context menu:

- **Format** — bold, italic, strikethrough, underline, highlight, inline code,
  superscript, subscript and inline math (`$…$`);
- **Paragraph** — Body and the six heading levels in a row of their own, then
  the bulleted, numbered and checkbox lists, the quote, outdent and indent;
- **Insert** — link, image, **embed a note** (`![[…]]`), table, columns, the
  diagram picker, a [view of the notes](view-block.md), Eisenhower matrix, code
  block, math block, footnote and horizontal rule: the inserts of the context
  menu, but for the callout and the template. In a file open outside a library there is nowhere to copy a picture to and
  there are no notes to show: Image and View keep their places in the panel,
  greyed, and a tap on one says why; the toolbar and the context menu leave them
  out.

On a phone the sections are pages, turned by a **swipe** to the left or the
right: the edge of the next one shows beside the one you are on, one swipe is
one section, and past the first and the last there is nothing. The three tabs
in the toolbar row do the same with a tap, and their pill moves with your
finger. A swipe that starts at the very edge of the screen, where the system
has its own Back gesture, is Back and turns nothing. On a phone on its side the
tiles stand in fewer, longer rows, so nothing scrolls there either. A tablet
with the room for it shows the three sections **side by side**, each under its
name, with no tabs and nothing to swipe.

What is on at the caret is tinted with the accent colour and has an accent
line around it, the same in the panel and on the toolbar: the bold word's tile,
the line's heading level. A tab with something on in its section, while you are
on another, has a small dot; body text does not count. A tile works on the selection, or the caret, as the
toolbar button does, and never takes the focus from the note. While the panel
is open the toolbar row above it keeps **Undo** and **Redo**, shows the three
tabs where its buttons were, and ends with the same button, in the same place,
drawn as a keyboard on a filled pill: it brings the keyboard back, and so does a tap in
the note. **Back** closes the panel first and leaves the note on the next
press. At a large text size the panel never clips: a tile has its label beside
the icon, two to a row, the heading strip wraps (Body on a row, H1 to H6 in two
rows of three) where its labels no longer fit one row, and a page that is
taller than the panel scrolls up and down, fading at its foot while there is
more.

The toolbar row is 48 dp tall on a phone and a tablet, in every state. Its
quick actions are the ones you pick: **Settings → Editor → Editor toolbar**
puts them in order, by the handle at the end of a row, and shows or hides
each (**Restore defaults**, first on the page, puts the shipped row back), and
the list now holds every
command of the panel too — each heading level and Body, subscript, inline code,
inline math, embed a note, view of the notes, Eisenhower matrix, math block, footnote and
horizontal rule. These start hidden, so the row reads as it did until you show
one, and a saved arrangement keeps working. The panel itself always holds
every command, shown on the row or not. Each button of the row and each tile
carries its name for a screen reader, and says on or off where it is a toggle;
an indent or an insert has no state to say.

On the desktop, which has no soft keyboard to give way, the **¶** button ends
the toolbar row and opens the same three tabs as a **popover** under it, about
380 px wide, its controls in a dense form: an icon and its name, two to a row.
A press runs on the note without taking its focus. A click outside or `Esc`
closes it, and `Ctrl+.` (`⌃.` on a Mac, where `⌘.` is the system's cancel)
opens and closes it from the keyboard; the key can be changed in Settings →
Keyboard shortcuts (see [shortcuts](shortcuts.md)), and **Format panel** is in
the command palette. The same key opens the panel on a phone or a tablet with
a keyboard.

### Tables in live mode

A table in live mode is drawn as the read view draws it, and edited as a
table (as Obsidian does):

- **The two `+`** add a column at the table's right edge and a row at its
  foot. On the desktop they show while the mouse is on the table; on a
  phone, while the caret is in it.
- **Right-click a cell** (long-press on a phone) for **Row ›** — add a row
  above or below, move it up or down, duplicate or delete it — **Column
  ›** — add a column to the left or right, move it, align it left, centre
  or right, duplicate or delete it — and **Sort by column**, A → Z or
  Z → A. On the desktop Row and Column open beside the menu as the mouse
  comes onto them; on a phone they open a sheet. What does not apply
  to the cell is greyed out: a row above the header, moving the last
  column right, deleting the only column.
- **Tab** goes to the next cell and Shift+Tab to the one before, the
  cell's text selected so what you type replaces it; Tab past the last
  cell adds a row. Outside a table Tab indents, as ever. The source editor
  does the same in a table (see *Tables in the source editor* below).
- **Enter** goes to the end of the cell below, in the same column; on the
  last row it leaves the table, to the line after it. **Shift+Enter** or
  **Ctrl+Enter** leave it from any row, and **Down** on the last row does
  too. A table the note ends with gets an empty line under it to leave
  to, so the keyboard alone always gets out. On a phone the keyboard's
  Enter does the same as Enter.
- The header stays the header: it is not moved, sorted or deleted. The
  sort compares numbers as numbers and the rest ignoring case, and rows
  that tie keep their order.

Every action is one change to the note's Markdown and one undo step, and
the caret lands in the cell the action leaves it in. A table written with
its columns padded to one width is written back padded, the pipes under
one another; one written with a single space round each cell stays that
way. A column's alignment (`:--`, `:-:`, `--:`) is drawn in both the read
view and live mode.

The spaces round a cell's text are the room that sets each cell on its
column, not text you read: `| Aria   |` and `| Aria |` are drawn alike, at
one width or the other. A space you type at the end of a cell's text is
still one space wide, as it is in the note — the room past it stays the
column's, and the cells after it do not move.

A table wider than the pane is fitted to it, the same way in the read view
and in live mode: every column shows, its cells wrap inside it, and a column
keeps its longest word whole where the pane has room for it. A long cell in
one column does not squeeze the others; where the pane cannot hold all the
words, the columns share it evenly and only the longest words break. A table
that already fits keeps each column as wide as its widest cell.

### Columns

Two or more columns of blocks on one row — a picture and a table beside
prose, two columns of text — written as Pandoc's and Quarto's fenced
divs:

```markdown
:::: columns
::: {.column width="40%"}
![[map.png]]

| Height | 2,218 m |
|---|---|
:::

::: column
Prose, a list, a table, a callout…
:::
::::
```

- **Fences.** A fence stands at the margin of what it is in — the note,
  a list item, a quote — with no indent, as Pandoc reads it. An opener is
  three colons or more and a class, `columns` or `column`, as a word or
  in braces (`::: {.column}`); colons after it are optional. A line of
  colons alone closes the div opened last, whatever its length. Any
  other `::: name` stays the text it is; inside `columns` its closer is
  matched with it, so it does not close the column around it. An opener
  needs a blank line, a heading or another fence before it: a `:::` line
  inside a paragraph is the paragraph's. An opener with no closer runs
  to the end of what it is in, as an unclosed code fence does.
- **Widths.** `width="40%"` gives a column its share of the row; the
  columns without one share what is left equally. Each column is at
  least 16 em wide: columns that do not fit move to the next row, and on
  a phone's pane they stack one under the other, in the order they are
  written. What decides is the width the note has, not the device: a
  narrow window stacks them too, a wide tablet puts them side by side.
- **What a block holds.** Anything: text, lists, tables, code, formulas,
  diagrams, pictures, callouts. Text inside `columns` but outside any
  `column` is a column of its own. A footnote defined in a column is
  drawn with the note's footnotes, at its end.
- **Nesting.** Columns may stand in a callout, a quote, a list item or a
  column. Only the outermost level sits side by side: columns inside a
  column are drawn one under the other.

In **live mode** the columns sit side by side and are edited where they
stand. Out of the caret's reach each fence is a thin band with nothing
in it; with the caret in the block the bands show a hairline and a chip
naming each column (`column · 40%`); with the caret on a fence line it
shows its source, to edit the width. A fence is reached by a click on
its band, by **Home** at the start of a column's first line, by a find,
or in source mode. The arrows go through the note in the order it is
written: **Right** at a column's last character goes to the next
column's first, **Down** on a column's last row to the next column's
first row — and out of the block after the last — and **Up** and
**Left** the other way. The gutter numbers the block's first and last
lines, with a bracket between them; source mode shows every line,
numbered, the fences coloured as a code fence's. The block's opener has
a fold arrow, which folds the block to its first line.

**Insert columns** writes two columns at the caret, on lines of their
own, with the first column's text selected so typing replaces it: the
**Columns** toolbar button, **Insert › Columns** in the editor's menu
(the Insert sheet on a phone), and **Insert columns** in the command
palette.

An export lays the columns out as the app does: the HTML page, the PDF
and the EPUB by the same rule, in CSS. Elsewhere — GitHub, Obsidian —
the `:::` lines show as text and the blocks one after the other; Pandoc
and Quarto read them as columns. Nothing is lost or reordered.

A few places keep the columns stacked, one under the other, where the
rest of the app sets them side by side: in live mode, a quote or a
callout of more than 2 000 lines, a quote inside another or inside a
list item, and a block with a folded section in it; and the read view
of a book or a recognized text, whose text can be selected. A heading in
a side-by-side column has no fold arrow of its own — the gutter has one
row for several columns — and folds inside its column where the columns
stack.

### Diagrams (Mermaid)

A fenced block whose language is `mermaid` is drawn as a diagram, in the
read view and in live mode alike:

    ```mermaid
    flowchart TD
      A[Start] --> B{Ok?}
      B -->|Yes| C[End]
    ```

Twenty-two kinds are drawn:

- **Flowcharts** (`flowchart` or `graph`): all four directions, the node
  shapes (the double circle `(((…)))` too), subgraphs (nested too, and
  joined by their names — `A --> S` or `S1 --> S2` reaches the box), every
  edge spelling and its label, the invisible link `~~~`, which places
  its nodes and draws nothing, and the look of a node or a subgraph —
  its fill, outline, outline width and text colour — given by `style`
  (`style B fill:#fef3c7,stroke:#d97706,stroke-width:2px,color:#000`) or
  by a class: `classDef warn fill:#fef3c7`, then `class B,C warn` or
  `B:::warn`, and `classDef default` for every node. A `style` wins over
  a class, and a class given later over one given earlier. A colour is
  written as `#rgb`, `#rrggbb`, `rgb(…)` or a CSS name; a fill with no
  `color` gets black or white text, whichever reads on it. Subgraphs are
  laid out as Mermaid lays them out: stacked in the chart's direction by
  the edges between them, never one over another. A subgraph's own
  `direction` is followed when no edge crosses its border and, as in
  Mermaid, ignored when one does; a node named in two subgraphs belongs to
  the first.
- **Sequence diagrams** (`sequenceDiagram`): participants and their
  aliases, an `actor` as a figure, every message arrow, notes, and the
  frames of `loop`, `alt`, `opt`, `par`, `critical` and `break` with their
  sections; the coloured background of `rect`, the `box` round some
  participants, the bar on a lifeline between `activate` and `deactivate`
  (or a message's `+` and `-`), and the numbers of `autonumber`.
- **Pie charts** (`pie`): the slices clockwise from the top with their
  shares, a legend (with each value under `showData`) and the title. Each
  slice has a colour of its own, told apart by colour-blind readers too;
  past eight slices the rest are gathered into "Other".
- **Class diagrams** (`classDiagram`): classes in three compartments —
  name and stereotype, attributes, methods — every UML relation with its
  ends, cardinalities and label, notes and namespaces.
- **State diagrams** (`stateDiagram`, `stateDiagram-v2`): states, the
  start and end `[*]`, forks, joins and choices, composite states (nested
  too) and notes.
- **Entity-relationship diagrams** (`erDiagram`): entities with their
  attributes and keys, and relationships ending in the crow's feet of
  their cardinalities, solid or dashed, with their labels.
- **C4 diagrams** (`C4Context`, `C4Container`, `C4Component`,
  `C4Dynamic`, `C4Deployment`): people, systems, containers and
  components — external ones, databases and queues too — as cards with
  their technology and description, inside nested boundaries, and the
  relationships between them; a relationship's direction (`Rel_U`,
  `Rel_L`…) is left to the layout.
- **Requirement diagrams** (`requirementDiagram`): requirements of every
  kind and elements, each with its attributes (a long text wrapped), and
  the relationships between them — `contains` with its circled cross, the
  others dashed with an arrow.
- **Gantt charts** (`gantt`): sections and their tasks on a time axis,
  every way of writing a start and an end (dates, durations, `after`,
  `until`), `done`, `active`, `crit` and milestones, the days `excludes`
  leaves out, the `dateFormat` and the `axisFormat`.
- **Timelines** (`timeline`): periods along a time line, their events
  under them, sections in a colour each.
- **User journeys** (`journey`): the tasks of each section with a face
  that shows how each went, and dots for the actors who took part.
- **Git graphs** (`gitGraph`): branches as lanes, commits with their ids,
  tags and types, merges and cherry-picks, left to right or top to bottom.
- **Kanban boards** (`kanban`): columns of cards, each with its ticket,
  assignee and priority. A note of your own that you move cards in is a
  [kanban board](kanban.md), not this diagram.
- **Quadrant charts** (`quadrantChart`): four named quadrants, the axes'
  ends, and points placed from 0 to 1 on each axis.
- **XY charts** (`xychart-beta`): bars and lines over categories, the
  values in round steps, upright or `horizontal`.
- **Sankey diagrams** (`sankey-beta`): flows written as CSV, drawn as
  bands as wide as their values between bars as tall as what passes
  through them.
- **Block diagrams** (`block-beta`): blocks in a grid of `columns`, as
  wide as the columns they `span`, empty cells with `space`, groups
  nesting a grid of their own, block arrows pointing any way, and edges
  between blocks.
- **Packet diagrams** (`packet-beta`): fields by their bits (`0-15`, `106`
  or `+16`) in rows of 32, each with its first and last bit's numbers, a
  field longer than its row going on in the next.
- **Radar charts** (`radar-beta`): axes as spokes clockwise from the top,
  curves with a value for each axis (in order or by axis id), rings as
  circles or polygons, `min`, `max`, `ticks` and a legend.
- **Treemaps** (`treemap-beta`): a tree written by indentation, each leaf
  a rectangle as large as its value's share, each section holding its
  nodes under its name; a leaf too small for its name is drawn without it.
- **Architecture diagrams** (`architecture-beta`): services with their
  icons (`cloud`, `database`, `disk`, `internet`, `server`; any other a
  plain box), junctions and nested groups, set on a grid by the sides
  their edges name (`db:L -- R:server` puts the server left of the
  database), each edge at right angles from side to side with its
  arrows and label.
- **Mind maps** (`mindmap`), the tree drawn left to right.

In any of them a label may write a character as an entity, as in Mermaid:
`&amp;`, `&nbsp;`, `&#65;`, or Mermaid's own `#quot;` and `#58;`. They are
written out after the line is read, so `#58;` puts a colon in a label
where a plain `:` would end it.

What only colours a diagram — C4's `UpdateElementStyle` and
`UpdateLayoutConfig`, a flowchart's `linkStyle`, and `style` or `classDef`
anywhere but in a flowchart — is read and drawn without, in the theme's own
colours. ZenUML, a plugin Mermaid itself
loads from outside, is left as source with a note saying so. While the caret is in the fence, live mode
shows the source again; a tap in the read view leaves it a diagram, and the
read view where it is. A syntax error
leaves the block as source, the offending line underlined and the
message under it ("Line 4: expected \"-->\" after \"--\""), so the
diagram is one edit away.

    ```mermaid
    sequenceDiagram
      Alice->>Bob: Hello
      alt is busy
        Bob-->>Alice: Later
      else
        Bob-->>Alice: Hi!
      end
    ```

The icon at the top right of a diagram opens it alone, to pinch and drag.
It opens whole and centred: a diagram larger than the screen is shrunk to
fit it, a smaller one keeps its own size, and the view never opens
enlarged. Pinch or scroll to zoom in (up to eight times its own size) and
drag to reach every edge; zooming out stops at the whole diagram, however
wide or tall it is. A double tap shows it at its own size where you tapped,
and a second one shows it whole again. Turning the device fits it again.
An export carries the diagram as SVG: the HTML, the PDF and the EPUB show
it, and outside Niman the block stays standard Mermaid.

Beside it, **Save as image** (the download icon) saves the diagram alone,
as **SVG**, **PNG** or **JPG**: pick the format from its menu, then where
the file goes, as for a note's export — outside the app through the
system's save dialog, or into a folder of the library (the note's own, to
start with). The file is the diagram as the note shows it, in the theme's
colours over the note's background, with a small margin round it: an SVG
stays sharp at any size and keeps its text as text; a PNG or a JPG is drawn
at three times its size, and a very large diagram is drawn smaller, to
4096 pixels on its longest side, where its SVG keeps it whole. The file is
named after the note and the diagram: its title when it has one (a pie's,
a Gantt chart's), otherwise its number among the note's diagrams — the ones
drawn, so an empty `mermaid` block or one inside a code block is not
counted — `Week - Diagram 2.png`.
The button is in live mode and in the preview, where the diagram is drawn,
on every platform; the source mode shows the text.

The engine is Niman's own, written in Dart and drawn on every platform;
there is no browser and no script inside the app.

**Diagram** asks which kind to make and drops a small `mermaid` fence of
it at the caret, on lines of its own, with its first label selected so
typing replaces it. It is the **Diagram** toolbar button, **Insert ›
Diagram** in the editor's menu (the Insert sheet on a phone) and **Insert
diagram…** in the command palette, in the source editor and in live mode
alike.

The picker lists the common kinds first, each with a line on what it is
for — flowchart, sequence, pie, Gantt, mind map, timeline, class and
state — and **All 22 kinds** shows every one the section above lists. It
is a sheet from the bottom on a phone and a dialog on the desktop. Each
kind starts from a few lines that show its shape (a flowchart with a
choice, a sequence with a reply), small enough to rewrite; a test holds
every one of them to parse and be drawn. The insert is one undo step.

#### Diagram builder

Seven kinds — **pie**, **flowchart**, **sequence**, **mind map**, **Gantt**,
**timeline** and **state** — carry a chevron in the picker, and choosing one
opens a builder instead of dropping a starter: a form that makes the diagram
without writing Mermaid. It starts from the kind's small example, ready to
edit.

- **Pie**: a title, a switch to show the values, and the slices as rows —
  the colour the pie draws it in, a label, a value with minus and plus (or
  typed), and a menu to delete. A value that is not above zero is marked,
  and **Insert** waits for it.
- **Flowchart**: the direction, then **Steps**, **Arrows** and **Groups** as
  three lists. A step has a shape — box, rounded box, pill, choice, circle,
  database and the rest of the fourteen Niman draws — a label and an id shown
  muted, which the arrows know it by; its menu colours it, puts it in a
  group, duplicates it or deletes it, and deleting a step says how many
  arrows go with it. **Step**, **Choice**, **Arrow** and **Group** add; an
  arrow is made or edited in a sheet (from, to, label, solid, dotted, thick
  or hidden line, its ends) with a button to swap its two ends, each a step
  or a group.
- **Groups** of a flowchart (Mermaid's subgraphs) are the boxes round some of
  its steps. **Group** puts the selected step in a new one, and a step's
  **Group** menu moves it to another or takes it out; what is added while a
  step is selected goes in its group. A group has a title, and in its menu a
  direction of its own, a colour, the group it is in and **Delete**, which
  keeps its steps. An arrow cannot join a group to what is inside it, and a
  group left with no step is no longer drawn: where moving a step would lose
  arrows for either reason, Niman asks first.
- **Sequence**: who takes part as chips (rename, participant or actor, move
  left or right, remove — with a word on the messages that go with it), then
  the messages and notes in the order they happen. A message has a sender,
  a receiver, its text and the look of its arrow; a note sits left of, right
  of or over one or two participants. **Message**, **Note** and **Reply** add;
  a reply goes back from the receiver of the message before it to its sender,
  dashed.
- **Blocks** of a sequence hold some of its rows: alternatives (`alt`), a loop,
  an optional part, things in parallel, a critical part, a break, or just a
  **shaded background**. **Block** adds an empty one, and **Put in a block**,
  in a row's menu, puts one round it. A block is a row where it opens and one
  where it ends, with what it holds set in between them: a row dragged there
  is in it, and what is added while a row of it is selected goes there too.
  **Add a section** gives it another (`else`, `and`, `option`). Deleting a
  block leaves what it held.
- **Activity, numbers and boxes** of a sequence: a message's **Activity** says
  whether its receiver becomes active or its sender stops being so, and
  **More** adds the same as a row of its own; one that ends where nothing was
  active is marked, since other Mermaid apps refuse it. **Message numbers**,
  under **More** too, numbers the messages from there on, from a number and by
  a step of your choice, or hides the numbers. A participant's **Box** puts it
  in a box with others, with a title and a colour.

- **Mind map**: the outline, a topic a row, each as far in as it is deep.
  **Topic** adds one after the selected one, and Enter in a topic starts the
  next. **Indent** puts the selected topic under the one before it, **Outdent**
  takes it out again; what is under a topic moves with it, and so it does when
  its row is dragged or moved from its menu. The menu also gives it an
  outline — a box, a rounded box, a circle, a hexagon or none — and deletes it,
  asking first when others are under it. The root stays.
- **Gantt**: a title, then sections and tasks, a row each. A task says from when
  to when it runs, and the selected one opens on what makes it so. **Starts** is
  a date — typed as the chart writes its dates, or from a calendar —, when the
  task before it ends, or after another task; **Lasts** is a number of days,
  weeks, hours or minutes, or it ends on a date or when another task starts. A
  task that would wait for itself is not offered. Its **Progress** is planned,
  under way or done, and it can be **Critical** and a **Milestone**. Under the
  rows are the **Days off** — days of the week and dates, which no task counts —
  and how the axis writes its dates. When a task others wait for is deleted,
  they keep the days they had.
- **Timeline**: a title, then sections, periods and the events of each, a row
  each. **Period**, **Event** and **Section** add after the selected row, and
  Enter in a period or an event starts the next event. A period moves with its
  events, and deleting it asks first; an event stays under a period.
- **State**: the flowchart's builder, with **States**, **Arrows** and
  **Groups**. A state is a plain one, a choice, or the bar of a **Fork or
  join**; **More** adds the last, and a **Start**, an **End** and a **Note**.
  There is one start and one end for the diagram and one for each group, tied to
  the selected state as they are added, and gone with their last arrow. A note
  is on a state or a group, left or right of it, and goes where that goes. An
  arrow has a label and no other look; a group — Mermaid's composite state —
  can be empty, and is then drawn as a state. The order the lists have is the
  one the text is written in, so an arrow inside a group comes with the group.

**Colour** offers none, eight ready ones, and **Other…** for any; in a
flowchart also the diagram's own classes (`classDef`) by their names. A colour
written by hand that is none of these stays, and shows as **Custom**.

Rows reorder by their handle, or with **Move up** and **Move down** in their
menu; every row is a labelled control, so the form
is the diagram for a screen reader, and the preview carries a one-line
summary. The preview is drawn by Niman's own engine from the text the
builder writes, so it is what the note will show; it follows the edits
after a short pause, and says calmly what is missing when there is nothing
to draw yet. The fit button puts a zoomed or dragged preview back.

**On the drawing.** What the form does, the drawing does too:

- **Select** with a tap: a step, an arrow anywhere along its line, a
  participant, a message, a note, a slice or the title of a pie; and, where
  nothing in it is, a group, a block, its section or a box. Its row in
  the form is selected with it, and the other way round. A tap on nothing
  lets it go. When the drawing is zoomed, the view follows what is selected
  as the layout moves it.
- **Type its text in place**: tap what is already selected, or double click.
  Enter or a tap elsewhere keeps the text, Esc puts back what was there.
- **Add and connect** from the round **+** of the selected step: a tap adds
  a step joined after it, and dragging it to another step or a group draws
  an arrow to that one. Let go on empty space it adds a step, as the tap
  does; back on its own step, or outside the drawing, it does nothing. Only
  the **+** starts an arrow: a drag anywhere else moves the view. A second
  **+** adds a step beside it, joined from the step before it. A participant
  has one too: dragged to another it adds a message, and a tap adds a
  participant with a message to it. An arrow from a step to itself is made
  in the form. A topic of a mind map has the two **+** as well, one for a topic
  under it and one for a topic beside it; the first, dragged to another topic,
  hangs that one from this one. So has a task of a Gantt chart: a tap adds a
  task after it, and dragged to another task, that one starts when it ends.
- **The bar** of the selection, beside it on the desktop and at the bottom
  on a phone: text, shape, colour, group and delete for a step; name, shape,
  box and delete for a participant; label, line, ends and delete for an arrow;
  text, arrow style, activity and delete for a message; text, where it sits
  and delete for a note; the title or text, the colour or kind, and delete for
  a group, a box or a block; text, shape, a level out, a level in and delete for
  a topic; text, progress, critical, milestone and delete for a task; text and
  delete for a section, a period or an event; text, shape, note, group and
  delete for a state. A pie has no bar: its values are in the form.
- **Keys**, once the drawing has been clicked: Enter or F2 opens the text of
  what is selected, Delete or Backspace deletes it.

**Undo and redo** have their buttons at the top, and Ctrl+Z and Ctrl+Shift+Z
or Ctrl+Y (Cmd+Z and Cmd+Shift+Z on a Mac). They go back through the builder's own edits, a
field typed in being one step, and give back what was selected. The history
ends with the builder: in the note, Insert or Save is one step.

On a phone the builder is a page of its own with **Insert** at the top, and
every kind but the pie has the drawing and the forms on two sides of a
switch, **Drawing** and **List**; a pie has its drawing over its form. On
the desktop it is a dialog, the form on the left, the preview on the right
and, under it, the Mermaid text being written, read-only. Ctrl+Enter
inserts (Cmd+Enter on a Mac); Esc or the close button asks before it
throws changes away. **Insert** writes a plain `mermaid` fence at the caret
as one undo step and puts the caret on the line after it, so in live mode
the diagram shows at once.

The note keeps nothing but that fence: no sidecar, no hidden comment. Mermaid
has no coordinates, so the layout is Mermaid's, and there is no dragging of
boxes.

##### Reopening a diagram

A diagram of one of these kinds already in the note opens in its builder
again: with the **Edit** button beside the diagram's full-screen button, in
live mode and in the read view, or with **Edit diagram** — in the editor's
menu and in the command palette — while the caret is in the fence, in the
source editor or in live mode. The builder opens on the diagram as it is,
titled **Edit flowchart** (or sequence, and so on) with **Save** in place of
Insert.

- **What it keeps as written.** In every kind but the pie, a line the
  builder does not edit but can put back is a locked row, **Kept as
  written**, that shows it as it is: a comment, a `click`, a participant's
  `link`, an accessibility text, a sequence's title, a directive
  (`%%{init: …}%%`), the front matter, a topic's `::icon(…)`, a Gantt
  chart's `todayMarker`. It says what it comes after, and is
  written back after it. If that is deleted the line stays where it was; its
  own menu deletes it. A comment at the end of a line goes on the line below
  (after a sequence's text a `%%` is no comment: Mermaid reads it as text);
  a `click` whose step was moved further down goes after the step, and a
  `link` or a title written in a `box` after the box, where every Mermaid app
  reads them. A participant's links are deleted with it.
- **What it refuses.** Anything else it could not write back with the same
  meaning keeps the diagram from opening: in a flowchart, an arrow longer
  than usual (`---->`) or in a spelling it does not offer (`<--`, `o--o`,
  `x--x`), a direction set apart from the chart's own, two groups with one
  name or a group with a step's, a `linkStyle` for an arrow there is not, and
  a `click` written before its step, which other Mermaid apps ignore;
  in a sequence, a participant created or destroyed on the way, a `link` of
  one not named yet, a note over three or more, and an `else` where it has no
  place; in a mind map, a class on a topic's own line (`:::urgent`);
  in a Gantt chart, two tasks with one id; in a state diagram, a class on a
  state (`:::hot`), parallel regions (`--`) and a group whose name an arrow
  outside it used first; in a pie, any comment or directive, and a slice that is not above zero; and in any of them
  something defined twice in different ways, an id it cannot write back, or a
  line Mermaid itself does not read. A dialog
  names the line of the note and says in words what is there; **Edit as
  text** puts the caret on that line (from the read view it switches to the
  editor first), and Cancel leaves everything as it was. Nothing is ever
  dropped or rewritten to make a block fit.
- **Too big.** A block of more than 300 rows (slices; steps, arrows and
  groups; participants and what happens between them; topics; the rows of a
  Gantt chart or a timeline) is refused the same way. It is not a matter of speed: such a diagram cannot be read in the
  preview, and a form of hundreds of rows is a poor way to work on it. The
  text is the better tool. A fence inside a quote or a list is refused too,
  since the builder does not reach into other blocks.
- **Save.** Save replaces the fence's body, as one undo step, with the
  diagram in the builder's own form (indentation, `graph` written as
  `flowchart`, one statement to a line, `A & B --> C` as two arrows) and
  puts the caret on the line after the fence. If nothing was changed,
  nothing is written. Before it writes, Niman checks that the fence in the
  note still says exactly what was read when the builder opened — sync or
  another window may have changed it — and if it does not, it does not
  overwrite it: it says so, and offers to add the result below the block as
  a new diagram, or to discard it.

### Mind map

**Insert mind map**, in the command palette, drops a small `mermaid` fence
at the caret with a `mindmap` in it: a root and one idea under it.

**Convert list to mind map** replaces the list at the cursor with a
`mindmap` fence as one undo step, so Ctrl+Z brings the list back. It is
in the command palette, and in the editor's Tools sheet on a phone. One
outermost item becomes the root; several get a root to hang from. A
paragraph or a code block an item holds joins that item's words, and the
cursor may stand in one. The **Tools** section below lists the sheet.

### Lists of tasks

A fenced block whose language is `todo` is drawn as a live list of tasks from
`todo.txt` and `done.txt` — the tasks that link the note, or any filter of the
whole list — in the read view and in live mode, and printed as it is in an
export. With the caret in the block it shows its source, coloured. The lines it
takes, its errors and its Add task are described with the tasks:
[A list of tasks in a note](tasks.md#a-list-of-tasks-in-a-note).

### Lists of notes

A fenced block whose language is `view` is drawn as the notes a search finds, as
a table, cards, columns or counts, and follows them as they change:
[the view block](view-block.md).

## Tools

The toolbar's **Tools** button opens the editor's extra tools. They are
not formats: each one reads the note, or a part of it, and writes
something back. The Eisenhower matrix is the exception, an insertion
that reads nothing. Both editors offer the same tools, and a tool that
has nothing to work on in this note is listed greyed with the reason
rather than hidden.

### Indenting a list item

Tab, Shift+Tab and the toolbar's indent and outdent (`Ctrl/⌘+M`,
`Ctrl/⌘+Shift+M`) move a list item to where its list says, not by a fixed
number of spaces: Markdown only nests a line under an item when it is indented
to that item's content, which is three columns for `6. `, four for `10. `, two
for `- ` or `- [ ] `.

- **Indent** nests the item under the item above it at its level. An
  ordered item starts the sublist at `1` (or goes on from the last number of a
  sublist already open under that item); a bulleted item keeps its bullet. The
  lines under the item that belong to it move with it. The items that were
  numbered one by one after it close up (`8.` becomes `7.`); a list numbered
  any other way is left as written. Enter on `6. foo` and then Tab on the empty
  `7. ` gives `1. ` under `6.`, with the caret ready to type.
- **Outdent** is the inverse: the item goes back to its parent's indent, takes
  the number after the parent's when both are ordered, and the parent's next
  siblings make room. An item with no parent loses up to the indent width of
  its own indent.
- The first item of a list has nothing to nest under, so it moves by the
  indent width (Settings, 2–8). So does every line that is not a list item,
  but for a blank line among several selected lines, which is left blank rather
  than given trailing spaces.
- On several selected lines, each item is placed by the same rule; items
  selected together move together, and an item selected with its own children
  keeps its shape. Inside a quote or a callout the rule is the same, behind the
  `>`.
- A selection that ends at the very start of a line — a triple click, or
  Shift+Down from the start of a line — does not include that line, here and
  in every command that works on the lines of the selection (the list, quote,
  numbered-list, checklist, heading and Body commands).
- With the caret on a line that is not a list item, Tab puts the indent at the
  caret and Shift+Tab takes back the spaces right before it, so one undoes the
  other wherever the caret is; with none before it, Shift+Tab takes up to the
  indent width of the line's leading spaces. Only spaces are ever taken.
- In a fenced code block, a math block or the frontmatter a line is text
  whatever it says: Tab and Shift+Tab only add and take spaces — at the caret,
  or at the start of each selected line — and nothing is nested or renumbered.
  The same holds for a selection that reaches into code from the lines above.

### Line commands

The editor has the commands every code editor has for working on whole
lines. Each is one undo step, is in the command palette (**Editor**), and has a
key that can be changed in Settings → Keyboard shortcuts; on a phone the
palette is the way to them. They work on the lines the selection touches, and a
selection that ends at the very start of a line does not touch that line, as for
the other commands on lines.

- **Move line up / down** (`Alt+↑` / `Alt+↓`) moves the lines one place, the
  selection staying on them. A folded heading moves with its section, and a
  line that meets a folded section goes past all of it; the fold stays on the
  heading. The last line of a note that does not end with a line break is still
  the last one afterwards, and a note keeps its own line endings, CRLF
  included.
- **Duplicate line up / down** (`Shift+Alt+↑` / `Shift+Alt+↓`) copies the lines
  above or below them; the selection goes to the lower copy for *down* and stays
  on the upper one for *up*, so pressing it again goes on from there. A copy of a
  folded heading is folded too.
- **Delete line** (`Ctrl+Shift+K`) deletes the lines with their line breaks,
  and a folded heading with its section. The caret goes to the line that took
  their place, in the column it was in.
- **Insert line below / above** (`Ctrl+Enter` / `Ctrl+Shift+Enter`) opens a new
  line, the way Enter at the end of the line does: a list item or a quote line
  starts the next one with its marker or its marks — also an empty item, which
  Enter would end the list on — and a numbered list is numbered on (above the
  item, the new item takes its number and the following ones are one up). Below a
  folded heading is below its section, and in code, maths or the frontmatter the
  new line is empty. In a table in live mode these two keys keep leaving the
  table, as they always did.
- **Select line** (`Ctrl+L`) selects the lines with their line breaks; pressed
  again, it takes one line more.

On a Mac `⌥↑` and `⌥↓` already go to the start and end of the line, so move is
`⌃⌥↑` / `⌃⌥↓` and duplicate `⇧⌃⌥↑` / `⇧⌃⌥↓`; the others are `Ctrl` with `⌘`
instead: `⇧⌘K`, `⌘↩`, `⇧⌘↩`, `⌘L`. A key does nothing while a text field outside
the note — the search box, a rename — has the keyboard, so it stays what that
field means by it; the palette and the menus run the commands whatever has the
focus. The commands work in the editor, in Source and in Live mode alike: the
palette offers them, and the keys answer, while the note is open in an editor —
not while it is shown only as its preview.

### Line transforms

More commands work on the selection or the lines it touches. Like the line
commands they are one undo step each, in the command palette (**Editor**),
changeable in Settings → Keyboard shortcuts, and offered while the note is open
in an editor. Toggle comment and Join lines ship with a key; the case and sort
commands ship with none, as in VS Code.

- **Toggle comment** (`Ctrl/⌘+/`) wraps the selection — or, with a caret, the
  line, from its first character to its last — in `<!-- … -->`, the comment
  every Markdown renderer hides (Obsidian's `%%` is not Markdown). With the
  caret or the selection inside a comment, or on a line that is one, it takes
  the markers off instead, with the space either side and the lines the markers
  stood alone on; a comment of several lines comes off whole. Comments do not
  nest, so text that holds a `-->` is left as it is. On an empty line it opens
  an empty comment with the caret inside.
- **Join lines** (`Ctrl/⌘+J`) joins the selected lines — or the caret's line and
  the next — with one space. What opens each line after the first is left out:
  its quote marks, its list marker and its task box; a line with nothing after
  them adds nothing. The caret goes to the join.
- **Transform to upper case, lower case, title case** change the selection, or
  the word at the caret, which stays where it was. A word is what the caret
  moves by (letters, digits and underscores, an accent staying with its
  letter), and in a title an apostrophe between two letters belongs to it:
  `don't` is `Don't`.
- **Sort lines ascending, descending** sorts the selected lines the way a
  table's column is sorted: numbers as numbers, the rest without regard to
  case, equal lines in the order they had. The last line of a note that does
  not end with a line break is still the last one afterwards.

### Matching bracket

With the caret right after or right before a `(`, `[` or `{` or its closer, the
bracket and the one it pairs with are boxed, in Source mode and in the code of
Live mode; a bracket with no pair is boxed in the error colour instead. The
bracket before the caret is the one looked at first. Nothing is boxed while
something is selected.

The pair is found when the caret moves, not as the note is drawn, and the
search is bounded so it costs nothing on a huge note: it reads at most 10 000
characters from the bracket, and never goes out of the block the caret is in
— a paragraph, a list item, a code block — so a `(` and a `)` in two paragraphs
are no pair. Each kind is counted on its own, so the `[` and `{` between a `(`
and its `)` are not looked at. In prose the brackets inside a code span are
left out; in a code block everything in the block is counted, as code is
written with brackets that nothing else says anything about. An escaped
bracket counts like any other, and in a table that Live mode draws as a grid
nothing is boxed, as there is no source to box.

**Go to matching bracket** (`Ctrl+Shift+\`, `⇧⌘\` on a Mac) puts the caret on
the other bracket of the pair: after a closer, before an opener, so that
pressing it again comes back. It is in the command palette (**Editor**), is
changeable in Settings → Keyboard shortcuts, and is offered while the note is
open in an editor. Where the backslash needs `AltGr`, as on an Italian or a
German keyboard, give the command another key there.

### Smart typography

**Settings → Editor → Smart typography** (off by default, per library) sets
quotes, dashes and ellipses as you type, in Source mode and in Live mode:

- a straight `"` or `'` becomes the quotation mark of the language — `“…”` for
  English, `„…“` for German, `«…»` for Italian, `«…»` for French and so on —
  opening after a space, a line's start or an opening bracket, closing
  elsewhere; a `'` after a letter is the apostrophe `’`. The language is the
  note's own (its `lang:`, see [Spellcheck](#spellcheck)) or, when it has none,
  the interface's. A quotation typed whole keeps its pair, as brackets do: the
  closing mark is stepped over, and a quote typed over a selection wraps it;
- `--` becomes an en dash `–`, and a `-` after that an em dash `—`;
- `...` becomes an ellipsis `…`.

It never acts in a code block, a code span, maths, the properties, a link, a
wikilink, a tag or an HTML block; nor on a line made of dashes alone (a
thematic break, a heading's underline, a table's delimiter row), nor after the
`<!` of a comment. The replacing of a dash or of an ellipsis is a step of its
own: one undo gives the characters back as you typed them. Text already in the
note, pasted or typed before the setting was on, is not touched.

### Tables in the source editor

A table is text there, and the keys that move through one in live mode work on
it too (#1407):

- **Tab** goes to the next cell and **Shift+Tab** to the one before, the cell's
  text selected (with nothing in it, the caret between its pipes), going on
  over the rows; **Tab past the last cell adds a row**, one undo step. With
  several lines selected Tab still indents them, and outside a table it indents
  as ever.
- **Format table** (in the command palette, and in the live table's context
  menu; it has no key as shipped, so give it one in Settings → Keyboard
  shortcuts) pads every column to its widest cell so the pipes stand under one
  another, in the source editor and in live mode alike, as one undo step with
  the caret at its place in the text of its cell. The delimiter row is dashed
  to match and keeps each column's alignment: `:--` left, `:-:` centred and
  `--:` right, the cells' text aligned the same way. Width is measured in
  grapheme clusters, a Chinese, Japanese or Korean character, a fullwidth form
  or an emoji counting for two columns and an accent written as a combining
  mark for none, so a table of such cells lines up in a monospaced face. A
  row that is short is filled in and one that is long widens the table; the
  outer pipes are written if the table had none. The cells' text, trimmed, is
  never changed, and a table that is padded already is left and leaves no undo
  step. Nothing happens with the caret outside a table.

Tab needs a keyboard, and a phone's has none; on a phone Format table is in the
command palette, and in the live table's context menu.

### Go to heading, Go to line

Two modes of the command palette move through a long note, and two commands
step through its headings. All four are in the palette (**Editor**) and have a
key that can be changed in Settings → Keyboard shortcuts.

- **Go to heading…** (`Ctrl+Shift+G`) lists the note's headings, indented by
  level, with the one the caret is under selected. Typing filters them, every
  word typed having to be in the heading, the best match first; `Enter` goes
  there, with the caret at the start of the heading's text and the heading at
  the top of the view. A heading inside a folded section unfolds it. It reads the
  outline the editor already holds, so it works on a note of any length, and it
  works while the note is shown only as its preview too.
- **Go to line…** (`Ctrl+G`) asks for a `line`, or a `line:column`, counted from
  1: `120` goes to line 120, `120:8` to its eighth character. A number past the
  note goes to its last line, one past the line's end to the line's end, and the
  row under the field says where the number lands before `Enter` goes there. The
  caret goes to the middle of the view.
- **Next heading** (`Ctrl+PageDown`) and **Previous heading** (`Ctrl+PageUp`) go
  to the first heading below the caret's line, or the last one above it, the same
  way; nothing happens past the first or the last.

On a Mac Go to line is `⌃G` — `⌘L` is Select line — and Go to heading `⌃⇧G`;
the next and the previous heading are `⌃⌘↓` and `⌃⌘↑`. The keys do nothing
while a text field outside the note has the keyboard; the palette runs the
commands whatever has the focus. Go to line and the two steps work while the
note is open in an editor, source or live; Go to heading also in the preview.

### Folding

A fold arrow stands in the gutter beside the first line of what can be folded;
a click folds it to that line, and the arrow turns to say it is folded. What
folds:

- a **heading**, with the section under it up to the next heading of its level
  or above (when it has two lines or more under it);
- a **list item** with something under it: its sub-items and the lines that
  continue it, up to the next item of its own level;
- a **fenced code block** or a **math block**, folded to its opening line;
- a **quote** or a **callout** of more than one line, folded to its first line;
- a `columns` block, folded to its opener (see [Columns](#columns)).

Folds nest: a folded item inside an unfolded section is still folded when the
section is opened. Folding works in the editor, source and live alike, on a note
of any length: where a range ends is read off the note's blocks, which the
editor already holds, so folding a section of a 300 000-line note costs what its
blocks do and no line of the note is read to find it.

The arrows stand in the gutter, between the line numbers and the text. With the
line numbers off (Settings → Editor) they stand alone in the margin to the left
of the text, which does not move: an open arrow fainter, a folded one in full.
The three commands below do not need the gutter at all.

Three commands work on the folds: **Toggle fold**, **Fold all** and **Unfold
all**, in the command palette (**Editor**) and changeable in Settings →
Keyboard shortcuts. *Toggle fold* (`Ctrl+Shift+[`, `⌥⌘[` on a Mac) folds the
range the caret's line opens, or unfolds it when it is folded; on a line that
opens none it folds the innermost range around the caret — the code block or the
callout it is in, the list item, the heading's section — and puts the caret on
the line the fold leaves. *Fold all* folds every heading, item, code block and
quote of the note (not what stands in a side-by-side column); *Unfold all* opens
every fold. Those two have no key as shipped, as in VS Code, where they are
chords; `[` needs a key of its own, so on a keyboard that types it with `AltGr`
the key is to be changed in Settings.

The caret, a find, Go to heading and the next and previous heading open a fold
they land in, as a heading's has always been opened.

**Folds are kept with the note on this device**, as the caret and the scroll
are: closing the note and opening it again, or restarting the app, puts them
back. Each is kept as its line and a hash of what the line says (its first 80
characters), a few bytes a fold, so every fold of a note is kept, however many.
A note changed outside the app — by sync, or another editor — gets each fold on
the nearest line, within 60 lines of where it was, that still says the same,
and one whose line is gone, or no longer opens anything, is let go; folds that
all moved by the same number of lines are put back a line each.

### Move to tasks

Turns the checkbox items under the cursor or the selection into tasks of the
Todo place and takes them out of the note. It is also on the context menu and in
the command palette, and is described with the tasks:
[Move to tasks](tasks.md#move-to-tasks). Listed greyed with the reason where
the cursor is on an item with sub-items or on no checkbox item, and not
listed while the library has Todo off.

### Count a list

Turns a list into a checklist of totals — *who ordered what* into *what
to buy*.

Each row is cut at its first separator and the rest split on commas, so
`Alessandro - acqua naturale, brioche` counts as two values. The sheet
shows which list it is about to count (a picker, when the note has
several), how it will read each row, the order the totals come out in,
and a preview of exactly what it would write. The four readings are:

| Reading | `Chiara - succo, brioche` gives |
| --- | --- |
| Name - values | `succo`, `brioche` |
| Name: values | the whole row (no colon in it) |
| Values, comma separated | `Chiara - succo`, `brioche` |
| The whole row, as one value | `Chiara - succo, brioche` |

The dash may be a hyphen, an en dash or an em dash, and needs a space
only before it. A row with no separator counts as one value, so a plain
shopping list with repeats works too. Two spellings of one value count
together under the first one seen: `acqua naturale` and `Acqua naturale`
are one line.

The result is written under the list as ordinary Markdown:

```markdown
- [ ] brioche: 7
- [ ] succo pesca: 5
- [ ] macchiato: 3
```

Nothing marks the block as generated — its shape is what identifies it.
Run the tool again after the list changes and that block is replaced
rather than a second one written, and **a total you had already ticked
stays ticked**; a total that no longer appears takes its tick with it.
Move the block away from its list and the next run will not find it, and
will write a new one under the list.

It counts strings, not ideas: `tramezzino`, `tramezzino cip` and
`tramezzino olive` are three totals, not three of one. Grouping them is
yours to do.

### Eisenhower matrix

**Insert Eisenhower matrix** writes a grid of urgent against important,
with the four quadrants to put tasks in:

|  | Urgent | Not urgent |
| --- | --- | --- |
| **Important** |  |  |
| **Not important** |  |  |

It is also **Insert › Eisenhower matrix** in the editor's menu (the Insert
sheet on a phone), and **Insert Eisenhower matrix** in the command
palette. It needs no list and asks nothing: run it again and a second
matrix is written under the first, since the caret it leaves is in the
first one.

The labels are the app's language at the moment the tool runs, so in
Italian the same insertion reads `Urgente`, `Non urgente`, `Importante`
and `Non importante`. Changing the app language later does not rewrite a
matrix already in a note: it is plain Markdown, written once.

The grid is an ordinary GFM table, so GitHub, Obsidian and every export
read it, and the table tools work on it — Tab from cell to cell, **Row ›**
and **Column ›** to add and remove. It goes on lines of its own, a blank
line kept from the text around it, as one undo step, and the caret lands
in the first quadrant, ready to write a task.

## Preview

The note is one pane, and it holds one of the two: the editor you write
in, or the rendered note you read. The eye flips between them — in the
note's status row on a wide window, in the app bar on a phone, or *Show
preview* / *Show editor* in the palette anywhere. On a tablet the eye is
**Edit | Read**, a pair at the top of the note beside its ⋮, the one on
screen selected (#1266); in a narrow pane it keeps the two icons and
names them in their tooltips. What you leave behind
keeps its place: the caret, the undo history, the typeset math and the
images are all there when you come back. The note stays where you were
reading it, too: flipping to the preview, back to
the editor, or between source and live keeps the line at the top of the
pane at its top, however differently the two draw what is above it.

The rendered note shows Markdown, math, diagrams, and fenced code
coloured by the language its fence names.

Extras: word count, heading outline, [folding](#folding).

### Read aloud

A note is read aloud (#1476) from its ⋮ menu (**Read aloud**) or from the
palette (*Note: Read aloud*), on every platform that has a voice
([platforms](platforms.md#reading-a-book-aloud)). In the editor the voice
starts at the paragraph the caret is in; in the preview, at the paragraph at
the top of the view. The language is the one the note names in its `lang:`
property (`lang: it`, `lang: pt-BR`), else the app's; with no voice
installed for it, Niman says so and offers the default one, as for a book.

The controls are a book's: a player under the note with the place, how far
into the note along its top edge, stop, the paragraph before and after, play
and pause, the speed and a sheet for the voice. In the preview the sentence
spoken is marked and the view follows it; scroll away by hand and the voice
goes on, **Back to the voice** bringing the view back. In the editor nothing
is marked and the caret stays where it is. What is read is the text of the
note — headings, paragraphs, list items, quotes; the frontmatter, code,
tables and pictures are skipped, a link reads as its words. A change to the
note stops the reading: the voice was following the lines as they stood.
A long note is read a part at a time, so it starts at once. Voice notes
(`type: audio`) have no entry: their body is a list of clips.

The word count is of your words, not of the Markdown around them. The
marks at the head of a line — a heading's `#`, a list's `-` or `1.` and
its task box, a quote's `>` — are not counted, so `## Title` is one word
and `- [ ] buy milk` is two. A line that is only syntax counts for
nothing: a rule (`---`, `***`), a table's `|---|---|` row, the pipes
between a table row's cells and the lines that open and close a code
fence. The frontmatter at the top of the note, between its two `---`
lines, is not counted either. The words inside a code block are.

**A word goal.** A note whose properties have a `goal:` — a whole number of
words, `goal: 1500` — shows its progress in the status row: a thin bar and
`812 / 1500` where the word count is, a check mark once the goal is reached.
The tooltip says it in words. It counts as the word count does, a huge note
included, and follows the edits and the property: change or remove `goal:` in
the properties panel or in the source and the row follows. A `goal:` that is
not a positive whole number is ignored, and the count shows as ever.

## Images

Pasting or inserting an image copies the file into the library — notes
never carry base64 blobs. The note references the copied file, in the
library's link format: `![[assets/…png]]`, or, in a library that writes
Markdown links, `![photo](../assets/…png)` — written from the note's
folder, as a dropped file's link is, so another Markdown tool, the
Markdown export and a browser opening an HTML export all find it. A link
written from the library root by an older Niman still shows.

## Spellcheck

Every platform spellchecks: the system and the keyboard (IME) on
Android, hunspell on Linux, the system's own checker on Windows, macOS
and iOS. Everywhere but Android the dictionaries are chosen per library
(`spellDictionaries`, a list of names in selection order; empty = locale
default): hunspell dictionaries on Linux, the languages the system offers
on Windows, macOS and iOS. A word passes when any selected dictionary
knows it. The same languages are the ones Search finds the other forms of a
word in (see [search](search.md#the-languages-of-the-forms)); changing them makes
the library's notes be read again for it, in the background.

**Settings → Editor → Check spelling** turns the underlines off and on. The
choice is the library's, kept on this device: it holds after a restart, and
another library keeps its own.

Every platform with a checker of its own (Linux, Windows, macOS and iOS)
additionally has a per-library personal dictionary: right-clicking
a flagged word in either editor offers *Add to dictionary*, which writes
the word to `<library>/.niman/dictionary.txt` (one word per line, next
to `settings.json`). A personal word always passes, whatever the
engines say, and its underline clears on the next scan. Words are read
case-insensitively but stored as first typed. The file travels with the
library, so different libraries can carry different vocabularies; it
survives app restarts, and the WebDAV sync merges it word by word, so
a word added on one device is known on the others.

**A language per note.** A note whose properties have a `lang:` — a language
code, `it`, `en-GB`, `pt_BR` — is checked in that language, whatever the
library chose: a library that mixes languages no longer flags the words of
every note that is not in the first of them. The dictionary is the one the
machine has for it (`en-GB` finds `en_GB`; `en` takes the library's own
English dictionary, else the first one there is), loaded in the background as
the library's are, and kept for the other notes of that language. A language
the machine has no dictionary for checks nothing, and the pane says so. The
panel has the choice as well: its **Language of this note** menu lists the
languages the machine has, writes `lang:` in the properties (made if the note
has none) and takes it out again with **Library's languages**; it is one undo
step like any edit of the properties. The spelling panel's list, the underline
and the context menu's suggestions all follow the note's language, and so does
the [smart typography](#smart-typography)'s choice of quotation marks.

The spelling panel lists the note's misspellings, each with the checker's
suggestions; tapping one replaces the word. The panel opens at once on
any note, however long: it checks the note a little at a time, with a
bar showing how far it has got, and the list fills as it goes. The suggestions arrive just after the words they
belong to. A fix updates the list on the spot, without checking the
whole note again. The panel lists at most 200 words; when a note has
more it says so, and **Check again** lists the next ones once some are
fixed.

Wherever the wide layout shows the panel, the review is its **Spelling**
pane — beside the note, or over it on a narrower window (#712): you keep
writing while it is open, and it checks the note again after each edit,
once you pause. A
click on a word selects it in the note; **Ignore** takes the word off the
list for as long as the note stays open, however much you edit it and even
if you close the pane and open it again (it is not remembered after that:
**Add to dictionary** adds it to the library's words for good). The list
stays on screen while the note is checked again, and if the note changed
under a word before you used it, nothing is replaced: the list is
refreshed instead. A phone, and a window too narrow for the wide layout,
opens it as a sheet over the note from the status row's button.
