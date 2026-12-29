# A dedicated sync server: evaluation

**Status: backlog.** There is no plan to implement any of this at the moment:
no issue, no phase, no date. This record keeps an evaluation (2026-12-22, on
0.5.1) for whoever takes the subject up again. The recommendation below is a
proposal, not a decision, and the questions at the end are open.

**Overtaken in part, 2026-12-29.** The requirements changed: several users,
shared libraries, edits at the same time, end-to-end encryption. The design for
those is [shared-sync-server.md](shared-sync-server.md), which says which of the
conclusions here still hold. What follows is still the answer for one person
without encryption.

The question was whether Niman should have a sync server of its own, beside
the WebDAV sync of [sync.md](sync.md) and not in its place. Nothing was
installed or timed: the timings are those of the issues cited, and what is
said of other products comes from their documentation and repositories as they
stood that day.

## In short

- **Proposed, if it is ever done:** a small self-hosted server in Dart that
  speaks WebDAV and adds a change feed and a "something changed" signal. The
  app keeps one sync engine, and plain WebDAV servers go on working.
- **The first step** would be a prototype that needs no change in the app. It
  is what says whether the rest is worth building.
- **Some of the cost was the client's**, and was fixed without any server
  (2026-12-29): what is left to gain is smaller than it was.

## What the sync costs today

### Only a server can fix it

| Cost | Where it shows |
|---|---|
| Finding the remote changes lists every folder, unless the server has collection ETags that change with the subtree (#1492). An OpenMediaVault server took 2.5–3.7 s for 13 folders | `SyncScanner.scanRemote`, #1107 |
| No push: a remote change waits for the periodic run, a minute by default, with the app open | `SyncScheduler` |
| Without `If-Match` the client looks before it writes. That narrows the window in which another device's write is lost, and cannot close it | `SyncSides.remoteUnchangedSince` |
| An upload is two requests, three without `If-Match`, unless the server's answer to it carries the ETag it lists | `SyncSides.uploadAndRecord` |
| No atomic change over several files: a rename, the links it rewrites and the settings travel apart | `SyncStepRunner` |
| Whole files, no resume, and the server's limit on a body | #617 reports the limit; it does not lift it |
| The history stays on the device that wrote it | [sync.md](sync.md), "What syncs" |

### The client can fix it, for every server

Done on 2026-12-29, each only where the probe finds that the server can; the
numbers are in [sync.md](sync.md), "Tests":

- **Folders are listed four at a time**, not one. It stays one request a
  folder.
- **A folder renamed here** is one `MOVE` of the folder, not one a file.
- **An upload** is one request where the server answers it with the ETag.
- **The server's checksum** tells the files both sides already hold. It has to
  be a SHA-1 the server kept from the upload or computed itself; without it
  they are still downloaded.
- **A quick run** reads the rows of what changed only.

Still open:

- **The local side of a full run** walks the whole library and loads every
  `sync_items` row. At a million notes that counts, and **no server helps with
  it**.

## The options

- **A. WebDAV only**, with the client improved as above.
- **B. An existing product**: OpenCloud or Nextcloud.
- **C. A server of our own with a protocol of its own.**
- **D. A server of our own that speaks WebDAV, plus extensions.** Proposed.

| | A | B | C | D |
|---|---|---|---|---|
| Change feed | no | not for files | yes | yes |
| Push | no | yes | yes | yes |
| Transfers | whole files | chunked | to design | whole files, resumable later |
| Safe writes | the server's | `If-Match` | to design | `If-Match`, a batch commit later |
| Conflicts | merged by the app | merged by the app | merged by the app | merged by the app |
| History on the server | no | yes | to write | later |
| Accounts | the server's | full users, app tokens | tokens | one token a device |
| End-to-end encryption | possible, in the app | none that suits us | possible | possible, at the price of the plain files |
| Plain files on the server | yes | yes | our choice | yes |
| Installed as | already there | usually Docker | a container | a container |
| Updated by | the server's owner | the product's releases | a new image | a new image |
| Backup | the folder | the folder and the server's data | depends on the format | the folder |
| Work in the app | little | little, per product | a second engine | one capability at a time |
| Upkeep | least | following someone else's changes | most | releases and security fixes |

**A helper beside an existing WebDAV server** would watch the folder and
publish the changes. It is half of D: it gives the feed, the signal and the
hashes, not safe writes, and a destination would need two addresses.

**Delta transfer** gains little on notes: the block sizes in use (128 KiB at
least in [Syncthing](https://docs.syncthing.net/specs/bep-v1.html)) are larger
than most of them. Resuming a large attachment is worth more.

### Existing products

| Product | For | Against |
|---|---|---|
| **OpenCloud** | The closest: Go, [no database](https://docs.opencloud.eu/docs/admin/getting-started/requirements), [plain files](https://github.com/opencloud-eu/docs/blob/main/docs/admin/configuration/storage/posixfs.md), server-sent events, `If-Match` | Young; an [open report of a mass deletion](https://github.com/opencloud-eu/opencloud/issues/2574), its cause not confirmed |
| **Nextcloud** | Mature, with the collection ETags Niman already uses | [No sync token on files](https://github.com/nextcloud/server/issues/22584); [push needs Redis](https://github.com/nextcloud/notify_push) |
| **Syncthing** | Complete, plain files, usable today through the *Local folder* destination (#1493) | Embedded, it is a Go engine and a second index in every app; on iOS a sync [may take 24 hours to start](https://mobiussync.com/faq/) |
| **CouchDB with LiveSync** | A change feed, encryption | [A format declared not stable](https://github.com/vrtmrz/obsidian-livesync/blob/main/docs/datastructure.md), no plain files |
| **Joplin Server** | A delta API, encryption | [A personal, non-commercial licence](https://github.com/laurent22/joplin/blob/dev/packages/server/LICENSE.md), items of its own |
| **Seafile** | History, push | MariaDB and Redis, [100,000 files a library](https://manual.seafile.com/latest/config/seafile-conf/) unless raised, no plain files |
| **S3 storage** | Simple to run | Storage, not sync; [MinIO is archived](https://github.com/minio/minio), [Garage has no conditional writes](https://git.deuxfleurs.fr/Deuxfleurs/garage/issues/1052) |
| **Git** | The whole history, plain files | No push; [every phone carries the full history](https://github.com/libgit2/libgit2/issues/5564) |

Two projects of the same shape are worth reading first, both in Go and neither
keeping a plain library folder:
[SimpleSync](https://github.com/jirkacepelka/SimpleSync), young, with a commit
accepted only on the version it was based on and a websocket that says "new
revision"; and
[fast-note-sync-service](https://github.com/haierkeys/fast-note-sync-service),
fuller, which fixed a bug that lost data in its 3.6.0.

### The language

- **Dart** (proposed): one language, a start in `LocalFolderServer` (#1493:
  `dart:*` and `crypto` only), and the engine's tests able to run against the
  real server. With SQLite it ships as
  [a folder rather than one file](https://dart.dev/tools/dart-compile), or as
  [a small image](https://hub.docker.com/_/dart).
- **Go**: a true single binary, with
  [SQLite free of C](https://pkg.go.dev/modernc.org/sqlite). A second language
  and toolchain, and nothing reused.
- **Rust**: no advantage here that pays for its cost.

## The shape of D

- **Files.** A folder a library, the plain `.md` files in it. Disk stays the
  source of truth.
- **Journal.** SQLite beside the folder: sequence, path, kind, sha256, size,
  file id, moved from. It can be rebuilt from the folder; a lost one starts a
  new epoch, and the clients compare in full once.
- **WebDAV**, with all the probe looks for: file ETags, collection ETags that
  change with the subtree, `If-Match`, file ids, `X-OC-Mtime`, sha256. The
  client uses all but the last already.
- **Feed.** "What changed since this cursor", deletions included, in pages,
  with an answer for a cursor too old: the model of
  [RFC 6578](https://www.rfc-editor.org/rfc/rfc6578.html).
- **Signal.** Only "there is something new", over server-sent events or long
  polling. A lost one costs time, never correctness.
- **Changes made behind it** (a share, another WebDAV server on the same
  folder): a watch, and a rescan now and then.
- **No merging on the server.** It refuses a write based on an old version,
  and the client merges as it does today.
- **Later, each on its own:** a commit of several files at once, resumable
  uploads, history on the server.

## What the app would need

The planner, the merges, the queue, the scheduler and the mass-deletion guard
do not depend on the protocol. The types they pass around do (`WebDavClient`,
`WebDavResource`, `WebDavCapabilities`, `WebDavFailure`), which is why adding
capabilities to WebDAV costs less than a second engine: the way #1493 took for
a folder on the device.

1. The feed as a probed capability, applied to the last known listing. Not to
   `sync_items`: a file whose download failed is in no row. The full
   comparison stays as the net.
2. A listener that asks the scheduler for a run.
3. The server's sha256 for a path new on both sides: the client reads a SHA-1
   there today.
4. Apart, for every server: a full run that does not walk the whole library
   and load every row.

**Moving a library** is a change of address: the rows go, and the first sync
compares contents and deletes nothing. It also downloads everything, unless
the new server lists checksums (point 3). Devices can move one at a time while both servers serve the same
folder.

**Two destinations from one device** are not advised: `sync_destinations`,
`sync_items` and the history's `syncBase` pin hold one a library. A second copy
is better made on the server, as a backup of the folder.

## The platforms

| | App open | App closed |
|---|---|---|
| **Windows, Linux, macOS** | near at once, from the tray too | no sync |
| **Android** | near at once | a check [every 15 minutes at best](https://developer.android.com/develop/background-work/background-tasks/persistent/getting-started/define-work), to be built |
| **iOS** | near at once | on opening, or when the system grants a refresh |

- **Android** [cuts an idle phone's network](https://developer.android.com/training/monitoring-device-state/doze-standby).
  Push without Google is possible with
  [UnifiedPush](https://unifiedpush.org/users/faq/), which needs one more app,
  such as ntfy.
- **iOS** has no UnifiedPush. Apple's push needs the paid membership and a key
  only the app's developer holds, hence a relay run for every user.

## How it would be proved

1. **The server alone, the app unchanged**: a prototype in a container, over a
   copy of a library. Against the present server, measure a run with nothing to
   do, one note edited and one folder renamed, on a real library and on a
   generated one of 100,000 files.
2. **Only if that holds**, the feed and the signal in the app, measuring how
   long an edit takes from one device to another.

It stops there if the gain over overlapping folder listings (option A) is
small, or if OpenCloud on the same machine gives the same numbers.

## Open questions

None is decided. The proposals are where the evaluation would start from.

| Question | Proposal | Why |
|---|---|---|
| Who hosts it? | Each user, on their own machine | A hosted service brings costs, and other people's data |
| One user or several? | One, with several libraries and a token a device | It covers today's use |
| Shared libraries? | No | They need users and permissions: another project |
| End-to-end encryption? | No, as #26 was closed | It takes the plain files off the server, and a lost key loses that copy |
| For the owner, or for every user? | After the prototype | Shipping it means support and security fixes |

## Not verified

- The gains of D: expected, not measured.
- The memory of Dart with SQLite on a small NAS, and watching a folder of very
  many files.
- Whether OpenCloud's collection ETags change with the whole subtree.
- A million notes: none of the products looked at documents that many files
  synced to a phone.
