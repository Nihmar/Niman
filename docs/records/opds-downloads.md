# OPDS downloads: a book into the library, where it came from, thumbnails (#1521)

Part of the Shelf work (#1518). This record is the engine under the catalog
browser's **Download**, **In the library** and thumbnails. It has no screen of
its own: the Shelf's catalog list and book page call it
(`lib/src/opds/download/`, `lib/src/opds/thumbnails/`). The reading of a
catalog is #1519, the list of catalogs and their secrets #1520
([opds-catalogs.md](opds-catalogs.md)).

## The owner's decisions (2026-12-11)

- **A downloaded book is a file of the library and syncs like any other.** The
  sync does not change; one more state file says where the file came from.
- **A folder of its own, one folder per author**:
  `Libri/Italo Svevo/Senilità.epub`. The folder is a library setting, named in
  the app's language when first set.
- **DRM-protected entries and formats Niman does not open are not
  downloaded.** The screen disables them; the engine refuses them too.

## Downloading

`BookDownloads.start(catalog:, entry:, acquisition:, defaultFolder:,
unknownAuthor:)` returns a `BookDownload` at once, whose work is on a
background isolate (`book_download_worker.dart`).

- **Streamed, never held whole.** `OpdsTransport.stream` hands back the headers
  and the body as a stream, under the rules `get` has: Basic after the
  challenge, redirects, the credentials only to the catalog's own origin (a
  redirect to another host, or an acquisition link on one, never carries the
  account), the one trusted certificate, the chunk timeout. The answer is asked
  for uncompressed, so an announced length is the length that arrives, and a
  body that falls short is a failure.
- **Hidden name, then renamed in.** The bytes go to
  `.<name>.niman-tmp-<micros>` in the book's folder (the name every atomic write
  of the library uses, which the indexer skips and a stale-file sweep removes),
  one chunk at a time with the stream paused during each write, so a slow disk
  holds the network back. When the body is whole the file is flushed and put in
  the library by `placeBookFile`, the same placement `addBookToLibrary` gives a
  copy: the same book, byte for byte, under one of the names the library would
  try is used as it is (`reused`), and a taken name gets the first free one
  (`Senilità_1.epub`). The watcher and the sync see one complete file.
- **Where.** `BookDestination.of`: the library's books folder, the first
  author's folder, the title as the name, the format's extension (`OpdsFormat
  .extension`). Names pass through `sanitizeName`, the library's one rule: no
  character a file system refuses, no trailing dot or space, no device name, a
  length a name can have. An entry with no author goes in the folder the caller
  names (`unknownAuthor`, in the app's language). The title's rule is
  `bookFileName`'s (`Book` when nothing usable is left); the extension is the
  acquisition's, so a PDF is a `.pdf` — `bookFileName` itself says `.epub` for
  anything that is not a comic.
- **The books folder** is `booksFolder` in `.niman/settings.json`, empty until a
  download names it: `BookDownloadFolder.resolve(defaultFolder)` keeps the word
  the caller brought (`Books`, `Libri`) the first time, and another device or
  language never renames it. It follows its folder when that is renamed, like
  the other folder settings.
- **Progress** is `BookDownload.progress`, a `ValueListenable<DownloadProgress>`
  (`received`, `total` when announced, `fraction`), sent at most ten times a
  second, with a last word for a connection that goes quiet. `BookDownloads` is
  a `ChangeNotifier` that tells when a download starts, advances or ends, and
  answers `activeFor(catalogId, entryId)`: the row asks it when it is drawn.
  Asking for an entry already being downloaded returns that download.
- **Cancel.** `BookDownload.cancel()` stops the transfer at once, even while the
  catalog is still answering; the isolate deletes the partial file and the
  folders it alone made (those left empty), and `result` throws
  `DownloadCancelled`. An isolate that does not answer in five seconds is
  killed and the partial file removed from outside.
- **Failures are typed, and leave nothing.** `result` throws an `OpdsFailure`:
  `OpdsAuthFailure` (`credentialsSent` tells a missing account from a refused
  one; a catalog whose password this device lacks fails before any request),
  `OpdsCertificateFailure`, `OpdsNotFound`, `OpdsNetworkFailure` (a server error
  has `status >= 500`; so does a connection cut short), `OpdsProtocolFailure`
  (a web page instead of a book, a book past the cap, a bad redirect) and the
  new `OpdsStorageFailure` (`diskFull`; also a folder that cannot be made).
- **A full disk** is told by the OS error numbers of the platform running
  (`disk_full.dart`): Windows 39 and 112, Linux and Android 28 and 122, Apple
  28 and 69. The same numbers mean other things elsewhere (39 is `ENOTEMPTY` on
  Linux, 122 `ERROR_INSUFFICIENT_BUFFER` on Windows), so one flat list would
  call a different error a full disk.
- **The size cap** is `maxBytes` of `BookDownloads`, 512 MiB by default: a
  larger announced length fails before a byte is written, and a larger body
  fails as it passes the cap.
- **Disposing** the registry cancels its downloads, and the notifications those
  downloads' ends would make are dropped, not sent to a notifier that is gone.

## Where a book came from: `.niman/books.json`

```json
{
  "Libri/Italo Svevo/Senilità.epub": {
    "catalog": "9f3a6c1d0b27e845",
    "entry": "urn:uuid:…",
    "url": "https://books.example.org/get/1.epub",
    "at": "2026-12-11T10:00:00.000Z"
  }
}
```

A library state file (`BookOrigins`, over `LibraryStateFile`): library path to
the catalog's id, the OPDS entry's id, the acquisition address and when. One
entry per file; a file taken again from another entry keeps the later origin and
any field a newer build added.

- **Synced**, as one of `libraryStateFiles`, and merged **book by book**
  (`mergeBooksJson`): a book one side added, moved away or dropped takes that
  side, and one both changed takes the later `at`. Two devices that download two
  books never conflict.
- **Follows the file.** `NoteRelocation` carries the entries of a file, or of
  every file under a folder, on a move or a rename, beside `reading.json`'s
  (a note is skipped without reading the file).
- **Dropped on delete**, as `reading.json`'s are (#367, #492): only a deletion
  the library observed drops an entry, since one the sync brought may be for a
  file that has not arrived yet. `LibraryState._onRemoved` calls
  `BookOrigins.removed` with the other two.
- `BookOrigins.changes` says when this app changed the file.

### The lookup a page of rows uses: `BookOriginIndex`

"Is this entry of this catalog in the library, and where" must be answerable
while a row is drawn, so the index is a **snapshot** read synchronously:
`find(catalogId, entryId)` / `pathOf(...)`. `refresh()` builds it on a
background isolate from `books.json` and a stat of each path it names — an entry
for a file that is not there (not arrived yet, gone) is not in it; an entry
taken twice answers with the later. It remakes itself on `BookOrigins.changes`
and, when given the sync's stream of locally written paths (`syncChanges`), when
the sync brings `books.json` or a book it names. It is a `ChangeNotifier`, told
only when the answer changed. Calls that come while it runs are served by one
more run, not one each. The first `refresh()` is what loads it (`isLoaded`).

## Thumbnails: `CatalogThumbnails`

`request(catalog, link)` returns a `ThumbnailRequest` (`bytes`, never throws,
null for none; `cancel()`), meant to be called as a row is drawn.

- A `data:` address (Project Gutenberg) is decoded where it stands: no network,
  no cache.
- Others are looked for in the `BoundedFolderCache` (`lib/src/core/`, #1526), and fetched with the catalog's
  account and trusted certificate (`accessOf`, `CatalogService.access`) when
  absent, then kept. Images over 4 MiB, web pages and XML are not taken.
- **At most four at once**, the last asked first (a row just drawn is on
  screen), a request cancelled before it began never goes out, and two asks for
  one address *of one account* share a fetch (see the key below). A failed
  address is left alone for two minutes.
- **The cache** is a folder of the device (`thumbnailCacheDirectory()`: the
  application's cache folder), never in a library and never synced. One file per
  address *and account*, named as the pages of a comic read online are
  (`CatalogCacheNames`, `lib/src/opds/catalog/`): the catalog's id hashed, the
  account's (its origin and user) hashed, then the SHA-256 of the address — the
  same key names the fetch and a remembered failure, so two catalogs with one
  address never share what one's account fetched, and a picture is never served
  to another account. Written to a hidden name and renamed in. Past
  64 MiB the **least recently used** go until it is down to 80%: a file's
  modification time is its last use, set when written and renewed by a read
  older than an hour, so a read is not a write each time. The folder's walk runs
  on a background isolate.

## How the app uses it (#1521, #1523)

The engine is the **library's**, not a screen's. `LibraryBooks`
(`lib/src/opds/library_books.dart`) holds the `BookDownloads`, the
`BookOriginIndex` and the `CatalogThumbnails` of the open library beside its
`CatalogService`; `OpenLibrarySettings` makes it when the settings are
attached and disposes it when they are detached (which cancels the downloads
and leaves no partial file), and `LibraryPreferences.books` hands it out. A
download therefore goes on when the user leaves the Shelf, closes a pushed
page, or the window changes between a phone's shape and a wide one.

- **Nothing on disk before it is used.** The registry, the index and the
  thumbnails are each made on their first ask; the index is not read until a
  row of a catalog asks (`refresh()`), and the cache folder is only looked up
  when the first thumbnail is asked for (a request made before it is found can
  still be cancelled, and then never goes out). Opening a library gains no
  work.
- **The index follows the sync** through the sync service's `localChanges`
  (library-relative paths). The sync is made after the settings, so it is
  handed over (`LibraryBooks.followSync`) and not asked for: an index made
  before, by a Shelf on screen while the library opens, hears it too.
- **A book that is in is told to the library's index**:
  `LibraryBooks.download` waits for the result and calls
  `LibrarySession.wrote(root:, files: [absolute path])` with the root captured
  at the start, so a library switched meanwhile is not told; the watcher alone
  does not see it on Android.
- **A failure is said, a cancel is not.** `LibraryBooks.failures` is a
  broadcast stream of `BookDownloadFailure` (the title, the typed failure, and
  a `retry` only for a network or server failure: a refused password, a
  certificate, a full disk or a book that is not there do not change by
  trying again). The app listens from its start (`DownloadNotices`) and shows
  a note wherever the user is, with the title and the reason in words and no
  address.
- **A changed account reaches the thumbnails.** `CatalogService.accountChanges`
  names the catalog whose address, user, password or trusted certificate was
  changed through the service, or that was removed; `LibraryBooks` listens and
  calls `CatalogThumbnails.forget`: the connection made with the old account
  goes, **and so do the catalog's pictures on the device** (`removeWithPrefix`
  by the catalog's part of the name) **and the failures remembered**, so a new
  password does not wait out the two minutes. A picture whose fetch began
  before the change is served but not written after it (an epoch per catalog,
  also guarding the connection made from an account read before the change).
  When the thumbnails were not made yet in this run, `LibraryBooks` drops the
  pictures an earlier run kept all the same. The next picture is fetched with
  the account of now. Nothing in the screens has to remember. Files named the
  old way (the address's hash alone) by a test build are not migrated: no
  release had the Shelf, and they age out of the least-recently-used cache.
- **One format for the row and the page**: `CatalogFormatList.preselected`
  (EPUB first, else the first format Niman opens).
- **The rows' reading of the engine** is `LibraryCatalogDownloads`
  (`ui/shelf/`): downloading, then in the library, else the entry's own state;
  every ask names the catalog, since an entry's id means something only inside
  its catalog.

## What was not done

- **A server error has no type of its own**: it is an `OpdsNetworkFailure` with
  a `status`, as the client already had it, so the probe's results did not
  change.
- **One path has one origin.** The same book (same bytes) downloaded from a
  second catalog is reused, and its entry is replaced by the later: the first
  catalog's row stops reading "In the library". Two origins on one path would be
  the answer if that proves to matter.
- **Resume** of an interrupted download is not done: the partial file is
  removed, and the book is downloaded again.
- Nothing here has been tried on a device or against a real catalog; the tests
  are against a loopback server.
