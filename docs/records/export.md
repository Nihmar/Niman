# Export: plan (#24, #63, #303)

Export a note, a folder or the library as Markdown, HTML and PDF. The
decisions are in the #24 thread
(<https://github.com/Nihmar/Niman/issues/24#issuecomment-5834935542>).
This file is the working plan: what is done, what is left, and in what
order. Tick the steps off as they land.

## Done (branches `feat/24-export`, then `feat/63-pdf`)

| Commit | What |
|---|---|
| `a8c0349b` | `nimanInlineSyntaxes`: `==mark==` and `<u>`/`<sup>`/`<sub>` shared by the read view and the export |
| `85cfa667` | `MathSvg`: a formula as inline SVG from `katex_dart`. The fonts are stripped from each drawing and declared once by the page, and only when a drawing writes text |
| `f3d52926` | `wikiDisplayText`: one rule for what a wikilink shows |
| `aaa94d20` | `NoteHtml` + `htmlPage`: a note as one self-contained HTML page (see below) |
| `f693ad30` | `ExportSources`: the embed resolver shared with the read view; pictures gathered and read as `data:` URIs off the UI isolate |
| `2b5cc8ac` | A note as Markdown or one HTML page, behind the `SaveExportFile` seam; the ⋮ menu and the palette |
| `73e98c8a` | A folder or the library as one zip, streamed with progress and cancel; the tree menus and the library palette command |

**How `NoteHtml` works.**
- One `md.Document` parse over the whole note, with GFM plus the shared inline syntaxes.
- Before the parse, the blocks the read view draws itself are replaced by tokens: fences (highlighted by `highlight`), math blocks, raw HTML blocks (shown as source) and callouts (`<details>` when they fold).
- Inside every other block, the constructs `ExtensionMasker` finds become tokens too.
- Tokens are put back after the parse. In an attribute they become the construct's plain text.
- Pictures and link targets come in resolved, in `NoteHtmlSource`. Building a page reads nothing, so it can run on any isolate.

Checked in a browser on the 10 KB and 50 KB fixtures, light and dark:
- Tables, task lists, stretchy delimiters and inline formulas render right.
- About 0.1–0.2 s per note. The KaTeX fonts, about 500 KB, are added once when needed.

## 1. Finish HTML (#24)

### 1.1 Resolving the sources
- [x] Extract `NoteViewState._resolveEmbed` into a shared `resolveEmbedPath(target, notePath, root, linkSource)`, used by the read view and the export. Its lookup order stays as it is: library root, then the note's folder, then `LinkSource.resolveWiki`.
- [x] `ExportSources` collects a note's picture targets:
  - an embed's (`ExtensionMasker` spans of kind `embed`);
  - an image's (`md` `img` `src`, as written and decoded).

  Each target is resolved with the shared resolver. Only `EmbedView.imageExtensions` count as pictures.
- [x] Bytes become `data:` URIs off the UI isolate (`Isolate.run`), with the MIME type from the extension. There is no size cap; a picture that cannot be read stays as written, and the skip is logged.
- [x] The page is built off the UI isolate too: `Isolate.run(() => htmlPage(NoteHtml(source).body() …))`.
- [x] Tests: the resolver's order, an unreadable picture, a note with none.

### 1.2 Single note
- [x] `.md`: the note's bytes as they are on disk.
- [x] `.html`: the page above. Its title is the note's display name (`displayNameOf`) and its `lang` is the app language.
- [x] Save through `FilePicker.saveFile(bytes: …)`, as `theme_files.dart` does. Put it behind an injectable typedef so widget tests can replace it. On Android this goes through SAF; on desktop, a save dialog.

### 1.3 Folder and library
- [x] **Zip of `.md`:** the subtree as it is on disk, attachments included, dot folders (`.niman`, `.trash`, `.history`) left out.
  - The zip is streamed to a file (`archive`'s `ZipFileEncoder`), never built in memory: a library can be a million notes. Keep the design rule "no O(n) in memory on a hot path".
  - Destination: a folder picked with `FilePicker.getDirectoryPath`, written with `dart:io`. Android can do this too, because the app already has all-files access (`storage_access.dart`); SAF would need the bytes up front.
- [x] **Zip of HTML pages:** every note becomes `path/Name.html` at its own relative path.
  - `links` and `images` resolve **inside the exported subtree**: a target there becomes a relative URL, one that is not stays as the note wrote it. *Changed from the plan's `LinkSource.resolveBatch`: the index lives on the UI isolate, and resolving against the tree keeps the whole export on the export isolate and gives the behavior the export wants anyway.*
  - Pictures are copied into the zip at their tree-relative paths, and `images` maps them to relative URLs instead of `data:`, so a picture used by many notes is stored once.
  - Non-note files, and notes that are not Markdown, are copied as they are.
- [x] Work runs one entry at a time in a background isolate, with progress and cancellation. A cancelled export deletes its partial zip.
- [x] Tests:
  - zip contents and relative hrefs across folders;
  - the heading anchor of `[[Note#Part]]`;
  - a link to a note outside the exported folder, which becomes highlighted text;
  - cancellation.

## 2. PDF (#63), on its own branch after #24

The PDF is the exported HTML page, printed. `htmlPage` already has
`@media print` rules. Add `@page { size: A4; margin: 18mm; }` and keep
`break-inside: avoid` on blocks.

### 2.1 Engines
- [x] A `PdfPrinter` interface: `Future<PdfOutcome> print(String htmlPath, String pdfPath)`. `PdfOutcome` is one of: printed, no engine, or failed (with a message).
- [x] **Windows: Edge.** Find `msedge.exe` through the `App Paths` registry key, then `Program Files (x86)\Microsoft\Edge\Application`. Run it with:
  - `--headless=new --disable-gpu --no-pdf-header-footer`
  - `--print-to-pdf=<out> file:///<page>`

  Use a timeout that kills the engine, and check that the file exists and is not empty.
- [x] **Linux: a Chromium.** Search `PATH` for the family's names — `chromium`, `google-chrome`, `microsoft-edge`, `brave`, `vivaldi`, `helium-browser` and their variants — with the same flags. Every one of them is the same engine under a different name, so the search is a name list, not a per-browser branch: Helium's wrapper was on `PATH` with nothing matching it, and a machine that had an engine printed nothing and drew the note instead.
- [x] **Android: WebView.** A `MethodChannel` (`niman/pdf`) in `MainActivity`:
  1. An offscreen `WebView` loads the page with `loadUrl` (a `file:` URL).
  2. On `onPageFinished`, call `createPrintDocumentAdapter`.
  3. `layout` and `write` go to a file through a small helper in the `android.print` package, because its callback constructors are package-private.
  4. A4 with the page's own 18 mm margin (`PrintAttributes.Margins`), and a 300 dpi resolution: the WebView's adapter refuses a layout whose attributes do not name one — without it every Android PDF silently fell back to a picture.

  A `cancel` call destroys the view and answers a waiting print, so a
  cancelled export leaves no busy bridge. No on-device test yet.
- [x] Tests: engine discovery with a fake `PATH` and a fake file system; the command line that is built; the outcomes.

### 2.2 Raster fallback (Linux without Chromium)
- [x] Lay out `MarkdownExportView` offscreen at the page's content width. The pipeline (`RenderView`, `BuildOwner`, `PipelineOwner`) is left to the caller by `markdown_export.dart`, so it lives here.
- [x] The page is a **slice of the one tall layout**, and the slice ends where the layout has a gap: the break moves up to the last offset between two lines — `pdf_breaks.dart` asks the render tree for its lines (a paragraph's `getBoxesForSelection`, one span per line) and every picture, and takes the page's edge back to the last clear offset. So a page never cuts a line in half; a line or a picture taller than the page has nowhere to break and is cut. A page is drawn from the top of its content box, so a short page still starts where the others do. (The planned block-level page breaks were not built: the printed browser path owns real pagination, and this is the fallback for a machine without one.)
- [x] The note is recorded **once** and sliced per page; pages go into a `PdfWriter` one at a time, so a novel does not hold every page's pixels at once.
- [x] Every picture the note shows is decoded and drawn in place — the fallback hands the page its pictures, or the note would silently lose them.
- [x] The printed page points at its pictures with `file:` URLs, where the exported HTML must carry `data:` URIs: the engine fetches them itself, and embedding a library's photos built pages of hundreds of megabytes — the Android bridge read one into its own heap until it OOM'd.
- [x] The export says it is running — the engine printing, then the pages drawn — and can be cancelled from the dialog; the fallback checks between pages, and Android's bridge stops a print in flight.
- [x] The machine is asked **before** the note is read: no engine to print with means a picture of the pages, so the export shows a pre-flight dialog (*Cancel* / *Export anyway*) and stops there if the user wants; the note is read and the dialog closed behind the progress one, so nothing is done before the answer. Afterwards the app says what happened as well: the PDF is a picture of the pages, and a browser engine on the machine gives selectable text.
- [x] Tests: the page count over a known note; a break never falls inside a line of a real layout; the paper is A4 in points; a picture handed in is drawn; the writer round-trips its image streams.

### 2.3 What gets exported as PDF
- [x] A note gives one `.pdf`.
- [x] A folder gives a zip with one `.pdf` per note, its pictures embedded. A combined PDF is an open question (below).

## 3. Hooking up the UI

Every entry exists on Android, Linux and Windows.

- [x] **The note's ⋮ menu.**
  - Add `NoteMenuAction.export` in `ui/note_menu.dart`, inside `if (textNote)`, next to Format and History; the key is `note-menu-export`.
  - It is handled in `shell.dart`'s `_noteMenu()`.
  - It opens an **Export** sheet (phone) or dialog (desktop) with the formats Markdown / HTML / PDF. *(PDF in #63.)*
- [x] **The tree row menu** (`ui/shell_row_menu.dart`, `rowMenuGroups`, the file group):
  - a note gets "Export…", the same chooser;
  - a folder gets "Export folder…", with Markdown zip / HTML zip. *(PDF in #63.)*

  Dispatch goes in `ui/shell_row_actions.dart` `run`.
- [x] **The tree's background menu** (`showTreeBackgroundMenuAt`): "Export library…", the folder chooser for the root.
- [x] **Command palette.** Add `AppCommand.exportNote` and `AppCommand.exportLibrary` in `ui/app_shortcuts.dart`, with labels.
  - `paletteGroup`: note / library. `paletteAsks`: true.
  - `commandNeeds`: `{CommandNeed.textNote}` for the note.
  - Handlers in `shell.dart` `_allCommandHandlers()`. Key maps and pins pick them up from `AppCommand.values`.
- [x] **Progress.** A single note is quick: a snackbar at the end. A folder gets a progress dialog with a cancel button.
- [x] **When it is done.** A snackbar with where the file went. On desktop it also offers **Show in folder** (`file_tree_context.dart`).
- [x] **Strings** in every locale (`ui/strings/*.dart`).
- [ ] **Docs:**
  - [x] `docs/user/`: a new `export.md`, linked from `organization.md`;
  - [x] `platforms.md`: the PDF engine per platform and the Linux fallback; *(with #63)*
  - [x] `settings.md`, if a setting appears; *(no setting)*
  - [x] `CHANGELOG.md` at the release. *(shipped in 0.1.0)*
- [x] **Widget tests:** the menu entries, the chooser, the save call through the fake picker, and cancellation.

## 4. Order of work

1. `feat/24-export`:
   1. 1.1 sources;
   2. 1.2 single note;
   3. the UI entries for a single note (part of 3);
   4. 1.3 folders and the library, with their UI entries;
   5. docs;
   6. PR `Closes #24`.
2. `feat/63-pdf`:
   1. 2.1 engines, Windows and Linux first, then Android;
   2. 2.2 fallback;
   3. 2.3;
   4. the PDF format in the choosers;
   5. docs;
   6. PR `Closes #63`.

Commit each step as it lands. Run analyze and the targeted tests on each commit, and the integration tests before the PR.

## 5. EPUB (#303), after the pages

A note is a one-chapter book; a folder (or the library) is **one** book
with a chapter per note. The body is the same exported page (`NoteHtml`,
`MathSvg`, the tree's link and picture resolution) in the XHTML an EPUB
demands; the container is `mimetype` (stored, first),
`META-INF/container.xml`, `OEBPS/content.opf`, `OEBPS/nav.xhtml`,
`style.css` and the pictures under `OEBPS/images/`.

- [x] `EpubBook`: chapters and pictures streamed into the container, the
  package and the nav written last; a picture copied once whatever the
  chapter that shows it, the maths fonts declared once for the book.
- [x] One note → one `.epub`, its pictures inside.
- [x] Folder/library → one `.epub`, a chapter per note, links between
  chapters internal, one nav entry per chapter. Its frontmatter is
  `index.md`'s at the folder's root, when there is one.
- [x] The EPUB format in both choosers, on every platform, `.epub` file
  names, strings in every locale.
- [x] Tests: the container's shape and first-stored `mimetype`, every
  XHTML and the OPF parsed as XML, math as inline SVG, pictures inside,
  a shared picture copied once, links between chapters.
- [ ] Read back by hand in Calibre / Apple Books / KOReader **and** in the
  app's own pane (#280).
- [x] Cover and metadata from the frontmatter: the note's own, or
  `index.md`'s at the exported folder's root. `cover:`, `title`,
  `author`, `language`/`lang`, `description`, `publisher`, `published`
  (not `date:`, which is the note's own), `tags` (→ `dc:subject`),
  `series` + `series_index` (EPUB 3 `belongs-to-collection`), `rights`,
  `identifier`/`isbn`. The cover is a `cover.xhtml` page first in the
  spine, the EPUB 3 `cover-image` property, and the EPUB 2
  `meta name="cover"` for older readers. The Markdown cheatsheet
  documents the keys, in every language.
- [x] A folder with no `index.md` at its root, or one whose `index.md`
  has no frontmatter, asks before the export starts — the book would
  carry the folder's name and nothing else — with *Cancel* (stop and
  write the note) and *Export anyway*; the export logs the missing
  source, and a `cover:` that does not resolve too (E3).
- [x] The package's `unique-identifier` is the frontmatter's
  `identifier:`/`isbn:` (an ISBN as `urn:isbn:<digits>`, check digit
  verified) or a name-based UUID v5 of the exported note's or folder's
  library-relative path (`epub_identifier.dart`, namespace v5 of the
  project's address), never random: the same export twice is one book to a
  reader. A second `dc:identifier` is not written (#1307).
- [x] In an EPUB a picture that is not in the container is its alt text
  (#1309): `NoteHtmlSource.epub` turns on `ExportHooks.image`, a new
  `HtmlHooks` way out the inline writer asks before it writes an `<img>`
  (with whether the picture sits inside a link, which an anchor must not
  nest in). A remote picture is `<a href>alt</a>` (the address when there
  is no alt), a local one the book does not carry bare alt text. The
  HTML page and the PDF leave the flag off and keep the `<img>`.
- [x] A picture on the web is downloaded into the book (#1309), as the
  PDF's engine fetches it while printing: `EpubWebPictures`
  (`epub_web_pictures.dart`) runs on the isolate that writes the container
  — `epub_note_writer.dart` for a note, `export_tree.dart` for a folder —
  never the UI isolate. It is the capture's own download
  (`downloadPicture`, `pictureHttpClient`, now in `capture_pictures.dart`
  with the HTML import still reaching them from its store): http and https
  only, at most 60 addresses a book, 15 MB and 30 s a picture, four at a
  time, each address once. What came goes into the book as bytes, named by
  their SHA-256 (`EpubBook.imageBytesHref`), so two addresses of the
  same bytes are one item, and is let go once it is there: the book numbers
  its pictures in the note's order, so one that comes early waits; the type is read from the bytes
  (`epubPictureExtension`) and must be one of `epubPictureTypes`. The
  chapter's `images` map then holds the address, and the hook only draws
  the link for what did not come. A stop is looked for before each picture
  and every 25 ms while one comes: the note's writer answers
  `EpubExportCancelled`, the folder's loop stops as between two entries.
  No file is written but the book. The note's text and the library are never
  written.
- [x] A note's book is written off the UI isolate (#1305,
  `epub_note_writer.dart`): the UI side resolves the cover and the pictures
  against the link index — the one thing only it can do — and sends plain
  strings and maps; the isolate stores the pictures, typesets the page,
  cuts the chapters and closes the zip, handing the bytes over without a
  copy. The zip is made in memory (`epub_container.dart`), where a stored
  picture is the bytes that were read rather than a copy in a growing
  buffer; a folder's book, which can be a library, is written to its file
  as it is made. A stop is asked for over a port and seen between the
  writer's stages, as the folder export's is. Pictures are stored
  (`CompressionType.none`, they are compressed already), `mimetype` first
  and stored, text entries deflated — for the folder export too
  (`EpubBook`).
- [x] A folder's walk is by name key (`nameSortKey`, the name breaking a
  tie) with folders and notes together — not the tree's folders-first,
  because a converted book numbers parts and loose chapters in one
  sequence — shared by every format; a book's chapters are that order with
  the root `index.md` first, and the nav nests by folder
  (`epub_nav.dart`): a folder's chapters under its entry, its own `00 …`
  first note as the entry's target (#1308).

## Open questions

- **Very large pictures** inline in a single-note page: embed them all, or link them above some size.
- A **library-wide HTML zip on a phone**: it streams, so memory is bounded, but the time for a million notes calls for a progress estimate before it starts.

## The paper (#1285)

A PDF export is printed on the paper picked in **Settings → Import, convert, export**, one
app-wide setting (`AppPreferences.pdfPaper`, the `pdf_paper` column of
`app_settings`, schema v34). It is A4 by default, and a name it does not
know reads as A4.

- `lib/src/export/paper_size.dart` lists the sizes: `PaperSize` A0–A5,
  Letter, Legal and Tabloid, each in millimetres, standing up.
- `PdfPaper` is a size and a way it lies, or the slides' 16:9 sheet.
  Before #1285 it was an enum of three sheets.
- The page states its sheet in millimetres in `@page`
  (`PdfPaper.cssSize`), since `A4` names no A0 and no Tabloid. A4 keeps
  `pageStyle`'s own rule, and another paper adds one after it.
- The system WebViews are told the sheet on `niman/pdf`:
  - `paper` is `portrait`, `landscape` or `slides`, and `width` and
    `height` are the sheet as it lies, in points;
  - on Android `PdfSheet.of` reads them into a custom
    `PrintAttributes.MediaSize`, and the Apple bridges into
    `NSPrintInfo.paperSize` and the iOS page size;
  - the old names, `a4` and `a4Landscape`, still read as A4.
- The raster fallback draws on the same sheet.
- A kanban board's rule (`kanban_sheet.dart`) counts columns on the
  paper. It lies on its side when its columns fit one row there, each
  60 mm wide or more; standing up, as many go to a row as fit:
  - A4 holds four columns on its side and two standing up;
  - Letter holds three on its side;
  - A3 holds five on its side;
  - A5 standing up holds one.

Tests: `test/unit/paper_size_test.dart`, the paper groups of
`test/unit/kanban_paper_test.dart` and `kanban_export_test.dart`, the v34
group of `database_migration_test.dart`,
`test/widget/settings_export_test.dart` and `PdfSheetTest.kt`.

## One PDF of a folder (#1457)

**How → One PDF** beside the zip, in the Convert dialog: the "one document"
choice an EPUB already had, now for a PDF too. The engine is
`export_tree_pdf.dart`, `ExportTreeFormat.onePdf` of `TreeExport`: same isolate,
walk, order, progress, pause, stop and report as the zip.

- **One page, printed once.** Merging the PDFs of single notes would need a PDF
  writer the app does not have, and the links between them would be lost. The
  notes are written one at a time into a file in the scratch directory, each a
  `<section>` with `break-before: page`, so the app holds one note in memory
  whatever the folder's size.
- **Ids.** Two notes have headings, footnotes and drawings of the same name.
  Every id of a note is prefixed with its place (`n3-the-storm`), and so is every
  link to one, `url(#…)` of a drawing included; a link to another note takes
  that note's prefix. It is done on the page written, tag by tag, rather than by
  a prefix handed down through every writer.
- **The contents** are links under the folders' names, with **no page numbers**:
  an engine cannot be asked on which page something will land before it has laid
  it out (`target-counter` is in no browser that prints for us).
- **Kanban.** A document lies one way on every engine that prints for us, so a
  board stands up in the grid that a board too wide for a landscape sheet
  already used.
- **The cap.** The engine, not the app, holds the whole document. It is offered
  up to 500 notes, since the dialog knows the count and not the size, and refused past
  24 MB of page (6 MB for a system WebView, which has a phone's memory and a
  four-minute watchdog), pictures not counted, with a message that says to make
  a zip. It does not turn into a zip by itself: the file asked for has been
  given a name and a place. Measured on Linux with a Chromium: 300 notes, 13 MB
  of page, 4,509 sheets, 21 seconds. The system WebViews' figure is an estimate:
  no phone and no Mac has printed one that long yet.
- **A note that cannot be read** is left out and reported, as in a zip and not
  as in a book: the document is a print of the folder, not a published work.
