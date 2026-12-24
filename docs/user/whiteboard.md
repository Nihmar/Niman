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
	"nodes":[],
	"edges":[]
}
```

A `.canvas` file opens on its surface. Drag to move the surface; zoom with the
buttons at the foot, a pinch or `Ctrl` with the wheel. The zoom and the place
are kept in the tab on this device, so looking around never writes the file.

## The surface

Only the cards on screen are built, at three distances: text, previews and
pictures when near; titles midway; patches of colour when far. A group is the
area it covers, with its name at the corner.

- **Text cards** show their Markdown. A tap selects one; a second tap edits its
  text in place, saving through the library's write path.
- **Note cards** show the note's name and the start of its text. A tap selects
  one; a second tap opens the note. A picture card shows the picture. A card
  whose note is gone says **Note not found** and **Look for it** chooses the
  note again.
- **Web pages** show their address; a second tap opens it in the browser.
- **Groups** lie under the cards, the larger ones lower. A tap on a group's name
  or on its bare area selects it. A group moves with everything inside it, the
  groups within it too.
- **Arrows** run from the side of a card to the side of another and follow the
  cards while they are dragged. A tap near the line selects one, to give it a
  **label**, a **colour** and a **head** at the start or at the end, or to
  delete it.

### Adding cards

The bar at the foot — the **Add** button on a phone and a tablet — adds a text
card, a note or a file of the library, a new note, a picture or a file of the
device, a web page and a group. The card goes in the middle of what is on
screen, on the grid. A group is put around the cards that are selected and asks
its name.

Two taps on the bare surface write a text card there. A row of the tree dropped
on the whiteboard is a card where it lands; folders are left out. A file of the
system dropped on the window is copied into the library and its card goes in the
middle. **Paste** takes files and pictures, a web address, a text, and cards
copied from a whiteboard: Niman copies them as JSON Canvas, with the arrows
between them.

### Changing them

The commands of what is selected are beside it on a desktop, in a bar at the
bottom on a phone and a tablet; on a phone the bar takes the place of the
**Add** button. **More actions** has the rest: bring to the front, send to the
back, turn into a note, copy, delete.

Drag a selected card to move it and one of its corners to resize it; both keep
to the grid, and `Alt` frees them. Several cards dragged together keep their
distances. Drag from the point on a side of a card to another card for an arrow,
or use **Connect** and choose the second card. `Escape` gives up what is being
dragged.

`Shift` or `Ctrl`/`Cmd` with a click selects several cards.

### Keys

| Key | What it does |
| --- | --- |
| `Tab`, `Shift`+`Tab` | the next and the previous card or arrow, in reading order; past the last one, the bars |
| `Space` | keeps the card selected while going to others |
| `Enter` | edits the text, opens the note or the page, names the group, labels the arrow |
| Arrow keys | move the selected cards by ten, with `Shift` by one; with nothing selected, the view |
| `T`, `N`, `W`, `G` | a text card, a note or a file of the library, a web page, a group |
| `A` or `Insert` | everything that can be added |
| `C` | an arrow from the selected card: `Tab` to the other card, then `Enter` |
| `Delete` | deletes what is selected |
| `Shift`+`F10` | the menu of the selected card |
| `F6` | to the bars, and back |
| `Escape` | leaves one thing at a time: the text, the arrow, the selection |
| `Ctrl`/`Cmd`+`A`, `C`, `X`, `V` | select all, copy, cut, paste |
| `Ctrl`/`Cmd`+`Z`, `Ctrl`/`Cmd`+`Shift`+`Z` or `Y` | undo, redo |
| `Ctrl`/`Cmd`+`+`, `-`, `0`, and `Home` | zoom in, out, to 100%, and fit to screen |

While a text is written in a card the keys are the text's.

### By touch

One finger moves the view, also from a card that is not selected; a tap selects,
and only the selected card is dragged. Two fingers zoom and never move a card: a
second finger put down while a card is dragged puts the card back.

The **List** button shows the same whiteboard by group, with the arrows written
out; a card there can be opened, edited, connected, moved to another group or
deleted.

**Turn into a note** makes a note from a text card, keeping its place, its
arrows and its `id`. Undoing it gives the text back to the card and leaves the
note in the library.

## A file that is not JSON Canvas

A file that does not parse is shown as its text, with the reason in a line
above it, and nothing writes over it. **History** there brings back an older
version.

## What Niman writes in the file

Only what changed. The other cards and arrows, the fields Niman does not know,
the spacing, the line endings and the order stay as they are, and a new card is
laid out as the ones beside it: one a line with tabs in a file from Obsidian.
Places and sizes are whole numbers.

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

## When the file changes under an open whiteboard

A sync, a rename or another program can write the file while it is on screen.
With nothing to save, the whiteboard shows the new file; with edits not saved
yet, the two are merged card by card, as a sync merges them. A text written in
two ways is kept twice, the second card beside the first, and Niman says so. A
version that cannot be merged goes to **History**, and yours is saved. Undo
starts again from there: a step back would take the other change away with it.

A file deleted meanwhile is not brought back by itself: what the whiteboard
holds stays on screen, and **Save again** writes it.
