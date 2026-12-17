# Reading a comic from a catalog, page by page (#1526)

Part of the Shelf work (#1518), phase 3. A catalog that speaks **OPDS-PSE**
(Page Streaming Extension: Kavita, Komga, Codex, LANraragi), or serves a
Readium manifest of pictures (OPDS 2.0), lets a comic be read without
downloading its file. This record is the engine under the book page's **Read
online**; the reader is the comic reader of [comic-reader.md](comic-reader.md),
the catalogs and the downloads are [opds-catalogs.md](opds-catalogs.md) and
[opds-downloads.md](opds-downloads.md).

## The owner's decisions (2026-12-11)

- **Later than the 1.2 client.** Until this, a comic is downloaded like a book.
- The place of a streamed comic is not a library file's, so it is **kept on
  the device**, as `outside_books.dart` keeps the books opened from outside a
  library, **keyed by catalog and entry**; a later download into the library
  **carries it over**.
- Every platform.

## The spec, checked (https://github.com/anansi-project/opds-pse)

- A link `rel="http://vaemendis.net/opds-pse/stream"` in the namespace
  `http://vaemendis.net/opds-pse/ns`, whose `href` has `{pageNumber}` and may
  have `{maxWidth}`; `pse:count` is the page count (1.0), `pse:lastRead` the
  last page read (1.1) and `pse:lastReadDate` (1.2).
- **`{pageNumber}` counts from 0; `lastRead` counts from 1.** The comic's own
  places count from 1, so `lastRead` is the page to open at, held to the
  comic's pages (`OnlinePages.resumePage`); 0, or none, is no place.
- The spec says the `type` must be an image type and `count` must be there.
  Servers write the prefix freely, and Kavita puts a `pse:count` on its file
  links as well, which are no stream. So: a stream link with no usable count
  (not a number, or under 1), or with no `{pageNumber}`, is no stream — the
  entry is read as if it had none (`opds_page_stream_parser.dart`).
- An entry with only a stream and no file is a publication
  (`OpdsEntryParser`: `kind` is `acquisition`, and it is no folder row).

## The source: one interface, two implementations

The reader used to hold a `ComicSession`, the isolate over an archive. What it
really uses is small, so it is `ComicSource` (`lib/src/comic/comic_source.dart`):
`id`, `pageCount`, `info`, `sizes` and `learnSize`, `page(index, {width})`,
`focus`, `isClosed`, `close`. The archive's `ComicSession` is unchanged in
behaviour; `OnlineComic` is the other. Ids come from one counter
(`nextComicSourceId`), since a decoded picture is keyed by source and page.

No widget asks what kind of source it holds. What a streamed comic lacks is
told as the outside-a-library comic is, by what `ComicPane` is given: no
`path` (so no *Open in default app* and no `Show`), no `positions` (so no link
to a page, no annotating, no marks), no `ocr`; each such button stays in its
place, greyed, or is left out where it was already optional. `ComicPane` takes
a `path`, or an `opener` and a `name`; `ComicBar` takes the same.

## `page(index, {width})`: what is asked of the server

`ComicPageImage` knows the real decode bound: the box in physical pixels
(`decodeBound`, in steps of 256, with the zoom's depth already in it), and
`pageDecodeSize` keeps the page inside it. It passes `fetchWidth` to the
source: the box's width, or, when its height binds the page first, the width
the page has at that height (from the page's *shape*, never from the size of a
picture fetched small, or a zoom would ask for the same small picture again),
held to what `maxPagePixels` keeps. `OnlineComic` rounds it up to the step
(so the neighbours of a page, asked the same box, share a key) and fills
`{maxWidth}` with it. Where the box does not bound a side, it asks for 16384,
the widest texture a device draws. A template without `{maxWidth}` is fetched
and kept as the server stores it.

## Fetching (`lib/src/opds/pages/`)

- **With the catalog's own account** through `OpdsTransport`, the one the feeds
  and downloads use: Basic after the challenge, the account to the catalog's
  origin only (a page on another host gets none), the one trusted
  certificate. `OnlineComics` keeps one transport per catalog the way it is
  opened now.
- **A few at a time** (`PageFetcher`, three), the page the reader is on first
  (`focus`, nearest the first of them), else the newest asked for. When the
  reader moves, what was asked for before, has not begun and is now more than
  6 pages behind or 10 ahead is **parked**: not fetched, not failed — whatever
  waits for it keeps waiting — and put back when the reader comes near. What
  has begun is left to end and is kept. A request made *after* the move is
  queued wherever it is: the pages grid asks far from the page being read.
- **Two asks for one page share one fetch** (same page, same width).
- **Neighbours** are prefetched by the views as they already were: the paged
  view precaches two views ahead and one back through the same provider, with
  the same box, so the second finds the first's fetch; the stream builds the
  pages within a screen and a half either side, which fetch as they are built.
- **What arrives must be a picture**: its head is read for its size
  (`pictureSizeOf`); a sign-in page served with 200 is an
  `OpdsProtocolFailure`, not kept, and not decoded. The size is learnt at
  once (`learnSize`), or comes from the manifest.
- **A manifest** (`OpdsPageManifest`, `application/divina+json`) is fetched
  with the same account and parsed off the UI isolate (`readPageManifest`):
  the `readingOrder`'s items with an address and no non-image `type`, relative
  addresses resolved against where the manifest came from, `width` and
  `height` when positive. Not JSON, or no page, is an `OpdsParseFailure`.
- **What was not done**: an in-flight request is not aborted — `OpdsTransport.get`
  has no handle to cancel — it ends and is kept, which costs at most three
  pages of bandwidth after a jump.

## The cache

`BoundedFolderCache` (`lib/src/core/`) is the thumbnails' bounded folder,
generalised: a name for its log lines, and `removeWithPrefix`. The pages have a
folder of their own, `opds-pages` in the application's cache folder, and a
bound of their own, 256 MiB; the thumbnails keep their 64 MiB. Never in a
library, never synced; the system may empty it.

The first two parts are `CatalogCacheNames`, shared with the thumbnails, which are named by the same catalog and account and then the address's hash (see [opds-downloads.md](opds-downloads.md)).

A file is `<catalog>.<account>.<entry>.<page>.<width>`: the catalog's id
hashed; its origin and user hashed; the entry's id and page count hashed; the
page; the width it was fetched at. So **one catalog's pages are never served to
another's, nor one account's to another's**, across restarts as well, since
nothing but the name says whose they are. A page kept at a width at least as
great serves a narrower ask (the decode brings it down). Which widths are
kept is learnt from the folder when the comic is opened (`OnlinePageStore.learn`,
a walk by prefix on an isolate, in `bounded_folder_cache_blocking.dart`) and
kept up to date by the run's reads and writes, so a comic reopened offline
after the window was resized or the phone turned finds its pages under another
width.

**A stand-in.** When a page cannot be had at the width asked — the network is
down, the account refused, any `OpdsFailure` — and some width of it is kept,
`OnlineComic` gives the widest kept (`standsIn` says so for that page and
width) instead of failing: the page on screen is not replaced by the failure box
because a zoom asked for more. Nothing kept means the failure, as before. The
reader must not keep the stand-in as the picture of the deeper size:
`ComicPageImage` evicts its key from the image cache when the source says the
picture stands in, so the next ask goes to the source again, and gets the
sharper one once the network is back (`test/widget/comic_page_image_test.dart`). `LibraryBooks` drops everything of a
catalog (`removeCatalog`, by the first part of the name) when
`CatalogService.accountChanges` names it — an edit of its address, user,
password or certificate, or its removal — and does it when the engine was not
made yet this run too, for pages an earlier run kept. A catalog removed by the
sync alone, from another device, is not announced; its pages are never served
and go with the least-recently-used.

**The account changing under an open comic** (`OnlineComics.forget`):

- Each catalog has a count of how many times its way in changed. A connection
  is made only from an account read under the current count (a read still
  pending when `forget` runs is asked again), so a transport made with the old
  account is never put back in the map; and a page whose fetch began under an
  older count is served but not kept, so nothing the old account fetched
  lands after `removeCatalog`. `CatalogThumbnails` has the same guard for its
  connections. (Forgetting force-closes the connections, so a fetch still on the
  wire fails and is asked for again; the guard covers the bytes already in
  hand.)
- A source is opened from a `Catalog` as it was then. When the catalog's
  address or user is no longer that — or the catalog is gone — `forget` closes
  the source, and a connection is not made for it either: a secret of now is
  never paired with the user of before. The screen closes with it
  (`OnlineComicScreen._check`, which reads the same change through
  `ShelfCatalogs`), so no "closed" error is shown.
- Only the password or the certificate changed: the same catalog and user, so
  reading on is right. The cache of the catalog is dropped, and what is fetched
  next is fetched with the account of now.

## Failures

A page's failure is an `OpdsFailure`, and `ComicPicture` shows it where the page
should be (`ComicPageFailure`): the words of `catalogFailureText` for a refused
account, one needed, a certificate to trust, a catalog that cannot be reached
or has no such page; `catalogPageNotPicture` for an answer that is no picture;
and **Retry**, which asks for that page alone (a new key for the `Image`, the
provider evicted). The box shrinks the text to fit half of a pair on a phone.
Any other failure is the broken-picture icon it was. A manifest that does not
come is said on the screen, in `catalogPagesNotListed` for a body that is no
manifest, with Retry. Nothing logs an address's path (a Kavita key sits in it):
logs say the page number or the failure's type.

## The place

Kept in `OutsideBooks` (`outside-books.json`: the place and the comic's own
choices) under `opds:<catalog id>:<first 32 hex of the SHA-256 of the entry's
id>` (`onlineComicKey`), which no `id:…` or `sha256:…` key can equal, and whose
length does not depend on the entry's id. With none kept, `OnlineComicPlaces`
answers the server's `lastRead` as the place; opening there is not reading, so
nothing is written until the reader moves.

**When the same entry is downloaded into the library**, `LibraryBooks`, on
success, calls `carryPlaceToLibrary`: the place and the choices go to
`reading.json` for the new file — **unless the library already has a place for
it** (then neither is touched; a choice the library has stays when only the
place is missing). `outside_book_add.dart`'s carry is the same function
without the rule (the file was just copied in). This works with the reader
closed (the device's file is read then), and with it open: `OnlineComicPlaces`
also writes the library's `reading.json` once the entry is a file of it
(`BookOriginIndex.pathOf`), so the open reader keeps both in step from its
next move. What the reader had not yet written (under a second) lands in both
a moment later.

## The screen (`lib/src/ui/shelf/online_comic_screen.dart`)

`ShelfView` pushes it through `ShelfRoutes`, so opening a book of the library
takes it away with the Shelf's other pages (`removeRoute`, which disposes the
pane: it flushes its place and closes its source). It is over the shell on
every platform, with the outside screen's frame, shared now
(`ReaderScreenFrame`: the bar — the app's slim one where it draws its own, an
app bar elsewhere —, the device's looks put over the library's, full screen
for the window, and Back leaving full screen first), and the device's comic
look (`OutsideComicLook`). The screen watches the library through
`ShelfCatalogs`: when it closes or another opens (the engine it read with is
not the library's), the catalog is removed or its address or user changes, or
the feature is switched off, the screen goes; it never reads on with a disposed
engine. A new password or certificate does not close it.

**Read online** is on the book's page beside **Download** for an entry with a
page stream; an entry with a stream and no file Niman opens is shown as
readable (`CatalogOnlineOnly`: a **Read online** button on its row; its page
has no list of formats and no Download), not as *No format that Niman can
open*. An entry already in the library keeps **Open**.

## What was not done

- Nothing was tried on a device or against a real Kavita or Komga: the tests
  are against a loopback server that serves PNGs.
- The server's reading progress is not written back (`pse:lastRead` is read
  only); Kavita and Komga each have their own call for it.
- OCR is not offered on a streamed page, though the bytes are there: it is one
  of the controls a comic with no library goes without, by the owner's brief.
- Pages are fetched whole, in order of need; no resumable or ranged requests.
