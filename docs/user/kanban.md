# Kanban boards

A **board** is a note whose frontmatter says `type: kanban`. The app shows
it as columns of cards instead of a document: you move a card by dragging
it (or from a menu), tick it, edit it and add the next one. It is still an
ordinary `.md` file — the pencil beside the ⋮ (on a phone, the first entry of the ⋮) opens the raw editor — and
everything the board writes is plain Markdown, so the same file reads as
sections and tasks in any other editor.

Kanban boards are one of the [Features](features.md). Switched off, a
board opens as plain Markdown with its `type:` kept.

```markdown
---
type: kanban
---
## To do
- [ ] Write the brief #work
- [ ] Book the venue due:2026-11-10

## Doing
- [ ] Draft the slides
  Outline first, then visuals.

## Done
- [x] Pick the date
```

The body is the format of the Obsidian Kanban plugin, but what makes a note
a board is different: here it is `type: kanban` in the frontmatter, while
Obsidian marks its boards with `kanban-plugin: board`, which Niman does not
read. A board made in Obsidian opens here as a board once `type: kanban` is
added to its frontmatter. A board made here carries no `kanban-plugin` key,
so Obsidian shows it as a plain note until that key is added there.
Obsidian's `%% kanban:settings %%` footer is kept untouched at the end of
the file.

Create one with **Board** in the phone's **New** sheet, the **New** menu on the
wide layout's rail, **New Kanban board here** on a folder, or the command palette. A new
board has three empty columns: *To do*, *Doing* and *Done*.

## How the file is read

- A **`##` heading is a column**; its text is the column's name.
- A **list item at the top level of a column is a card** — with a box
  (`- [ ]`, `- [x]`) or without (`- text`). Its first line is the title;
  the lines indented under it are its body.
- A card shows its `#tags` and its `due:YYYY-MM-DD` as chips, and a link
  in its title follows as it does in the read view.
- The order of the columns and of the cards is the order in the file.
  Nothing else holds it.
- Anything else — text before the first column, a paragraph between
  cards, a heading of another level — stays where it is and is not a
  card.
- Ticking a card does not move it, and moving a card into *Done* does not
  tick it.

Every change rewrites only the lines it touches; the rest of the file
keeps its bytes, line endings included. One change is one step of the
note's undo.

## On a computer and a tablet

A window wide enough shows the columns side by side, scrolling sideways.

- **Drag** a card to another column or within its column; a bar shows
  where it will land. With a finger, press and hold the card first.
- **Tap** a card to select it, tap its title again to edit it; `Enter`
  saves, `Esc` cancels.
- **Add a card** with the dashed field under a column's title (on a phone,
  at the foot of the column's cards) and a **column** with the one after the
  last column. The field takes the typing at the first click. The column's ⋮ renames
  or deletes it.
- A card's ⋮ (or a right-click) moves it left, right, up or down, and
  deletes it.

Keys, on the selected card: `Alt+←` / `Alt+→` move it to the neighbouring
column, `Alt+↑` / `Alt+↓` within its column, `Enter` edits, `Space` ticks,
`Delete` removes, the arrows move the selection.

## On a phone

A phone, or a tablet's narrow pane, shows **one column at a time**: tabs along
the top carry each column's name and its number of cards, and swiping changes
column. On a desktop a narrow pane keeps the columns side by side and scrolls
them.

- **Press and hold** a card for its sheet: **Move to…** lists the other
  columns and puts the card at the end of the one you pick; **Move up**
  and **Move down**, **Edit** and **Delete** follow. There is no
  dragging across columns here.
- The ⋮ beside the tabs renames or deletes the column on screen, and **+**
  adds a column.

## Without dragging

Every move has a way that needs no drag — the keys, the card's menu, the
phone's sheet. A screen reader reads a card as *Card 2 of 5, column
Doing*, offers the moves as actions on it, and announces where a card
went.

## Limits and collapsed columns

A column can have a **card limit**, and a column can be **collapsed**. Both
are written in the board's own frontmatter, keyed by the column's heading,
so they travel with the file and read the same wherever it opens:

```markdown
---
type: kanban
limits: {Doing: 3, "To do": 8}
collapsed: [Done]
---
```

- **A limit** is set from the column's ⋮ (**Set card limit…**; **Clear the
  limit** takes it away). The column's count then reads `3/3`, and goes red
  once the column holds more than its limit allows. The limit is a warning,
  not a rule: a card can still be moved in.
- **Collapsing** (**Collapse column** in the ⋮) folds the column into a
  narrow lane with its name and count on a wide window, and hides its cards
  behind **Expand column** on a phone. Opening it again takes the line out.
- Renaming a column takes its limit and its collapse along; deleting it takes
  them away. A name no column has is kept in the frontmatter, unread.

Only the `limits` and `collapsed` lines are ever rewritten; every other byte
of the board keeps its place.

## A board over a tag

A board can show the **notes that carry a tag** instead of cards written in
it. Its frontmatter says which tag, which field to group by, and the columns:

```markdown
---
type: kanban
query: #work
group: status
columns: [To do, Doing, Done]
---
```

- **`query: #work`** names the tag; its cards are the notes tagged `#work`
  (the first 500 by path; a line over the board says *Showing the first 500
  of N* when the tag has more).
- **`group: status`** is the frontmatter field of those notes that sets the
  column (`status` when the line is left out); **`columns:`** lists its
  values in the order the board shows them. A note whose field is missing, or
  holds a value the list does not have, sits in a **No column** lane in front,
  which only shows when there is such a note.
- **Moving a card** rewrites that field in the card's own note: one line of
  its frontmatter, through the same save as an edit in the editor, so the
  note's version history ([editing](editing.md)) keeps what it was. A note
  that is open with changes you have not saved is saved first, as a
  [replace](search.md) does, and its editor shows the new field; if it will
  not save, the card stays where it was and the board says so. The order of
  the cards in a column is the notes' path order: there is no manual order.
- **Tapping** a card opens its note. The card's ⋮ lists the columns to move
  it to; on a wide window a card can also be pressed and held, then dragged
  onto another lane.
- Limits and collapsed columns are kept in the board note's frontmatter, as
  above. Columns are added, renamed and deleted in the frontmatter (**Edit as
  Markdown**).

The body of the board note is not read. The board follows the notes as the
index sees them, so a note changed from another app shows up once the library
has scanned it.

## Export

HTML, PDF and EPUB draw the board: see [export](export.md#what-each-format-is). A
board of up to four columns prints on A4 landscape (on another paper,
as many as fit: see [export](export.md#what-each-format-is)).

## Not yet

Several boards in one view, and cards that are notes of a board written in
Markdown (rather than tagged notes), are tracked in #1171. A board over a
query of more than one tag, a manual order inside a column of a tag board and
new columns made from the board itself are not built.
