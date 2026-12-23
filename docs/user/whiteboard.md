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

- **Text cards** show their Markdown. Tap one to edit its text; the result is
  saved through the library's write path.
- **Note cards** show the note's name and the start of its text. A tap opens
  the note. A picture card shows the picture.
- **Link cards** show their address.
- **Groups** sit behind the cards inside them.
- **Arrows** are drawn under the cards with their labels and colours.

**Add text card** at the foot puts a new text card in the middle of the view.
**Undo** takes back the last change.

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
Whiteboards keep history as notes do, and two devices' whiteboards are merged
card by card: different cards and arrows are both kept, different fields of one
card are both kept, a field both sides changed keeps this device's, and a text
rewritten two ways is kept as two cards side by side with a notice. Without a
common version, or with a side that does not parse or repeats an `id`, nothing
is merged and the choice is between the two whole files.

Every platform ships whiteboards the same way; they are all Dart.
