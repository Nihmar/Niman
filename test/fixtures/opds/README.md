# OPDS fixtures

Feeds for `test/unit/opds_*_test.dart` (#1519). They are stored byte for byte
(`test/fixtures/** -text`). Each file says below where it came from and how
faithful it is.

## Captured from the live servers (2026-12-11)

Fetched with a plain `GET` and kept as served; where a feed is long, only the
tail of its entries was cut, with every other line left as it was.

| File | Source |
| --- | --- |
| `gutenberg-root.xml` | `https://www.gutenberg.org/ebooks.opds/` (whole) |
| `gutenberg-search.xml` | `https://www.gutenberg.org/ebooks/search.opds/?query=dracula` (whole) |
| `gutenberg-popular.xml` | `https://www.gutenberg.org/ebooks/search.opds/?sort_order=downloads`, the first 5 of its 25 entries; the `rel="next"` link is the live one |
| `gutenberg-book.xml` | `https://www.gutenberg.org/ebooks/345.opds` (whole): the acquisition entries of one book |
| `standardebooks-opensearch.xml` | `https://standardebooks.org/opensearch` (whole) |

Project Gutenberg's feed advertises an OpenSearch description at
`/catalog/osd-books.xml` that answers 404 today, so there is no description
fixture for it. Its thumbnails are inline `data:` URIs.

## Standard Ebooks (reconstructed from source)

`https://standardebooks.org/feeds/opds` answers `401` with a Basic challenge
to anyone who is not a Patrons Circle member, so the feeds were rebuilt from
the site's own templates and generator
(`standardebooks/web`: `templates/OpdsNavigationFeed.php`,
`templates/OpdsAcquisitionFeed.php`, `templates/OpdsAcquisitionEntry.php`,
`scripts/generate-feeds`). The titles and descriptions are made up for two
real books; the structure, relations, media types and link order are the
templates'.

- `standardebooks-root.xml`
- `standardebooks-new-releases.xml`

## OPDS 2.0 (captured 2026-12-14)

Fetched with a plain `GET` (User-Agent `Niman`, no account). JSON is kept as
re-serialised with two-space indentation when something was cut (Python's
`json.dumps`, `ensure_ascii` off); nothing else was changed.

| File | Source |
| --- | --- |
| `readium-home.json` | `https://test.opds.io/2.0/home.json`, the Readium/OPDS test feed, **as served** (`Content-Type: application/json`) |
| `openlibrary-root.json` | `https://openlibrary.org/opds/` (served as `application/opds+json`; the address without the slash answers 308). Cut: navigation to 3 links, the facets to 2 groups of 4 links, the groups to 3 (the first to 3 navigation links, the others to 2 publications each, each with its subjects cut to 3 and its links to the first two) |
| `openlibrary-search.json` | `https://openlibrary.org/opds/search?query=dracula&mode=open_access&limit=3`. Cut: 2 of the 3 publications, subjects to 3, facets to 4 links |
| `openlibrary-work.json` | `https://openlibrary.org/opds/search?work=OL1844074W&edition=OL23172040M`, a publication document (`application/opds-publication+json`). Cut: subjects to 3 |
| `openlibrary-edition.json` | `https://openlibrary.org/opds/books/OL37044817M`, an edition's publication document, the one with a direct EPUB. Cut: subjects to 3 |
| `komga2-authentication.json` | `https://demo.komga.org/opds/v2/auth`, as served. The demo answers `401` for `/opds/v2/catalog` with this document as the body (`application/opds-authentication+json`), a `WWW-Authenticate: Basic` header and a `Link` header (`rel="http://opds-spec.org/auth/document"`) |

Open Library's publications carry no file of their own: the files are behind
the editions' publication documents (`rel="alternate"`).

### Reconstructed from Komga's source

`komga2-catalog.json` and `komga2-series.json` are written out by following
`gotson/komga` (`interfaces/api/opds/v2/Opds2Controller.kt` and its `dto`,
`interfaces/api/OpdsGenerator.kt`, `WebPubGenerator.kt`) to the letter: the
property order, the relations, the `self` link that is the Divina manifest of
a comic, the acquisition link with no `open-access`, the thumbnail with no
size, the `{?query}` search, a group whose publications are also in other
groups. The library content is invented and the host is `komga.example.org`.
They are as faithful as reading the code allows, not recordings.

## Public catalogs (captured 2026-12-14)

Fetched with a plain `GET` (User-Agent `Niman`); where a feed is long, only
the tail of its entries was cut and a `</feed>` put in its place. Behind
`test/unit/public_catalogs_test.dart` (Project Gutenberg's are the files at
the top).

| File | Source |
| --- | --- |
| `textos-root.xml` | `https://www.textos.info/catalogo.atom` (whole) |
| `textos-popular.xml` | `https://www.textos.info/populares.atom`, the first 3 of 50 entries |
| `textos-authors.xml` | `https://www.textos.info/autores.atom`, the first 4 entries |
| `textos-opensearch.xml` | `https://www.textos.info/opensearch.xml` (whole) |
| `textos-search.xml` | `https://www.textos.info/busqueda.atom&query=kafka`, the first 2 of 5 entries |
| `wolnelektury-root.xml` | `https://wolnelektury.pl/opds/` (whole) |
| `wolnelektury-books.xml` | `https://wolnelektury.pl/opds/kind/liryka/`, the first 3 of 1257 entries (the genre is one page of a megabyte) |
| `wolnelektury-opensearch.xml` | `http://wolnelektury.pl/static/opensearch.xml` (whole) |
| `wolnelektury-search.xml` | `https://wolnelektury.pl/opds/search/?q=dante` (whole) |
| `ebooksgratuits-root.xml` | `https://www.ebooksgratuits.com/opds/index.php`, the first 2 of 5 entries; the inline icons (`data:` URIs of 1.5 KB each) replaced by a tiny valid one |
| `ebooksgratuits-books.xml` | `https://www.ebooksgratuits.com/opds/feed.php`, the first 2 of 100 entries |
| `ebooksgratuits-opensearch.xml` | `https://www.ebooksgratuits.com/opds/opensearch.xml` (whole) |

Ebooks libres et gratuits is not in the list of public catalogs (its server
took 4 to 40 s for one request), but its feeds are the evidence of what the
parser had to read: doors with no `rel`, `published` for `updated`, inline
icons, `xmlns:opds="http://opds-spec.org/"`.

## Reconstructed from the servers' source, not captured live

These servers need a private instance, so each file was written out by
following the project's own code and templates on GitHub to the letter, with
invented library content. They are as faithful as reading the code allows,
not recordings: a real server may differ in details the code does not show
(whitespace, attribute order, the exact ids).

| Files | Built from |
| --- | --- |
| `calibre-root.xml`, `calibre-newest.xml` | `kovidgoyal/calibre`, `src/calibre/srv/opds.py` (the `LINK`/`NAVLINK` types, `NAVCATALOG_ENTRY`, `ACQUISITION_ENTRY`, `pagination_links`; ids are the SHA-1 of the href as the code does) |
| `calibre-web-index.xml`, `calibre-web-books.xml` | `janeczku/calibre-web`, `cps/templates/index.xml` and `feed.xml` rendered by hand; the MIME types are those `cps/__init__.py` registers |
| `kavita-root.xml`, `kavita-recently-added.xml`, `kavita-search-description.xml` | `Kareadita/Kavita`, `Kavita.Services/OpdsService.cs`, `Kavita.Server/Controllers/OPDSController.cs` and the `Kavita.Models/DTOs/OPDS` classes, as .NET's `XmlSerializer` writes them: no namespace on the children, hence the `xmlns=""` (that serializer detail is inferred, not seen) |
| `komga-catalog.xml`, `komga-all-series.xml`, `komga-series.xml`, `komga-search-description.xml` | `gotson/komga`, `interfaces/api/opds/v1/OpdsController.kt` and its `dto` classes; the file media types are the ones Komga stores (`application/zip` for a CBZ, a RAR type with a version parameter for a CBR) |
| `jellyfin-root.xml`, `jellyfin-alphabetical.xml`, `jellyfin-books.xml`, `jellyfin-search-description.xml` | `jellyfin/jellyfin-plugin-opds`, `Jellyfin.Plugin.Opds/Services/OpdsFeedProvider.cs` and its `Models`; the book media types come from Jellyfin's `MimeTypes`. `jellyfin-books.xml` keeps the plugin's own mislabelling: an acquisition feed whose `self` link says `kind=navigation` |

## Written by hand from the specification

`opds-spec-facets-and-drm.xml` is not from any server. It assembles the
examples of the OPDS 1.2 specification (facets with `opds:facetGroup`,
`opds:activeFacet` and `thr:count`; `opds:indirectAcquisition` with nested
types; `opds:price`; the acquisition relations) with the two DRM media types
the client must recognise (Adobe ADEPT and Readium LCP), and entries that
are not publications.
