# EPUB reader (#280)

EPUBs open in the note pane, beside pictures and PDFs
(`lib/src/ui/attachment_view.dart`), on Android, Linux, Windows, macOS and
iOS.

## Why not a package

`epub_view` was tried and dropped (spike result in #280): every `epubx`
wants `xml` ^6, `image` ^3 and `archive` ^3 against the app's `xml` ^7 and
`pdfrx`'s `image` ^4.8 / `archive` ^4, and with overrides it still does not
compile (`epubx` imports `xml`'s removed `src/xml/builder.dart`;
`flutter_html` 3.0.0 does not compile on the current `html`/`csslib`).
`flutter_epub_viewer_kit` sits on the same two packages, has no Windows or
Linux, and loads `google_fonts` from the network.

## The way taken

Read the EPUB with what the app has, draw it with the app's read view.

## How it is built

- `lib/src/epub/epub_archive.dart` — `EpubArchive` (#1138): the zip,
  decoded from the file and never held whole, read within bounds — at most
  100,000 entries and 1 GiB declared or inflated in all, 32 MiB for one
  file read as text, every entry inflated against what is left of the
  budget (`import/bounded_entry.dart`, the Notion import's reader) — and a
  book whose spine files `META-INF/encryption.xml` lists is refused as
  protected (DRM; an obfuscated font is listed there too and is harmless).
  `EpubRefused` says why: not a book, protected, too large.
  `looksLikeEpub` tells a book by its first entry, `mimetype`, whatever the
  file is called.
- `lib/src/epub/epub_book.dart` — `parseEpub`: the book read into its parts
  (`EpubBook`: metadata, spine, chapters as Markdown, contents, the pictures
  and links the chapters name), one parse for the reader and the
  conversion. A chapter is converted on its own (`readEpubChapter`,
  `epub_chapter_read.dart`), its pictures and links numbered through the
  book afterwards, so the first opening of a long book converts its chapters
  on up to four isolates (`parseEpubParallel`; under 1 MB of chapters, on
  the reader's alone); `epub_info.dart` reads the package's metadata.
- `lib/src/markdown/from_html/html_markdown.dart` — `HtmlMarkdown` (it began
  here as `XhtmlMarkdown` and is shared with web capture and the HTML
  import): one chapter's XHTML to Markdown, called with `xhtml: true`
  (`MarkdownWithAnchors`: the text, and `id` → line for the links into
  it). Headings, paragraphs, emphasis, strike, inline code,
  `<br>` as a hard break, lists (nested, `start=`), blockquotes, `<pre>`,
  `<hr>`, tables (GFM, first row as header), pictures (`img`, SVG
  `image` — inline, as a browser has them), links. Every text character
  Markdown or the app's own extensions read as syntax is
  backslash-escaped (`#` tags, `$` math, `[[` links, `*`, `|`, `=`, `~`,
  `^`, `&`, `!`…; the extension masker and `findInlineMath` honour the
  backslash), and a paragraph, or a line after a `<br>`, opening with `-`,
  `+` or `1.` is escaped too. Two inlines of a kind that touch are one
  (`<b>Wo</b><b>rd</b>` is `**Word**`: `**Wo****rd**` is no bold), one in
  another of its kind adds nothing, and a space or a `<br>` at the ends of
  one is written outside it (`InlineMarks`). Pictures and links go through callbacks that name them
  (`picture(src)`, `link(href)`). The book's CSS is not read.
- `lib/src/epub/epub_document.dart` — `readEpub(path, pictureDir)` /
  `openEpub(path, cacheDir)` (on an isolate, the file stat'ed there too):
  `META-INF/container.xml` → OPF (elements matched by local name,
  `<opf:item>` too) → manifest and spine → every chapter converted and
  joined in spine order with a `---` between, line numbers tracked. The
  join is `epubBookText`'s, the conversion's own: a contents entry or a
  link on a spine page with no text opens at the next chapter. A text file
  is decoded by its byte order mark (UTF-8, UTF-16), else the `encoding`
  of its XML declaration (ISO-8859-1 and windows-1252 as Windows-1252),
  else as UTF-8 (`epub_text_bytes.dart`); a chapter's self-closed
  non-void elements (`<title/>`, `<a id="x"/>`) are written as empty pairs
  before the HTML parser reads it (`xhtml_source.dart`); an archive entry
  can be read as often as it is asked for (the spine may list the nav, or
  a page twice).
  Table of contents from the EPUB 3 nav (`properties` containing `nav`,
  `nav[epub:type=toc] ol`) or the EPUB 2 NCX (`spine@toc`), as
  `EpubContentsEntry (title, line, depth)`. Pictures named
  `epub-picture:N` and extracted once to `pictureDir/N.ext`, the folder
  named by a sha1 of the book's path, size and mtime (`pictureDirOf`)
  under `<app cache>/epub`. A picture is written to a temp name of its
  folder and renamed in, so a crash leaves a temp file, never a cut-short
  picture; a stale temp is removed when the book is read again. The cache
  is bounded (#1311, `epub_picture_cache.dart`): each read marks its folder
  as used (`.used`, a file whose time says when), and `openEpub` prunes
  after the book is read, on the reader's isolate, the least recently used
  folders past 512 MiB or 200 books, the one in use never. The converted
  book is kept in that folder too (#1481, `epub_document_cache.dart`): the
  text, the contents, the links and the chapters as `document.json`, written
  atomically after the first read, read by `openEpub` before the zip is
  opened, so a long book reopens without being converted again. Another
  size or time is another folder, so a changed book reads nothing of the
  old one; a file that does not read, a version other than
  `epubConversionVersion` (raised whenever the conversion's output would
  change, and pinned by `epub_document_cache_test.dart`) or a picture gone
  from the folder is no cache, and the book is converted and the file
  written anew. It is outside the library and never synced. `openEpub`
  answers with the text cut in lines and, under `backgroundScanLines`, its
  blocks too (`EpubReading`), so the UI isolate only draws. Links into the
  book named `epub-link:N`
  (`EpubDocument.lineOfLink`), external ones (`http:`, `mailto:`…) kept
  as they are.
- `lib/src/ui/epub_pane.dart` — `EpubPane`: `AttachmentView` hands it
  every `.epub`. A spinner while the book is read, the unreadable message
  on any error. The book is a `MarkdownReadView` in the shell's note
  column; its pictures resolve through `embedResolver`, `epub-link:N`
  taps `jumpToLine`, the rest go to `launchUrl`. The whole pane, its row
  included, sits in a `Theme` of the books' look (`epubThemeOf`) and a
  `MediaQuery` at their text size (`epubTextScalerOf`), rebuilt on
  `EpubLooks.revision`.
- The books' look — `lib/src/epub/epub_look.dart`: `EpubLook` (theme id
  or null for the app's, `AppBrightness` or null for the app's,
  `EpubFont`, text scale, what the progress line shows, and whether full
  screen keeps the clock and the battery), every key a device key of the
  library's settings (`epubTheme`, `epubBrightness`, `epubFont`,
  `epubTextScale`, `epubProgress`, `epubShowClock`, `epubShowBattery`, and
  those of `EpubSpacing`, below),
  part of `LibraryConfig` as `epubLook`. `LibrarySession.librarySettings`'
  `epubLook` / `setEpubLook` read and keep it; the session publishes it, with the
  theme it names resolved (a custom theme from the app database, none
  when it is gone), to the global `EpubLooks` (`epub_looks.dart`) when
  the library opens, when it is set, and when a custom theme is saved or
  deleted; closing the library resets it. `lib/src/ui/epub_theme.dart`
  turns it into the pane's `ThemeData`: the app's own theme untouched
  when the books ask for nothing else, otherwise `buildAppTheme` at the
  books' brightness, its `textTheme` in the books' face. The faces:
  Literata, bundled (`assets/fonts/literata/`, one variable file each for
  the upright and the italic, weights 300 to 900, SIL OFL 1.1 with its
  `OFL.txt` as an asset); `serif` and
  `monospace` with the common platform faces as fallbacks (Windows has
  no `serif` alias); the app's own for sans serif. Code blocks stay
  monospace whatever the face.
- `lib/src/ui/epub_look_sheet.dart` — `showEpubLookSheet` /
  `EpubLookPanel`: a tab each (`EpubLookTab`) for the text, its paragraphs,
  the page and the theme; a slider shows its value on the book, through
  `EpubLooks`, while it moves, and keeps it when let go. The book's **Aa**
  button opens it (`EpubPane.onEditLook`, from the shell through
  `ShellDetailPane` / `AttachmentView`), and so does Settings →
  Appearance → *Book appearance* (`SettingsKeys.epubLook`, in the
  settings search too), whose value is `epubLookSummary`; the two status
  switches are rows of their own under it (`SettingsKeys.epubStatusClock`,
  `SettingsKeys.epubStatusBattery`, in the search too).
- `lib/src/ui/attachment_bar.dart` — `AttachmentBar`, the row under
  every attachment, with an `actions` slot left of *Open in default
  app*. A book has a row of its own instead (see *The book's row and its
  controls*), with its contents on it (see *The contents, beside the
  text*).

Tests: `test/unit/html_markdown_test.dart`, `test/unit/xhtml_source_test.dart`,
`test/unit/epub_document_test.dart` (books built by
`test/fakes/epub_builder.dart`), `test/unit/epub_archive_bounds_test.dart`,
`test/unit/epub_text_bytes_test.dart`, `test/unit/epub_marks_test.dart`,
`test/unit/epub_picture_cache_test.dart`,
`test/perf/epub_marks_perf_test.dart`, `test/unit/epub_look_test.dart`,
`test/widget/epub_pane_test.dart`, `test/widget/epub_look_sheet_test.dart`,
`test/widget/epub_look_settings_test.dart`.

## How the text is set (2026-12-30)

The look had a face and a size; it has the spacing, the margins, the
hyphenation, the pages and a look per book as well. With nothing chosen a book
is drawn as before, but for the headings: Literata is a variable font now, so
their weight of 600 is a true 600 rather than the bold file.

- **The values** are `EpubSpacing` (`lib/src/epub/epub_spacing.dart`): the
  numbers are an enum, `EpubMeasure`, each with its key, range, step and
  standard value, and the switches another, `EpubToggle`. A value that is the
  standard one is not written. A new one is a line there, its key in
  `EpubSpacing.keys` (written out: the settings use it in constant sets), its
  place in `EpubLookTab` and its name in `epubMeasureTitle` or the sheet.
- **They reach the text** as `ProseSetting`, a `ThemeExtension` only a book's
  theme has (`epubThemeOf`), which `markdownThemeOf` reads: the notes, their
  preview and the exports have none and are drawn as they were.
- **The line being read stays at the top** as the text is set anew:
  `EpubLineKeeper.relaid` puts back the line that was there, and the same one
  through a whole slide of a slider.
- **The indent** is a placeholder before the first word (`ProseSpan`), on a
  paragraph that follows another (`ReadEntries.goesOn`): blocks of their own,
  a list's or a quote's paragraphs have none.
- **Hyphenation** puts soft hyphens in the words
  (`lib/src/markdown/hyphenation/hyphenator.dart`, Liang's algorithm over the
  TeX patterns) and lets the engine break there. The engine breaks at one but
  draws nothing, so `RenderLineHyphens` paints the hyphen, hanging past the
  line's end: Flutter's paragraph gives no way to make room for it in a
  justified line. The lists are `assets/hyphenation/`, unmodified, with their
  licences in its `README.md`; `EpubHyphens` parses one off the UI isolate the
  first time a book asks for it. Left out for their licence or for want of one:
  Czech, Hungarian, Latvian, Macedonian and Romanian.
- **Neither is text.** Marks, bookmarks, the find, a selection and what is
  copied count and hold the characters as they are read; what is laid out
  beside them is mapped away in one place, `DrawnProse`
  (`lib/src/markdown/render/prose_span.dart`).

### A page at a time

`ReadPages` (`lib/src/markdown/render/read_pages.dart`) keeps the read view the
scroll view it is and stops it being scrolled by hand. A page is the offset it
starts at; the sliver paints from there to where `endOf` says the last line
that fits ends, and the next page starts at the first line after it. So a turn
costs what is on screen, in a book of any length, and everything that speaks of
a place in the text — the contents, links, bookmarks, the place kept, the
progress — works on it unchanged.

- Where a line ends is asked of the layout (`inkSpansOf`, which the drawn PDF
  cuts its pages with too). A chapter's first line ends the page before it, a
  heading at a page's foot goes to the next one, and only what is taller than a
  page is cut.
- A place gone to is the start of a page (`ReadJumps` lands through
  `ReadPages.place`). So the pages are not the same from one visit to another:
  going back from a link's target shows the page that ends there. Going back
  over pages turned shows those, which are remembered.
- Paginating the book instead was measured: 208 ms for a chapter of 40,000
  words, on a desktop, at every change of the size or the window. It would have
  given page numbers, and nothing else.
- `EpubPagedView` hears the hand: what slides away is a picture of the page
  left, over the new one already there. The drags are heard inside the
  selection (`MarkdownReadView.pageHand`), which claims a finger's sideways
  drag before anything around it.
- Two pages are two read views: the right one starts where the left one ends
  (`ReadPages.right`), and its keys are the left one's. A selection is one
  view's, so it does not go from one page to the other.
- `MarkdownReadView.reveal` brings a word into sight for the find and the voice:
  scrolled, its paragraph goes to the top, as before; turned, a page that shows
  it stays, and the next one is turned to.

### A look for one book

`EpubBookChoice` is the keys changed for a book, laid over the look of all of
them; `EpubOwnLook` is the look a pane draws with. Only how the text is set can
be a book's own. The choices are in one file on the device, `book-looks.json`
in the application support folder (`EpubBookLooks`), under the library's path
and the book's in it, or under the key a book outside a library keeps its place
by. A comic's choices are in the synced `reading.json` instead: a direction of
reading is the same on every device, a text size is not. They follow a move or a
rename and are dropped with the file, as the reading place is, and are carried
into the library with a book added to it.

Tests: `test/unit/hyphenator_test.dart`, `test/unit/epub_book_looks_test.dart`,
`test/widget/epub_spacing_test.dart`, `test/widget/epub_pages_test.dart`,
`test/widget/epub_drawn_offsets_test.dart`,
`test/widget/epub_look_sheet_test.dart`.

## How far it has been read (#1275)

`lib/src/epub/epub_progress.dart`: `EpubCounts` counts the book's
Markdown once, a line at a time — its characters, whitespace left out,
and its words, kept in halves so a script written without spaces counts a
word every two characters — on the isolate that reads the book
(`readEpub`), into `EpubDocument.counts`. `EpubProgress` looks a place up
in them against the chapters' first lines: the chapter (a binary search),
how far into it and into the book, and the minutes left to each at 250
words a minute. In characters, not lines or laid-out pixels: a book's
paragraphs vary too much in length for lines to be fair, and the pixels
are known only for the part built so far.

`lib/src/ui/epub_progress_line.dart` — `EpubProgressLine`, one button
(its semantics a container of its own: the label is what it shows, the
hint what a tap shows next) cycling `EpubProgressView` chapter → book →
time; a tooltip has the three at once. The pane follows the view's top
anchor into a `ValueNotifier` on every scroll, and the book's end once the
view can go no further, so only the line rebuilds. `EpubBar` lays it out
in one of its `EpubProgressShape`s: `compact` (label over track, filling
the phone's row between its buttons) below 640 logical pixels, `inline`
from there (the book's title over the label, then the track across the
room the actions leave — see the row below), and `hairline` while the
controls are hidden (see
[The book's row and its controls](#the-books-row-and-its-controls)). In
the chapter's view the title and the percentage are two texts, so the
title gives way first. The view is the books' look's `progress` (`epubProgress`), shown
on every open book at once through `EpubLooks` and kept through
`EpubPane.onProgressView` → `keepEpubProgressView`.

The track is a scrubber: a horizontal drag along it — the row's track in a
finger-high band (`EpubProgressLine.scrubHeight`), or the whole hairline —
goes through the text as the finger passes, the track filled to the finger
until it lets go. The drag maps to a place by the inverse of the measure:
`EpubProgress.placeInChapter` in the chapter's and the time's views, into
the chapter the drag started in and short of the next one's opening, and
`placeInBook` in the book's, both through `EpubCounts.placeOf` (a binary
search over the characters before each line). The pane hands the place to
`MarkdownReadViewState.showAnchor`, whose later moves supersede the earlier
ones, so the jumps of one drag never pile up. Only a drag: a tap stays the
next view (the hairline's, the controls), since a tap that jumped would
lose the reader's place too easily.

To a screen reader the line is adjustable (#1440): besides its label and the
tap, it says its value as a percentage of what the track covers (the
chapter, the book in the book's view), with the value an increase and a
decrease would give, and `onIncrease` / `onDecrease` move a tenth of the
track (`EpubProgressLine.adjustStep`) forward or back from where the reader
is, through the same `_placeAt` and `onSeek` a drag goes through. Without
`onSeek` the line is only the button it was. Both bounds hold as for a drag:
the end of the chapter is its last character, never the next chapter's
opening.

Tests: `test/unit/epub_progress_test.dart`,
`test/widget/epub_progress_line_test.dart`,
`test/widget/epub_controls_test.dart` (the hairline's drag), and in the
progress line's test the screen reader's increase and decrease. The mockups and what was
decided with them: [docs/design/book-progress](../design/book-progress/README.md).

## Find in the book (#1498)

The book is one Markdown text, so its find is the note's: `FindMatcher`
(`markdown/edit/find_matcher.dart`) run over the book's paragraphs, not over
the Markdown. What it searches is the text the read view lays out, so a hit's
characters are the ones the view marks: `BookText` (`epub/book_text.dart`)
scans the book into blocks and reads each with `ReadParser`, as the read view
does, and keeps the text of every heading, paragraph, list item and quote
(`readableLeaves`, shared with the voice) in one string, with the line each
block opens on. It is made once per book on an isolate, when the first query
is asked, and every query runs `findInBook` over it on an isolate too
(`Isolate.run`; the string and three typed lists hand over cheaply). A hit
is a paragraph and its characters; at most `bookFindLimit` (5000) are kept.

`EpubFind` (`ui/epub_find.dart`) is what the pane holds: the query rests
`epubFindDelay` before it is searched, an answer to a query changed meanwhile
is dropped, the first hit is the first at or below the top of the view, and
next/previous wrap. Its marks are `BlockMark`s, as the voice's sentence is: the
hit's characters where the block is only that text (a heading, a paragraph),
the whole block for an item of a list or a quote, and the current hit pink
over the others' yellow. The bar is the PDF's (`ui/reader_find_bar.dart`),
with a list button that opens `EpubFindResults`: hits under the contents entry
they fall under, a snippet of 40 characters either side, cut at a word.
Code blocks and tables are not searched.

## Read aloud (#1276)

Every platform has an engine (`ReadAloudEngine.platform`, #1475;
`docs/user/platforms.md`). Android's is its own service below; iOS, macOS,
Windows and Linux go through `QueuedReadAloudEngine`
(`epub_read_aloud_queue.dart`): the queue, the utterance ids and the events
the reading is written against live in Dart, over a `SpeechBackend` that
speaks one sentence and says when it is over — `FlutterTtsBackend` on iOS,
macOS and Windows (`flutter_tts`, `awaitSpeakCompletion`; the speed is
`0.5 x rate`, the plugin's scale having 0.5 as normal) and
`SpeechDispatcherBackend` on Linux (`spd-say -w`, stopped by `spd-say -S`,
the speed `(rate - 1) x 100`). A platform that does not list its voices
still reads with its default. There is no notification, no remote command
and no settings page there (`ReadAloudEngine.hasSettings`), so the voice
sheet leaves those out. None of the three native paths has run on a device
yet; `test/unit/read_aloud_system_test.dart` runs the queue and the
mappings over fakes.

- `lib/src/epub/read_aloud_text.dart` — what is spoken, off the blocks the
  read view draws (`MarkdownReadViewState.readBlocks`): a heading's or a
  paragraph's `ReadInline.plainOf`, pictures written as nothing, split by
  `splitSentences` (a stop, any closing quote, then a space and no
  lowercase word; cut at a space past 4000 characters, the engine's
  limit). A leaf block's sentences carry their characters, so the view
  marks them where they are; a list item's or a quote's mark the whole
  block, whose drawn text has more than its words.
- `lib/src/ui/epub_read_aloud.dart` — `EpubReadAloud`, the reading: a
  sentence handed to the engine at a time with the next queued behind it
  (no gap), utterance ids so what a flush dropped is not listened to,
  chapters read when reached (two kept), the place told back
  (`onSpoken` → `ReadingTracker.moved`). Pause is a stop that keeps the
  sentence. The pace and the voice last picked are kept for the session.
- `lib/src/ui/read_aloud_host.dart` — `ReadAloudHost`, what a pane holds of a
  reading (#1476): the text's parts, its paragraphs, the view followed, the bar
  and the way back to the voice, over any text; `epub_read_aloud_host.dart`
  is a book's, over its chapters and the blocks of its read view. A note is
  read the same way (`ui/note_read_aloud.dart`, `reading/note_read_aloud_text.dart`:
  the blocks scanned without a view, in parts of about 400 lines; the
  language from `frontmatter/note_language.dart`). The reading is a snapshot
  of the note, stopped when its buffer's revision moves.
- `lib/src/ui/epub_read_aloud_engine.dart` — the engine's seam and the
  `niman/read_aloud` channel; `epub_read_aloud_host.dart` — what the pane
  holds: the no-voice dialog, the mark, following until a drag
  (`ScrollStartNotification.dragDetails`), *Back to the voice*;
  `epub_read_aloud_bar.dart`, `epub_read_aloud_sheet.dart` — the player
  and the voice sheet.
- Android: `ReadAloudBridge.kt` over `TextToSpeech` and its
  `UtteranceProgressListener`, audio focus (lost → `pause`, never resumed
  by itself) and `ACTION_AUDIO_BECOMING_NOISY`, a platform `MediaSession`
  for the outside controls; `ReadAloudService.kt`, a `mediaPlayback`
  foreground service under a `Notification.MediaStyle` notification,
  stopping the reading when the task is removed; `ReadAloudVoices.kt`,
  the voices of a language, its country's first, offline before network.
  The manifest asks `FOREGROUND_SERVICE_MEDIA_PLAYBACK` and queries
  `TTS_SERVICE` (package visibility).

Tests: `test/unit/read_aloud_text_test.dart`,
`test/unit/epub_read_aloud_test.dart` (over
`test/fakes/fake_read_aloud_engine.dart`),
`test/widget/epub_read_aloud_pane_test.dart`,
`android/app/src/test/.../ReadAloudVoicesTest.kt`. The mockups:
[docs/design/book-read-aloud](../design/book-read-aloud/README.md).

## Where the reader was left (#281)

`lib/src/reading/`: a `BookLocation` is a place in a document in its own
terms — a PDF's page and how far down it, an EPUB's chapter (its spine
path), a line of that chapter and how far into it. Per chapter, not per
line of the whole book: the book is Markdown converted from its XHTML, so
a change to `HtmlMarkdown` moves lines, and kept per chapter the place
moves within one chapter at most (`EpubDocument.chapters`,
`locationAt`, `lineOfLocation`, which keeps a place past a shortened
chapter inside it). Links into a document (#282) and annotations (#284)
point with the same type, with room for a character range (#283).

A link names a place in its `#fragment` (#282): `BookLocation.fromFragment`
reads `page=N` (the PDF open-parameters form Obsidian uses, other keys
passed over) and `chapter=<path>&line=N`, values percent-decoded
(`core/percent.dart`); `toFragment` writes them, escaping what would end
the fragment or the link. `EpubDocument.lineOfLocation` finds a chapter
by its exact path, else whatever its case (a Markdown href's fragment),
else its file name alone, through maps built once (#1306), and keeps a
place of the last chapter within `lineCount`, the book's lines counted
as it is read. The pane places a book's marks once per change of the
marks or the book (`EpubBlockMarksCache`), not in every build. The shell hands the fragment to the pane as the
tab's `anchor`, the one a note gets for a heading, with the reload token
for the same link followed again; the pane goes there on open, over the
saved position, and on a new fragment or token later — not on the same
fragment handed again as a tab comes back.

The link button on the row of a book (`EpubBar`) and of a PDF
(`PdfDocumentView`, which now brings its own row) is a `PlaceLinkButton`:
it asks the pane for the place being read — the book's top line, the next
one when the view is mostly past it, labelled with the contents entry
being read; the PDF's page, labelled `pdfPageLabel` — and copies
`placeLink` (`lib/src/links/place_link.dart`): the library-relative path,
which always resolves, the fragment, and the label as the alias or the
Markdown text, the href percent-encoded as Obsidian writes one.

`ReadingPositions` keeps them in `.niman/reading.json`, by library-relative
path, each with the time it was read (`at`); it is a library state file,
synced and merged book by book (`mergeReadingJson`, see `sync.md`).
Nothing is cached: a pane reads the file when it opens a document, and the
writes of a library run one after the other, each reading the file afresh.
`NoteOps` carries the entries of a file or folder it moves or renames.

`ReadingTracker` is what a pane feeds: `placed` once the document is set
where it was left, `moved` as the view moves (the EPUB pane from the read
view's `topAnchor` on every scroll, and again after the frame that lays
out what it scrolled to: a page further than the paragraphs around the
last is placed by estimates until then; the PDF view from pdfrx's
`visibleRect` against its page layout), `flush` when it lets the document
go. It writes a place once the reader rests a second, and never a place
the view merely settled on (`BookLocation.isNear`): a book opened and not
moved is not a reading, and must not outdate, by its newer `at`, the place
another device wrote.

Tests: `test/unit/reading_positions_test.dart`,
`test/unit/pdf_location_test.dart`, `test/unit/note_ops_reading_test.dart`,
the `#281` groups of `test/widget/epub_pane_test.dart` and
`test/unit/state_merge_test.dart`. The PDF view's own widget test is
`test/widget/pdf_contents_test.dart`, over a PDF pdfium lays out.

## A book opened from outside any library (#281)

A book a launch hands over — *Open with* on any platform, a path on the
command line, a book dropped on the library picker — is read, not offered
for conversion (the conversion stays what a drop onto an open library and an
Android *Share* give). `ShellOutsideRoutes.readLaunchedBook` sorts it: a
book inside the open library's root opens in the library's pane (`openNote`),
as a click in the tree does; any other goes to `openOutsideBook`, which
pushes `OutsideBookScreen` over whatever shows, one book at a time
(`OutsideBook`, the app's single state; a second request replaces the first
and lets its file go). `library_home.dart` does the same with no library, and
passes no convert or add.

The pane is the library's own `EpubPane`, given an `OutsidePlace` — a
`PositionStore` and a key — instead of `ReadingPositions`, so `ReadingTracker`
follows it unchanged. The store is `OutsideBooks`, one JSON file
(`outside-books.json`, application support folder: `positions` by key, and
the `look`), read and written through `LibraryStateFile` like the library's
own state files, never synced; the 200 latest positions are kept. The key
(`outsideBookKey`, on an isolate) is the book's package identifier with its
title, else the SHA-256 of the file: not its path, since an Android *Open
with* is a new copy in the cache each time. The look is `OutsideEpubLook`,
an `EpubLookSource` the Aa sheet edits, put over `EpubLooks` while the screen
is up and taken off after the frame it goes.

`consume` marks a file the app made for the book (Android's copy): the screen
deletes it when it lets the book go, unless a conversion took it. A user's
own file is never deleted.

**What is not there** is everything that needs a library: no annotations,
marks or place links (their buttons are greyed). Adding the book to the
library is how it gets them: `OutsideBookRequest.onAddToLibrary` is the way,
and the screen's bar offers *Add to library* when the opener passes one (`OutsideBookAdd`, wired by
`readLaunchedBook`; the library-less home passes none). It asks the folder
with `pickLibraryFolder`, on the attachments folder (what the library
already does with the files it is handed that are not notes), copies the
file with `addBookToLibrary` — on an isolate, under its name made free by
`uniqueFileName`, written under a hidden name and renamed in, as an export
into the library is, and told to the index (`LibrarySession.wrote`) rather
than left to the watcher, which Android's shared storage may leave blind —
or reuses the file when the same bytes are already under
the name or one of its numbered successors, and writes the place read from
`OutsideBooks` into `ReadingPositions` before the book opens. The screen
closes first and the book opens afterwards (`OutsideBook.added`): a phone's
pane is a route, and opening it under the screen would pop the wrong one.
A failed copy leaves the screen as it was.

The pane is not asked about the readers switch of Features (#1109): a book
outside any library has no library to ask. A book inside the library, and a
book just added to it, open through `isShownAttachment`, which does; so
*Add to library* is not offered while the open library has its readers
off, as the book would not be read where it lands.

Tests: `test/unit/outside_books_test.dart`, `test/unit/outside_book_key_test.dart`,
`test/unit/outside_epub_look_test.dart`, `test/unit/book_into_library_test.dart`,
`test/widget/outside_book_screen_test.dart`,
`test/widget/outside_book_add_test.dart`, `test/widget/launch_open_test.dart`.

## Converting a book into notes (#1138)

The same parse (`parseEpub`) feeds the conversion, on an isolate of its
own (`epub_convert_job.dart`, driven from the UI by `epub_conversion.dart`
with a cooperative cancel): the reader's text, joined by `epubBookText`,
is planned into notes by the book's contents (`epub_convert_plan.dart`
over `import/book/book_plan.dart`, shared with the HTML book), each note's
pictures and links rewritten to the library's files
(`epub_convert_render.dart` — only where the converter wrote a
placeholder, never words of the book that look like one), and the whole
written into a hidden `.epub.niman-tmp-<micros>` folder moved in at the end
(`import/book/book_move_in.dart`). The pictures are named by their content
and typed by their bytes (`epub_picture_type.dart`). What a user sees:
[organization](../user/organization.md#converting-a-book-into-notes).

Tests: `test/unit/epub_convert_test.dart`,
`test/unit/epub_convert_plan_test.dart`, `test/unit/epub_picture_type_test.dart`,
`test/widget/epub_convert_dialog_test.dart`,
`test/widget/epub_convert_flow_test.dart`.

## The contents, beside the text

A book's contents and a PDF's were a menu that covered the text and went at
every pick. They are a panel of the reader now; what was drawn and why this
one is [docs/design/reader-contents](../design/reader-contents/README.md).
The code is in `lib/src/ui/reader_contents/`, and knows neither format:

- `reader_contents.dart` — `ReaderContents`, one for each pane that reads:
  the entries (`ReaderContentsEntry`: title, depth, where it begins), the one
  being read (`current`), the pages (`ReaderPages`, with the page being read
  in `page`), and where the panel is. `fit` is told the pane's width as it is
  laid out: from 780 (`width` + `minTextWidth`) the panel is `beside` the
  text; under it, `press` shows it `over` the text for a pointer and opens
  the sheet for a thumb. A phone has the sheet at any width. Being open, and
  with which part, is kept in memory for the next file, never on disk.
  The panel has two parts (`ReaderPanelPart`), the contents and the pages, and
  one shape logic: `press(part)` shows the panel with that part, swaps to it
  when the other shows, and puts the panel away when it is what shows, so the
  two buttons of a row are one code path and each is lit by
  `ReaderContentsScope.partOf`.
- `reader_contents_pane.dart` — `ReaderContentsScope`, around the whole pane,
  measures it and tells the row's button whether the panel shows;
  `ReaderContentsHost`, around the text, lays the panel out. The text keeps
  its place in the tree in every case, and with it its state. The list's
  scroll notifications stop at the panel: a drag there is not one of the
  page, which would put the row away in full screen.
- `reader_contents_view.dart` — the header, the filter (`foldName` on both
  sides) and its keys, shared with the sheet (`reader_contents_sheet.dart`).
  The keys are the input method's while it composes a word. With less than
  160 pixels of height, as a phone on its side leaves over its keyboard, the
  header goes and the filter and the list have the room.
- `reader_pages_view.dart`, `reader_pages.dart`, `reader_pages_sheet.dart` —
  the pages: a grid of thumbnails, lazy (`GridView.builder`), with as many
  columns as fit at least 120 pixels each, so that 300 pixels of panel give
  two. It opens with the page being read in the middle, outlines it, and
  follows it when it has left the view and no pointer is over the grid, as
  the list does. A PDF gives it `pdfReaderPages` (`pdf_pages.dart`) and a comic
  `comicReaderPages` (`comic_pages.dart`); `reader_panel_header.dart` is the
  header both parts share, and `reader_panel_body.dart` the panel's surface
  around either. Beside the text the pages take no keyboard (the reader keeps
  its arrows and Page Down, and a swap from the contents, whose filter had the
  keys, hands them back); over the text they take it, for Esc.
- `reader_contents_list.dart`, `reader_contents_row.dart`,
  `reader_contents_place.dart` — the rows, built as they come into view. Two
  lines make a row higher than one, so where the thousandth is cannot be
  worked out without the others: the list starts from the row it opens at
  (`CustomScrollView.center`), and only the rows around it are measured. A
  title is measured in the weight it has while read, so that no row changes
  height as the reading reaches it. The list is put anew at the current row
  only when that row has left the view, and never under a pointer: what the
  reading did meanwhile is followed once the pointer has left.

- `reader_column.dart`, `reader_column_panel.dart` — the right column of the
  notes' window, which the panel shares with the side panel (decided
  2026-12-17, [the design](../design/reader-contents/README.md)). `ReaderColumn`
  belongs to the shell's `ShellDock`, and `ShellWideLayout` binds what only it
  knows: whether a panel can take the column (wide, one pane, no Zen, no book
  over the shell, nothing laid over the deck), the width the panes would have
  with the column free (`across`), and the path of the file on stage. A
  reader's `ReaderContentsScope` claims the column for its file
  (`ReaderColumnFile`, put around each attachment tab by `ShellDetailPane`),
  and `held` answers the last claim of the file on stage whose panel is
  beside the text. A claim is kept current in one place, `ReaderColumn.update`
  (its path, which follows a file renamed or moved while its tab stays open,
  its device and its look), and `owns(claim)` says whether the column is the
  claim's to draw in: the reader draws its own panel beside the text whenever
  it is not, so a panel it says is shown always has a place. `ShellDock.shown` and `on` are false while one is held, so
  the title bar's tab row, the divider and the dock follow it, `toggleOpen`
  and `showPanel` put the panel away first, and `ShellWideBody` draws
  `ReaderColumnPanel` — the panel on an `Island` — where the dock would be.
  The pane's own `ReaderContentsHost` then draws no panel beside the text, and
  still draws the one over it. The editor's scope, nested in the book's, is a
  later claim of the same file, so it holds the column over the book it hides.
  Nothing below the shell is told in a build: a claim made or let go of, and
  contents loaded, are announced after the frame.
  **What decides the room** is `across`, from the window alone (its width, less
  where the panes start and the two gaps), and `held` fits the panel to it
  before answering; the reader's own layout uses the same number when the
  column is enabled. The pane's width as laid out is never read: it is wider
  once the dock gives way, so a decision made from it would flip the dock and
  the panel at each frame near the threshold. `test/widget/shell_reader_column_test.dart`
  sweeps the window's width across each threshold, up and down, with the dock
  open or shut, and asks that the next frames change nothing and that the
  same width is the same screen however it was reached.

A book gives it `epubContents` (`epub_contents.dart`: the share of the
characters before each entry) and follows `EpubProgressHere.entry`; the width
the panel takes or gives back goes through `EpubLineKeeper.keep`, so the line
read stays. `EpubPaneLook` gives the panel the book's colours in the app's
face. A PDF gives it `pdfContentsRows` and looks the entry up once a page.

A pick, and a link inside the book, go through `showAnchor` and not
`jumpToLine`: the second leaves the end of what comes before in sight, and the
line at the top, which the contents and the progress are told by, was still
the chapter before's. `ReadJumps.topAnchor` counts a line within the half
pixel a move lands in as the one at the top, for the same reason.

Tests: `test/unit/reader_contents_place_test.dart`,
`test/widget/reader_contents_test.dart`, `test/widget/reader_pages_panel_test.dart`,
`test/widget/reader_column_test.dart`, `test/widget/shell_reader_column_test.dart`,
`test/widget/epub_contents_test.dart`, `test/widget/pdf_contents_test.dart`.

## The book's row and its controls

The row used to be two lines on a phone: the progress line over it, then
the file's name and eight buttons of equal weight. Most of them are rare
while reading (converting, the default app, the link — which the
selection's menu also has, as it has annotating), and the name repeats the
app bar's. Four directions were drawn (a menu on the row, a chrome that a
tap hides, a top bar for the book, one row); the one taken is one row
ordered by use, with a tap that hides the controls and a full screen in
two levels.

`lib/src/ui/epub_bar.dart` — `EpubBar`. Below 640 logical pixels one row
a thumb high: contents, the `compact` progress, the bookmark, full screen,
more. From 640 (600 before the bookmark's button took 40) the row is three
zones, 56 pixels high (`EpubBar.wideHeight`):

- the book's title (`EpubDocument.title`, its own metadata, the file's
  name without its extension when it gives none) over the progress label,
  at most 260 pixels (`EpubProgressLine.headingWidth`) and at most two
  fifths of the line, so the words give way before the track;
- the track, taking every pixel the zone left, the three dots at its end;
- after a 24-pixel gap (`EpubBar.wideGap`) the actions in three groups
  split by a thin line (`RowGroupDivider`, `row_group_divider.dart`):
  reading (contents, look, read aloud), marking (bookmark, annotate, link) and
  the screen (full screen, more), so they end the row on its right edge.

The progress line draws the first two zones, the title handed to it by the
row through `EpubProgressBuilder`'s `heading`; with no line (the book
opening, a book with no text) the title stands alone in its place and the
actions do not move. The title is part of the line's button, so a tap on it
moves to the next view as a tap on the label does, and it is left out of
what a screen reader says of the line (the tab and the app bar name the
book). It replaced (December 2026) a row that showed the file's name, kept
the track at 96 pixels and packed everything to the left, leaving the
right of a wide window empty; three layouts were drawn — these three
zones, a track along the row's whole top edge, a centred reading column —
and the first taken, as the one that changes least of the row's height and
model. More opens `showEpubBookSheet`
(`epub_book_sheet.dart`) through `showActionSheet`: a sheet naming the
book on touch, a menu at the button on a pointer, with whatever the row
does not carry; an entry that cannot run is greyed, not left out.

The controls are two switches (`epub_controls.dart`, `EpubControls`):
shown or hidden, and the screen the shell holds in a
`ValueNotifier<BookScreen?>` (`full_screen.dart`) — the pane in place
(null), over the shell with the system's bars kept (`immersive: false`),
or over everything (`immersive: true`). A tap on the text comes from
`MarkdownReadView.onTapText` (`markdown/render/read_text_tap.dart`): a
recognizer on each block, inside the `SelectionArea` and the scroll view,
so the arena gives it only the taps no link, mark or picture (deeper) and
no selection (shallower) takes, and the scrollable's own `IgnorePointer`
keeps from it the tap that stops a fling. It declines a mouse, a second
finger, and any pointer while a selection is held.

- 0 → 1: a tap moves the pane into the root overlay, `immersive: false`:
  the app bar and the tabs go, the system's status bar stays. The bottom
  is the `hairline` progress, a button that brings the controls back.
- 0 → 2: the button, `immersive: true`, the controls hidden; a tap or the
  hairline floats the row over the book's bottom (`EpubChrome`, a
  `Material` in a `Stack`, nothing resized), the next tap or a drag of the
  page hides it, and a pointer shows it from the bottom band and hides it
  on leaving the row — not in the middle of a scrub of the progress track
  (#1437): the line reports the drag's start and end (`onScrub`), and
  `EpubControls.scrub` holds the pointer's word until the button is let go.
  The clock and
  the battery, when the look asks for them, take a line at the top, where
  the status bar was (`EpubStatusLine`, below), and the bottom is the
  hairline's alone.
- Back, Esc and the row's button give the screen back, the controls shown.
  Only a change of `immersive` calls `applyFullScreen`, so reading never
  touches the window or Android's bars.

`epub_status_line.dart` — `EpubStatusLine` is what full screen wears in the
system status bar's place when the look asks for it (#1414): a row at the
top, above the book, the clock at one end, in the device's 12 or 24 hour reading
(`MaterialLocalizations.formatTimeOfDay`), the battery at the other — the
nearest bar and `73%`, from `core/device_battery.dart`. A timer set for the
next minute moves the clock and reads the level again; a device that cannot
report one (a desktop without a battery) leaves the battery out.
`readDeviceBattery` asks `battery_plus`, which reports a missing battery as
an error on Android, iOS, macOS and Windows; on Linux it hands back UPower's
display device as it is, at 0% on a machine without a battery, so Linux is
read from `upower` directly and a display device that is not present
(`IsPresent`) is no battery. The pane builds the
line only in full screen (`EpubControls.immersive`) and hands it to
`EpubChrome` as `status`, laid above the book (it was first above the
hairline, which left the reader looking for the time at the foot of the
page and the bottom crowded); the switches reach it through
`EpubLooks.revision` as the rest of the look does, and both readings can be
handed in, so a test needs neither a clock nor a battery. Above the book it
moves the text as it comes and goes, so the pane hands the move to
`EpubLineKeeper` — with the screen's own move, and on a look's change in
full screen (`EpubPaneState._onLook`) — and the line read stays still. The
comic's pane wears the same chrome, so its clock is at the top too.

`epub_line_keeper.dart` — `EpubLineKeeper` notes the view's global top
before the pane moves and, after the frame, scrolls by the move, so the
line read stays where it was on screen; it keeps listening to the
platform's metrics while the pane is held, for bars that come frames
later. Where the width changes too (a desktop pane going over the whole
window), it shows the top anchor again instead.

While the voice reads, its player (`epub_read_aloud_bar.dart`, two rows,
the chapter's track along its top edge) stays at the bottom in every
state.

Tests: `test/widget/epub_bar_test.dart` (the zones, the groups, the
actions' place with no progress), `test/widget/epub_controls_test.dart`,
`test/widget/read_text_tap_test.dart`, `test/widget/epub_pane_test.dart`,
`test/widget/epub_status_line_test.dart`.

## A selection's bar, under a thumb

Until 2026-12-22 a selection on a phone had Flutter's toolbar,
`AdaptiveTextSelectionToolbar.buttonItems`. On Android that is the system's:
as many words as fit in a row, then a ⋮ whose list is as tall as the screen,
and in it every `ACTION_PROCESS_TEXT` activity installed, by whatever label it
declares (some a class's name), before Niman's own actions. Of three
directions drawn ([the design](../design/selection-bar/README.md)) the one
taken is a compact bar beside the words, with a *More* sheet behind it.

- **What an action is, not what it is called.** `ReadSelectionAction` carries
  a `SelectionCommandKind`, and the kind has its icon and its
  `SelectionPlace`: the bar's colours, its first row, its second, the sheet,
  the sheet's end. A surface lists what it can do; nothing looks at a label.
  Highlighting is a `ReadHighlightAction`, which also takes a colour and tells
  the one last chosen (`AnnotationMarkSource.colour`): a colour tapped becomes
  the last, for a pointer's *Highlight* and a highlight's menu as well.
- **One bar for every surface** (`lib/src/ui/selection_bar/`). `SelectionBar`
  draws a `SelectionOffer`; `readSelectionBar` makes one from a
  `SelectableRegion` (a book, a scan's text), `pdfSelectionBar` from pdfrx's
  delegate. `pointerDense` decides: a pointer keeps `SelectionButtonsMenu`.
- **Placed by its measured size** (`SelectionBarPlacement`). Flutter's toolbar
  assumes its height and can land on the words. The bar is laid out first, then
  set above the words if it fits whole, else below the handles, else at the
  edge of the roomier side. It wraps by measuring its names (`labelsFit`)
  rather than by a list of languages: a row becomes two before a word is cut.
- **The book's colours.** The menu is drawn in the root overlay, and Flutter
  carries over only the themes above it: the bar is wrapped in the ones of the
  region, so it follows the book's look.
- **The selection outlives the sheet.** The sheet opens without taking the
  focus (`requestFocus: false`), since a `SelectableRegion` that loses it drops
  what is selected; and the selection is held as *More* is tapped, so a command
  chosen in the sheet runs on it whatever happens under it. The bar hides while
  the sheet is up and is back if nothing was chosen.
- **Other apps are asked for by Niman** (`ProcessTextBridge.kt`, channel
  `niman/process_text`): the framework's own list gives a label and nothing
  else. The name is the activity's label, or the app's where the label is
  missing or is a class's name (`ProcessTextLabel`); two that would read the
  same get the app's name beside them (`toldApart`). Asked off the main thread
  as the first bar shows, and again once Niman has been left and come back to.
  Pins are the device's, not the library's: `text-apps.json` in the support
  folder, a list of `package/activity`; one uninstalled stays in it and is not
  shown, so an app put back is pinned again.
- **iOS** has no apps of the kind. Flutter offers *Look Up* and *Search Web*
  over a page through `SystemChannels.platform`, which the sheet uses; its
  `Share.invoke` places an iPad's popover by a text field, which a book has
  none of, so sharing is a channel of ours (`TextShareIOS.swift`).

## Editing a book's text (#1532–#1536)

The text of a book of a library is edited in the reader, a chapter at a
time, in the live editor (`MarkdownSurface`, `live` mode) dressed in the
books' look. Mockups: `docs/design/epub-edit/` (`sp.png` the phone,
`sd1.png` the desktop). The marks that follow the text (#1536) are in
[annotations.md](annotations.md).

- **Entering.** The book's ⋮ sheet has *Edit text*: greyed, with the
  reason under it, while the check runs (`epubEditRefusalOf`, on an
  isolate) and for a book that is protected, signed, or whose zip cannot be
  rewritten, and for a book opened from outside any library (*Add the
  book to the library*). A selection's menu has *Edit from here*, which
  opens the chapter with the caret at that place. Both live in the
  reader (`LibraryFeature.readers`): with the readers off the book is not
  shown, so there is nothing to edit. On a phone the editor takes the
  screen (`EpubControls.beginEditing`) and has its own bar; on a desktop
  it is in place and holds the screen only so that Back steps out of it.
- **The editor** is `lib/src/ui/epub_edit/epub_editor.dart`, with
  `EpubEditHost` as the collaborator the pane wires in. One chapter at a
  time; the contents, the previous and the next chapter are in its ⋮
  menu. Only the formats the write-back can store are offered: bold,
  italic, a heading, a quote, and a line break inside the paragraph.
  There is no wikilink suggester, no context menu of inserts.
- **The bar** (`EpubEditBar`): Read | Edit, the toolbar on a desktop, what is
  said of the changes, Cancel and Save. Read keeps the draft, as Esc and
  Back do. **Cancel** (`EpubEditorState._cancel`): with nothing unsaved
  (`EpubEditSession.hasUnsavedChanges`, which also looks at the open
  chapters' text, since the counts trail an edit by the draft's rest) it
  leaves at once; else `askEpubEditLeave` offers keep-and-leave, discard
  (`EpubEditHost.discard`, which says whether it did: not while another
  pane edits the book) or go on; a dismissed question is going on. On a
  phone the close button is the Cancel, a button of its own having no room.
  Save's tooltip says a review comes first; Read's that the changes stay as
  a draft. Below `EpubEditBar.roomyWidth` — scaled by the text size, as the
  status line and the changes' buttons need more room with it — nothing
  more is added to the row, and a phone's pill is scaled down (`FittedBox`)
  rather than overflow a large text. `test/widget/epub_edit_bar_test.dart`
  lays the bar out at 360, 480, 600, 860 and 1280 px, in every language,
  at text 1 and 1.3.
- **Previous and next change**: `EpubEditSession.changeFrom` finds the
  paragraph of the chapter, then of the next chapter in the book's order
  that has changes (counted, or opened), round to the start. A paragraph is
  a run of lines between blank ones (`ChangedParagraphs`), changed when one
  of its lines is not a line of the chapter as it was
  (`ChapterMarks.isChangedLine`, the test `changedIn` starts from, which
  also holds for a line that only lost words): the marks are not computed a
  second time, and only the lines between the caret and the change are
  read, on a press, never per keystroke. Paragraphs taken out leave nothing
  in the text: they are counted, and not reachable (a notice says so). No
  shortcut yet: a key is an `AppCommand` of the remappable map, with its
  strings, its entry in Settings and its line in `shortcuts.md`, and the
  alt-arrows and the find's keys are taken; to be added if the buttons
  prove too far. No `n / m` either: it would need the whole chapter
  scanned after every edit.
- **Enter is a paragraph** (`SourceBehaviour.paragraphKeys`, off for
  notes): a line break inside a paragraph is only a space in a book, so
  Enter writes a blank line; Shift+Enter (the ⋮ menu's *Line break* on a
  phone) a hard break, backslash and newline; lists and quotes go on as
  they do in notes. Backspace at the start of a paragraph joins it to the
  one before in one press. A paste is paragraphs where blank lines
  separate them, and a single line break is a space, as Markdown reads it
  (text with a list, a heading or a table in it is left as it is); brackets
  are not paired.
- **Read-only blocks** are guarded where every edit passes: the buffer asks
  its `EditGuard` before it applies any edit (`SourceBuffer.guard`), and an
  edit it refuses is not applied (`SourceEdit.refused`). Typing, an IME,
  a paste, a cut, select all and delete, an undo, the toolbar's commands,
  drag and drop and Replace all (which skips the matches in a locked
  block) all end in `SourceBuffer.replaceRange`. The guard of a chapter is
  `LockedLines`: the blocks `EpubChapterSource` says cannot be edited, with
  the blank lines round them, followed as the lines above move. A refusal
  says why once (`EpubEditNotice`), and a locked block is tinted with a
  lock that says why on a hover or a tap.
- **Changed words** are marked in the theme's *added* colour
  (`SyntaxColors.task`, the diff's own): `ChapterMarks` remembers the line
  of the chapter as it was each line came from and compares only the lines
  an edit touched, word by word.
- **The draft** (`lib/src/epub/draft/`, `lib/src/epub/editing/`): what was
  changed and not saved is kept in `<application support>/epub-drafts/`,
  one file a book named by its library and path — on this device only,
  never in the library folder, never synced. Two lines of JSON: a header
  (the book, the stamp of the file the draft was made on) and, per
  chapter, the original Markdown, the edited one and the paragraphs that
  could not be placed. It is written a moment after the last edit, off the
  UI isolate, and atomically; a file that does not read is set aside
  (`.unread-<time>`), never deleted. A chapter edited back to what it was
  leaves it. If the book changed on disk since, the chapters whose
  original is the same carry on, and the others are merged block by block
  with the alignment of #1534 (`mergeDraftChapter`): a paragraph the writer
  changed is changed again where the book has it as it was; what the book
  changed too, or removed, is kept and shown (*N paragraphs could not be
  placed*, with Copy and Dismiss), never dropped. A moved or renamed book
  takes its draft along (`NoteRelocation`, as the reading positions), and
  a deleted one loses it when the library sees the file leave.
- **The reader** shows a strip over the book while there are unsaved
  changes (*3 paragraphs to save*, Continue, Discard), which is also how
  opening the book again offers to go on.
  Two panes on one book share the draft: `EpubDrafts` counts its writes and
  says when one happens, so a pane that only shows the draft follows the
  other's, only one edits at a time, and neither writes over what it has not
  read.
- **The contents** are the readers' panel (`ReaderContentsHost`) over the
  editor's text, with a `ReaderContents` of its own. A line the reader names
  is one of the chapter as the book has it: `ChapterMarks.lineFrom` finds
  where it stands in the edited text, `originOf` the way back.

### Replacing in the whole book (#1537)

Mockup: `docs/design/epub-edit/Desktop2.html`. The model is in
`lib/src/epub/replace/`, the panel in `lib/src/ui/epub_edit/replace/`.

- **The search** (`ReplaceIndex`, `findToReplace`) is over the text the
  reader's find searches, footnotes among it, a chapter at a time: a chapter
  open in the session or in the draft gives its edited text, any other its
  slice of `EpubDocument.markdown`. A chapter is read again only when its
  edits changed. Off the UI isolate, with no limit (`bookFindLimit` is the
  find's): the hits are typed lists, and the rows are built as they show.
- **The ticks** (`ReplaceTicks`) are kept when only the new words change, or
  when the text is edited under the panel (`carryTicks` finds the same
  paragraphs again); a new query starts with all of them on.
- **What is locked** is not known from the text: after a search each chapter
  with hits is read from the book on an isolate, one at a time
  (`readReplaceLocks`), and its hits show greyed with the reason. The button
  does not wait for it: a lock met while replacing is counted and said.
- **Replacing** (`replaceInBook`) opens only the chapters with chosen hits.
  `planReplacements`, on an isolate, finds each paragraph again, maps the
  hit from the read text to the Markdown through the inline nodes, writes the
  new words where the first letter was, with its formatting, as literal text,
  and reads the result again: a paragraph that does not read as it should is
  left out (`ReplaceRefusal`). Only when every chapter is worked out are the
  edits made, each chapter's as one step of its history, through the surface
  and so past the guard. Cancelled before that, nothing changed.
- **The host** (`EpubReplaceHost`) holds the panel over the reader or the
  editor (400 px, the whole pane below 560), or a page on a phone.
  `EpubEditHost.claim` gives it the session as the editor would have it —
  the book read again if it changed, another pane's draft taken in, refused
  while another edits it — and keeps the book from being read again while the
  hits are replaced. Then `showReplaced` opens the editor on the first change,
  or moves the open one.
- Left out on purpose: regular expressions; a hit across two paragraphs;
  tables and code.

A footnote is often a word or two, and a replace can leave none of them. The
write-back knows it by its label then (`alignLeaves`): paired by its words
alone it was one note taken out and one added, which is refused.

Known limits: a hit that spans the end of one emphasis and the start of
another of the same kind, with nothing left between them, is refused, as the
write-back could not store it. The review may still refuse a paragraph a
replace changed, as it does one typed by hand.

### The save

`saveEpubBook` (`lib/src/epub/editing/epub_edit_saver.dart`), in an order
that leaves the book or the draft whole wherever it stops:

1. the draft is kept;
2. `reviewEdits`, before it and on an isolate, has written every changed
   chapter back and read it again; the save takes only a review made from
   exactly what the chapters say now;
3. `saveEpubEdits` writes the new book beside the old one and checks it
   against it, then `NoteOperations.replaceFileWith` puts the old one in the
   trash and renames the new one in its place, if the old one is still the
   file that was opened;
4. the notes and the reading position follow (`EpubPlacePlan.apply`);
5. the draft goes, or keeps only the paragraphs that had no place.

A failure up to 3 changes nothing and says why (`EpubSaveProblem`). One in 4
or 5 is no failure of the save: the book is saved, and a strip over it offers
to try the notes again. If the app dies after 3, the draft's chapters read as
the book's own at the next opening and go by themselves (`reconcileDraft`),
and the marks are found by their quotes.

### A chapter written back (#1534)

`lib/src/epub/edit/chapter_*.dart`. The chapter is never written again from
its Markdown: what a page holds and Markdown does not (classes, ids, empty
elements, styles) would be lost.

- `EpubChapterSource` converts the XHTML as the reader does and traces each
  block of the Markdown to the stretch of bytes it came from. A block that
  cannot be traced, or that Markdown does not say whole, is locked with its
  reason (`ChapterLockReason`).
- `writeBackChapter` lines the old blocks up with the new ones
  (`alignBlocks`). A block not touched keeps its bytes. Changed words are
  patched between the tags; changed formatting has the block's inside written
  again in the same element; a new block is dressed as those near it; a block
  taken out leaves its `id`s to the next, so links to it still land.
- The changes are splices of the original bytes, in its own encoding and line
  endings. Two that overlap are an error, never merged.
- **The result is converted again and has to read exactly as what was
  edited**, and be well-formed; otherwise the block is refused
  (`ChapterWriteFailure`) with its line. The patch is tried on the source's
  own text first and, if that does not read back, with the inside of the
  blocks written anew.

### The zip (#1533)

`lib/src/epub/edit/zip_*.dart` and `epub_edit_save.dart`. The records of the
other files are copied as the bytes they are, in their order, `mimetype`
first and stored; only the offsets in the directory change. A zip that is not
a plain classic one, or that disagrees with itself, is refused before any
editing (`epubEditRefusalOf`), as are a book with DRM (`rights.xml`, or an
`encryption.xml` that names more than the two font obfuscations) and one that
is signed: the signature would break. The copy is read back against the
original before it is published. A book is never held whole in memory.

Known limits: a book edited on two devices before a sync is a conflict of
whole files, as any attachment is; chapters are neither added, removed nor
reordered; footnotes are not added.

Tests: `epub_chapter_*_test.dart` (with random edits of generated chapters),
`zip_patch_test.dart`, `epub_edit_refusal_test.dart`,
`epub_edit_session_test.dart`, `epub_draft*_test.dart`,
`epub_edit_save_test.dart` and `epub_edit_save_hardening_test.dart` (a real
library), `test/widget/epub_edit_pane_test.dart`,
`test/widget/epub_review_test.dart`, `test/widget/chapter_guard_paths_test.dart`,
`epub_replace_test.dart` (the unit one with random replaces, the widget one
from the find bar to the saved zip);
the speeds in `test/perf/epub_*_perf_test.dart`.

## Setting a book's cover

`lib/src/epub/cover/` and `lib/src/ui/shelf/cover/`. **Set cover…** on a
library book's page writes a picture into the `.epub`, over the zip and the
save of the text editing (`rewriteEpub` in `lib/src/epub/rewrite/`, which the
[details](#editing-a-books-details) go through too): `planEpubCover` says which files of the zip change,
`patchZip` writes them (it adds and takes out entries now, besides replacing
them), the copy is read back against the original, and
`NoteOperations.replaceFileWith` puts it in the book's place, the old one to
the trash.

**The package.** The cover is an item of the manifest: EPUB 3 marks it
`cover-image`, EPUB 2 names it in `<meta name="cover">`. An EPUB 3 book gets
both, since many readers still look for the second alone. The edits are splices
of the document's own text, prefixes and encoding kept.

- **The old picture** gives its place to the new one when it is of the same
  type: same path, same item, only other bytes. Of another type, the new file
  is `cover.<ext>` beside it, the item keeps its id and the old file goes.
- **Used elsewhere, it stays**, and the new one is another item. "Used" is
  asked of every text file of the book by the picture's name, escaped or not,
  and a file too large to look at counts as a use: a picture kept for nothing
  costs its bytes, one taken away is a hole in a page.
- **Names** are looked for free among the entries of the zip, whatever their
  case, and among the ids of the package.

**The cover page** is the one the guide or the landmarks call the cover, else
the first of the spine when it shows the declared cover, else, where none is
declared, a first page that is one picture and no words. Its picture is pointed
at the new one; the `viewBox` of an SVG round it and a height in pixels take
the new shape, or the picture would be stretched. A book without one is *given*
none: it would be a page the author did not write, one more chapter for the
reading positions, and every reader shows the cover from the package. A cover
page that is not well-formed is left as it is.

**The picture** (`prepareEpubCover`) is told by its bytes, whatever its name or
the server say, and always decoded once: what does not decode is refused. JPEG,
PNG and GIF, the types both versions of the format have to be read in, stay as
they are within 1600 by 2560 and 4 MiB. The rest is encoded as a JPEG at
quality 90 in those bounds: a WebP (no core type of EPUB 2, and of EPUB 3 only
since 3.3), what else the system's decoder reads, and a JPEG whose EXIF turns
it, since not every reader honours that.

**Refused**: what the text editing refuses (DRM, a signature, a zip that is not
plain), a file that is read-only, and a book with a draft or an editing session
in any window, whose changes are held against the book's bytes. The commands
are greyed with that reason before anything is asked: `epubRewriteBar` tells it
from the zip's directory and the drafts, for the Shelf's menu as it opens and
for the book's page with the rest of the book, read again when its draft
changes; the reader's **⋯** has it from its own editing
(`EpubEditHost.rewriteBar`). The write looks again, and its answer is the one
that counts.

**What follows.** The write is the library's own, so the index hears of it as
of any file. The Shelf's covers are kept under the file's fingerprint, which
the size and the last 64 KiB of the zip are part of: the new book has another,
and its cover is asked for again. Positions, highlights and bookmarks are kept
by path, chapter and line, and none of them moves.

**Two commands, not one form.** The mockup of #1538 had the cover inside the
details' form, one save for both. It stays a command of its own (decided
2026-12-23): a cover alone is changed in fewer steps. Changing both is two
saves, and two books in the trash.

**From the reader** (#1538) the same two forms open over the book, through one
callback of the shell (`rewriteOpenBook`): the Shelf's index says its title and
cover when it has them, and is not made to read the library's books for it.

**The dialog** takes its sources as a list of `CoverPictureSource`: another one
is another entry in it. The library's pictures are one of their own, chosen in
the library's tree, since the system's picker on iOS shows the photos and no
file. The tree lists every file, and one that is no picture is said to be none. There is no undo of its own: like the text editing, it
relies on the trash. Dropping a picture on it is not there: the window's drops
go to the note on screen, and the dialog would need a target of its own.

Tests: `epub_cover_plan_test.dart` (the package and the pages),
`epub_cover_set_test.dart` (the picture, and a real library),
`zip_patch_test.dart`, `test/widget/set_cover_flow_test.dart`, and
`shelf_book_pages_test.dart` for the grid after it.

## Editing a book's details

`lib/src/epub/details/` and `lib/src/ui/shelf/details/`. **Edit details…**
changes title, authors, series, year, publisher, language, description and
subjects in the package document, and no other file of the zip. It is
`rewriteEpub` with another plan: the refusals, the check of the copy, the trash
and the message at the end are the cover's.

**Only the fields changed are written**, as splices of the document's own text
(`MarkupEdits`): prefixes, quotes, comments, order and encoding stay. The plan
is read back before the zip is written, and the package once more from the
written copy: a book that would not say what was asked is not put in place.
When nothing changed nothing is written.

| Field | EPUB 3 | EPUB 2 |
|---|---|---|
| Title | The `dc:title` refined as `main`, else the first with no type | The first |
| Authors | `dc:creator`, with `role` and `file-as` in metas that refine it | `opf:role`, `opf:file-as` |
| Series | `belongs-to-collection` of type `series` and its `group-position` | `calibre:series`, `calibre:series_index` |
| Year | `dc:date` | `dc:date`, of the event `publication` where dates have events |

- **Calibre's metas in an EPUB 3** are kept in step when they are there, and not
  added when they are not. An EPUB 3 whose series is only in them gets the
  collection too.
- **Authors** are the creators with no role, or none that is clearly another
  part, as an illustrator's or a translator's is (`EpubCreator.isAuthor`). An
  author put in gets the role `aut`. The others are not
  in the form, and keep their place, their attributes and what refines them:
  the authors move among the places authors had. Taking one out, or a series,
  takes what refines it.
- **What is not the main one stays**: a subtitle, a second language, the date
  a file was made. A book whose only dates are those has no year.
- **A title changed** drops how the old one was filed (`file-as`,
  `calibre:title_sort`), which was the old one's.
- **The last language** cleared becomes `und`: the format asks for one.
- **`dcterms:modified`** is set in an EPUB 3, which requires it, and not in an
  EPUB 2, which has none.
- **The identifier is never touched**: the obfuscated fonts are deciphered by
  it. The form shows it as text, the ISBN when the book has one.
- **A description** with markup is shown as text and written only when the text
  changed. Text that would read as markup is written as paragraphs of it.

**The form** knows what the book said when it was read. A save finds a book that
says something else in a field that was changed: nothing is written, the form
takes what the book says now in the fields not typed in, and the next save is
over that.

**The suggestions** are the index's (`ShelfBookQueries.authors`, `series`,
`publishers`). An author comes with how they are filed where the name alone
would file them otherwise. `RawAutocomplete` takes its first offer on *Enter*;
`SuggestField` takes one only once the arrows went to it, since on a phone
*next* is how the form is gone through.

**What follows.** The library's index and the covers hear of it as of the
cover. A reader with the book open reads it again where it was
(`EpubEditHost.changedOnDisk`). A book opened from outside any library is known
by its identifier and its **title**
(`outside_book_key.dart`): with another title it is another book there, with no
place kept. The key was not changed for this, or every book known by it would
lose its place.

Tests: `epub_details_write_test.dart` (the package),
`epub_details_save_test.dart` (a real library),
`test/widget/edit_details_flow_test.dart` (the form),
`shelf_book_pages_test.dart` for the page and the grid after it.

## Editing a book's contents list (#1539)

`lib/src/epub/contents/` and `lib/src/ui/epub_edit/contents/`. A list being
edited is a flat one of `ContentsEntry`: a title, a level, a target as the
book writes it, and which item of the navigation document and which point of
the NCX it came from. `contents_tree.dart` has every operation on it, pure, and
none can make an entry more than one level deeper than the one before.

**What is read** is what the reader reads (`contents_lists.dart`, now shared
with it): the navigation document, and the NCX when that has no contents.
Nothing is left out: an entry with no title or no place in the book is in the
editor, marked. Sharing it fixed two faults of the reader: a navigation
document with only landmarks or pages gave those as the contents, and a title
in a CDATA section was lost. `epubConversionVersion` is 2 for it, so converted
books are converted once more. An entry of the navigation document is paired
with the point of the NCX that says the same (`contents_match.dart`), and the
editor says when the two lists differ.

**The write** is `rewriteEpub` with `planEpubContents`. Both documents are
patched as text, in their encoding:

- A **rename** changes the text of the label and nothing else, and only the
  run that differs where the label has markup.
- When the **structure** changes the list is put together again from the
  entries' own markup, with the indentation of the document around it
  (`contents_rebuild.dart`). Outside the list every byte stays: the landmarks,
  the page list, the headings.
- A **label with no link** stays one in the navigation document. A point of
  the NCX must have a target: it takes the one of its first entry.
- **One document only** is written when the book has one. With neither, an
  EPUB 3 gets a navigation document and an EPUB 2 an NCX, beside the package
  and listed in it.
- An NCX that is not well-formed, beside a navigation document, is left as it
  is. Where the list being read is in such a file, the book is refused
  (`contentsDamaged`).

The plan is read back before the zip is written, and the copy once more, with
the reader's own parse: titles, order, levels and targets in both documents,
and the text of every chapter as it was.

**`playOrder`.** The numbers of an NCX run through all its lists, the page list
too. epubcheck (`ncx.sch`) asks for a 1, no gaps, and the same number for two
targets only when they are the same place; and for the same number when they
are. The attribute is optional on a point.

- With **no numbered page list** the entries are counted again, a place that
  comes back keeping its number.
- With one, **the page list is not touched**, so its numbers are given. An
  entry that stays keeps its number, one at the place of a page takes the
  page's, a new one takes a number free between its neighbours', or has none
  when there is none. The other way was to number the page list again too,
  which changes a list nobody asked to change. The price: a number that only a
  removed entry had leaves a gap, which epubcheck reports.
- An NCX whose points had no number gets none.

`dtb:depth` is set to the depth there is.

**Anchors.** A new entry opens at the `id` of the element at its line, or at
one right beside it. When there is none the start tag gets `id="toc-N"`, unique
in the file: the one change of the chapter, whose Markdown must come out
identical (`chapter_anchors.dart`). The start of a chapter needs none. Where a
chapter cannot be patched, an entry opens at an `id` that is there already or
at the start, and the editor says so. The navigation document as a page of the
spine is never marked: it is written anew by the same save.

**The editor.** One set of commands (`ContentsCommand`) is behind the row's
buttons, its menu, the keys and the actions of a screen reader. The row's
height is one for all, so that a list of thousands is built as it is seen and
can still be scrolled to an entry that is not built. A list with no entry
cannot be saved: neither format allows it.

A book that changed on disk is read again. What was done goes over what it
says now (`contents_rebase.dart`): an entry not renamed here takes the title it
has there, one gone there goes, a new one comes in after the one it follows. A
place that had no `id` yet is found again by the text of its line. The undo
stops there.

**The command** is `ReaderContents.edit`, in the head of the panel and of the
sheet; its reason is `EpubEditHost.rewriteBar`. The button of the contents of a
book that has none is enabled when the book can be given some, and shows them
only when asked: the window's side-panel button goes on opening the notes'
panel for it.

Highlights, links and the place read are kept by chapter and text, and no text
changes. The exception is a navigation document that is also a page of the
book: its page says the new list.

Tests: `epub_contents_edit_test.dart` (the plan, with a randomised one),
`epub_contents_save_test.dart` (a real library),
`test/widget/edit_contents_view_test.dart` (the editor),
`reader_contents_test.dart` and `epub_contents_test.dart` (the command). They
do not run epubcheck: its rules above were read from its sources.

## Later, maybe

- A chapter-per-scan cache is not needed once the converted book is kept
  (#1481, above): a book changed on disk is another folder, so a chapter
  never outlives the book it was converted from.
