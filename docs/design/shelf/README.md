# Shelf and OPDS catalogs — the screens, and the decisions

The mockups the Shelf (#1518) was agreed against (2026-12-11), before any
code: five desktop screens, three tablet screens and three phone screens, in
`html/`. They are drawn to look like Niman, in a light palette close to the
Day palette of `lib/src/ui/theme/niman.dart`, with the Italian strings. Where
a mockup and the app disagree, the app is what ships. The tablet screens
follow direction A of [the tablet design](../tablet/README.md).

| Screen | Desktop | Tablet | Phone |
|---|---|---|---|
| The library's books: the **In the library / Catalogs** column, the **Reading** row, the grid of covers with kind badge, stars and progress, and the filters | [Desktop-1-Shelf](html/Desktop-1-Shelf.html) | [Tablet-1-Shelf](html/Tablet-1-Shelf.html) (landscape), [Tablet-3-Portrait](html/Tablet-3-Portrait.html) (portrait: no column, a **Catalogs** button) | [Phone-1-Shelf](html/Phone-1-Shelf.html) |
| A catalog's acquisition feed: breadcrumb, search, the server's facets, and each row's state (In the library, Download, Downloading, Protected by DRM), the next page loading | [Desktop-2-Catalog](html/Desktop-2-Catalog.html) | [Tablet-2-Catalog](html/Tablet-2-Catalog.html) (the book's page beside the list) | — |
| A catalog book's page: the format chosen (one Niman cannot open, disabled), **Download into the library**, where it goes | [Desktop-3-Book](html/Desktop-3-Book.html) | (in Tablet-2) | [Phone-2-Book](html/Phone-2-Book.html) |
| Adding a catalog: try the address, the name, user and password, the `http://` warning, the public catalogs | [Desktop-4-AddCatalog](html/Desktop-4-AddCatalog.html) | — | — |
| A library book's page: origin, read state with **Mark as unread**, the stars, the review, the highlights | [Desktop-5-LocalBook](html/Desktop-5-LocalBook.html) | — | [Phone-3-LocalBook](html/Phone-3-LocalBook.html) |

## Decided with the owner

- **A downloaded book is a file of the library and syncs like any other.**
  The sync does not change. A new library state file, `.niman/books.json`,
  keeps only where a file came from: the catalog, the OPDS entry and its
  acquisition URL. That is how a catalog row reads "In the library" and how a
  tile says which catalog its book came from.
- **Downloads go to a folder the library names**, `Libri/` / `Books/` by
  default, with **one folder per author**: `Libri/Italo Svevo/Senilità.epub`.
- **The Shelf lists every EPUB, PDF and comic of the library**, not only
  those that came from a catalog.
- **Catalogs belong to the library; passwords belong to the device.** The
  list (name, address, user) is in `.niman/settings.json` and travels with
  the sync. The password is in the OS secure storage, as the WebDAV
  password is, and another device asks for it once.
- **`http://` is allowed everywhere and warned about.** `dart:io` is not
  bound by the Android and iOS cleartext policies, and the WebDAV sync
  already relies on that. A self-signed certificate is trusted the way the
  sync trusts one: that certificate, that server, this device.
- **DRM-protected entries are shown, not downloadable**, and say why.
- **Features:** the tab follows `LibraryFeature.readers`. A new child,
  `LibraryFeature.catalogs`, turns off the network part and leaves the
  library's books.
- **The name is "Scaffale" / "Shelf".** "Books" would leave out the PDFs and
  comics it holds. "Lettura" is already the note's Edit | Read mode and the
  comic reader's mode. "Library" is the notes collection's. Inside the tab,
  the library's own files are **In the library**, beside **Catalogs**.
- **Its place is after Home and before Study, hidden until useful**, as Study
  is: it is offered when the library first has a book or a catalog is added.
- **Rating, review and read state are local, in the companion note** (#284),
  the note that already holds the file's annotations and highlights:
  - `rating:` is whole stars from 1 to 5, and tapping the chosen star clears
    it;
  - `finished:` is the day it was read;
  - the review is the body's first block, before the first annotation.

  **Read** means `finished:` is set. Reaching the end sets it, and so does
  **Mark as read**. **Mark as unread** clears it.
- **A tap on a book of the grid opens its page** (2026-12-15), as a catalog's
  does, and the page opens the reader. The Reading row opens the reader at
  once, with a button for the page. #1523 had the grid open the reader.
- **The filters:** kind; read state (Reading, Unread, Read); rating (rated,
  unrated, at least N stars); with a review; with highlights or annotations;
  catalog of origin or added by hand; author; series. Each one is an indexed
  query, never a read of the book files.
- **OPDS 1.2 first.** It covers Calibre, Calibre-Web, Kavita, Komga and the
  Jellyfin plugin, which marks its acquisition feeds `kind=navigation`, so an
  entry is judged by its links. OPDS 2.0, OPDS-PSE (streamed comic pages)
  and the public catalogs come in phase 3. Until then a comic is downloaded
  as its archive.
- **Out of scope:** sending reading progress back to a server. OPDS has no
  standard for it.

## The pieces

| Phase | Issue |
|---|---|
| 1 | #1519 OPDS 1.2 client · #1520 catalogs and credentials · #1524 rating, review, read state |
| 2, after the search index bump (#1507–#1509) | #1522 book metadata in the index, covers · #1523 the Shelf destination · #1521 browse, book page, download |
| 3 | #1525 OPDS 2.0 · #1526 OPDS-PSE · #1527 public catalogs |
