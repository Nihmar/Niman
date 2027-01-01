# Architecture

## Principle

**Disk is source of truth.** One note = one `.md` file. SQLite (drift)
is a rebuildable per-library index (FTS5 search, tree rows, frontmatter
fields) — it stores nothing that cannot be reconstructed from disk.

## Layout (`lib/src/<module>/`)

| Module | Contents |
|--------|----------|
| `core/` | Settings (`settings/library_config.dart`), logging, the in-flight isolate gauge (`isolate_gauge.dart`), storage access, themes and their `.json` transfer, language, shortcuts/launch args, share-in (`share_in.dart`), the first-run state (`welcome.dart`), single instance, the tray, the changelog parser, running a program with a timeout (`process_run.dart`) |
| `update/` | The GitHub-Releases update check, its scheduler and the download of the next build |
| `library/` | Library open/session state, note file ops, the note write path (`NoteWriter`), watcher, image/audio import, Markdown import |
| `import/` | Bringing a Notion export into the library (#25): the zip walk, page ids off the names, links rewritten, assets kept; and, in `html/`, an HTML file converted into a note on its own isolate (#1293: `html_page`, `html_note`, `html_convert_job`, `html_conversion`; in memory, for a page made an EPUB or a PDF, `html_memory_job`), or, for a page that is a book, into a folder of notes (#1294: `html/book/`, an AO3 profile and a rule by headings), planned by `book/` — the plan, the destinations and the moving in the EPUB conversion shares — whose UI is `ui/html_convert_flow.dart` and, for a drop, `ui/html_drop_flow.dart` |
| `export/` | What leaves the app: a note's one-page HTML (`note_html.dart`, `html_*`), the PDF through the system browser and its drawn fallback (`export_pdf.dart`, `pdf_webview.dart`), the EPUB books (`epub_book.dart`, `epub_note.dart`) and the folder/library zips (`export_tree*.dart`); its UI is `ui/shell_export_flow.dart` (the questions, and a folder's export), `ui/note_export_builder.dart` (a note made into its file, with no knowledge of the library), `ui/export_destination.dart` (outside the app or into the library, a folder picked with the shared `ui/library_folder_tile.dart`) and `ui/export_delivery.dart` (the file written, a free name in the library, and the banner) |
| `workspace/` | The open notes of one library on one device: panes, tabs and their mementos — see [workspace.md](../records/workspace.md) |
| `journal/` | The journal's day pattern, settings and calendar summaries (see [journal](../user/journal.md)) |
| `reading/` | Where each PDF and each book was left, kept in `.niman/reading.json`; and, on the device only, the books opened from outside any library (#281: `outside_books` keeps their places and look in `outside-books.json` under the application support folder, `outside_book_key` tells a book by its identifier and title, or its bytes) — shown by `ui/outside_book_screen.dart` over `ui/outside_book.dart`, and added to the open library by `ui/outside_book_add.dart` over `library/book_into_library.dart` |
| `flashcards/` | Decks (#533): the cards read from a note (`Deck.read`), the SM-2 scheduler and the study session, the review states kept in `.niman/review.json`, and the deck catalog Study counts from — see [flashcards.md](../records/flashcards.md); the deck view and the review are `ui/kinds/flashcards/`, Study and its settings `ui/study/` |
| `activity/` | What was done in the library (#1576): the record of daily totals in `.niman/activity.json` and its merge (`activity_store`), what counts into it (`activity_feed`, `stretch_meter`, `written_words`, `activity_recorder`), the counts read from the files (`file_activity`), and the weeks, months and years they are added up over — the page is `ui/statistics/`; see [statistics.md](../records/statistics.md) |
| `annotations/` | A file's companion notes, the annotation model and its marks, and the file's rating, finished day and review kept in the companion (#1524: `file_verdict`, `verdict_notes`, `finish_on_arrival` on `ReadingPositions.arrivals`) — see [annotations.md](../records/annotations.md) |
| `attachments/` | Every file of the library that is not a note (#1571), over the index's `attachments` rows, which triggers keep: the pages, counts and names asked of them (`attachment_queries`), what an open library hands the UI (`LibraryAttachments`), and `thumbnails/`, the pictures made on the device and kept in its cache by the queue of the book covers (`shelf/covers/cover_queue`); `unused/`, what uses a file that is no edge of the index and where a text has its name; `duplicates/`, the search for identical files and what *Keep one* rewrites (`library/duplicate_merge`) — the window and the page are `ui/attachments/`; see [attachments.md](../records/attachments.md) |
| `opds/` | The OPDS client (#1519): the feed model, the Atom parser and the OPDS 2.0 JSON one (#1525, [opds-2.md](../records/opds-2.md)), both on an isolate, OpenSearch and RFC 6570 templates, and the transport with Basic auth after a challenge (a header or an OPDS authentication document), safe redirects and one trusted certificate (`core/certificate_trust.dart`, shared with the sync); `catalog/` holds a library's catalogs (#1520): the list in `.niman/settings.json`, the password and trusted certificate on the device (`core/secure_key_store.dart`, shared with the sync), the address a user types and the probe — see [opds-catalogs.md](../records/opds-catalogs.md); `download/` takes a book into the library on a background isolate and keeps where it came from in `.niman/books.json`, and `thumbnails/` fetches the covers of the rows on screen into a cache of the device (#1521) — see [opds-downloads.md](../records/opds-downloads.md); `pages/` reads a comic a catalog serves page by page (OPDS-PSE, #1526): the fetcher, the page cache (`core/bounded_folder_cache.dart`, the thumbnails' folder generalised) and `OnlineComic`, a `comic/comic_source.dart` like the archive's session — see [opds-streaming.md](../records/opds-streaming.md) |
| `shelf/` | The library's books as the index has them (#1522): the rows' queries and their orders (`shelf_book_queries`), the queue that reads what an EPUB, a comic or a PDF says about itself (`shelf_book_queue`, from the moment the Shelf is opened), `LibraryShelf`, what an open library hands the UI, and `covers/`, the covers made on the device and kept in its cache, and `grid/`, the filters, orders and counts of the Shelf's grid over the index and what is said of the books outside it (`library_shelf_grid`, `shelf_facts_reader`, #1523), and `book/`, one book with its verdict and marks, read and written (#1524) — see [shelf-books.md](../records/shelf-books.md), [shelf-grid.md](../records/shelf-grid.md), [shelf-book-page.md](../records/shelf-book-page.md) and [shelf-covers.md](../records/shelf-covers.md); the tables are `db/shelf_books_table.dart`, the screens `ui/shelf/` |
| `capture/` | Capturing a web page as a note (#531): the download and its charsets (`fetch/`), a Dart port of Mozilla's Readability.js (`readability/`, held to upstream's test pages), the pictures into the attachments folder, the note — see [web-capture.md](../records/web-capture.md) |
| `epub/` | Reading an EPUB within bounds into its parts (`epub_archive`, `epub_info`, `epub_book`), joined for the reader (`epub_document`) or converted into notes (#1138: `epub_convert_plan` over `import/book/book_plan`, `epub_convert_render`, `epub_convert_job`, `epub_conversion`), its look (`epub_look`, `epub_spacing`; a book's own, `epub_book_looks`), its hyphenation and its marks; `package/` splices the package document, `rewrite/` is how a changed book takes the place of the old one, and `cover/` and `details/` are the two changes made through it — see [epub-reader.md](../records/epub-reader.md) |
| `history/` | `.history/` versions: snapshot policy, the store (content-addressed objects, deltas, an append-only log a note, the upkeep that packs and collects; all off-isolate), `NoteHistory` service — see [sync.md](../records/sync.md) and [history-store.md](../records/history-store.md) |
| `diff/` | Myers line diff with its hunk summary, and the three-way merge over them, shared by history rollback and sync conflicts |
| `sync/webdav/` | WebDAV client on `dart:io` (streamed GET/PUT, PROPFIND parsing, typed failures) and the capability probe — see [sync.md](../records/sync.md) |
| `sync/transfers/` | The bulk transfers of a sync run (download, hash-by-download, upload): a worker isolate per run in production, the run's own client in tests — see [sync.md](../records/sync.md) |
| `sync/` | Sync state store (`sync_destinations`, `sync_items`, `sync_ops`), secure password store, pure reconcile, the engine (full and quick runs), the trigger scheduler and network monitor, and `LibrarySyncService` for the UI |
| `sync/server/` | The Niman server's side in the app: the worker isolate with the encryption, the copy of the server's file list and the loopback WebDAV server the engine speaks to (`server_worker`, `server_index`, `ServerConnection`), the calls (`server_client`), keys and people, live editing (`live_text`, `live_note`, `live_files`), the past of a file (`server_past`) — see [shared-sync-server.md](../records/shared-sync-server.md). The server is Go, in `server/` at the root of the repository |
| `core/sealed/` | A library encrypted on this device: `SealedFiles`, an `IOOverrides` that stands between the whole app and the disk (`SealedFile`, `SealedDirectory`, `SealedPieceFile`), the format (`sealed_format`), the password and the work on every file (`LibrarySeal`), the readable copies for other programs (`plain_copy`) and the app's own folders of such a library (`DeviceFolders`). **Every isolate starts with `runApart` or `inApart`** (`core/run_apart.dart`), or it would not see the library. Opening and locking are `library/library_seals.dart`, the screens `ui/seal/` |
| `ui/sync/server/` | The Niman server's screens: joining, people, devices, the recovery code, sharing, versions and deleted files |
| `ui/sync/` | WebDAV settings screen (with the trigger options), status icon and panel (with the queue), first-sync and mass-deletion dialogs, conflict screen (merge by region, or whole copies) |
| `db/` | `AppDatabase` (app settings, migration chain) + `IndexDatabase` (one per library, no migration chain: a schema bump drops every table and rescans, so deleting the file rebuilds it too); the indexer facade, the full scan that reconciles one directory at a time with bounded memory (#302), the tree materialization and the content store |
| `markdown/` | The one Markdown surface ([unified-surface.md](../records/unified-surface.md)): `SourceBuffer`, the block scanner and parser (over the `markdown` AST), the styler, the surface controller, and under `render/` the source view (modes `source` and `live`, the WYSIWYG) and the read view (the preview); `edit/` holds selection, caret motion, input, history and find; `from_html/` turns HTML into Markdown (an EPUB's chapters, captured pages) |
| `editor/` | What the surface is driven by: the incremental tokenizer (`highlighting.dart`), the Markdown commands (`md_editing.dart`), toolbar and its layout, context menu, find bar, outline, word count, list tally, typewriter and note column |
| `preview/` | KaTeX math (typesetting, cache, rasterizing), code highlight, image aspect, picture files (`picture_file.dart`: every picture on screen comes from there, an SVG drawn by `svg/`) — what the surface draws with |
| `links/` | Wikilink/Markdown-link parse + resolve (single parse rule shared by editor, preview, indexer), in properties too |
| `search/` | FTS query builder (user text is never raw FTS), field/tag queries, excerpts and the contains scan read from the notes, replace |
| `frontmatter/` | YAML parse, known fields (`title tags date pinned aliases`), field repo |
| `templates/` | Substitution engine (`engine.dart`), directives, includes, `ask`/`choice` prompts, counters |
| `todo/` | todo.txt line model, file store, filters, reminder scheduling backends; the next copy of a recurring task (`recurring_line.dart`, #1189); the links between tasks and notes (`task_link*.dart`, #1152) and the `todo` fence that draws the tasks it asks for (`todo_block_*.dart`) — see [recurring-tasks.md](../records/recurring-tasks.md) and [todo-note-links.md](../records/todo-note-links.md) |
| `calendar/` | `calendar.txt` beside `todo.txt`: the line parser, the file store and writer, the events of a day and, for a repeating one, its occurrences read from the rule (`calendar_recurrence.dart`, #1190) with `except:`/`until:` — see [calendar-txt.md](../records/calendar-txt.md) and [recurring-events.md](../records/recurring-events.md) |
| `home/` | A library's Home (#535): its tiles and actions, and the `.niman/home.json` layout that syncs key by key — the screens are `ui/home/` |
| `holidays/` | The Home's holiday decorations: the days and the languages they belong to (`holiday.dart`), when each falls (`holiday_dates.dart`; the Lunar New Year and Diwali are tables, to be made longer before they end), the user's choices, and the drawings (`holiday_drawing.dart`): SVGs in `assets/holidays/` whose `var(--name)` colors the theme gives and whose `data-motion` groups move once a day — the widgets are `ui/holidays/` |
| `kanban/` | A board read from a note's text (`board_parser.dart`, `KanbanBoard`) and the byte-stable edits of its columns and cards — see [kanban.md](../records/kanban.md); the view is `ui/kinds/` |
| `whiteboard/` | Whiteboards (#1607): JSON Canvas 1.0 read with the place of every node, edge and field (`json_spans`, `whiteboard_document`), byte-preserving edits (`whiteboard_edits`), the spatial index of the cards (`whiteboard_index`), the card-by-card merge of two devices (`whiteboard_merge`), the texts it kept twice and settling them (`whiteboard_twice`) and comparison of two versions (`whiteboard_compare`, `whiteboard_versions`), the one rule for the file a card names (`whiteboard_targets`), which the index (`whiteboard_links`, with the words and the tags of the cards, `whiteboard_texts`, read through the queue in `db/whiteboard_queue.dart`), the renames (`whiteboard_rewrite`) and *Links to this note* (`whiteboard_mentions`) all ask — see [whiteboard.md](../records/whiteboard.md); the surface is `ui/whiteboard/`, drawn with no window by `whiteboard_image` for a picture, a PDF and the exports of a note that embeds one; in a project, `whiteboard_project` reads what its cards say of the project's notes, `whiteboard_card_kind` and `whiteboard_card_fields` make and change them |
| `projects/` | Projects (#1587): the folders that hold a `type: project` note and the one a path is in (`library_projects`), the fields a type's templates declare under `niman: fields:` (`project_fields_reader`, which the template checker reads through too), what a note is in its project (`project_notes`), the Novel type copied into the library (`novel_type`), what a new project creates (`new_project`), a type copied, given another kind of note and changed in its templates' own text (`project_types`, `type_edits`), the parts its bar leads to (`project_sections`), a note's properties as its sheet reads them (`sheet_values`), the scenes that name a note (`project_scenes`), which project is part of which (`project_series`), the Manuscript over the board's reader and where a scene is in it (`manuscript`, `chapter_edits`), its scenes laid out on a whiteboard (`manuscript_whiteboard`), what the Overview shows (`project_overview`) and its text as the panels it is made of (`overview_panels`, `overview_blocks`), the scenes as they happen and as they are told (`timeline`, laid out by `ui/projects/timeline/timeline_layout`) and by who is in them (`timeline_lanes`), the scenes made one text and what a conversion is told of it (`book_text`, `project_book`), the days of a story and the calendars that count them (`story_date`, `story_calendar`, `calendar_months`, `story_notes`) and the state every screen of the projects listens to (`projects_state`) — see [projects.md](../records/projects.md) |
| `views/` | The `view` fence (#1599): its lines (`view_block`), what the index answers (`view_reader`, `view_answer`), in groups by the value of a field (`view_grouping`), its lines (`view_draft`) and its question (`view_find`) as the editor changes them, with what there is to choose from (`view_choices`, `view_fields`); drawn in `ui/views/`, made in `ui/views/editor/`, printed by `export/printed_view` |
| `diagrams/` | The Mermaid engine of Niman's own (#530): a parser per diagram kind behind `mermaid_parser.dart`, a layout (the flowchart and the kinds drawn as one — class, state, ER, requirement, C4, mind map — share a compound layered layout after dagre, `layered_*.dart`: [record](../records/flowchart-layout.md)), and one drawing (`diagram_renderer.dart`) that targets the Flutter canvas for the screen and live mode or the SVG target for an export |
| `lint/` | The rules of the Markdown corrector behind *Tidy the Markdown* (`lint_rule.dart`): list, fence, paragraph and hard-break fixes, each switchable per library |
| `ocr/` | Text recognition (#532): the Tesseract bindings and where the engine comes from (bundled or downloaded), the languages, the job queue and worker, and the `.ocr.md` note a recognition writes beside its file — see [ocr.md](../records/ocr.md); the screens are `ui/ocr/` |
| `spellcheck/` | hunspell (Linux), the system checker (Windows: `windows_spell_checker.dart`; macOS and iOS: `apple_spell_checker.dart`) and the system IME (Android) providers, per-library personal dictionary layered in front (right-click *Add to dictionary*) |
| `transcription/` | On-device speech-to-text for audio notes (whisper_ggml): model catalog, downloads, the model directory, transcription settings — see [transcription.md](../records/transcription.md) |
| `ui/` | Shell, tree, settings screens, shared widgets; `ui/welcome/` is the first-run deck (#266) and `ui/tour/` the guided tour with its target registry; `ui/kinds/` the views of the note kinds (`type:`); `ui/shelf/` is the Shelf — its state is one `ShelfPlace`, made on the first visit by `ShellShelf` (`ui/shell_shelf.dart`) and kept with the shell, which the Books' column (`ShelfColumn`, in the left island) and their page (`ShelfView`, in the pane) are drawn from — : its catalogs, their browsing and the downloads' rows (#1520, #1521), the grid of the library's books (`ui/shelf/grid/`) with its header and filters (`ui/shelf/filters/`, #1523), a book's own page (`ui/shelf/book/`, #1524), the forms that write a cover and the details into a book (`ui/shelf/cover/`, `ui/shelf/details/`), over the library's own engine (`opds/library_books.dart`); `ui/shelf/online_comic_screen.dart` reads a comic from a catalog on a page of its own, in the frame it shares with the outside-a-library screen (`ui/reader_screen_frame.dart`); the public catalogs of the Add catalog dialog are data in `ui/shelf/public_catalogs.dart` (#1527) |
| `widget/` | Android home-screen widgets: placement, payload, refresh, theming, background row ops (native Kotlin providers in `android/app/src/main/kotlin/dev/niman/niman/`) |

`packages/` holds two path packages: `niman_apple`, the Swift native code
macOS and iOS share (audio decoding, the PDF export, the clipboard's HTML,
the page reader of web capture, quick actions and background time — see
[apple-platforms.md](../records/apple-platforms.md)), and
`ffmpeg_kit_flutter_new_min`, a copy of the FFmpeg plugin `whisper_ggml`
depends on, put in place of the published one by `dependency_overrides` and
left out of the Apple builds.

State: Riverpod. No god classes — one class per file, split at ~300
lines or when responsibilities mix.

## Key flows

- **Open library:** read `.niman/settings.json` and the device's share
  (`library_device_settings`, `LibraryConfig.deviceKeys`) once into
  `LibraryConfigRepo` (cached per session) → scan files off the UI
  isolate (`Isolate.run` — every stat is a FUSE round trip on Android) →
  upsert into `IndexDatabase` on main. An index that has rows is ready at
  once and reconciled with the disk behind the ready bump; an empty one
  gets its tree first and its notes read behind it — no open waits for a
  full walk, whichever screen it came from (#1073). Behind the ready bump, a sweep off
  the UI isolate removes the `.niman-tmp-*` files a killed write left
  (`core/files.dart`, #379), taking only files older than
  `staleTempMinimumAge` so a write in flight is never touched.
- **Keeping the index current:** the file watcher carries live changes;
  the full walk (`Indexer.fullScan`) is the net under it, run by
  `RescanScheduler` (`library/rescan_scheduler.dart`, #1067): one walk at a
  time (a request during one shares a single follow-up), the next periodic
  one scheduled after the last ended — ten times its duration at least,
  five minutes at least, three times that while the watch is healthy — and
  none while the app is in the background or hidden. A watch that restarts
  (`missedChanges`) and the manual rescan ask for a walk at once. A
  library that closes ends the walk first: `Indexer.close`
  (`db/index_work.dart`) stops it, and the pass that makes the stems again,
  between two steps, lets the writes already asked for be made, and only
  then does `LibraryIndexFiles.close` close the database — after ten seconds
  at most, for a step that is that long. The next open goes on from what the
  walk had written. The
  watcher's batches run through `WatchBatchQueue` — one in flight, the ones
  that arrive meanwhile merged into one (#1062). A move the OS paired with
  its destination is those two paths; only a move with no known destination
  reconciles its parent folder, against a listing of that folder's own
  entries (`IndexTree.syncDirLevel`), never its subtree.
- **Folder rename and move:** the app's own rename or move of a folder is
  `Indexer.relocateFolder` (`db/index_move.dart`, #1063): one statement
  rewrites the paths of every row under it, so no note is read and every
  note keeps its id — with its full-text row, tags and link edges. Only the
  notes with a link that reads from their own folder (an edge to a note
  outside the folder, a dead Markdown or `../` link) are read again. A move
  the index cannot carry (a destination that is already indexed, a disk that
  does not show it) goes through `applyEvents` as an external change does.
- **Tree rows:** the tree holds the rows its list can draw, not the rows it
  has scrolled past (#1200, `docs/records/tree-window.md`). `VisibleTree`
  (`ui/visible_tree.dart`) is the list without its rows: the root's child
  count and, for each expanded folder, its rank among its siblings and its
  child count (`NoteDao.childCount`, `rankOf`), from which an index maps to a
  `(folder, position)` and back. `TreePages` (`ui/tree_pages.dart`) keeps the
  pages of rows around the viewport, each a run of 2000 positions of one
  folder: read by keyset from a neighbour held (`childrenPage`, `after:` or
  `before:`) or, with none, by position (`childrenAt`), and let go when the
  list's own layout leaves them (`TreeRowsDelegate` tells the widget what it
  built). `NoteTree` draws them in a `SliverFixedExtentList`: a row whose page
  is not loaded is an empty row of the same height, its page asked for after
  the frame. A text recognition sidecar is nested within its page
  (`TreeListing`), and the row being made is one virtual row under its folder's
  (`ui/tree_listing.dart`). The keyboard's walk, the cursor and the marks hold
  paths, and find a path's index by its rank; a typed name is asked of the
  index run by run (`TreeNameSearch`, `firstChildStartingWith`) when the rows
  in memory do not answer, and a Shift+click range is read a page at a time
  (`TreeRangeReader`). Closing a folder drops its pages and keeps its count.
  A new revision forgets what it moved: a reindex of a note in place or a pin
  names the note's folder (`Indexer.changedFolders`), the session keeps what
  each recent revision moved (`TreeMoves`, `foldersMovedSince`), and the tree
  and the folder grid re-read those folders and the pinned notes alone
  (#1132); any other change, or a new order, forgets everything. While a newer
  read is out the rows on screen are drawn from the pages they had, so a
  change does not blank the tree. In a name order a page walks the
  `notes_tree` index (`(parent, is_dir DESC, name_key, name)`; `name_key` is
  `nameSortKey`: case and accents folded, digit runs by value, #1070) and
  sorts nothing. One read of the model runs at a time with one waiting behind
  it; the pinned notes come from the `notes_pinned` partial index (#1065) and
  are read once per revision.
- **Edit:** `NoteOps.saveNote` → history snapshot and atomic write
  (temp + rename) in one isolate pass → the note is rescanned into the
  index, never beside a write of it: a reindex due while the note's saves
  run waits for them, and a save asked for while one reads the note cancels
  it (`NoteWriter`, #1132). A write that starts from the note's text goes
  through `NoteOps.editNote`, which reads it again in the turn that writes it,
  so an edit saved meanwhile is kept (#1647, #1652). Every mode of the surface shares one tokenizer for links. Every
  atomic write — the joined one and the streaming one alike — ends in
  `publishTempFile` (`core/files.dart`): the temp file is flushed to storage
  before the rename, so a power cut after it cannot bring the note back
  empty (#1058).
- **Sync download:** a note lands the same way (snapshot + rename on an
  isolate). An **attachment** has no snapshot, so it lands through
  `swapFileIn` on the calling isolate instead — a stat, a mkdir and a
  rename are async I/O that never block the loop, and an isolate around
  async-only work buys nothing. On Windows that rename hangs on the third
  attachment of every run, so it is given three seconds and then the
  bytes are copied instead: a workaround for
  [#103](https://github.com/Nihmar/Niman/issues/103). See
  [sync.md](../records/sync.md) for what has been ruled out.
- **Isolate jobs:** the scan, probe and write passes above go through
  `IsolateGauge.run` (`core/isolate_gauge.dart`) instead of `Isolate.run`
  directly, which logs each job's start and finish with how many are in
  flight, and warns when one outlives 10 s. A job that hangs otherwise
  logs nothing at all — an exported log then shows a gap and no reason,
  which is what made #103 unreadable until the gauge went in.
- **Search:** one grammar (#1502, [design](../design/search/README.md)):
  `search/query/query_parser.dart` reads the box into words, phrases,
  exclusions and filters (never throwing; what it does not know is text) and
  `query_compiler.dart` builds one SQL statement from them — the FTS5 MATCH
  from the words, each quoted, the last one with a prefix `*`, and `EXISTS`
  and ranges on the index's own tables for the filters. `search/query.dart`
  keeps the plain quoted MATCH the wikilink suggester asks for. The FTS table is contentless (`content=''`): it
  holds the word index and no copy of the text, which made the index file
  as large as the notes. A word result's excerpt and the contains scan read
  the note on disk, on an isolate and only up to the first match
  (`search/search_excerpt.dart`); the passages under a word result — the best
  window, the others, the match count — are read from the first 256 KB the
  same way (`search/passage_reader.dart`, [the record](../records/search-passage.md)).
- **Reminders:** first valid `rem:YYYY-MM-DDTHH:MM` per task schedules an
  exact alarm (Android plugin backend, desktop backend); health/warnings
  surface permission problems.
- **Home-screen widgets (Android):** placed instances are pushed a
  payload whenever the todo snapshot or pinned note moves; rows render
  natively (RemoteViews) and row taps come back as `niman://` intents
  handled off the UI isolate. Placement runs a native config activity
  (library/note pick).
- **Memory:** where the desktop's resident set goes — the three SQLite
  connections and their isolates, the open note buffers, the image and math
  caches, the loaded whisper model — and how to watch it, in
  [memory.md](memory.md) (#511).

## Planned, not built

- Nothing large at the moment. The one Markdown surface that was planned
  here is built (#247): [unified-surface.md](../records/unified-surface.md) is its
  design and record, and [editor-alternatives.md](../records/editor-alternatives.md) the
  measured record of the packages it replaced.
