# Kanban board (#1154)

A note with `type: kanban` is a **board**: columns of cards, shown and
edited as a board on a phone, a tablet and the desktop. Written before the
code (2026-10-22), as the design the implementation issues follow. Nothing
is built under #1154.

The constraint that shapes all of it is the app's first rule: **the disk is
the source of truth.** A board is one `.md` file that reads as an ordinary
note — sections and tasks — in any other editor. The view only rewrites
lines of it.

## The note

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

This is the format of the Obsidian Kanban plugin, so a board made there
opens here and the other way round.

- **`type: kanban`** makes it a board. Like `type: slides` and
  `type: flashcard`, it opens in its own view wherever it is opened from,
  and **Edit as Markdown** shows the text.
- **A `##` heading is a column**; its text is the column's name.
- **A top-level list item is a card.** `- [ ]`, `- [x]` and a plain `- `
  are all cards; the box, when there is one, stays as written.
- **A card's first line is its title.** The lines nested under it (by
  indentation) are its body.
- **On the card**, read from its lines with the parsers the app already
  has: `#tags`, `due:YYYY-MM-DD`, links and wikilinks, pictures.
- **Order is the file's order**, for the columns and for the cards. There
  is no other source of order.
- Text before the first `##` (and any line that is neither a heading, a
  card nor a card's body) is **kept where it is** and is not a card.
- The Mermaid `kanban` fence is unchanged: a read-only diagram.

## Round-trip rules

- An edit rewrites **only the lines it touches**. Every other line keeps its
  bytes, line endings included; a moved card keeps its bytes apart from the
  leading spaces. The model is `moveSubtree` in `list_parser.dart`, and the
  write goes through `NoteKindHost.applyEdit`.
- Obsidian's `%% kanban:settings %%` footer (and the fenced block after it)
  is **read and kept untouched**, never written by Niman.
- A heading level other than `##` inside a board is prose, not a column.
- A card moved to an empty column lands right under its heading; a card
  moved to the end of a column lands before the blank line that separates
  it from the next heading, so the file's spacing is kept.
- Undo is the note's own: one board edit is one `applyEdit`, hence one step.

## The view

One model, three shapes (every platform ships every feature; the shape
adapts to the surface).

### Desktop and tablet in landscape

- Columns side by side, each a fixed width, the board scrolling
  horizontally.
- A card dragged between columns and within one, which rewrites the lines.
- A card edited in place; **Add a card** at the end of each column and
  **Add a column** at the end of the board.
- Keyboard: `Alt+←/→` moves the focused card to the neighbouring column,
  `Alt+↑/↓` within its column, `Enter` edits, `Delete` removes (with undo).

### Tablet in portrait

As the desktop, two or three columns in view and horizontal scroll.

### Phone

- **One column at a time**, swiped; tabs along the top carry each column's
  name and count.
- The cards of the column in a list.
- **Moving a card**: long-press, then a **Move to…** sheet listing the
  columns (and *Move up / Move down*). No cross-column drag on a narrow
  screen.

### Everywhere

- The source editor is a toggle away (the pencil beside the ⋮).
- Controls keep their place: a button that does not apply is disabled, not
  removed.
- Icons are outline.
- Every move is available without drag (the menu, the keys); a screen
  reader says *Card 2 of 5, column Doing*, and *moved to Done*.

## Decided (2026-10-22)

1. **Syntax**: headings as columns, list items as cards (option 1 of the
   issue). The Mermaid fence stays a diagram; a table is not a board.
2. **No per-column setting in v1** (WIP limit, collapsed column). If one
   comes, it goes in the frontmatter and does not change the syntax.
   (Taken up in #1489, below.)
3. **Done**: ticking a card and moving it are independent. A column named
   *Done* does not tick what enters it, and a ticked card does not move.
4. **`todo.txt`**: a board is self-contained. A link between cards and
   tasks belongs to the todo↔note links issue.
5. **Out of scope, later issues**: several boards in one view, cards that
   are notes, a board over a query of tags, drawing the board in HTML, PDF
   and EPUB export (they show it as sections until then).

## Phases

One branch, `feat/kanban`, one PR into `main`; a commit per step.

1. **The model**: reader and byte-stable edits (move, add, edit, delete,
   column add/rename/delete), the settings footer kept; unit tests,
   including files written by Obsidian.
2. **The kind**: `type: kanban` in `NoteKinds`, `LibraryFeature.kindKanban`,
   New → Kanban board.
3. **The wide view**: columns, drag, inline edit, keys.
4. **The phone view**: column tabs, the list, **Move to…**.
5. **Docs**: `docs/user/kanban.md`, `platforms.md`, the editing page's
   Mermaid entry pointing to the kind; this record's *As built*.

Main risk: a heading-and-list note not written for a board (prose between
cards, nested headings). Kept to the rules above and tested on such files.

## As built (2026-10-22)

Phases 1–4 in `feat`-prefixed commits on `docs/kanban-record` (#1165,
#1166, #1167, #1168); the user documentation is `docs/user/kanban.md`.

- **Model** (`lib/src/kanban/`): `parseKanban` and the edits. Only `-`, `*`
  and `+` items open a card (at most three spaces in); numbered items are
  prose. Tags and `due:` are read from the title line through
  `parseTodoLine`. An edit takes the text and column/card indexes and
  parses internally, so a caller cannot hand it a stale board. A move's
  `toIndex` is the card's final place in the destination.
- **Limits**: a 40,000-card board takes about a second to read, since the
  tokenizer reads every line. A note whose first line is `---` with no
  closing one is all frontmatter, so it has no column.
- **Kind**: `KanbanKindGui`, `LibraryFeature.kindKanban`, offered by the
  FAB, the tree footer's New menu, **New kanban board here**, and the
  `newKanban` command (no default chord). The Study empty state has no
  entry: its button is the deck's.
- **Wide view**: also used by a tablet in portrait. Pointers pick a card
  up at once, touch needs a long press; a touch screen on a desktop
  platform does not drag, and uses the card menu or the keys. `Alt+←/→`
  on a focused card moves the card, ahead of the global back/forward.
  Deleting a column asks nothing; the note's undo restores it.
- **Phone view**: tabs with counts, the ⋮ beside the strip for the
  column, **+** for a new column (selected after it is made), and the
  card's sheet for **Move to…**. The selected column survives edits.
- **Not tried**: either view running in the real app (the tests use a
  harness, not the shell), a screen reader speaking the announcements,
  and the vertical edge scroll of a column during a drag.
- **Export** (#1170, 2026-10-22): the board is drawn in HTML, PDF and
  EPUB, with the feature on. Up to four columns print on A4 landscape,
  more on A4 portrait at two to a row (the 60 mm column floor decides
  both, in `lib/src/export/kanban_sheet.dart`). The raster fallback draws
  the same board. Cards resolve references and footnotes over the whole
  note.

## Limits, collapsed columns and a board over a tag (#1489, 2026-12-11)

Out of decision 2 and #1171. Decided before the code:

1. **Settings live in the board note's frontmatter**, keyed by the column's
   heading as written: `limits: {Doing: 3, "To do": 8}` (a whole number above
   zero) and `collapsed: [Done]`. They are written as one line each, in flow
   form, and read with the YAML parser, so a block mapping or list written by
   hand reads the same. `setFrontmatterKey` and `removeFrontmatterKey` do the
   writing: every other line of the note keeps its bytes, an edit that changes
   nothing hands the very same string back, and a key left empty is taken out.
   The syntax of the body does not change, and a board made in Obsidian
   (`%% kanban:settings %%` footer kept untouched) takes the two keys as any
   other.
2. **A limit warns and never refuses.** The count reads `3/3`, in the error
   colour past the limit; moving a card into a full column still works. A hard
   stop would need a message for the drag, the keys, the phone's sheet and the
   card's menu, and the file can be edited by hand anyway.
3. **A renamed column keeps its settings, a deleted one drops them**, in the
   same `applyEdit` (one undo step). A setting naming a column the board does
   not have is kept and ignored.
4. **A board over a tag is a note with `query: #tag`** in its frontmatter,
   with `group:` (the field its columns stand for, `status` when absent) and
   `columns:` (the values, in the board's order). The `#` after the colon is a
   YAML comment, so the query is read from its line, not from the YAML; a
   quoted `"#work"` reads the same. The body is not read.
5. **Its cards are the notes carrying the tag** (the first 500 *notes*, in
   path order: `tagNotesLimit`; a list-valued field has several rows per note
   and must not eat the limit), each with the first value of the field
   (`TagFieldSource.notesWithTagField`: the notes of the tag, then the field's
   rows of those notes alone, by the `(key, value, note_id)` index). When the
   list was cut, the tag's notes are counted and the board says *Showing the
   first N of M* (`searchShowingFirst`, as the search does). A note whose field is missing
   or not in `columns:` goes to a **No column** lane in front, shown only when
   it holds a note; no card can be moved *into* it.
6. **Moving a card rewrites the field in the card's note**: `ops.readNote`,
   `setFrontmatterKey`, `ops.saveNote` with an edit session of its own, so the
   text it replaces is kept as a version (the editor's history), the index and
   the sync see an ordinary save. No other route (the pin's head-only write
   keeps no version). A note that is open with unsaved edits is saved first
   (`UnsavedTracker.saveUnder`, as a replace does, #1042), and the open editors
   are told the file changed (`notifyDiskChanged`), so neither side writes the
   old field over the other; a save that fails stops the move and the board
   says so. The board shows the card in its new column at once and
   holds it there until the index has read the note again — told by the row's
   modification time changing, not by a delay.
7. **No manual order in a tag board**: cards are in path order, as no other
   source of order exists. A column's limit and collapse are the board note's
   own settings, as on any board.
8. **Both shapes**: lanes side by side (a card pressed and dragged onto a lane,
   or moved from its ⋮) and one column at a time under tabs on a phone (the
   ⋮ only). A collapsed column is a narrow lane on the wide board and a
   button on a phone.

As built: `lib/src/kanban/` gains `kanban_settings.dart`, `settings_edits.dart`,
`kanban_query.dart`, `query_grouping.dart` (and the two small value classes);
`lib/src/ui/kinds/kanban/` the `kanban_query_*` views and the limit sheet.
`KanbanNoteView` picks the query view when `readKanbanQuery` finds a tag.
**Not tried**: either view in the real app (the tests use a harness with a
fake store), the tag query on a large library, and a card whose note is open
in the editor while the board moves it.
