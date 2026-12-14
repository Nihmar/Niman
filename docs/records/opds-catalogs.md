# OPDS catalogs: where they live, and what the device keeps (#1520)

Part of the Shelf work (#1518). This record is the engine under the *Add
catalog* dialog: the list of a library's catalogs, the password that stays on
the device, the probe that tries an address, and the service that ties them
together. The Shelf tab, the dialog, the `LibraryFeature.catalogs` switch and
the strings come in the next phase; nothing here has a screen yet. The OPDS
client itself is #1519 (`lib/src/opds/`).

## The owner's decisions (2026-12-11)

- Catalogs **belong to the library**: the list — id, name, address, user name
  — is in `<library>/.niman/settings.json` and travels with the sync.
- The **password stays on the device**, in the OS secure storage, as the
  WebDAV password does. On another device the catalog is there and asks for
  its password the first time it is opened. A trusted self-signed certificate
  is per device too.

## The list: `catalogs` in `settings.json`

```json
"catalogs": {
  "9f3a6c1d0b27e845": {
    "name": "calibre-web",
    "url": "https://books.example.org/opds",
    "user": "reader"
  }
}
```

- An **object keyed by the catalog's id**, in the order they were added. The
  id is 64 random bits in hex, drawn once when the catalog is added
  (`newCatalogId`): two devices adding a catalog offline never mint the same
  one, and renaming it or moving it to another address keeps its secret.
- `user` is left out when empty. There is no password and no fingerprint in
  the file, ever. A library with no catalogs writes no `catalogs` key, so a
  file that never meets the feature stays byte for byte as it was.
- It is a library key, not a device key: it is not in
  `LibraryConfig.deviceKeys`.
- **Reading is tolerant.** An entry that is not an object, or has no `http(s)`
  address, is not listed — and is written back as it was, as are the fields of
  an entry that this build does not know. A hand-edited file or a newer build's
  loses nothing. A `catalogs` value that is not an object reads as none.
- **Why an object and not a list.** The sync merges `settings.json` key by key
  (`mergeSettingsJson`); a list under one key would be a conflict as soon as two
  devices each added a catalog. `catalogs` is therefore merged catalog by
  catalog, and inside one catalog field by field, over the base both sides
  last agreed on: a catalog added on each device is on both; a rename on one
  and a new address on the other both land; a field changed on both takes the
  newer file, as any key does; a side without the key is a side without
  catalogs.

## The device's secret

One entry per library and catalog in the OS secure storage, under the key

    opds.<normalized library path>.<catalog id>

with a JSON value:

```json
{"origin":"https://books.example.org","password":"…","fingerprint":"AB:CD:…"}
```

`password` and `fingerprint` (the certificate's SHA-256, as the sync's trust
flow writes it) are there only when there is one. **An empty password is a
password**: some catalogs (Standard Ebooks') ask for the account with the
e-mail as the user and the password left blank, so `"password": ""` is kept and
read back as given, and told apart from a secret with no `password`, which is
a device that holds none. Removing a catalog deletes
the entry. A catalog with no entry on this device — it came with the sync —
reads as *needs the password*; so does one with a user and no `password` in its
entry. One with `"password": ""` does not: its account is sent, empty, once
the catalog asks for it.

The storage handling is the sync's. `SecureSyncSecretStore` used to hold the
Android Keystore / Credential Manager / libsecret / Keychain calls and the
macOS fallback of #1244 (a build without the `keychain-access-groups`
entitlement answers `errSecMissingEntitlement`; the login keychain keeps the
entry instead). That code moved, unchanged, into `SecureKeyStore`
(`lib/src/core/secure_key_store.dart`), a store of strings by key; the sync's
store is now a thin wrapper with the same `sync.<path>` keys and the same log
lines, and `SecureCatalogSecretStore` is the second. The sync's own tests pass
unchanged.

**The origin is in the secret** on purpose. The list travels with the sync, so
the address of a catalog can be edited on another device — or by whoever
controls the sync server — and arrive here pointing at another host. A password
typed for `books.example.org` must not be sent to it. `CatalogService.access`
hands out the password and the certificate only when the secret's origin
(`scheme://host[:port]`) is the catalog's current one; otherwise the catalog
*needs the password* again, and `update` drops the old secret when a catalog
moves to another origin.

Nothing logs a password: the secret's and the credentials' `toString` leave it
out, and the log lines name the catalog's id only.

## The address a user types

`CatalogAddress.parse`:

- surrounding spaces go;
- **no scheme means `https://`** (`books.home/opds` is `https://books.home/opds`);
  a host with a port (`nas:8080/opds`) is not taken for a scheme. The address is
  **never downgraded** to `http://`: when the `https` try fails the result says
  so, and the user types `http://` if that is what the catalog speaks. An
  `http://` address is accepted and flagged (`isPlain`), for the dialog's
  warning that the password and the books travel unencrypted — it is never
  refused;
- scheme and host are lowercased, the path and the query are kept as typed (a
  Kavita key sits in the path), the fragment goes;
- refused, with a reason: nothing typed, a scheme other than `http`/`https`,
  a user name or password inside the address (they are asked apart), and what
  is no web address at all.

## The probe

`CatalogProbe.probe(address, user:, password:, trustedFingerprint:)` fetches
the root feed with `OpdsClient` and never throws; it answers a sealed
`CatalogProbeResult`:

| Result | When |
|--------|------|
| `CatalogFound` | an OPDS feed: its title (the default name), whether the account was needed, whether it is searchable |
| `CatalogNeedsCredentials` | 401/403 and no user and password were given |
| `CatalogCredentialsRefused` | the account given was refused |
| `CatalogUntrustedCertificate` | the device cannot verify the certificate: host and fingerprint to confirm |
| `CatalogNotOpds` | a web page, other XML, a status the client cannot take, a sign-in that is not Basic |
| `CatalogNotFound` | 404 or 410 |
| `CatalogUnreachable` | no connection, an unknown host, a timeout, a server error, a failed TLS handshake |
| `CatalogInvalidAddress` | the address is none (the reason is in the result) |

Every address that was tried carries `isPlain`. The feed is first asked for
**without** the account, so "the catalog asks for one" is known rather than
guessed, and a catalog that needs none never receives one; only after a
challenge are the user and password sent, to that origin only (the client's
rule).

## Public catalogs, ready to add (#1527)

`publicCatalogs` (`lib/src/ui/shelf/public_catalogs.dart`) is the list, as
data: one `PublicCatalog` per catalog (an id, its name, its address, the
languages of its books, and a function giving one line on what it holds in the
language of the app). **Adding or removing a catalog is one entry there, its
line in `ui/strings/` (all the language files) and its fixtures** in
`test/fixtures/opds/`, named in the one-line-per-catalog table of
`test/unit/public_catalogs_test.dart`, which fails for a catalog with none.

The *Add catalog* dialog shows them under its fields (not when editing), each
with **Add**. One tap runs the same probe as **Try** on the catalog's address
and, if it is found, closes the dialog with the result the typed address would
have given (the catalog's name, no user), so `CatalogService.add` and the
secrets are the ones every catalog goes through. The catalog is kept **at the
address the list gives**: the probe may have followed a 1.2 root to its OPDS 2.0
one (see [opds-2.md](opds-2.md)), and the dialog puts the vouched address back
(`CatalogFound.at`), so that it is still this catalog in the library. Which
catalog is which is `PublicCatalog.isIn`: the address it is kept at, or one the
entry vouches for in `alsoAt`, compared as `CatalogAddress` writes them,
**never the host**, because another catalog on the same server is another
catalog. A catalog typed by hand at that address, or brought by the sync, is the
same one. While it is tried the row
shows a spinner and the other **Add** buttons wait; a failure is the probe's
own words, under the list, and the dialog stays. A catalog is *in the library*
when `isIn` says so (one typed by hand that the probe moved to an OPDS 2.0
address the list does not vouch for is not recognised).

**A search of its own.** An entry may carry `search`, an OpenSearch template
kept beside its address. `OpdsClient` takes it as `fallbackSearch` and uses it
only when the catalog's own description does not answer as one: a 404, a page
that is no description, or a description with no template to use. A description
that works wins, and a network or account failure is told as it is.
`openCatalogFeeds` looks it up with `publicCatalogOf(catalog)`, so a catalog
added by hand, or one that was already in the library, has it too; nothing is
stored in the catalog.

What an entry has to be: free and DRM-free books, an EPUB offered straight, no
account. What was checked on 2026-12-14, walking the live feeds:

- **Project Gutenberg**: the root and *Popular* open, each book is a door to
  its own feed, and that feed offers its EPUBs straight. Its OpenSearch
  description (the only search it gives, `/catalog/osd-books.xml`) answers 404
  while `/ebooks/search.opds/?query=…` itself works, so the entry carries that as
  its `search` (above).
- **textos.info**: sections use `rel="http://opds-spec.org/subsection"`, which
  `OpdsEntryParser` did not take for a door (*Autores*, *Titulos* read as
  notes); it does now. Search is an OpenSearch description whose Atom template
  has `&query=` after a path with no `?`, which the template expands as
  written.
- **Wolne Lektury**: a genre is one page with every book (a megabyte, no
  paging); a book links both to its page (`subsection`) and to its EPUB, and is
  a book; the search template carries `{atom:author}` and friends, which are
  left out. Its thumbnails are one placeholder picture.
- **Ebooks libres et gratuits** (French) is **not offered**: its feeds are read
  without a problem (no relations on its doors, inline icons, `published` for
  `updated`, the older `xmlns:opds`), but its server took from 4 to 40 s to
  answer the same request (several tries), and the probe waits 15 s.
- **Standard Ebooks** answers 401 and wants a Patrons Circle account.

## The service

`CatalogService` (one per library, over the library's `LibraryConfigRepo` and a
`CatalogSecretStore`): `list`, `byId`, `probe`, `add(found, name:, password:)`,
`update(id, name:, url:, user:, password:, trustedFingerprint:)`, `remove(id)`
and `access(catalog)`, which gives `OpdsClient` its `credentials` and
`trustedFingerprint`, or says `needsPassword`.

**An empty password.** The dialog turns **a user with the password box left empty into an account
with an empty password** (never into "none"), which the probe sends only after
the catalog asks for one, as it does any account, and says *refused* if the
catalog does not take it. In **Edit** an empty box keeps the device's password
as long as the user is the same; when the user is changed, the old user's
password is not carried to the new one: an empty box is then an empty password,
which is what `update` stores (`password: ''` sets it, `null` leaves it, and a
changed user with `null` keeps none). The password dialog (a catalog that came
with the sync) accepts an empty answer, and keeps it. A secret is still for one
origin only.

`add` stores the secret before the list, so a catalog never shows up on this device without it, and takes the
secret back if the list cannot be written; `remove` takes the catalog out of
the list, then deletes the secret.
