# The attachment manager (#1571)

The plan, written before the code (2026-12-23). Nothing is built yet. The
screens are in [docs/design/attachments](../design/attachments/README.md).

Niman stores pictures, clips and documents and links them; it has no place that
shows them all, says what they take, or finds the ones nothing uses.

## Phase 1: the index knows every use (#1579)

The index holds every file, notes or not, with its size and dates, and
`note_links` holds which note links or embeds which file. Two kinds of use are
missing, because the parser rightly does not read them as links:

- a picture in HTML: `<img src="assets/map.png" width="300">`;
- a file named in a property: `cover: assets/dune.jpg`, `ocr:`.

A manager built on today's index would call those files unused and offer to
delete them. **A rename has the same hole today**: it follows links and embeds,
not these two.

- Both are indexed as uses, each with its own `kind`. *Links to this note*
  reads the kinds it reads now.
- A property's value is a use when it resolves to a file of the library, with
  or without `[[ ]]`, relative to the note or to the library.
- Rename and move rewrite both, in the form they were written in.
- A partial index over the rows that are not notes serves the manager's pages.

It is a schema bump, so every library is scanned again once. It lands with the
other work that needs one: tasks in the index (#1529), and links to notes in
properties, which read the same values in the same pass.

## Phase 2: the manager (#1580)

**Where.** As the trash: a window over the note on a desktop, a page on a phone.
From the library's menu, More, the palette, and Settings → Folders and paths. No
place in Navigation: it is a tool, not somewhere to stay. No switch in Features:
attachments are core.

**What it lists.** Every file that is not a note, but not Niman's own
(`.niman/`, `todo.txt`, `calendar.txt`). Books, PDFs and comics are listed, so
the space it reports is the true one.

**List and grid.** Two views of the same rows, with the same filters, order and
selection. The choice is the device's.

- *The list* shows the folder, the uses and the size.
- *The grid* shows the pictures, two columns on a phone and as many as fit
  elsewhere, with the name, the size and the uses under each.

The folder grid has no thumbnails, on purpose: it must draw a folder without
reading a file ([folder-grid](../design/folder-grid/README.md)). Here seeing the
picture is the point, so the rules are those of the book covers
([shelf-covers](shelf-covers.md)): made only for tiles on screen, the last asked
first, two at a time, off the UI isolate, with the header checked before
decoding; kept as small JPEGs in the device's cache, under a key made of the
path, size and date. The first drawing never waits for one: the tile has its
icon until the picture is there. A file that is not a picture keeps its icon.

**Pages, not lists.** Rows come from the index a page at a time, by the order
chosen. The counts on the filters and the total are aggregates over the partial
index. Bars to hold at a million files, measured in `test/perf/` as
every bar is: first page in 100 ms, a filter's count in
300 ms. If the counts miss, they become counters kept by triggers, as the
Shelf's rows are.

## Phase 3: unused files (#1581)

A file is unused when nothing uses it. What counts as a use:

- any edge of phase 1;
- a mention in `todo.txt` or `calendar.txt`;
- a picture or a file on the Home;
- a use in a note that is in the trash, since it may be restored.

What a note looked like in its history does not count, and the question says so.

The list is offered only once the index is complete. Before anything is
removed:

1. open notes are saved, so what was just typed counts;
2. each file is checked again;
3. its name is looked for in the text of the notes. Found, the file moves to
   **Check first**, with the note that names it.

Then it goes to the trash, with **Undo**. With the trash off, one question says
how many files are lost for good. Nothing is ever removed automatically: a file
used only by another program looks unused from here.

Books, PDFs and comics are never in the list: being read is their use.

## Phase 4: duplicates (#1582)

Pictures pasted into Niman are named by their content, so they do not repeat.
Imported and synced files do.

- Same size first, from the index. Only those are read and hashed, on an
  isolate, with progress and **Stop**.
- The file kept is the most used one unless another is picked.
- Links, uses in HTML and in properties, and `annotates:` of companion notes are
  pointed at it. Only then do the copies go to the trash. One **Undo** for all.
- A copy whose link could not be rewritten stays, and the report names it.

## Platforms

Everything is Dart, on all five. *Show in the file manager* is for the desktops:
Android and iOS have no equivalent for a file of the library, and
`docs/user/platforms.md` will say so.
