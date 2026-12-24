# Whiteboards

A **whiteboard** is a `.canvas` file: a free surface of cards — notes, short
texts, pictures and web pages — gathered in groups and joined by arrows. The
file is [JSON Canvas 1.0](https://jsoncanvas.org/spec/1.0/), the format
Obsidian writes, with nothing of Niman's added to it: what Niman does not know
stays as it was.

Whiteboards are one of the [Features](features.md). Switched off, a whiteboard
opens as text, as any JSON file did before.

## Creating one and opening it

**New whiteboard** is in the folder's **New** menu, in the **New** sheet on a
phone and a tablet, and the command palette. It asks for a name and writes an
empty `.canvas` file with two empty arrays:

```json
{
  "nodes": [],
  "edges": []
}
```

A `.canvas` file opens on its surface. Drag to move the surface; zoom with the
buttons at the foot, a pinch or `Ctrl` with the wheel. The zoom and the place
are kept in the tab on this device, so looking around never writes the file.

## The surface

Only the cards on screen are built, at three distances: text, previews and
pictures when near; titles midway; patches of colour when far. A group is the
area it covers, with its name at the corner.

- **Text cards** are drawn as Markdown, cut to the size of the card. A tap
  selects one, and a link in a selected card is followed by a tap. A second
  tap edits the text in place, saving through the library's write path, and
  **Edit** in the bar does the same. While it is written, undo, the arrows and
  `Backspace` act on the text; `[[` offers the library's notes; `Esc`, a tap
  elsewhere or, on a phone, **Done** ends it.
- **Note cards** show the note's title and the start of its text. A note with
  a `type:` in its frontmatter shows its fields first, without its tags and
  the keys Niman keeps for itself. A tap selects one; a second tap opens the
  note. The card follows its note as it is edited or renamed.
- **Pictures** fill their card. An SVG is a file with its name, as elsewhere
  in Niman.
- **Books** show their cover, title and authors, and any other **file** its
  icon and name, another whiteboard included.
- **Link cards** show the page's title or site and its address; nothing is
  downloaded. The web, mail and telephone addresses open at once; any other
  kind is shown whole and asked about first.
- A card whose file the library does not have is dashed and says **Note not
  found** or **File not found**; **Look for it** chooses the file again.
- **Groups** sit behind the cards inside them; drag one to move its cards too.
  A group can have a picture behind it, as the file says: filling it, shown
  whole or repeated.
- **Arrows** are drawn under the cards with their labels and colours. Select a
  card and drag from a point on its edge to another card, or use **Connect**
  in the bar and tap the second card; on the List the arrows are written out
  under the card they touch.

**Add text card**, **Add note**, **Add link** and **Add group** at the foot add
cards in the middle of the view; a double tap on bare surface adds a text card
there, dragging a row from the tree adds it, and pasting text adds a card with
it. A selected card is dragged (snapping to the grid; hold `Alt` to move
freely), resized from its corner points, coloured, brought to the front or
sent to the back, copied into a note with **Turn into a note**, and deleted.
Several cards are selected with `Ctrl`/`Cmd` and a tap.

The **keyboard** does the same: `Tab` moves through the cards in reading order,
the arrow keys move the selected cards (`Shift` for one unit), `Delete` removes
them, `Ctrl`/`Cmd`+`Z` undoes and `Ctrl`/`Cmd`+`Shift`+`Z` (or `Y`) redoes.
**Undo** and **Redo** in the bar do the same.

On a phone and a tablet a **tap selects** a card, and only the selected card is
dragged; one finger on the bare surface moves the view and two fingers zoom.
The commands of the selected card are in the bar at the bottom. The **List**
button shows the same whiteboard by group: each card once, under the innermost
group it is in, in reading order, with the arrows that leave it and those that
reach it written out. A card there can be opened, edited, connected, moved to
another group or deleted.

Choosing a file of the library, for a new card or for one whose file is gone,
finds notes and any other file by name. The files changed last are listed
before anything is typed, those already on the whiteboard are marked, and the
arrow keys and `Enter` choose one.

**Turn into a note** makes a note from a text card, keeping its place, its
arrows and its `id`. Undoing it gives the text back to the card and leaves the
note in the library.

## A file that is not JSON Canvas

A file that does not parse is shown as its text, with the reason in a line
above it, and nothing writes over it.

## On disk

The nodes and edges are the JSON Canvas 1.0 kinds: `text`, `file`, `link` and
`group`, with `x`, `y`, `width`, `height` and the optional `color`, `text`,
`file`, `subpath`, `url`, `label`, `background` and `backgroundStyle`, and
edges with `id`, `fromNode`, `toNode`, `fromSide`, `fromEnd`, `toSide`,
`toEnd`, `color` and `label`.

An edit rewrites only what it touches: moving a card changes its `x` and `y`,
and every other byte, spacing, unknown field and unknown node type stays.
Whiteboards keep history as notes do, and comparing two versions shows which
cards and arrows were added, removed and changed. Two devices' whiteboards are
merged card by card: different cards and arrows are both kept, different fields of one
card are both kept, a field both sides changed keeps this device's, and a text
rewritten two ways is kept as two cards side by side with a notice. Without a
common version, or with a side that does not parse or repeats an `id`, nothing
is merged and the choice is between the two whole files.

Every platform ships whiteboards the same way; they are all Dart.
