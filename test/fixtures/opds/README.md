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
