# The covers of the library's books (#1522)

Part of the Shelf work (#1518), phase 3. The covers of the EPUBs, PDFs and
comics of the library are made on the device, kept in a cache, and drawn
wherever a book is: first the Reading row of the Shelf, later its grid.

## What a cover is

- **EPUB**: the package's cover item (EPUB 3 `cover-image`, or EPUB 2's
  `<meta name="cover">`). When it is none, or no picture the engine decodes,
  the first picture of the first document of the spine, but only when that
  document is small (256 KiB): a cover page is a few lines of markup, and
  nothing else is worth opening a book's text for. Otherwise the book has no
  cover. A cover can be written into the book from its page
  ([EPUB reader](epub-reader.md#setting-a-books-cover)).
- **Comic**: the page `ComicInfo.xml` marks `FrontCover`, else page 1.
- **PDF**: page 1, rendered by pdfium at the size it needs, on white, as
  pdfrx *background work* so the pages a reader has on screen go first. The
  document is closed on every path.
- Every picture is checked in its header before anything is decoded: a
  picture that declares more than 50 million pixels, or a side over 32768, is
  refused (a PNG header of 30000 by 30000 is a few bytes and gigabytes of
  pixels). The engine's codecs then decode it straight to its kept size, off
  the UI thread, so the full picture is never held.
- **Kept as** a JPEG at quality 85, 480 high at most and 640 wide at most,
  never scaled up (a PDF page, being vector, is), a transparent picture laid
  on white; encoded on an isolate. One size serves a grid tile and a row.

## Where, and under what

- `shelf-covers` in the application's cache folder: on the device, outside
  every library, never synced, which the system may empty. A
  `BoundedFolderCache` of 128 MiB, looked up and made on first use.
- The key is the book's **fingerprint** (`f1-<sha256>`), so a renamed or moved
  book keeps its cover and an edited one gets a new one. A book whose file was
  never read has none yet: it is keyed by a hash of its path, size and
  modification time (`p1-<sha256>`), in a namespace of its own. The `1` is the
  format of the cover (its size, its quality): a change makes new covers.
- A book gets its fingerprint some time after its cover was made (the queue
  reads the file), and loses it at once when the file changes. A fingerprinted
  book whose key is missing is looked for under the key of its file as it is
  now (the empty "none" too) and, when found, kept under the fingerprint and
  answered without opening the book. A cover that waits to be made for a path
  is joined by the request that arrives for it with a fingerprint, and ends up
  under that key. One that is being made is not: it may be of the file as it
  was, and what is found there would stay under the new fingerprint. The
  request waits for it to end, then looks as above.
  On screen the old picture stays until the new request answers.
- A book with **no cover** is an empty file under its key, so its file is not
  opened at every scroll. A failure that may pass (the file busy, an I/O
  error, pdfium not started) is *not* kept: the book is left alone for 30
  seconds and asked again.

## Making them (`BookCovers`)

The rules below are `CoverQueue`'s (`shelf/covers/cover_queue.dart`), which
the attachment manager's thumbnails share ([attachments](attachments.md)).
`BookCovers` says what is a book's own: its fingerprint, its maker, and which
files are slow. Each has its folder in the cache, so neither pushes the other's
pictures out; `coverFormat` is common to both.

- A cover kept is read first, and the file is not opened.
- At most two are made at a time, and a comic in a RAR or a 7z (`.cbr`,
  `.cb7`), which is read from its start, alone. The request made last goes
  first, since the tile just drawn is the one on screen; a request cancelled
  before it began is never made; two requests for one book share the work.
- The file is held in `FileHolds` while it is read. A rename or a delete waits
  for the read in hand to end and close the file, and the cover is made again
  once it is given back. **The reading isolate is never killed**: a file handle
  of a killed isolate is not closed, and on Windows the file stays held (tried:
  a `kill` and the file was still not deletable a second later).
- `close()` ends everything: the requests answer null and nothing is written
  after.

## On screen

`BookCover` draws a `ShelfBook` at a height, in a place of 0.7 of it wide that
is the same size before, while and after the picture comes. It asks for the
cover when first drawn and gives it up when it leaves; the picture is decoded
at the size it is drawn. Until it comes, or when there is none, a tile stands
in for it: the title (and the author when there is room) on a tint of the
theme taken from the title, or, below 56 px, where a title does not fit, the
icon of the book's kind. The cover is decorative beside a visible title and
labelled with it where it stands alone.
