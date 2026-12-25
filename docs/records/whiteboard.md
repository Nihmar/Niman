# Whiteboards (#1607)

The plan, written before the code (2026-12-23), and how phase 1 was built
([below](#as-built-phase-1-2026-12-24)). All four phases are built. The
screens are in [docs/design/whiteboard](../design/whiteboard/README.md), and the
user's page is [whiteboard](../user/whiteboard.md).

A **whiteboard** is a surface without edges where notes, short texts, pictures
and web pages are laid out as cards, gathered in groups and joined by arrows.
It is for thinking before there is an order: a trip, a kitchen, the plot of a
novel. It works in any folder. In a [project](projects.md) it also knows the
project's notes.

It is worth its cost when *where things are* means something. For a tidy map of
ideas the diagram builder ([diagram-editing](diagram-editing.md)) is enough.

## Decisions (with the owner, 2026-12-23)

1. **What is in it at first:** cards of text, notes, pictures, files and web
   pages; groups; arrows with a label; colours; undo. Not in it: freehand
   drawing, shapes, editing a note inside its card, working on one whiteboard
   together at the same moment.
2. **On a desktop, the tools are a bar at the bottom.** The panel of notes opens
   when it is needed, and starts open in a project.
3. **On a phone, the same surface, and a List** one tap away. A tap selects,
   only the selected card is dragged, and two cards are joined by tapping the
   second one.
4. **The file is JSON Canvas 1.0, with nothing of Niman's in it.** What Niman
   does not know stays as it was.
5. **A card is a real link**: it follows renames and moves, and the note lists
   the whiteboard among its incoming links.
6. **Two devices are merged card by card.** A text rewritten in two ways is kept
   twice, side by side, with a notice.
7. **History as for notes**, restore included.
8. **A project's whiteboards are those in its folder**; new ones go in
   `Whiteboards/`. The project's bar has one entry for all of them.
9. **A whiteboard writes only its own file.** A note changes only by an explicit
   command.
10. **The name is Whiteboard**, *Lavagna* in Italian, where *Bacheca* is already
    the Kanban board. The extension is `.canvas`, and the word stays there: it
    is not in Niman's vocabulary.
11. **It comes after phase 1 of the projects** (#1587). It does not depend on it
    until phase 3, so the order can change.

## Where things stood before the code

- **A `.canvas` file already opens, as text.** It is not a shown attachment
  (`isShownAttachment`, `lib/src/ui/attachment_view.dart`), so it falls to the
  editor, which shows its JSON and saves what is typed in it.
- `NoteKinds` (`lib/src/frontmatter/note_kind.dart`) chooses a view by `type:`
  in the frontmatter. A `.canvas` has none, so a whiteboard is chosen by its
  extension, where the panes choose the attachments: `_view` in
  `lib/src/ui/shell_detail_pane.dart` and `_phoneNote` in
  `lib/src/ui/shell_note_panes.dart`.
- **Every file has a row in `notes`; only `.md` is read** (`isNoteFile`,
  `lib/src/db/index_scan.dart`). The check that an index is complete counts the
  `.md` rows, so a whiteboard pushed through the notes' content pass would look
  like a missing row for ever (`applyContent`,
  `lib/src/db/index_content_store.dart`).
- **One function decides three things.** `NoteSyncWrites.keepsHistory`
  (`lib/src/library/note_sync_writes.dart`) says which files have a history,
  which ones the sync merges **line by line** (`_tryMerge`,
  `lib/src/sync/sync_conflict_merge.dart`), and which ones the conflict screen
  merges by region (`lib/src/ui/sync/sync_conflict_screen.dart`). Adding
  `.canvas` there alone would let two devices write broken JSON.
- **A rename rewrites Markdown** (`rewriteMovedLinks`,
  `lib/src/links/rewrite.dart`, called by `lib/src/library/note_relocation.dart`
  on every file with an edge). A whiteboard with edges in the index would be
  handed to it.
- *Links to this note* finds the line to show by reading the referrer's text
  (`lib/src/links/mention_reader.dart`). For a whiteboard that is a line of
  JSON.
- `PreviewReader` (`lib/src/links/preview_reader.dart`) reads the start of a
  note off the UI isolate, at most 256 KB, and keeps 16. A whiteboard shows
  more than 16 notes at once.
- `InteractiveViewer`, used for pictures and diagrams, builds everything it
  holds. It does not fit a thousand cards.

## On disk

```json
{
  "nodes": [
    {"id":"a1","type":"file",
     "file":"Projects/The Tides of Orsa/Scenes/Nerina lies.md",
     "x":52,"y":384,"width":378,"height":96,"color":"2"},
    {"id":"b7","type":"text",
     "text":"What if [[Teo Varga]] put the lamp out?",
     "x":562,"y":524,"width":216,"height":92,"color":"6",
     "another-app":"cloud"}
  ],
  "edges": [
    {"id":"f3","fromNode":"a1","toNode":"b7","label":"so"}
  ]
}
```

The format is [JSON Canvas 1.0](https://jsoncanvas.org/spec/1.0/), the one
Obsidian writes: nodes of type `text`, `file`, `link` and `group`, and edges
between them. A group holds what lies inside it: there is no list of members.

- **An edit rewrites only what it touches.** Moving a card changes its `x` and
  `y`; every other byte of the file stays, order, spacing and unknown fields
  included. The rule is the Kanban board's ([kanban](kanban.md)), on JSON.
- **Unknown things are kept.** A node of an unknown type is drawn as an empty
  card that can be moved; an unknown field is never dropped; an arrow to a node
  that is not there is kept and not drawn.
- **Opening is not writing.** The zoom and the place are the tab's, on the
  device (`lib/src/workspace/note_memento.dart`), so looking around never starts
  a sync.
- **A file that does not parse** is shown as text, with the reason and a way to
  its history. Niman writes nothing over it on its own.
- **`file` is read from the root of the library**, as Obsidian reads it from the
  root of the vault.

## Phase 1: a whiteboard to use every day

Very large: as much as a phase of the projects. The six pieces are built in this
order, and **none is released before all six are in**: without the links a
renamed folder breaks a whiteboard, and without the merge two devices have to
throw one copy away.

### The file (#1608)

`lib/src/whiteboard/`, with no widget in it.

- A reader that keeps where each node, each edge and each of their fields
  starts and ends in the text. `jsonDecode` gives the values and not the places,
  so it is a small parser of our own, run off the UI isolate.
- The edits, each a text in and a text out: add, change, remove, order.
- Saves go through `NoteWriter` (`lib/src/library/note_writer.dart`) as a note's
  do: one at a time, never over a version somebody else wrote.
- The history keeps versions of a whiteboard. *History* draws the version
  chosen, and a comparison says which cards were added, removed and changed, not
  which lines.
- `keepsHistory` is split in two questions, *has a history* and *merges by
  line*, and a whiteboard answers yes and no.
- A file changed on disk while it is open is read again when nothing is unsaved.
  Otherwise the two are merged as [two devices are](#two-devices-1613).
  Either way undo starts again: each step holds the whole text of before, so a
  step back would take the other change away with it. A save looks at the file in
  its own turn of writing, and never brings back one that was deleted.

### The surface (#1609)

- **Only what is on screen is built**, found through a grid of the cards'
  places. The arrows are one painting under the cards.
- **Three distances.** Near: text, fields and pictures. Midway: titles. Far:
  patches of colour and the names of the groups, with no text to lay out.
- **Text is laid out on the UI isolate only**, so a frame lays out a few new
  cards at most; the others wait as titles.
- A note's card reads the start of the note through the reader of the previews,
  with a cache of its own sized to a screenful. Pictures are decoded at the size
  they are shown.
- **The target is 1,000 cards that pan and zoom without a missed frame**, and it
  is a target: nothing was measured. `test/perf/` gets the fixture, with the
  bar behind `NIMAN_PERF` as every bar is.
- *New whiteboard* is in the New sheet, in a folder's menu and in the palette. A
  whiteboard has its own icon in the tree (`lib/src/ui/file_family.dart`).
- A **Whiteboards** switch in Features. Off, the file opens as text, as it does
  now, and its links still follow a rename.

### Editing (#1610)

- **Adding**: from the bar, by a double click on an empty place, by dragging a
  row from the tree or a file from the system, by pasting. The panel searches
  notes and files and marks the ones already here.
- **Moving**: one card or several, a group with what is inside it. Resizing from
  the corners. Order front and back.
- **Arrows**: dragged from the edge of a card, with a label, a colour and a head
  at either end.
- **Text cards** are Markdown, edited in place, with links completed as in a
  note.
- **Turn into a note** makes a note from a text card. The card keeps its place,
  its arrows and its `id`, and becomes the note's.
- **Undo and redo**, a step for each gesture. Undoing *Turn into a note* gives
  the text back to the card and leaves the note, and says so.
- **The keyboard does all of it**: cards are reached with Tab in reading order,
  moved with the arrows, joined and deleted from the menu.

### Phone and tablet, and the List (#1611)

- **One finger moves the surface, never a card by mistake.** A tap selects; the
  selected card, and only that, is dragged; two fingers zoom. The commands of
  the selected card are in a bar at the bottom.
- **Connect** asks for the second card: *Tap the card it leads to*.
- **Add** opens a sheet and puts the card in the middle of the screen.
- **The List** shows the same whiteboard by group, with the arrows written out
  (*or else: First week, the south*). It is on every device, and it is the form
  a screen reader reads. From it a card is opened, edited, connected, moved to
  another group and deleted.

### Links (#1612)

- The index reads the whiteboards: the `file` of a card, the `background` of a
  group, and the links in the texts. Each is an edge of `note_links` with a
  `kind` of its own. A target that is not there waits in `dangling_links`, so a
  note restored from the trash finds its card again.
- **No schema bump.** The table is there and its `kind` is text; what an older
  index lacks is the reading. The whiteboards are few, so they are queued and
  read when the library opens, as the Shelf queues its books
  (`lib/src/db/shelf_books_table.dart`). A rename reads first the ones still
  waiting. It does not have to land with #1588 and #1579.
- **A rename and a move rewrite the file**, with the edits of the first piece
  and never with `rewriteMovedLinks` on the JSON. A renamed heading
  (`lib/src/library/heading_link_rewrites.dart`) rewrites `subpath`.
- **This reader and this rewriter ship in one change.** An edge without its
  rewriter is a file handed to the wrong one.
- *Links to this note* shows the whiteboard, with the group the card is in or
  the text around the link; a tap opens it on that card.
- A note that is gone leaves its card, which says *Note not found* and offers to
  look for it.
- **For the attachments** (#1571): a file on a whiteboard is a use, so it is
  never *unused*, and a `.canvas` is not an attachment to list. Keeping one of
  several identical files rewrites the whiteboards that name the others, or
  leaves the copy where it is (`attachments/duplicates/kept_in_whiteboard.dart`).

### Two devices (#1613)

Obsidian Sync keeps the last whiteboard written and
[drops the other](https://obsidian.md/help/sync/troubleshoot). Niman has the
version both sides started from, pinned in the history ([sync](sync.md)), so it
can do better.

| What changed | What is kept |
|---|---|
| Different cards or arrows | Both |
| Different fields of one card: moved here, coloured there | Both |
| The place or the size of one card, on both | This device's |
| The same text, in places that do not overlap | The two edits, merged as a note's lines are |
| The same text, rewritten in two ways | Both, as two cards side by side, with a notice |
| Another field, a colour say, on both | This device's |
| Deleted on one side, changed or connected on the other | The card stays |

- The result is this device's file with the edits applied, so what nobody
  touched keeps its bytes.
- **Without a common version**, or with a side that does not parse or repeats an
  `id`, nothing is merged: the choice is between the two whole files, as for any
  file today.
- The conflict screen offers whole copies for a whiteboard, never regions of
  JSON.

### As built: phase 1 (2026-12-24)

All six pieces are in. What differs from the plan, or was settled on the way:

**The file.**

- The model is `lib/src/whiteboard/`: the reader, the edits, the merge and the
  comparison, with no widget. An edit of many cards is one pass over the text.
- **The last node of the file is the one on top**, as JSON Canvas says, so *Bring
  to the front* moves it to the end. A new line has the file's own line ending
  and indentation.
- **New ids are random**, 16 hex digits as Obsidian's. Ids that count up would
  be the same on two devices, and the merge would take two cards for one.
- A card's fields change together: a text that becomes a note is never, not even
  between two steps, a file without a path.
- An open whiteboard saves through the notes' pipeline
  (`lib/src/ui/note_save_pipeline.dart`). `WhiteboardDisk` looks at the file in
  the turn of the write, and merges what somebody else put there. What cannot
  be merged goes to the history, with a notice. After such a merge the steps of
  undo are gone: each is a whole text, and one from before would silently take
  the other's change back.

**The surface.**

- The groups, the arrows and the cards are three layers over one viewport. The
  cards are a `Flow`: a pan inside the margin already built only paints.
- A frame gives at most 24 cards their title and 4 their text.
- A note with a `type:` shows its fields, then its text if there is room.
- The bars are those of the design: at the foot on a desktop, an **Add** button
  and a bar for the selected card on a phone.
- One machine reads the pointers (`whiteboard_gestures.dart`), with no widget in
  it, so what each finger does is tested without a device.

**The links.**

- The edges have the kinds `canvasFile`, `canvasBackground`, `canvasWiki` and
  `canvasMd` (`lib/src/links/link_kind.dart`). A table of the index, `whiteboard_index`, holds the whiteboards
  waiting to be read, and triggers on `notes` fill it.
- *Links to this note* follows a whiteboard to its card. `linksto:` and
  `has:link` in the search count whiteboards too.

**Two devices.**

- The place and the size of a card are one thing: the merge never makes a box
  that neither device had.
- When both rewrote a text, the copy kept beside it has an id worked out from
  what it holds, so merging the same files again gives the same whiteboard.
- An arrow whose card went on the other device keeps the card, as a changed card
  does.

**Not verified**: the gestures and the screen readers on a device, and a file
taken to Obsidian and back. Neither is promised in the user's page.

## Phase 2: find it and show it

Medium. Its three pieces are independent.

**Search and tags (#1614).** The texts, the names of the groups and the labels go
into the full-text table as a whiteboard's body, so the search finds the words
and never the JSON around them. A hit opens the whiteboard on its card. The
check of a complete index learns to count the whiteboards.

**In a note, as a picture and as a PDF (#1615).** `![[Iceland, loose ideas.canvas]]`
draws the whiteboard, still, and a tap opens it. *Save as a picture* and *Export
to PDF* draw all of it or the selection, on one page. The drawing follows the
diagrams', which already has a target for the screen and one for SVG
(`lib/src/diagrams/canvas_target.dart`, `svg_target.dart`).

**Choosing between two texts (#1616).** What phase 1 keeps twice can be settled:
this one, the other, or both, with a list of what was merged. It does not hold
the sync up: until then the two cards are there.

### As built: search and tags (#1614, 2026-12-24)

- The reading that made the links makes the words and the tags too, in the same
  transaction: `whiteboard_links.dart` answers all three, and the texts are
  those of `whiteboard_texts.dart` for the index, the passages and Contains
  alike, so what is found is what is shown.
- **No schema bump.** The state of a whiteboard read is now 2. One read by
  phase 1 has 1, is not what the index wants, and is read again: a later piece
  that keeps more raises the number.
- The check of a complete index takes the rows of the whiteboards out of the
  count of the notes. A whiteboard not yet read is the queue's to find, not the
  scan's.
- When the library's languages change every whiteboard is queued: they are read
  whole after the notes, not page by page.
- **The replace and the unlinked mentions change the texts alone**, one by one
  (`whiteboard_written.dart`), never the JSON. A Kanban board over a tag asks
  for notes, since its columns are a property, which a whiteboard has not; the
  unused attachments read the whiteboards by themselves.
- An arrow's label opens the card the arrow leaves. A search of a tag alone has
  no words to look for on the cards, so it opens the whiteboard where it was.

### As built: in a note, as a picture and as a PDF (#1615, 2026-12-24)

- **No SVG target.** The plan followed the diagrams, which are shapes and
  labels. A card is Markdown, with tables, math and pictures: an SVG would need
  a second renderer that says something else than the screen. One drawing
  (`whiteboard_image.dart`) lays the surface's own widgets out with no window
  and takes their picture, for the PNG, the PDF and the exports alike.
- One frame has to have everything, so what the cards show is read and decoded
  first (`whiteboard_held.dart`): pictures, embeds and covers.
- The picture keeps the diagrams' limits, three pixels a point and 4096 a side.
  Below the zoom at which the surface draws patches the picture draws them too.
- The PDF holds that picture, on one page of the paper chosen, in light colours.
- The embed is `whiteboard_embed.dart`, handed to the Markdown renderer by
  `whiteboard_embed_scope.dart`, which knows nothing of the surface.
- An export of a folder runs on an isolate, which cannot draw: it asks the UI
  isolate for each whiteboard (`export_tree_whiteboards.dart`), as it asks it
  for a print. The pictures are files of a folder the export deletes.

### As built: choosing between two texts (#1616, 2026-12-24)

- **The file says which two are one card.** The copy a merge makes has the id
  of its card and eight digits of the two texts, `a1b2~0c9d8e7f`: an id is any
  text in JSON Canvas, so nothing of Niman's is added, and the choice is there
  after a restart and on every device. The id is still worked out from what the
  copy holds, so two devices that merge the same files make the same one.
- Choosing the copy puts its text on the card, which keeps its place, its id and
  what links to it. **Both** gives the copy a new id: that is all that says it
  is settled.
- The list of what was merged is the history's comparison, of each side with the
  version they started from. It is this device's, in its support folder
  (`whiteboard_merges.dart`); the texts to choose between are in the file.
- The question is one dialog, two columns on a wide window and the whole screen
  on a phone, where the texts are one under the other. A button at the head of
  the whiteboard and the message of the merge open it.
- The mockup names the devices and the hour. A `.canvas` says neither: a text is
  *From this device* or *From elsewhere* while the merge is remembered, and the
  first or the second after.

## Phase 3: in a project

Medium. After phase 1 of the projects: the fields (#1589), the place (#1590),
the sheet (#1591) and the Manuscript (#1592).

**The project's whiteboards (#1617).**

- **Whiteboards** in the project's bar lists every `.canvas` in its folder. A
  whiteboard belongs to the project because of where it is; it has no `type:`
  and no `part_of:`.
- **The panel** is *From the project*: its notes by kind, with *Only what is not
  here* and, when the project is part of a series (#1602), the series' notes.
- **A card shows the fields of its type.** `show:` in a field's declaration
  takes one more value, `whiteboard`. The chapter and the number of a scene are
  read from the Manuscript and never copied into the file.

### As built: in a project (#1617, 2026-12-24)

- **Settled: a card does not take the colour of its type.** The icon says it.
- **Two more reads than a card had**: the project's notes with their properties,
  which the bar and the pickers read too, and the Manuscript, kept until the
  index changes. The cards of one whiteboard share them
  (`whiteboard_project.dart`).
- The labels are the type's and the values are read as the sheet reads them; a
  type that shows nothing on whiteboards leaves its cards with a title and the
  first lines.
- *Scenes*, on a character or a place, counts the ones that name it in a
  property: what its sheet lists.
- **The panel's parts are the bar's**: the folders the templates name, with the
  scenes first. The picker of a phone and of a narrow
  window is the same list.
- **The series' notes wait for #1602**, which says what a series is. A whiteboard
  kept in the folder of the series is the series' own, and has its notes.

**Turn into a scene, a character, a place, an event (#1618).** The note is made
from its template, in the folder the template says. A new scene is in no
chapter: the Manuscript shows it under *Not placed*. The fields of a note can be
changed from its card, with the form of its sheet.

What a whiteboard can change:

| What is done | In the whiteboard | In the notes |
|---|---|---|
| Move or resize a card | Its place | Nothing: no order, no chapter, no `when:` |
| Join two cards | An arrow | Nothing: an arrow is a remark, not a tie between characters |
| Remove a note's card | The card and its arrows | Nothing |
| Delete a text card | The text, which was only there. Undo and History bring it back | Nothing |
| Turn a text into a scene | The card stays and shows the note | A new note |
| Change a field from the card | Nothing | That field |
| Rename or move a note, anywhere | The card follows | As today |
| Delete a note, anywhere | The card stays: *Note not found* | To the trash, as today |

### As built: turn into, and the fields (#1618, 2026-12-24)

- **One place in the bar for what the project has to do to a card**: *Turn into*
  for a text, *Fields* for a note of the project. It is *Group*'s, which goes in
  the menu there: six names are what fits on a phone.
- The kinds are the templates of the project's type, by their names, so a type
  of the user's own has its own; the Manuscript and the project note are left
  out.
- The text goes at the end of the note, after what the template wrote, and is
  written before the card gives it up: a note that cannot be written loses
  nothing.
- **Fields** is the form of the sheet over a note that is not open. An edit is a
  rewrite of one note, the path a renamed tag takes: the open notes are saved
  first, the text it replaces is in the history, the index and the sync follow.
  Undo on the whiteboard does not take it back, for it is not in the whiteboard.

## Phase 4: ready to start (#1619)

Small, and only if phase 3 is used. *Lay out the scenes by chapter* makes a new
whiteboard from the Manuscript: a picture of that moment, not a second place
where the order lives. A project type can bring whiteboards along, with
`{{project}}` replaced in the paths of their cards.

### As built (#1619, 2026-12-25)

- *Lay out the scenes by chapter* is in the list of the project's whiteboards,
  under *New whiteboard*, when the Manuscript has a scene. A chapter is a group
  with its scenes in a column, six chapters to a row; a part is a group around
  its chapters. The file is named after the Manuscript.
- A scene that names no note is a text card with its link. The writer's own
  lines, and the scenes not placed, are left out.
- **A type's whiteboards** are the `.canvas` files of its folder. All the
  placeholders of a template that need no answer are replaced, not `{{project}}`
  alone: the project note is named by `{{title}}`. A folder made a project gets
  none, as it gets no Manuscript.

## Rules for the code

- **Nothing in `shell.dart` or `note_view.dart`** beyond the wiring: the model is
  `lib/src/whiteboard/`, the screens `lib/src/ui/whiteboard/`.
- **Every phase ships on Android, Linux, Windows, macOS and iOS.** It is all
  Dart. `docs/user/platforms.md` says what differs.
- `docs/user/whiteboard.md` is written with phase 1.

## Risks

- **The gestures.** Moving the surface, selecting and dragging have to stay
  apart on every screen. It is the main risk of phase 1, and only devices
  settle it.
- **It is almost another app.** The format is the fence: what JSON Canvas cannot
  say is not added.
- **A large whiteboard is awkward to build on a phone.** True: there it is read,
  added to and adjusted.
- **It is not Markdown.** The price of a free surface. The format is open, the
  texts in it are Markdown and the notes stay `.md`.

## Settled, and to settle

| Question | Answer | For |
|---|---|---|
| Does Obsidian keep the unknown fields of cards and arrows? The specification does not say | **Still to try**, with a file there and back. Nothing here depends on it, since Niman adds none, and the docs do not promise it | #1608 |
| A library that is a folder inside a vault: Obsidian's paths start higher up | The file is looked for from the library's root, then by the end of its path, then without the folders the library itself is in (`lib/src/whiteboard/whiteboard_targets.dart`). The path is written from the library's root for the cards Niman adds; a rename keeps the start the other app wrote. To be tried with a real vault | #1612 |
| Does a note's card show the start of the text, or only the title and the fields? | The first lines for a note without a type; the fields for one with a type, then the text if there is room | #1609 |
| Do cards snap to the grid of dots? | Yes, and `Alt` held down frees them. Cards dragged together keep their distances | #1610 |
| Can several cards be selected by touch? | Phase 1 selects one, as the design draws it, and a group moves its cards together. Then: a long press on a card starts choosing several, as in the tree (`WhiteboardSelection.hold`) | #1611 |
| Does a card take the colour of its note's type? | Proposed: no, the colour in the file is the user's. The type shows in the icon. **Not put to the owner yet** | #1617 |

## Not planned

- A pen, highlighters and shapes: the format has no place for them (decision 1).
- Editing a note inside its card: it opens beside the whiteboard.
- Two people on one whiteboard at the same moment.
- An arrow that writes a tie into the notes' fields (decision 9).
