# Design records

These are the design, research and measurement records behind Niman's
features — not how-to documentation, and not kept current with the code.
Each was written while a feature was designed or a decision was taken, and
says what was measured, which options were rejected and why. They are kept
because the numbers and the reasons are the argument a later change has to
answer.

**Moved here from `docs/dev/` on 2026-09-25.** `docs/dev/` now holds only
the living documentation — architecture, building, conventions, memory, the
documentation site and the release process. The records' content is
unchanged apart from the links that followed the move; the code and the
tests cite them by path in comments (`docs/records/<name>.md`). The three
block-parser plans followed on 2026-11-26.

| Record | What it covers |
|--------|----------------|
| [unified-surface.md](unified-surface.md) | Research and design for one Markdown surface — built (#247) |
| [editor-alternatives.md](editor-alternatives.md) | The WYSIWYG packages measured and rejected before that decision |
| [block-tree.md](block-tree.md) | One block tree and an inline parser of our own, to `cmark-gfm`'s reading: the plan, its phases and the oracle (the specifications' own examples) — built, replacing `package:markdown` |
| [block-scanner-containers.md](block-scanner-containers.md) | The block scanner taken to CommonMark's containers, proved by a differential test against `package:markdown` — superseded by block-tree, kept for its evidence |
| [block-scanner-indent-model.md](block-scanner-indent-model.md) | The indentation model designed for the scanner's remaining repros — superseded by block-tree, kept for its evidence |
| [read-live-parity.md](read-live-parity.md) | Where the read view and `live` stand, and the decisions that aligned them |
| [huge-notes.md](huge-notes.md) | The 246 MB note: what was measured and what changed because of it |
| [desktop-performance.md](desktop-performance.md) | The desktop audit (#62): the cold-start and integration-test baseline, the animation inventory and the proposed policy |
| [performance-audit.md](performance-audit.md) | The performance baseline (#1135): the scenarios, Android's numbers from the device logs, the Linux perf suite, a million notes, the APK's libraries, and the prioritized list; the second pass (2026-12-26): every module read for work that holds the UI isolate, what was fixed and what is proposed |
| [memory-usage.md](memory-usage.md) | Where the running app's RAM goes: the log's resident set, a retention probe, nine holders ranked with their fixes, and what was ruled out (#511, #1144) |
| [tree-window.md](tree-window.md) | The note tree bounded by what is on screen: a model of the visible rows from counts, pages around the viewport, the flows that read the whole list, measured over a million rows (#1200) |
| [workspace.md](workspace.md) | The open-note model — tabs and panes (#23) |
| [epub-reader.md](epub-reader.md) | Reading an EPUB into Markdown (#280) |
| [comic-reader.md](comic-reader.md) | Reading comic archives (CBZ, CBR, CB7, CBT): RAR in pure Dart, the costly archives and their cache, the look, the hints and the choice per comic, spreads (#1420) |
| [annotations.md](annotations.md) | Annotating a PDF or a book in a companion note (#284) |
| [bookmarks.md](bookmarks.md) | Bookmarks in EPUBs, PDFs and comics, kept in the companion note as a highlight is: the plan, its phases, and each as built (#1569, #1573, #1574, #1575) |
| [dictionary.md](dictionary.md) | Looking up a selected word's meaning in packs built from Wiktionary, downloaded per language: the sources weighed, the owner's decisions, the 35 packs, the engine, the pipeline, the phases (#1379) |
| [search-rework.md](search-rework.md) | What the search could not do and the plan to fix it in three phases; phase 1, one query language — the grammar's decisions, the filters left out, and what each filter costs at a million notes (#1511, #1502) |
| [sync.md](sync.md) | Note history and WebDAV sync: the decisions, settled before the code |
| [sync-server.md](sync-server.md) | A sync server of Niman's own beside WebDAV: what the sync costs today, the options compared, the shape proposed — an evaluation, in the backlog with no plan to implement it |
| [shared-sync-server.md](shared-sync-server.md) | A sync server for shared, encrypted libraries: an ordered log of encrypted commits, the engine kept behind an adapter in the app, live editing without a CRDT, keys and people, readable or encrypted by choice, Go, the phases and the prototype — and what was built of it, encryption on the device included, with where it differs from the plan |
| [history-store.md](history-store.md) | The history as objects, deltas and an append-only log, with nothing flushed on a save's path (#1148) |
| [attachments.md](attachments.md) | The attachment manager: every use of a file in the index, a list and a grid, unused files removed safely, duplicates merged — the plan (#1571) |
| [home-phone-sizes.md](home-phone-sizes.md) | The Home on a phone: a tile's own width and height, where the two columns put it, the least each kind is useful at, editing in place, what an older build does to the sizes (#535) |
| [index-reconcile.md](index-reconcile.md) | The index scan, a directory at a time with bounded memory (#302) |
| [transcription.md](transcription.md) | On-device speech-to-text with `whisper_ggml` |
| [ocr.md](ocr.md) | Text recognition with Tesseract, engine and languages downloaded on demand (#532) |
| [web-capture.md](web-capture.md) | Capturing a web page or a selection as Markdown, with a Dart port of Readability (#531) |
| [flashcards.md](flashcards.md) | Decks of flashcards in notes, reviewed with SM-2, the review state in `.niman/review.json` (#533) |
| [statistics.md](statistics.md) | Personal statistics: what the files already say, the record of daily totals for the rest, how time is measured; the record, the question and the page are built (#1576), the Home tile and the goals are planned (#1570) |
| [export.md](export.md) | The working plan for exporting a note, a folder or the library as Markdown, HTML, PDF and EPUB (#24, #63, #303) |
| [convert.md](convert.md) | Several notes converted into one file each: the plan, the relay, the failure that belongs to its note, the stop (#1547) |
| [diagram-image.md](diagram-image.md) | A drawn diagram saved alone as SVG, PNG or JPG: how each file is made, and why it looks as the note shows it |
| [diagram-editing.md](diagram-editing.md) | The diagram builder after #1415: undo and editing on the drawing, reopening almost every diagram, mind map, Gantt, timeline and state — the plan, phase 1 built (#1572) |
| [flowchart-layout.md](flowchart-layout.md) | Why a flowchart with subgraphs drew them in one row, and the compound layered layout after dagre that replaced the first one (#530) |
| [projects.md](projects.md) | Projects: folders whose notes work together, the novel first — scenes, characters, events, the Manuscript, a timeline over invented calendars, the `view` block, types of your own — the plan and its phases (#1587) |
| [whiteboard.md](whiteboard.md) | Whiteboards: cards, groups and arrows in the open JSON Canvas format, links that follow renames, a merge card by card, and their place in a project — the plan and phase 1 as built (#1607) |
| [kanban.md](kanban.md) | A note as a board of columns and cards, shown and edited as a board on a phone, a tablet and the desktop (#1154) — built in 0.3.0 |
| [calendar-txt.md](calendar-txt.md) | Reading and writing `calendar.txt` beside `todo.txt`: the journal's events, the line-wise sync merge, reminders on an event (#730) |
| [recurring-tasks.md](recurring-tasks.md) | Recurring tasks: the `rec:` grammar shared with events, the copy completing one makes, its reminder and the sync merge (#1153) — built in 0.3.2 |
| [recurring-events.md](recurring-events.md) | Recurring events in `calendar.txt`: a rule on the event read virtually, `except:`/`until:`, the reminder horizon, the merge's rule pairing (#1153) — built in 0.3.2 |
| [todo-note-links.md](todo-note-links.md) | Tasks and notes linked both ways: a wikilink in a task, a note's tasks in its panel, a `todo` query block, Move to tasks (#1152) — built in 0.3.0 |
| [note-columns.md](note-columns.md) | Columns of blocks side by side with Pandoc's fenced divs, editable in `live` (#729) |
| [library-features.md](library-features.md) | A per-library switchboard for the macro features: the model, the gating seam, the introduction, the phases (#1109) — built in 0.2.6 |
| [apple-platforms.md](apple-platforms.md) | The plan for macOS and iOS: storage grants, the Mac desktop, widgets, signing, CI, phases and the owner's decisions — built in 0.3.0 (preview) |
| [opds-catalogs.md](opds-catalogs.md) | A library's OPDS catalogs: the list in `settings.json` and its merge, the password and the trusted certificate on the device, the address a user types, the probe (#1520) |
| [opds-2.md](opds-2.md) | OPDS 2.0: the JSON feeds read into the model of the Atom parser, groups and shared publications, RFC 6570 search templates, authentication documents, preferring 2.0 when a catalog offers both (#1525) |
| [opds-downloads.md](opds-downloads.md) | A book from a catalog into the library: the streamed download and where it lands, `.niman/books.json` and the lookup a page of rows asks, the thumbnails and their device cache (#1521) |
| [opds-streaming.md](opds-streaming.md) | A comic read from a catalog page by page, without downloading it: OPDS-PSE and manifests of pictures, the comic source behind the reader, the fetching, the page cache and what it is keyed by, the place kept on the device and carried into the library (#1526) |
| [shelf-book-page.md](shelf-book-page.md) | A library book's page: where each thing on it comes from, how its writes are ordered and kept to their library, how the review is saved, reading again from the start (#1524) |
| [shelf-books.md](shelf-books.md) | The Shelf's books in the index: the rows kept by triggers, what each file says about itself, the queue that reads it, the orders and their pages (#1522) |
| [review-v0.1.3.md](review-v0.1.3.md) | Code review of everything merged after v0.1.3: what was fixed, what is open |
| [shelf-covers.md](shelf-covers.md) | The covers of the library's books: which picture each kind gives, the bounds a picture is decoded within, the JPEG kept in the device's cache and what it is keyed by, how they are made (at most two at a time, newest first, the file held), the tile that stands in for one (#1522) |
| [shelf-grid.md](shelf-grid.md) | The grid of the library's books: what is filtered in the index and what from the reading places, the origins and the companion notes, the three read states, the orders that put some books first, the search, what a page costs, the menu of a book and the selection of several (#1523) |
