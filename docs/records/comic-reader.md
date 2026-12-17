# Comic reader (#1420)

Comic archives — `.cbz` (ZIP), `.cbr` (RAR), `.cb7` (7z), `.cbt` (TAR) —
open in the note pane, beside pictures, PDFs and books
(`lib/src/ui/attachment_view.dart`), on Android, Linux, Windows, macOS and
iOS, and on a screen of their own when opened from outside any library.
The model copied throughout is the [EPUB reader](epub-reader.md): its row,
its full screen, its place kept, its look per library; the mockups agreed
first are [docs/design/comic-reader/](../design/comic-reader/README.md).

## Reading RAR

ZIP and TAR are everywhere; RAR is the format that decides the choice.

- **`koni_archive` 0.9.0** (pub.dev, MIT): pure Dart, a clean-room RAR4 and
  RAR5 reader (solid archives, filters, PPMd), plus 7z, ZIP and TAR, the
  format told by the content (a `.cbr` that is a ZIP opens as one), entries
  read lazily from the file. It depends only on its own `koni_*` packages,
  so it does not clash with `archive` ^4. Tried here before it was taken:
  RAR4, RAR5, solid RAR, 7z, Japanese names, pages read out of order, bytes
  identical to 7-Zip's. The risk is one author and a young package; its
  fixtures (`test/fixtures/comic/`, credited in their README) keep it
  honest here.
- **libarchive over FFI** (BSD-2) is the fallback if koni fails on real
  comics: RAR4 and RAR5 read, but a native build per platform, as the OCR
  engine has.
- **The unRAR source** (`flutter_rar`, `unrar`, junrar, 7-Zip's RAR code)
  is not an option: its licence restricts its field of use, which keeps a
  program out of Debian, Fedora and F-Droid.
- The system's tools (Windows 11's `tar`, `bsdtar`) are command lines, not
  on the phones, with no lazy reads.

## What reading costs

Measured on 150 MB archives of 150 one-megabyte pages: a ZIP opens in
17 ms and gives any page in under 15 ms. A solid 7z took 517 ms for its
first page — the whole folder decoded — and held 160 MB more. koni's RAR
reader keeps every decoded file of a solid run in memory, and RAR4 solid
allocates the whole run. Every decoder of a solid archive decodes from the
start up to the page asked for; what differs is what it keeps.

Hence two kinds of archive (`lib/src/comic/comic_costly.dart`):

- **Cheap** — ZIP, TAR, a RAR packed file by file: a page is read when it
  is asked for; the page sizes come from each page's first 64 KiB.
- **Costly** — any 7z, and a RAR whose main header says solid (RAR5 archive
  flag `0x0004`, RAR4 `MAIN_HEAD` flag `0x0008`): the first opening reads
  the archive through once, in archive order, in the background, writing
  each page whole into the cache and taking its size from it; once every
  page is there the archive is closed — the memory koni held goes back —
  and the pages are served from the cache. A costly archive over 1 GiB is
  refused rather than read: the pass would hold too much on a phone.

## How it is built

- `lib/src/comic/comic_archive.dart` — `ComicArchive.open`: the pages are
  the archive's pictures (`.jpg .jpeg .png .gif .webp .bmp`, what Flutter
  decodes everywhere), skipping folders, encrypted entries, `__MACOSX/` and
  any path segment starting with `.`, in natural order on the full path
  (`natural_order.dart`: `p2` before `p10`). At most 20,000 pages and
  64 MiB a page, else `ComicRefused` (not an archive, no pages, protected,
  too large). The shallowest `ComicInfo.xml` is read too
  (`comic_info.dart`).
- `comic_worker.dart` / `comic_session.dart` — one long-lived isolate per
  open comic. The UI side asks for a page and gets its bytes as a
  `TransferableTypedData` (no copy); a page asked for goes ahead of the
  background pass that measures the pages' sizes (`picture_size.dart`:
  JPEG, PNG, GIF, WebP, BMP headers, no decode), which arrive in `sizes`.
  Of the pages waiting, the worker serves first those in `ComicSession.focus`
  (the pages the pane tells it the reader is on, nearest the first one
  first), else the newest asked for (`comic_request_order.dart`), so after
  a fast run of turns the page the reader lands on does not queue behind
  the ones skipped. A page the reader cannot read, or that makes the reader
  throw where nothing awaits it (a zip entry with an unsupported method),
  fails alone: the pass goes on and the comic stays open. Closing the comic
  kills the isolate.
- `comic_cache.dart` / `comic_manifest.dart` — a folder per comic in the
  app's cache, named by the comic's path, size and modification time: the
  manifest (names, sizes, what the hints need), so a second opening needs
  no pass, and for a costly archive its pages. Pruned as the EPUB pictures
  are, with their helpers: the least recently used past 1 GiB or 100
  comics, never the one open. "Open" is told by a heartbeat file (`.open`)
  each worker writes in its folder when it opens the comic and every
  minute while it runs, and deletes on close; pruning, which another
  comic's isolate or another app process may run, spares a folder whose
  heartbeat is under 3 minutes old, so a crashed worker's folder is
  prunable again.
- `comic_key.dart` — a comic outside any library is known by a `sha256:`
  of its pages' paths, sizes and CRCs: never the file's bytes, which can
  be 500 MB.

## Where the reader was left

A comic's place is a `PdfLocation`: the page, 1-based, and for the stream
how far down the page the view's top is. It is kept like a PDF's — in
`.niman/reading.json` for a comic of a library, synced; in `OutsideBooks`
on the device for one from outside, by its key — and the comic's own
choices are kept beside it, under a `comic` key of the entry, carried
through a write of the place.

The choice has a time of its own, `at`, inside it
(`comic: {"mode": ..., "at": "<iso>"}`), written by
`ReadingPositions.setComicChoice`, which leaves the place and its time
alone. Clearing it (*Use the library's look*) writes a dated empty choice,
`{"at": ...}`, not nothing: an entry holding only that reads as no place and
no choice. The sync (`mergeReadingJson`, `lib/src/sync/state_merge.dart`)
keeps the `comic` with the later own time of the two sides, whichever side's
place wins, so a choice changed or cleared on one device is not undone by
the other's older one, and one changed without reading does not lose to the
device that read last. A `comic` with no time is the epoch (data written
before there was one); `ComicChoice.fromJson` ignores the time. The
`language` is still kept as it was: the winning entry's, else the other
side's. `OutsideBooks` is device-only and not synced, so its choice has no
time of its own and is removed when cleared, as before.

## The look, the comic's hints, and the choice per comic

- **`ComicLook`** (`comic_look.dart`), per library and device like the
  books' look: theme, brightness, mode (`pages` / `stream`), axis
  (`horizontal` / `vertical`), direction (`leftToRight` / `rightToLeft`),
  spreads (`never` / `wide` / `always`), the cover alone, the width of the
  stream, the clock and the battery in full screen. Published to `ComicLooks` as the books' look is
  to `EpubLooks`. Default: one page at a time, sideways, left to right,
  pairs on a wide pane, the cover alone.
- **`ComicHints`** (`comic_detect.dart`): what the comic says of itself.
  `ComicInfo.xml`'s `Manga` `YesAndRightToLeft` — and `Yes`, which in
  ComicRack means a manga — reads it right to left; a `Format` naming a
  webtoon or a web comic reads it in the stream, and so do pages that are
  long strips (at least 3 of the first known sizes, and most of them,
  taller than 2.5 times their width).
- **`ComicChoice`**: the reader's own, field by field, for one comic.
- **`ComicLayout.resolve`**: for each field the choice first, then the
  hint, then the look. The owner reads Italian comics, manga and webtoons
  in one library: the hints get most of them right with no choice made,
  and the choice settles the rest.
- **Spreads** (`comic_spreads.dart`, `comicViews`): only one page at a
  time pairs pages; `wide` pairs them when the pane is at least as wide as
  it is tall. The cover stands alone when asked; a page wider than tall, or
  marked `DoublePage` in `ComicInfo.xml`, stands alone and the pairing
  starts again after it. A pair is drawn mirrored right to left.

## The pane

`lib/src/ui/comic_*.dart`, the pane only wired into `AttachmentView` and
the shell. It reuses the books' row pieces unchanged — `EpubControls` (the
full-screen levels), `EpubChrome`, `EpubStatusLine` (clock, battery),
`BookScreen`, `PlaceLinkButton`, `ReadingTracker` — and adds:

- **Pages decoded at the view's size**: an `ImageProvider` over the
  session's bytes, keyed by session, page and a size bucket, decoded with a
  target size and deeper when zoomed; the views around the current one are
  prefetched, two ahead and one behind.
- **One page at a time**: a `PageView` on the layout's axis, reversed right
  to left; each view zoomable (pinch, double tap, `Ctrl` + wheel), a zoomed
  page panned until its edge, the zoom reset on a turn. A tap waits for a
  possible double tap, about 300 ms, before it turns or shows the
  controls: the price of double-tap zoom. The side thirds turn, the middle
  one shows and hides the controls; keys and the plain wheel turn too.
- **The stream**: a lazy list of every page at the width the comic is read
  at (*The width of the stream*, below), each page's height from its size (unknown: the last known ratio, else
  2:3), the page in view kept in place when a size above it arrives. The
  list places its pages where the stream's geometry says they start
  (`ComicStreamList`, `ComicStreamSliver`), not by Flutter's list of varied
  extents: see *Scrolling a long stream*.
- **The progress line** is the scrubber: `Page 12 of 48 · 25%`, filled
  from the right when reading right to left, a tap or drag on it going to
  that page; as in a book, the floating row stays through a scrub that
  drifts off it and hides on release if the pointer is outside (#1437). On
  a wide pane the row (`ComicBar`) takes a book's three zones: the comic's
  name (its file's, without the extension) over the page, the track across
  the room left, and the buttons in groups — pages and look, annotate and
  link, full screen and more. The
  **pages grid** shows small thumbnails, the current page
  outlined, in the reader's panel beside the page, over it or as a sheet
  (`ui/reader_contents/reader_pages_view.dart`, which a PDF's pages share,
  #1472; the panel is the book's, see
  [epub-reader.md](epub-reader.md#the-contents-beside-the-text)). The pane
  gives it `comicReaderPages` (`ui/comic_pages.dart`) and the page being read.
  To a screen reader the line is adjustable (#1440): it says its value as a
  percentage with the values an increase and a decrease give, and they turn
  `ComicProgressLine.adjustStep` pages through `onJump`, the jump a drag ends
  in: one page, as a reader of a comic turns them, and a tenth of the comic
  once it has over 50 pages, where a page at a time would take hundreds of
  gestures to cross a strip. Increase goes toward the comic's end whichever
  way it is read, from the last page in view, and decrease back from the
  first. The line keeps `excludeSemantics`: the one node carries the label,
  the hint, the value and the actions (`test/widget/comic_bar_test.dart`).
- A pinch over a comic is the comic's, not the note text's
  (`shell_note_panes.dart`), as over a book.

## Annotations and areas

A comic is annotated like a PDF (`docs/records/annotations.md`): a companion
note, the file's marks read back from it, the sheet and the flow shared
(`ShellAnnotationFlow`). What is new is the picture, the area, and the way
an area is drawn. The code is in `lib/src/ui/comic_annotating.dart` (what the
pane wires in), `comic_areas.dart` (the state), `comic_page_layer.dart` and
its parts (what lies over a page), and, without widgets,
`lib/src/comic/comic_area.dart` and `comic_crop.dart`.

- **The place** is a `PdfLocation` with an `area`: `page=12&area=52,27,96,50`,
  the left, top, right and bottom edges in percent of the page, one decimal.
  While it is drawn an area is a `Rect` of fractions of the page, so it stays
  on the page at any size; it is rounded to percents (`pageAreaOf`) only
  when it is kept. It is never in the saved position.
- **Drawing.** `ComicPageLayer` is laid over each page's picture
  (`ComicPicture.layer`), in the rectangle the page really fills inside its
  box (`applyBoxFit` of the page's size), so it works for a single page, the
  halves of a pair and a stream page alike. The page's size comes from the
  worker's pass, or, sooner, from the picture's own decode
  (`ComicSession.learnSize`), so a page opened far from the start can be drawn
  on at once. A touch draws from a **long press** and a drag
  (`LongPressGestureRecognizer`, touch and stylus only); a mouse by a **drag**
  (`PanGestureRecognizer`, mouse only, `Shift` when the page is zoomed, since
  a plain drag then moves it). The recognizers are the layer's, nested in
  the page's own, so they win the arena for the drag.
- **The mouse no longer drags the pages.** Phase 2a let a mouse drag turn
  pages (`dragDevices` were all the pointer kinds); the page view's drag
  devices are now touch, stylus, trackpad and unknown, so the mouse's drag
  is free to draw. A mouse turns pages by the wheel, the keys, a click on a
  side third and the scrubber. In the stream a mouse drag draws too (it
  scrolls by the wheel and its scrollbar).
- **Adjusting and the menu.** A drawn area has a handle at each corner
  (`ComicAreaSelection`; a handle holds the corner across and moves its own,
  from where the finger came down) and a menu, **Annotate** / **Copy link to
  this area** (`ComicAreaMenu`). The menu hangs from the area by a
  `LayerLink` in the reading's `Stack`, outside the page's zoom, so its
  buttons keep their size; the handles, the strokes and the badge are
  divided by the zoom (`ComicZoomLevel`) for the same reason. A tap
  elsewhere, `Esc` and turning the page drop the area.
- **The picture.** `cropPage` decodes the page's bytes (from
  `ComicSession.page`) with the `image` package on an isolate, cuts the
  area, scales it to at most **1600 px** on its long side and encodes a
  JPEG, quality 85, transparency laid on white. The whole page is the crop
  for the row's button. The crop is made when the reader asks, so the sheet
  can show it; nothing is written yet.
- **Where it is written and how it is named.** When the sheet is saved,
  `ShellAnnotationFlow` writes the picture with `storeNamedAttachmentBytes`
  (`lib/src/library/attachment_store.dart`) into the library's **attachments
  folder** (the library's setting), on an isolate, under the folder's write
  queue as the other attachments are. The name is
  `<comic name> - p<page> - <first 4 hex of the SHA-256>.jpg` (as in the
  mockup): the same crop is the same file; a name that is taken by other
  bytes takes more of the hash, so one is never reused for different
  content; characters a wikilink or a path cannot hold become spaces. The
  app's other attachments are named by their whole hash; this one is for a
  reader of the folder and the note to tell. A picture that cannot be made
  or written leaves the annotation without it, and a snackbar says so.
- **The note.** `Annotation.picture` (`AnnotationPicture`) adds a line above
  the link back, written by `attachmentEmbed` as every other embed is
  (#56, #1282): `![[<library-relative path>]]` for wikilinks, and for
  Markdown links `![](<path from the note's folder>)`, percent-encoded
  (`../Attachments/…` from a note in the annotations folder), so other
  Markdown tools and the exports resolve it. `CompanionNotes.write` decides
  which note the text goes into before it builds it (the file's first
  companion, or the new one in the annotations folder), since the embed
  depends on its folder. The embed has no alt text; the heading is the
  label `Page 12`, and there is no quote. When the note cannot be written, the picture
  this save made is deleted again (a same-hash file that was already there
  stays): `storeNamedAttachmentBytes` says whether it made the file.
- **Marks.** `FileMarks` follows the comic's marks as it does a book's;
  `ComicPageMarks` draws, for each page, an area as a dashed outline in the
  highlighter's yellow, and a badge in the page's top corner counting its
  annotations. A tap opens them through `openAnnotationMarks` (one opens its
  note, several ask which). A tap on a mark waits for the double-tap
  timeout, like every tap on a page. Marks follow the zoom and pan.
- **Links.** A link with an area opens its page and outlines the area for 4
  seconds (`ComicAreas.flash`); in the stream the view is set a little above
  the area (`comicFractionOf`).

Tests: `comic_area_test.dart`, `comic_crop_test.dart` (maths, the 1600 px cap,
the isolate), `comic_annotate_test.dart` (the gestures with a finger and a
mouse, the menu, the marks, the links), the `#1420` groups of
`annotation_test.dart`, `annotation_mark_test.dart`,
`attachment_store_test.dart`, `annotation_sheet_test.dart` and
`shell_annotation_flow_test.dart`.

## Scrolling a long stream

A 500 MB webtoon `.cbz` scrolled jerkily on Android where Mihon scrolls it
smoothly. What the stream did on every frame of a scroll was Flutter's
`ListView.builder` with an `itemExtentBuilder` (`RenderSliverVariedExtentList`):

- **Every frame summed the pages above the view.** To place each page it
  lays out, and to find the first and last page in reach, it adds up the
  heights of every page from the first; to find its length, of every page.
  A frame cost more the further down the comic the reader was:
  `test/perf/comic_stream_scroll_test.dart` times Flutter's list at 2 ms a
  frame at page 4 of 20,000 and 5 ms at page 19,980 on the development
  host, the stream's own list the same at both.
  Every run holds the best of five windows of frames at the end to 2 times
  the best at the top (Flutter's list reads 2.5 to 3, the stream's 1, and a
  single window's mean was a coin a runner's pause could flip, #1438); the
  tight 1.5 and the 2 ms budget are asked for with `NIMAN_PERF=1`.
- **Its length was a guess.** It took the mean height of the pages it held
  at the moment times the pages left: for a stream of pages of two heights
  it said 1,199,200 px of a column 534,200 px high, and changed three times
  in one fling, whenever a page of another height came into reach. The
  scrollbar jumped with it, and the End key went to the guess
  (`test/widget/comic_stream_length_test.dart`). A fling is not slowed by
  it: its positions frame by frame were measured the same either way.

`ComicStreamSliver` keeps Flutter's layout and answers those questions from
`ComicStreamGeometry`, which holds where every page starts: a binary search
for the pages in reach, the column's height for the length.

`ComicStreamList` gives a screen reader the page count
(`semanticChildCount`, as `ListView.builder` does from its `itemCount`), and
its delegate keeps the semantic index of every page, so that the scroll
announcements say "page x of y" (`test/widget/comic_stream_list_test.dart`,
#1440).

A column with no height — a pane collapsed to no width, every page then 0
high — has every page start at 0, and "the last page starting above the
view's end" was the last page: the sliver laid all of them out, thousands of
pictures (the varied-extent list did the same). The geometry says it is flat
(`isFlat`) and finds page 0 and no other, in `lastStartingBefore` and in
`placeAt`, whose answer for the place the reader is at was the last page too
(`test/unit/comic_page_geometry_test.dart`,
`test/widget/comic_stream_list_test.dart`, #1439).

What could not be measured without the device and the file: the pages'
pictures. Each page is decoded whole at the column's width (bounded by
`maxPagePixels`) and drawn as one texture; a strip of a webtoon is a tall
texture to decode, upload and keep, where Mihon decodes only the tiles in
view (`SubsamplingScaleImageView`). Flutter has no decode of a region, so
tiles would take a decoder of our own. A profile build on the phone
(`scripts/niman.bat apk frames`, #1144) splits the frames into build and
raster and says whether that is where the time goes.

## The width of the stream

Until 2026-12-16 the stream's width was not a choice: the note column's in the
note pane, and, on the screens that had no column to give (a comic from
outside, or from a catalog), the whole window — on a 1920 px window a webtoon
drawn 800 px wide was one blurred panel to a screen.

- **`ComicWidth`** (`comic_width.dart`): `automatic`, a number of pixels, or
  `window`. A field of the look (`comicWidth`) and of the choice per comic
  (`width`), resolved like the others by `ComicLayout`; no hint has a say.
  The column is `min(window, width)`, the note column's own rule (#171).
- **Pixels, not a share of the window**: a choice per comic is synced, and the
  40% that suits a desktop is a sliver on a phone. Logical pixels, so it is
  the same size in the hand everywhere.
- **Automatic** is what each pane had or should have had: the note column in a
  library, unchanged for who reads there, and a fresh library's 700 px where
  there is no library (`ComicPane.column`'s default). `ComicLookSource`
  tells the sheet how wide that is.
- **Pictures may be drawn wider than their own pixels** when the reader asks:
  on a dense phone screen they always are. The default, near the 690–800 px a
  webtoon is drawn at, seldom does.
- **Greyed for pages read one at a time or in pairs**: each is whole in the
  window, so its width is the window's height's business.
- **`Ctrl` and the wheel** (`comicWheeled`, `comic_stream_width.dart`) change
  the width up to the window's, kept for the comic; past it they zoom, as they
  did, for as long as the comic is open. Where the window is narrower than the
  width kept, only the zoom moves, and a zoom on its way back rests at the
  window's width. A pinch is still only a zoom: on a touch screen it is how a
  detail is looked at, and it should not leave the column changed.
- **Adjusting and keeping** are apart: the slider and the wheel lay the comic
  out at every step (`ComicPaneState.adjustChoice`, `ComicLooks.preview`),
  and the width is written when the slider is let go or the wheel rests
  (`ComicChoiceKeeper`), and at once when the comic is closed before that.
- **The place kept** is what is at the top of the view (`_top`), which at the
  very end of the comic is not the place reported: the last page is the one
  being read there, even with the top on the page before it.
- **The decode follows once the width rests** (`ComicDecodeWidth`, 200 ms): a
  drag crosses several decode sizes, and each would decode every page in reach
  again and fetch a catalog's again. The pages keep the picture they have
  until the new one lands; a `frameBuilder` used to take it away.

Tests: `test/unit/comic_width_test.dart`, `test/widget/comic_width_test.dart`,
and the width's group in `test/widget/comic_look_sheet_test.dart`.

## Read from a catalog

A comic a catalog serves page by page (OPDS-PSE) reads in the same pane
without being downloaded: `ComicPane` holds a `ComicSource`, which the archive's
`ComicSession` and the catalog's `OnlineComic` both are; a page that does not
come says why in its place, with Retry. See [opds-streaming.md](opds-streaming.md).

## Later, maybe

- libarchive over FFI, if koni fails on real archives.
- Reading a costly archive's pages in the pass's order once they are
  cached, before the pass ends, for archives the pass takes long over.
