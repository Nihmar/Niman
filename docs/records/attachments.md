# The attachment manager (#1571)

The plan, written before the code (2026-12-23). Phase 1 is built, as *As
built* under it says; the rest is not. The screens are in [docs/design/attachments](../design/attachments/README.md).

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

### As built (2026-12-23)

It landed alone, as schema 15: #1529 and the links to notes in properties
(#1588) will bump it again.

- **Kinds.** `note_links.kind` is `wiki`, `md`, `html`, `prop` (a path in a
  property) or `propWiki` (a `[[…]]` in one) (`links/link_kind.dart`). *Links
  to this note*, `has:link` and `linksto:` read the first two; a rename asks
  for all.
- **One reading for the index and the rename**: `links/html_images.dart` for `<img src>`, over the read view's
  own parse, and `links/property_links.dart` for the properties, over the
  YAML the frontmatter is parsed into.
- **What a property has to be.** The whole value is the file: a path,
  `[[…]]`, `![[…]]` or `[t](p)`, on one line, with an extension that is not
  `.md`. Lists and nested maps are walked. `title`, `aliases` and `tags` are
  names. Without the extension every word of every property would be looked
  up, and kept waiting for a file of that name; an extension has a letter in
  it, so a date or a version is none.
- **A path is read beside the note, then in the library**, as a Markdown href
  is. **`[[…]]` in a property is read as a wikilink**, as the notes about a
  file read theirs (`CompanionNotes.queryOf`), and so is a path on its own in
  `annotates:`: the index, the rename and the
  readers have to agree on the file. An edge of these three kinds never
  points at a note.
- **A file's name before a note's.** `map.png` is the file even with a
  `map.png.md` beside it, which `map.png.md` written out names.
- **Uses outlive the row.** A file has no digest to be paired by, so a move, a
  sync or a restore gives it another row, and the note that names it by its
  name alone is rightly not read again. What named a file is kept in
  `dangling_links` with `found` set, and asked about again when the file goes
  (`DanglingLinkStore.filesGo`). It costs one row a use.
- **A Markdown link is rewritten by its destination alone**, so a picture in
  its label is rewritten on its own, once.
- **A path from the root wins.** `cover: assets/dune.jpg` with an
  `old/assets/dune.jpg` elsewhere was ambiguous, and so no edge at all. A
  file, not a note, whose whole path is what is written is now the answer,
  for links and embeds too.
- **`notes_files`** is the partial index, `(is_dir, size DESC, name_key,
  name)` where `IndexDatabase.filesWhere`. A query has to say that condition
  in those words. The other orders of phase 2 can have their own, built on a
  file that lacks them as `ensureNameIndex` is, without a schema bump.
- **The scan is not measurably slower.** A first scan of 600 notes, index in
  memory, several times in each of three runs, before and after in turn, the
  fastest of each run: 1598 to 1738 ms before and 1499 to 1683 ms after on the
  perf fixture; 1602 to 1897 ms before and 1669 to 1699 ms after with three
  pictures and two links added to every note. Which of the two was ahead
  changed from one set of runs to another.

What phase 3 has to know, since "unused" must be exact:

- **Not edges:** `<video>`, `<audio>`, `<source>` and `<a href>` in HTML; a
  path in a sentence or in a value of several lines; a name without an
  extension. The search of the text before the trash is what catches them.
- **An ambiguous name is no edge.** `![[photo.png]]` with two files of that
  name, neither at the root nor beside the note, is a use of neither. When
  one of them goes, the other has it.
- **The app looks elsewhere first.** Embeds are drawn from the root, then
  beside the note (`links/embed_path.dart`); the index reads a Markdown path
  beside first. With a file at both places the edge is on the one not drawn.
- **A nearer file that appears later does not take a use over** until the
  note is read again. One moved beside a note that names its namesake by the
  name alone is what the note then names.
- **`[[…]]` cannot name a file with a `#` in its name**: what follows is a
  heading.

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

### As built (2026-12-24)

- **Where in the settings.** The issue said *Maintenance*, which the settings no
  longer have; the plan's *Folders and paths* it is, right under the attachments
  folder. The page opens over the settings, as the trash does there.
- **A table of its own, with no schema bump.** Kind, uses and size could not be
  paged from `notes` without reading every row, so `attachments`
  (`db/attachments_table.dart`) has one row per file, kept by triggers on
  `notes` and `note_links`. An index from before it is not
  thrown away: the table is made and filled from what it holds, behind the tree,
  as `ensureNameIndex` makes its index. The schema stays 15.
- **The counts are aggregates**, as planned: the bars hold without counters.
  Measured on Windows at a million files, the index on disk:

  | | ms | bar |
  |---|---|---|
  | First page, the slowest order (all, by size) | 14 | 100 |
  | First page, any filter in any other order | 4 | 100 |
  | A page deep in the list | 5 | 100 |
  | Count and total, all files | 48 | 300 |
  | Count and total, one kind | 40 | 300 |
  | Count and total, nothing using them | 39 | 300 |
  | A name typed that every file has: page, count | 220, 210 | none |

- **What it costs the rest.** Filling the table of a library of a million files
  takes 6.6 s, once, on the database's own isolate; the manager, opened
  meanwhile, waits for it.
  Indexing 100 000 notes takes 619 ms against 601; a link each adds 172 ms
  against 68.
- **Pages follow a cursor**, the last file read, so a page deep in the list
  costs what the first does and a file that comes or goes above it repeats and
  skips none. A change of the index reads again what is on screen, no more often
  than four times a second.
- **Thumbnails** go through the book covers' queue, taken out of `BookCovers`
  as `CoverQueue`. 640 px on the longest side, JPEG, on white, the first frame
  of an animation; a narrow one (a page's screenshot) keeps 320 px of width as
  far as 2048 px of height. A source over 32 MiB is not read. They are kept in
  `attachment-thumbnails`, 128 MiB, by path, size and date as the disk has them.
- **The selection is the tree's** (`TreeMarks`), and so are rename, move, delete
  and their Undo: the manager calls the tree's actions. What a filter hides
  leaves the selection.
- **A book with no use says nothing**, not *Not used*.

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

### As built (2026-12-24)

- **What is outside the notes** is read off the disk when the list is asked for,
  and kept until it changes: `todo.txt`, `done.txt`, `calendar.txt`, the Home of
  the library and the device's, every path of the settings, and the notes in the
  trash. They are matched by name alone, so two files of one name are both kept.
  `attachments/unused/outside_uses.dart`.
- **The name is looked for before the list is shown, too**, not only before the
  trash: a file under *Check first* is there from the start. The words come from
  the full-text index, in every way the name can be written (percent and HTML
  escapes, JSON, accents composed or not, ideograms), and a link or a property
  that has the name without its extension counts. The library's other text files,
  whiteboards included, are read once and again when they change.
- **A whiteboard is no attachment** (#1612): `.canvas` files are not rows of the
  table, and what one names is a use, through the edges the index has of it.
- **What cannot be told is not offered.** An index that is behind, or a text
  that cannot be read, empties the list and says so. A name with no word the
  index could hold goes to *Check first*, *Its name could not be looked for*.
- **Before a removal the library is walked**, since a note another program wrote
  may not have been told of by the watch. Then the files are checked twice, at
  the beginning and at the end of the reading.
- *Select all* leaves out the files to check first. One chosen by itself goes.
- **Not seen:** a name inside an office file, an archive or a book, and what is
  in hidden folders other than the trash.
- Measured on 100 000 notes and 100 000 attachments, half of them with names
  that are hard to look for, a debug build: 40 ms for what is outside the notes,
  1 s for a page of sixty names, 8 s for the check of 500 files, under a progress
  bar.

## Phase 4: duplicates (#1582)

Pictures pasted into Niman are named by their content, so they do not repeat.
Imported and synced files do.

- Same size first, from the index. Only those are read and hashed, on an
  isolate, with progress and **Stop**.
- The file kept is the most used one unless another is picked.
- Links, uses in HTML and in properties, and `annotates:` of companion notes are
  pointed at it. Only then do the copies go to the trash. One **Undo** for all.
- A copy whose link could not be rewritten stays, and the report names it.

### As built (2026-12-24)

- **The search** (`attachments/duplicates/`) compares the first and the last
  4 KiB, then a sha256 of the whole, the largest files first; a stopped one
  keeps the groups it ended. What was read is remembered while the library is
  open. Symbolic links are left out, and two names of one file on the disk count
  once: removing one frees nothing. An operation on a file being read has it at
  once, and the search goes on after it.
- **Keep one** (`library/duplicate_merge.dart`) walks the library, saves the open
  notes and compares the files byte by byte again. A bare `[[name]]` stays bare
  only when nothing else has the name of the file kept; else it gets the whole
  path. Each link is resolved again as it is now written before the note is
  saved: one that does not mean the file kept leaves the note as it was.
- The tasks, the calendar, the Home, the quick note, the reading position and
  where a book came from follow too.
- **A copy goes last**, once no edge of the index, no line, no tile and no text
  names it, and both files are what they were when compared. Else it stays, with
  the reason in the report.
- **Undo** puts back the notes nobody edited since, and says how many things it
  could not. Several merges are undone last first.
- With the trash off, one question, and no Undo.
- **What it costs** (2027-01-02). Looking whether a text still names the copy read
  every text the word index does not hold for all the names in it: in a library
  with 923 saved pages, 275 MB, two minutes on a phone for one copy. The bytes
  are looked through first for the words of the name that no escape changes, in
  their order and near each other (`unused/name_needle.dart`), and of a text that
  has them only what is around them is read. 0.6.8 looked for the longest word
  alone, and a title is made of common ones: *The Power of Seven* had 560 pages of
  960 read, and took 32 s on a phone. On those pages, 266 MB, a debug build on a
  desktop takes 1.1 s, and 1.6 s for a name that is a phrase of 67 of them. The log says how
  long each part of a merge took.

## Platforms

Everything is Dart, on all five. *Show in the file manager* is for the desktops:
Android and iOS have no equivalent for a file of the library, and
`docs/user/platforms.md` will say so.
