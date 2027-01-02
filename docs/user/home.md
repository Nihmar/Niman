# Home

A library's **Home** is a page of tiles: what you come back to every day —
today's journal entry, the tasks due, the notes you changed last — and
buttons for what you do every day.

Home is one of the [Features](features.md): switched off there, the library has no Home, and a tile of a feature that is off is not drawn.

## Where it is

Home is one of the destinations of the navigation: in the phone's bottom
bar, and in the desktop's rail (`Ctrl/⌘+1`, or *Go to: Home* in the
command palette). **Settings → Navigation** says where it is — in the bar,
under **More** or hidden — and is where to move it, like any other destination
(see [settings](settings.md#navigation)). A library
still opens where it always did.

On a wide window the tiles sit on a grid of four columns, each tile one
to four cells wide and tall. That grid needs the room: Home opens as a
tab in the focused pane there (#712), and a pane narrower than the grid
falls back to the column. On a phone the tiles stand in a column, in an
order and at sizes of their own: each as wide as the page or half of it,
and one to four rows tall. Two halves in a row stand side by side; a half
with none beside it leaves the other half empty. A tablet, and a phone turned to landscape, get
the grid — when the content area is wide enough (640 px): the shape
follows the room, not the system. A phone in landscape keeps the phone's
layout around it (the bottom bar, the Home as a screen of its own); only
the tiles use the width.

## Tiles

- **Actions** — buttons that run something the app already does, with
  what it needs set in advance (see [actions](#actions)).
- **Today's journal** — the first lines of today's [journal](journal.md)
  entry, as plain text; a tap opens it. With no entry yet, *Write today's entry* makes
  it.
- **Tasks due** — the open tasks of `todo.txt`, due soonest first, in the
  order the Todo place and the home-screen widget use. Check one off right
  there; a tap on a task opens Todo.
- **Events today** — today's events from the library's `calendar.txt`,
  with the goals that cover the day over them (see
  [journal](journal.md#the-days-events)); a repeating event
  ([recurring events](journal.md#recurring-events)) is there on every day
  its rule reaches, with its rule in words; a row opens the event's line, a
  tap opens the journal.
- **Recently modified** — the notes changed last, newest first, the
  templates left out: the time for today, the day for older ones.
- **Pinned** — the notes whose frontmatter says `pinned: true`.
- **Journal calendar** — the journal's month, the days with an entry
  marked; a tap opens that day, in the tab the journal's setting names
  (see [journal](journal.md#which-tab-an-entry-opens-in)).
- **Top tags** — the twelve tags used most; a tap shows a tag's notes.
- **Random note** — a note picked at random, to read again; ↻ picks
  another.
- **Saved search** — a query of its own and its first results: the words
  and filters of [search](search.md), `#work status:draft` as much as `budget`.
- **Study** — the flashcard decks with cards to study today, the most
  cards first, and the day's due and new cards over them; a row opens its
  deck, **Study** reviews the first. With nothing due it says so.
- **Continue reading** (#1473) — the books, comics and PDFs read last, the
  latest first, each with how far you got (`42%`); a row opens the file where
  you left it. A file read through, or deleted since, is not listed. It is on
  the Home a library starts with, below the pinned notes, and draws nothing —
  no empty card — until a book, a comic or a PDF has been begun; a Home you
  edited before keeps its tiles, and *Add a tile* brings it. It needs the
  readers on ([features](features.md)).
- **Activity** — this week's tasks done, reading time and journal days, from
  the [statistics](statistics.md), with your
  [goals](statistics.md#goals) under them; a tap opens them. The reading time is there
  once you let it be recorded, and a feature that is off has no number. Add it
  with *Add a tile*; it needs Statistics on.

The tiles read the library's index and the task list: they store
nothing. While the Home is on screen, a change in the library shows in
its tiles; a change made while you were elsewhere is there when you come
back.

## Actions

An **Actions** tile is a row of buttons, each one something the app
already does with what it needs set in advance:

- **New note** — from a [template](templates.md) or empty, in a folder
  (with none chosen, where the library's setting for new notes puts it,
  see [organization](organization.md#where-new-notes-and-folders-go)), its
  name and frontmatter fields filled.
- **Add task** — the task dialog, its `+project` and `@context` already
  written in.
- **Open a note**.
- **Today's entry** — the [journal](journal.md)'s.
- **Capture web page** — into a folder of its own instead of the capture
  folder (see [web capture](web-capture.md)); with none chosen, into the
  capture folder, which does not follow the setting for new notes. The
  library root is not among the choices of either action.

Every value of a new note is **Fixed** or **Ask**:

- A fixed value is written as it is, after the template commands in it
  run: `{{date}} Meeting` is today's meeting. It may ask a question of
  its own: `{{ask:Topic}}`.
- An asked value is a question when the button is pressed. Under its
  box sit the values the library already holds for that frontmatter key,
  most used first: a tap writes one in, or adds it after a comma.
- A field named like one of the template's own questions (`Topic` for
  `{{ask:Topic}}`) answers that question; any other fills the frontmatter
  key of that name.
- A value lands in the frontmatter as YAML reads it: `3` is a number,
  `false` a boolean, `[a, b]` a list, `"007"` the text it quotes, and
  anything else text. `tags` is always a list: `book, scifi` is two tags.

All the questions come in one form — a dialog on a wide window, a sheet
on a phone — and with nothing to ask, the note is made at once. *Open
after creating* decides whether it opens. A button that asks something
says so with `…`.

An action keeps the template, folder or note it names by path: a rename
or a move follows it. One whose template or note is gone is marked on its
button, and pressed it says what is missing; restoring the note from the
trash mends it. A folder that is gone is simply made again.

To set the buttons, **Edit home** and the tile's ⚙: drag to reorder, the
bin to remove, a tap to edit one, *Add action* for another.

Every action of the Home on show is also in the [command
palette](shortcuts.md): type its name, and *Home: Meeting…* runs it from
anywhere, Home hidden from the rail or not. An action has no keyboard
shortcut of its own.

## Editing the Home

On a wide window, **Edit home** at the top right turns the grid into its
editor, with the tiles to add on the right:

- **Move** a tile by dragging it, **resize** it by dragging its corner.
  The tile you drop keeps its place; a tile it lands on moves down.
  Tiles stay on the row you put them on, so a gap stays until you move
  something into it. On a touch screen, press a tile a moment before you
  drag it, so a plain swipe still scrolls.
- **⋯** on a tile moves or sizes it one cell at a time, without a
  pointer.
- **✕** hides a tile. It waits under *Hidden* in the panel, its settings
  as they were, and comes back from there.
- **Add tiles** lists every kind; one a Home shows once is offered only
  while it has none. A Home can hold several *Actions* and *Saved search*
  tiles.
- **⚙** on a saved search sets its name and its query; on an actions
  tile, its buttons. With a mouse they open in an inspector in the panel
  beside the grid, in place of *Add tiles*, and every change is kept as
  you make it; its ✕ gives the panel back (#712).
- **A right click** on a tile gives its menu: its settings, the moves of
  ⋯, and Hide.
- **Reset** puts the default Home back, after asking.

On a phone, and in a pane too narrow for the grid, the ✎ beside the date
turns the column itself into its editor; the ✓ in its place, or Back, ends
it:

- **Resize** a tile by dragging its corner: half the page or all of it, one
  to four rows. An outline shows the size it will have when you let go. A
  tile in the right half has its corner on the left, the side it grows to.
- **Move** a tile by pressing it a moment and dragging: up, down, or to the
  other half; at the top and at the foot the page scrolls with it. A plain
  swipe scrolls as always. With a mouse there is no need to wait.
- **⋯** has the same steps without a drag: *Wider*, *Narrower*, *Taller*,
  *Shorter*, *Move up*, *Move down*. A screen reader finds them on the tile.
  A step there is no room for is greyed out.
- **✕** hides a tile and **⚙** opens its settings, as on the grid. The tiles
  to add, and the hidden ones, are under the column.

A phone's sizes are its own: they never move or size a tile of the grid. A
tile you have not made taller or shorter on the phone is as tall as on the
grid. An *Actions* tile is as tall as its buttons and never less; the
*Journal calendar* needs the whole width and two rows. In a small tile, or
with large text, what matters least goes first: the dates beside the notes,
the words of a button, whose icon stays.

Every change is kept as you make it.

A tile hidden here is hidden on every device. A phone that should show
fewer tiles than the desktop uses **Only on this device**, at the top of
either editor: the device keeps its own copy of the Home, starting from
the one on screen, and its changes stay there. **This library** goes back
to the library's Home, after asking, and drops the device's copy.

## Holidays

On a holiday the Home wears a drawing: a string of lights at Christmas,
bunting at New Year, bats and pumpkins at Halloween, eggs at Easter. It hangs
from the top edge, beside the title on a wide window and in the bar on a phone.
The four big ones — New Year, Easter, Halloween and Christmas — also have a
scene along the bottom, after the last tile, and the same scene stands under
the buttons of a pane with no note open, where there is room for it whole.

The drawings never cover a tile, take no click and are not read out by a
screen reader. Nothing is drawn in a note, a book, the tree or a whiteboard,
nor while the Home is being edited. No file of the library changes.

On a big holiday the drawing moves once a day, the first time the Home is on
screen, for less than three seconds. It stands still if the system asks for
reduced motion.

| Day | When | In which languages, to begin with |
| --- | --- | --- |
| New Year | 31 December and 1 January | all |
| Valentine's Day | 14 February | all |
| Easter | Saturday to Monday, by the Orthodox calendar in Greek, Romanian, Bulgarian, Serbian, Macedonian, Ukrainian and Belarusian | all but Turkish, Bosnian, Hindi, Chinese and Japanese |
| World Book Day | 23 April | all |
| Halloween | 29 to 31 October | all |
| Christmas | 18 to 26 December; 31 December to 8 January in Serbian and Macedonian; both in Belarusian | all but Turkish, Bosnian, Hindi and Chinese |
| Epiphany | 5 and 6 January | Italian, Spanish, Catalan, Galician, Basque |
| Lunar New Year | its eve and its day | Chinese |
| Carnival | the six days to Shrove Tuesday | Italian, Spanish, Portuguese, Catalan, Galician, Basque, French, German, Dutch, Croatian, Slovenian, Hungarian |
| First of March (Mărțișor) | 1 March | Romanian, Bulgarian, Macedonian |
| Midsummer | 23 and 24 June; in Swedish and Finnish the Friday from 19 to 25 June and the day after | Swedish, Finnish, Norwegian, Danish, Estonian, Latvian, Lithuanian |
| Diwali | its main day | Hindi |
| Saint Nicholas | 6 December, or 5 December in Dutch and Czech | Dutch, Czech, German, Hungarian, Polish, Romanian, Slovak, Slovenian, Croatian, Ukrainian |

The language is the app's own. Any day can be turned on or off, whatever the
language, under **Settings → Look and reading → Holidays**, which also has the
switch of all the decorations and the one of the animation. When two days meet,
the one that falls on that very day wins. The dates of the Lunar New Year are
known to Niman up to 2040 and those of Diwali up to 2035.

## Where it is kept

The Home belongs to the library: `.niman/home.json`, one entry per tile,
so it is the same on every device and travels with
[sync](sync.md). A library whose Home you never changed shows the default
one and keeps no file. A device's own Home (*Only on this device*) is
kept on the device, with its other device settings. The phone's sizes are
in the same entry as the grid's cell. A version of Niman from before them
drops them when it changes the Home: the tiles are then as wide as the page
again, and nothing else is lost.

A `home.json` that does not read — a hand edit with a stray comma — shows
the default Home, and is not lost: the next change you make sets it aside
as `.niman/home.json.bad` on this device before writing the new one, so
you can mend it and put it back.
