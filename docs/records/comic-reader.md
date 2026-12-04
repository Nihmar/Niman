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
  Closing the comic kills the isolate.
- `comic_cache.dart` / `comic_manifest.dart` — a folder per comic in the
  app's cache, named by the comic's path, size and modification time: the
  manifest (names, sizes, what the hints need), so a second opening needs
  no pass, and for a costly archive its pages. Pruned as the EPUB pictures
  are, with their helpers: the least recently used past 1 GiB or 100
  comics, never the one open.
- `comic_key.dart` — a comic outside any library is known by a `sha256:`
  of its pages' paths, sizes and CRCs: never the file's bytes, which can
  be 500 MB.

## Where the reader was left

A comic's place is a `PdfLocation`: the page, 1-based, and for the stream
how far down the page the view's top is. It is kept like a PDF's — in
`.niman/reading.json` for a comic of a library, synced; in `OutsideBooks`
on the device for one from outside, by its key — and the comic's own
choices are kept beside it, under a `comic` key of the entry, carried
through a write and merged by the sync as a book's `language` is
(`lib/src/sync/state_merge.dart`).

## The look, the comic's hints, and the choice per comic

- **`ComicLook`** (`comic_look.dart`), per library and device like the
  books' look: theme, brightness, mode (`pages` / `stream`), axis
  (`horizontal` / `vertical`), direction (`leftToRight` / `rightToLeft`),
  spreads (`never` / `wide` / `always`), the cover alone, the clock and the
  battery in full screen. Published to `ComicLooks` as the books' look is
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
- **The stream**: a lazy list of every page at the note column's width,
  each page's height from its size (unknown: the last known ratio, else
  2:3), the page in view kept in place when a size above it arrives.
- **The progress line** is the scrubber: `Page 12 of 48 · 25%`, filled
  from the right when reading right to left, a tap or drag on it going to
  that page. The **pages grid** shows small thumbnails, the current page
  outlined.
- A pinch over a comic is the comic's, not the note text's
  (`shell_note_panes.dart`), as over a book.

## Later, maybe

- libarchive over FFI, if koni fails on real archives.
- Reading a costly archive's pages in the pass's order once they are
  cached, before the pass ends, for archives the pass takes long over.
