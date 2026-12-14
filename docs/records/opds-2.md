# OPDS 2.0: JSON feeds behind the model the Atom parser fills (#1525)

Part of the Shelf work (#1518), phase 3. The client of #1519 read OPDS 1.2
(Atom). This record is what it does for OPDS 2.0, the Readium JSON catalogs
(`application/opds+json`): the browsing screens, the downloads and the
password, trust and sync flows are unchanged, because a 2.0 feed is read into
the same `OpdsFeed`, `OpdsEntry`, `OpdsLink`, `OpdsAcquisition`,
`OpdsFacetGroup` and `OpdsSearchTemplate`.

## Which parser

`OpdsFeedParser.parse` looks at the answer, not at its `Content-Type`:
servers send OPDS 2.0 as `application/json`, and an Atom feed as `text/xml`.
A body whose first character (after a BOM and white space) is `{` is JSON;
anything else is read as XML as before. The type only tells a single
publication from a feed (`application/opds-publication+json`), and a web page
(`text/html`) is still refused by the client before anything is parsed. A body
that is neither a feed nor a publication (a JSON list, an authentication
document, `{"error": …}`) is an `OpdsParseFailure`.

The `Accept` header asks for `application/opds+json` first, then Atom, then
anything: a server that negotiates serves 2.0.

The JSON is read on the same background isolate as the Atom (`Isolate.run`).
What is shared with 1.2 is in one place: `OpdsAcquisitionParser.fromLink`
(format, DRM, indirect types; the XML entry point collects the
`opds:indirectAcquisition` elements and calls it), `OpdsFeedLinks.rel` (next,
previous, first, last, start, up), `OpdsLink.hasRel`, `parseOpdsDate` and the
plain-text reader of descriptions.

## What a document becomes

| OPDS 2.0 | Model |
|---|---|
| `metadata.title`, `subtitle` (and Komga's `subTitle`), `modified`, `numberOfItems`, `itemsPerPage`, `currentPage` | feed title, subtitle, `updated`, `totalResults`, `itemsPerPage`, `startIndex` (first entry of the page) |
| links `next`, `previous`, `first`, `last`, `start`, `up` | the same fields |
| link `search`, `templated`, with `query` (or `searchTerms`) | `searchTemplate`, RFC 6570 |
| link `search` to an OpenSearch description | `searchDescription` |
| `navigation` link | a navigation entry (title, address; its id is the address) |
| `groups` | flattened, below |
| `publications` | acquisition entries |
| `facets` | `OpdsFacetGroup`s; a facet is active when its link has `rel` `self`, or `properties.active` (Open Library) |

The three collections come **in the order the document lists them** (JSON
objects keep their order): Komga writes `navigation`, then `groups`, then
`publications`.

**Groups are flattened** in the feed's order: a group with a `self` link
gives a navigation entry named as the group (its title, its description as the
summary), followed by its `navigation` and its `publications`. A group with no
`self` link adds its entries and no header (nothing can be opened there).

**One publication, once.** The same publication in two groups (Komga's
*Keep Reading*, *On Deck* and *Latest Books* do list the same books) is listed
once, at its first place. The list's keys, the selection and `books.json` are
all by entry id, so two entries with one id would be two rows with one key and
one selection. The group's row stays, with the books it lists for the first
time. Navigation links are never merged: two links to one address (the Readium
test feed has six links to its own home) are two rows, and the id of the later
ones takes `#2`, `#3`… after the address.

### A publication

- **id**: `metadata.identifier`, else its `self` link, else its first
  acquisition link, and only then its title. It is what `books.json` keeps to
  say a book is in the library, so it is the most stable thing the server
  gives.
- **title** is a string or a map of languages (English, else the first);
  **author** is a string, an object with a `name`, or a list of them;
  **language** and **publisher** likewise (the first is kept); **subject**
  gives the categories; **description** is plain text or HTML and becomes
  plain text; `published` and `modified` are dates, and what is not one is
  nothing. A value of another shape is nothing, never an error.
- **cover and thumbnail** from `images`: a picture that says it is a thumbnail
  (`http://opds-spec.org/image/thumbnail`, `thumbnail`) is the thumbnail; the
  cover is the largest picture (of those that say `cover`, if any do); with no
  explicit thumbnail, the smallest picture is one when it is smaller than the
  cover. Two pictures of one size (Open Library) are a cover alone.
- **acquisitions**: the links whose `rel` (a string, or one of a list) is an
  acquisition relation, with `properties.indirectAcquisition` flattened as in
  1.2 and DRM recognised the same way (`+lcp`, ADEPT). A server that says the
  file is behind the link and gives the link's own type (Open Library's EPUB
  does) has said nothing behind it, so the link is direct. A templated
  acquisition link is none.
- **`pageStream`** (#1526): a link whose type is `application/divina+json`,
  whatever its `rel` (Komga's `self` is one), is the Readium manifest of the
  pictures: `OpdsPageManifest(url)`. A publication that conforms to the Divina
  profile, or whose reading order is only pictures, is the manifest itself:
  its `self` link, else the address it was read from. Such a link is no
  acquisition (it is not a file). Fetching the manifest is the reader's. An
  entry that has a manifest and no file is still a publication.
- A publication has no navigation link: a `related` feed is not what a tap on
  a book opens. One with no file and no manifest (Open Library lists a work,
  and the files are behind its editions' own publication documents) is an
  entry of kind `other`: listed, with its page, offering nothing.

### A single publication

A document that is one publication (`application/opds-publication+json`, or
one with `images`, a reading order or an acquisition link and no collection of
entries) reads as a feed of one entry, as an Atom `<entry>` does.

## Templated links: RFC 6570

OPDS 2.0 writes its search as `/search{?query,title}`; OpenSearch writes
`{searchTerms}` and `{startPage?}`. `OpdsSearchTemplate` has a `syntax`
(`openSearch`, the default, or `uriTemplate`); `OpdsUriTemplate` expands levels
1 to 3 of RFC 6570 (`{x}`, `{+x}`, `{#x}`, `{.x}`, `{/x}`, `{;x}`, `{?x}`,
`{&x}`, lists, the `*` and `:n` modifiers read and ignored). The only values
are the search terms, given to `query` and to `searchTerms`; every other
variable has none and is left out with the punctuation that introduced it
(`{?query,limit}` is `?query=…`; a `{&x}` with no value is nothing). A
template with no place for the terms is not a search.

## Authentication documents

A server answering 401 may say how to sign in with an *authentication
document* (`application/opds-authentication+json`, or the older
`application/vnd.opds.authentication.v1.0+json`), with or without a
`WWW-Authenticate` header. Komga sends both; the specification lets a server
send the document alone. `OpdsTransport` reads what a 401 says
(`OpdsChallenge`):

- the document is the body, when its type says so (a body is read up to
  64 KiB);
- else a link to one is followed: a `Link` header, or a `links` entry of a
  JSON body, whose `rel` is `http://opds-spec.org/auth/document`, **on the
  catalog's own origin only**, fetched **without** the account;
- the client answers with **Basic** when the header says Basic, or the
  document offers `http://opds-spec.org/auth/basic`. The rules for the
  account are the 1.2 ones: only to the catalog's own origin, never after a
  step down from https to http, and once per address;
- a document that offers no Basic (OAuth only) and a 401 with no Basic header
  is an `OpdsAuthFailure` with `unsupportedSignIn`: an account is of no use, so
  the probe does not ask for one (it would only be refused) and says, as it
  does for a sign-in that is not Basic, *the catalog asks for a sign-in this app
  does not speak* (`CatalogNotOpds`). Browsing and downloading say the same
  through `catalogFailureText`. A 401 that says nothing about how to sign in
  is as before: it asks for an account;
- `catalogTitle` is the document's `title`. When a catalog asks for an
  account the probe hands it back (`CatalogNeedsCredentials.title`) and the
  dialog fills the name box with it, if it is empty or was filled by the app.

No address with a path and no credential is logged or put in a message: they
name the host only.

## Preferring 2.0

When a catalog offers both, the 2.0 one is added. The probe reads the root as
typed; when that root links to the same catalog with a link of type
`application/opds+json` and `rel` `alternate` (or `self`), on the same origin,
at another address, it reads that address (with the account that opened the
first, if one was needed) and, if it answers as a feed, **the catalog found is
that one**: its address and its title. If it does not answer, the one typed
stays. **Nothing is guessed**: Komga serves 1.2 at `/opds/v1.2/catalog` and 2.0
at `/opds/v2/catalog` with no link between them, so the user types the 2.0
address (said in [shelf.md](../user/shelf.md)). A catalog already in the list
is never moved.

## Fixtures and what was seen

The real answers are in `test/fixtures/opds/` (see its README): the Readium
test feed, Open Library's root, a search, a work and an edition, and Komga's
authentication document. Komga's feeds are rebuilt from its source. What the
real servers showed, and the parser was made to read:

- Open Library's groups have a `self` link whose `rel` is a list
  (`["self", "http://opds-spec.org/sort/popular"]`), and its facets mark the
  active one with `rel: ["self", …]` and `properties.active`;
- its descriptions are HTML, its authors objects with links, its subjects
  objects;
- its EPUB links carry an `indirectAcquisition` of their own type;
- its works have no file: the files are behind editions' publication documents
  (not followed);
- Komga's demo answers 401 with the document and a Basic challenge, and a
  `Link` header to the document;
- the Readium test feed links six times to its own home, under six names.
