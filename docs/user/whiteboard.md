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

- **Text cards** are drawn as Markdown, cut to the size of the card. A tap
  selects one, and a link in a selected card is followed by a tap. A second
  tap edits the text in place, saving through the library's write path, and
  **Edit** in the bar does the same. While it is written, undo, the arrows and
  `Backspace` act on the text; `[[` offers the library's notes; `Esc`, a tap
  elsewhere or, on a phone, **Done** ends it. The words the library's
  [spellcheck](editing.md#spellcheck) does not know are underlined, and the
  menu on one has what it could be and **Add to dictionary**.
- **Note cards** show the note's title and the start of its text. A note with
  a `type:` in its frontmatter shows its fields first, without its tags and
  the keys Niman keeps for itself. A tap selects one; a second tap opens the
  note. The card follows its note as it is edited or renamed.
- **Pictures** fill their card, an [SVG](organization.md#files-that-are-not-notes)
  among them.
- **Books** show their cover, title and authors, and any other **file** its
  icon and name, another whiteboard included.
- **Link cards** show the page's title or site and its address; nothing is
  downloaded. The web, mail and telephone addresses open at once; any other
  kind is shown whole and asked about first.
- A card whose file the library does not have is dashed and says **Note not
  found** or **File not found**; **Look for it** chooses the file again.
- **Groups** lie under the cards, the larger ones lower. A tap on a group's name
  or on its bare area selects it, and it moves with everything inside it, the
  groups within it too. A group can have a picture behind it, as the file says:
  filling it, shown whole or repeated.
- **Arrows** run from the side of a card to the side of another, under the
  cards, and follow them while they are dragged. A tap near the line selects
  one, to give it a **label**, a **colour** and a **head** at the start or at
  the end, or to delete it.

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

Choosing a file of the library, for a new card or for one whose file is gone,
finds notes and any other file by name. The files changed last are listed
before anything is typed, those already on the whiteboard are marked, and the
arrow keys and `Enter` choose one. On a desktop the list stays open beside the
surface, where there is room: a click on a file puts its card in the middle, and
a file dragged from it goes where it is dropped.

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
| `Ctrl`/`Cmd`+`A`, `C`, `X`, `V` | select all, copy, cut, paste; a group is copied and cut with what it holds |
| `Ctrl`/`Cmd`+`Z`, `Ctrl`/`Cmd`+`Shift`+`Z` or `Y` | undo, redo |
| `Ctrl`/`Cmd`+`+`, `-`, `0`, and `Home` | zoom in, out, to 100%, and fit to screen |

While a text is written in a card the keys are the text's.

### By touch

One finger moves the view, also from a card that is not selected; a tap selects,
and only the selected card is dragged. Two fingers zoom and never move a card: a
second finger put down while a card is dragged puts the card back.

A finger held on a card starts choosing several: each tap then takes one more
card, or lets it go. They are dragged, coloured, copied, grouped and deleted
together. The count at the head ends it, and so does a tap on the bare surface.

The **List** button shows the same whiteboard by group: each card once, under
the innermost group it is in, in reading order, with the arrows that leave it
and those that reach it written out. A card there can be opened, edited,
connected, moved to another group or deleted; a group can be renamed, deleted
without its cards, and given a new one.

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

## In the search

The texts of the cards, the names of the groups and the labels of the arrows
are found by the [search](search.md#whiteboards), and a result opens the
whiteboard on its card. A `#tag` in a text counts as a tag: the whiteboard is
in the tag list, and [renaming the tag](organization.md#renaming-or-merging-a-tag)
changes the card's text and nothing else of the file.

## In a project

A whiteboard anywhere in the folder of a [project](projects.md) is one of its
whiteboards. **Whiteboards**, in the project's bar, lists them and makes new
ones, in a *Whiteboards* folder of the project's.

**Lay out by chapter**, in the same list, makes a whiteboard from the
[Manuscript](projects.md#the-manuscript): a group for each chapter with its
scenes, and one around the chapters of a part. It is a picture of the book as it
is at that moment: moving a card there does not move the scene in the book, and
a scene moved in the book stays where it is there. Lay them out again for a new
picture.

- **The panel** that adds a note or a file is then *From the project*: its
  scenes in the order of the book, its characters, its world, each under its
  part, which a press folds. **Only what is not here** leaves out the notes that
  have a card already. What is typed looks in the whole library, as elsewhere.
- **A card of the project's notes** has the icon of its kind and the fields its
  type shows on whiteboards ([`show: whiteboard`](projects.md#fields)): when a
  scene is, a character's role. A scene says its chapter and its number in the
  [Manuscript](projects.md#the-manuscript), any other note how many
  of the scenes and events name it.

All of it is read from the notes at that moment, and none of it is written in
the file: move the scene in the Manuscript and its card says the new chapter.
**And nothing done to a card changes a note**: to move it, join it to another or
remove it is about the whiteboard, not about the story.

**Turn into**, in the bar of a text card, makes it a scene, a character, a place,
an event, or whatever else the project's type has a template for; **Plain note**
is the note of any other whiteboard. The note is made from its template, in the
folder the template says, with the text of the card at its end; the card keeps
its place, its arrows and its `id`, and undoing it gives the text back and leaves
the note. A new scene is in no chapter: the Manuscript has it under *Not placed*.

**Fields**, in the bar of a card of one of the project's notes, changes the
note's [fields](projects.md#the-sheet) without opening it. A change is written in
the note at once, and only in that line; what it was is in the note's history.

In a project these two take the place of **Group**, which is then in **More
actions**.

The colour of a card is yours: the icon says the kind.

A [type of project](projects.md#project-types) can bring whiteboards along, for
every new project of its kind.

## In a note

`![[Trip.canvas]]` draws the whiteboard in the note, whole and still; a tap
opens it. It follows the file when it changes. Exported or converted, the note
carries the drawing: in a web page, a PDF, an EPUB and a folder of them
([export](export.md)). With **Whiteboards** off, or a file that cannot be
read, the note shows the words of the embed.

## As a picture and as a PDF

**Save as image** and **Export as PDF** are in the `…` menu of the whiteboard,
for all of it, and under **More actions** of what is selected, for that alone.
Both take what is on screen, saved or not.

- The picture is a PNG in the colours of the app, up to 4096 pixels a side. A
  whiteboard too wide for its texts to be read at that size is drawn as it is
  seen from afar, in patches of colour: save a selection of it instead.
- The PDF is one page of the paper chosen in Settings, on its side for a
  whiteboard wider than it is tall, and always in light colours. The drawing in
  it is a picture: its text cannot be selected.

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

A file written by another program may give one `id` to two cards. Both are
shown, and neither can be moved, written in or deleted here, as nothing tells
which of the two is meant: Niman says so at each try, and leaves the file as it
is.

Every platform ships whiteboards the same way; they are all Dart.

## When the file changes under an open whiteboard

A sync, a rename or another program can write the file while it is on screen.
With nothing to save, the whiteboard shows the new file; with edits not saved
yet, the two are merged card by card, as a sync merges them. A text written in
two ways is kept twice, the second card beside the first, and Niman says so. A
version that cannot be merged goes to **History**, and yours is saved. Undo
goes on working: a step back takes away what you did, and leaves what was done
elsewhere. A step whose card was changed there too is passed over.

A file deleted meanwhile is not brought back by itself: what the whiteboard
holds stays on screen, and **Save again**, at its head, writes it.

A sync that keeps a text twice names the whiteboard in a message, and the sync
panel lists it until the next sync you ask for.

### Choosing between two texts

While a whiteboard has texts kept twice, a button at its head says how many,
also after the app is closed and on your other devices. It shows the two texts,
the words that differ marked, and asks what to keep:

- **First text** or **Second text**: the card holds that one, in its own place,
  and the other card goes. Its arrows come to the one that stays.
- **Both**: they stay as two cards, and nothing is asked again.

Under them is what was **already merged** by itself, card by card, on the
device that merged them. **Later** leaves everything as it is; nothing waits for the choice,
the sync least of all. Undo takes it back.
