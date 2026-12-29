# Note history and WebDAV sync — design

Decisions for M5 (#9) and the history it rests on (#13, #55, #67),
settled before the code. History ships first; sync builds on it.

## Principles

- **Disk stays the source of truth.** History lives in the library
  folder (`.history/`), so it survives an index rebuild and a folder
  copy. Sync state is the one exception: it is per device, cannot be
  rebuilt from disk, and lives in `AppDatabase`.
- **The editor writes through `NoteOps`.** `NoteOps.saveNote`
  (`NoteWriter`) writes atomically, takes the history snapshot in the
  same isolate pass, updates the index and (later) marks the file dirty
  for sync. Replace runs its own isolate chunks and calls the same
  snapshot routine with reason `replace`. The Android widget writes from
  a background isolate and stays outside; the periodic rescan and the
  sync reconcile catch it. `NoteOps` makes things *fast*; correctness never depends on it,
  because anything can edit the folder.
- **No global write queue for saves.** `NoteOps` serializes structural
  ops (create, rename, move, delete, trash) on one chain; saves take a
  per-path lock instead, so emptying a large trash never delays typing.
- **Log everything.** Logger names `history`, `sync`, `webdav`. Every
  snapshot taken or skipped (with the reason), rotation, pin move,
  restore, reconcile decision, HTTP request (verb, path, status, ETag,
  bytes, ms), retry and conflict is a log line. Never passwords,
  `Authorization` headers or note text — paths, sizes, short hashes and
  counts only.

## History

### Layout

**Since #1148 the store is content-addressed**: objects named by their
sha256 under `.history/.objects/`, a delta against the next version for the
older ones, and an append-only log a note, `.history/<path>.log`, with
nothing flushed on a save's path. [history-store.md](history-store.md) has
the layout, the crash analysis and the measurements; what follows is the
layout this section first designed, kept for the decisions it records. The
version semantics, rotation and pins below hold for both.

```
.history/
  Projects/
    Plan.md.v12        full snapshot, byte-for-byte
    Plan.md.v14
    Plan.md.json       manifest for Plan.md
```

- `.history/<library-relative path>.v<n>`: a full copy of the note. `n`
  grows forever and is never reused, so a version number is a stable id
  (the sync base points at one).
- `.history/<path>.json`: the note's manifest —
  `{"versions": [{"v": 14, "savedAt": <ms>, "reason": "session",
  "size": 5120, "sha256": "…"}], "pinned": {"syncBase": 12}}`.
  Read tolerantly like the trash manifest: a corrupt file is rebuilt
  from the `.v<n>` files present (mtime as `savedAt`, reason unknown);
  entries whose file is gone are dropped on the next write.
- `.history/` is a dot folder: the indexer, the templates and the tree
  already ignore it. Sync never uploads it.
- Text notes only (what the editor saves: `.md`, `.txt`); attachments
  get no history.

### What a version is

A version is **the content on disk before a save replaced it** — never
the text being written. The newest text is always the note itself
("Current version" in the list), so it never shows twice.

When a save arrives for a note, a snapshot of the old content is taken
when any of these holds:

| Reason (`reason`) | When |
|---|---|
| `session` | first save since the note was opened (the state it had when you started editing) |
| `interval` | the newest version is older than `historyIntervalMinutes` (default 5) |
| `restore` | right before a restore overwrites the note |
| `sync` | right before sync overwrites the note with a download or merge result |
| `replace` | right before a library-wide replace rewrites the note |
| `unknown` | a `.v<n>` file the manifest did not describe, read back on rebuild |

A snapshot is skipped — and logged as skipped — when the old content's
sha256 equals the newest version's (nothing to keep), when the note did
not exist yet, or when `historyVersions` is 0 and no pin needs it.

Autosave runs every ~500 ms while typing, so without this rule ten
versions would last five seconds.

### Rotation and the pinned base

- Keep the newest `historyVersions` versions (0–100, default 10).
- Pinned versions never count against the limit and are never rotated
  out. The only pin today is `syncBase`: the content both sides agreed on
  at the last successful sync of that note, the base of the 3-way merge.
  Moving the pin to a new version releases the old one to normal
  rotation.
- Rotation runs after each snapshot and deletes the oldest unpinned
  versions beyond the limit (file first, then manifest). Since #1148 it
  writes a `drop` line to the log, and the background collection deletes
  the objects no log names any more.
- A version is trusted only when its bytes still hash to the manifest's
  `sha256`. A file that drifted (a partial write, a sync race, an edit by
  hand) is never returned, nor pinned as the base: the version counts as
  having no base, so the path is treated as a conflict rather than a merge
  (#378).

### Settings (`.niman/settings.json`, per library)

| Key | Range | Default |
|---|---|---|
| `historyVersions` (exists) | 0–100 | 10 |
| `historyIntervalMinutes` (new) | 1–60, offered as 1, 2, 5, 10, 15, 30, 60 | 5 |

Out-of-range values in a hand-edited file read back as the default,
like `historyVersions` does today.

### Following the note

| Operation | History |
|---|---|
| rename / move note | `.v*` files and manifest move with it |
| rename / move folder | the matching `.history/<folder>` subtree moves |
| delete into trash | history stays at the original path |
| restore from trash | back at the original path: nothing to do; restored elsewhere (collision, parent gone): history moves to the new path |
| delete permanently / empty trash | history of the original path is removed when no note lives there again |
| hard delete (trash off) | history removed with the note |

Snapshots, rotation and moves run off the UI isolate (`Isolate.run`,
top-level entry points).

### UI (mockups H1–H7)

- Tree context menu and the note's new ⋮ menu (History, Rename, Move,
  Delete) open **History**: versions grouped by day, with time, reason
  label, `+added −removed` lines against the previous version, the
  pinned sync base marked.
- A version opens in `DiffView` against the current note, with a toggle
  to read the version's full text.
- Restore asks once, snapshots the current text (`restore`), writes the
  version through `NoteOps`, and offers Undo.
- Restore can also take part of a version: each hunk of the diff carries
  a control, and picking some turns the action into "Restore N changes".
  `DiffSummary.compose` builds the text — the current note everywhere
  but the hunks picked, which come back from the version — and
  `NoteOps.restoreNoteText` writes it with the same snapshot-first
  guarantee, so a partial restore is as undoable as a whole one. Before
  writing, the screen re-reads the note: one that moved meanwhile (a
  sync run, another window) refreshes the comparison instead of being
  written over from a stale read.
- Settings → Library gains the two rows above.

### DiffView (#67)

Two widgets rather than the single moded one first sketched here. The
mode turned out to be the caller's business, not the view's, and
folding three of them into one widget only moved that decision inside:

- `DiffView` shows two texts — `oldText`, `newText`. History compares a
  version against the note, the sync conflict screen compares the two
  copies, and neither is told which it is.
- `MergeView` shows a `MergeResult` from `lib/src/diff/three_way.dart`,
  with a choice per conflicting region.

Both are presentation only: what the actions mean, and what they write,
stays with the caller. `DiffView` takes a `hunkAction` builder for a
control on a hunk's header and reports the diff it computed through
`onSummary`, which is all a caller acting on hunks needs.

The line diff is Myers O(ND) in pure Dart, run in an isolate past 20k
characters; unchanged runs fold, and rows build lazily, so a long note
scrolls without laying every line out. Given at least
`diffSideBySideMinWidth` (720) the two texts read in columns, otherwise
inline — measured on the width the view is given, since it can sit in a
pane narrower than the window.

A three-way merge does not apply to a rollback: history is linear, so a
version is an ancestor of the note and not a second branch from a
common base. Taking part of a version is a per-hunk choice over the
two-way diff, which is what `compose` does.

## WebDAV sync (after history)

### Configuration

Per library, on the device: a `sync_destinations` table in
`AppDatabase` keyed by library path (URL, remote folder, user, trigger
options, detected capabilities). The password lives in
`flutter_secure_storage` under `sync.<library path>`. Not in
`.niman/settings.json`: the same server can have different URLs per
device, and a copied folder must not start syncing into the original's
remote with a separate state.

`http://` is allowed (VPN, LAN) with an informational warning.

`sync_destinations` (schema v22), one row per library:

| Column | Type | Notes |
|---|---|---|
| `library_path` | text, PK | absolute, normalized, like `known_libraries.path` |
| `url` | text | the remote folder the library maps to, e.g. `http://nas:8080/webdav/Notes/` (always stored with a trailing `/`) |
| `username` | text | empty for no auth |
| `enabled` | bool | off stops every trigger; rows and state stay |
| `auto_sync` | bool, default true | on-change, resume and periodic triggers |
| `interval_seconds` | int, default 60 | periodic trigger while the app is open; 0 = off |
| `wifi_only` | bool, default false | automatic triggers skip mobile data |
| `capabilities` | text (JSON) | the probe result, see below; `{}` = never probed |
| `last_sync_at_ms` | int, nullable | last full reconcile that ended without errors |
| `last_error` | text, nullable | short, user-readable, never a secret |

One URL rather than server + folder: servers disagree on where the
WebDAV root lives, and the user copies the address the server shows.
The password lives only in `flutter_secure_storage`
(`SecureSyncSecretStore`, key `sync.<library path>`); forgetting a
library deletes the row, its `sync_items`, its `sync_ops` and the
secret (a keychain failure is logged and does not block forgetting).

On macOS the entry lives in the data protection keychain, which needs the
`keychain-access-groups` entitlement of a signed build. An ad-hoc signed
build — every local one, without a Developer ID (#1244) — has its writes
refused with `errSecMissingEntitlement` (`-34018`), and the store keeps the
entry in the login keychain instead, which needs no entitlement, reading
from whichever of the two holds it. The plugin reports every Keychain
status under one code, `Unexpected security result code`, with the
`OSStatus` in `details` and in the message: the store reads the status
there — 0.3.3 read the code, never matched, and left the Mac without a
password. A read the data protection keychain refuses outright switches
the same way. Any other keychain error is the caller's.

A save writes the password before the destination: the secure storage is
the step that can refuse on its own, and a destination stored without its
password is a sync paused on every trigger. A save that fails says so on
the screen and changes nothing.

Saving the destination with another URL or user clears the library's
`sync_items` and capabilities: they describe a different remote, so the
next sync is a first sync, which never deletes. The queue stays, since
it describes the local side.

### State: `sync_items`

One row per synced path, per library: local `sha256`, `size`, `mtime`;
remote `etag`, `size`, `mtime`, `fileid` (when the server has one); the
history version pinned as base; `syncedAt`. It records what both sides
agreed on at the last success, which is what tells "deleted here" from
"created there". It lives in `AppDatabase` (schema v22) because the
index database is dropped on every schema bump, and losing it would make
every file look new on both sides.

| Column | Type | Notes |
|---|---|---|
| `library_path` | text | PK part 1 |
| `path` | text | PK part 2; library-relative, `/`-separated, files only |
| `local_sha256` | text | content both sides agreed on |
| `local_size` | int | |
| `local_mtime_ms` | int | disk mtime right after the sync wrote or read it |
| `remote_etag` | text, nullable | null when the server has no ETags |
| `remote_size` | int | |
| `remote_mtime_ms` | int | `getlastmodified` (second resolution) |
| `remote_file_id` | text, nullable | `oc:fileid` when offered |
| `remote_unverified` | bool | the listing could not rule out a same-second rewrite (no ETags, mtime = the server's current second): the next reconcile hashes the remote |
| `base_version` | int, nullable | the `.history` version pinned as `syncBase`; null for attachments and when history is off |
| `base_text` | text, nullable | for the library state files only (schema v28): the agreed content itself, since they keep no history — the base of their key-by-key merge |
| `synced_at_ms` | int | |

Folders get no rows: a folder exists remotely when a file under it
does, and MKCOL is idempotent enough (405 = already there). Local
change detection is cheap: `size` + `mtime` against the row, sha256
only when either differs (a touch without an edit uploads nothing).

Reconcile compares disk now and remote now against the row:

| Local vs row | Remote vs row | Action |
|---|---|---|
| same | same | nothing |
| changed | same | upload |
| same | changed | download (`sync` snapshot first) |
| changed | changed | conflict: 3-way merge on the pinned base, else 2-way |
| deleted | same | delete remote |
| same | deleted | move the local file to `.trash/` |
| deleted | changed | download again (the edit wins) |
| changed | deleted | upload again (the edit wins) |
| deleted | deleted | drop the row |
| new (no row) | absent | upload |
| absent | new (no row) | download |
| new | new | same sha: record only; different: 2-way conflict |

The first sync (empty table) compares by content only and **never
deletes** on either side; it shows a summary before it starts.

The library state files (`libraryStateFiles`: `.niman/settings.json`,
`.niman/counters.json`, `.niman/dictionary.txt`, `.niman/reading.json`,
`.niman/review.json`, `.niman/books.json`, `.niman/activity.json`) are never
deleted either: *deleted | same*
downloads and *same | deleted* uploads. A missing settings file is never
what the user meant, and treating it as a deletion let one device that
lost its copy delete it on the server, after which every other device
trashed its own and fell back to the defaults.

#### Reconcile (`lib/src/sync/reconcile.dart`)

Pure functions, no I/O and no clock, one unit test per row above:

- **Local verdict:** size + mtime equal to the row → unchanged without
  reading the file; otherwise the sha256 decides. A new file needs its
  hash too (the upload records it, move pairing uses it).
- **Remote verdict:** with file ETags (probed) on both the row and the
  listing, the ETag decides. Otherwise size + `getlastmodified`, except
  when they cannot rule out a same-second rewrite (`remote_unverified`,
  or a server that sends no mtime or size): then the downloaded
  content's sha256 decides.
- A side that needs a hash comes back as `hashLocal` / `hashRemote`; the
  engine hashes and plans again until nothing waits for one.
- Two more outcomes: `record` (content agrees but the row is stale —
  a touched file, a cleared doubt) and the table's actions carry their
  write guards: `If-Match` with the remote ETag, `If-None-Match: *` for
  a path that should not exist, or `checkRemoteFirst` when the server
  honors neither.
- **After an upload** the row is recorded from the `PUT`'s own answer when
  the probe found that its ETag is the one the server then lists
  (`putEtags`): one request a file. Otherwise, and for a new file on a server
  with file ids, whose id no answer tells, it is recorded from a listing of
  the file, which comes after the `PUT`. When the `PUT` answered an ETag and the
  listing shows another one (weak comparison), another device wrote in
  between: nothing is recorded, the step is skipped, and the next run
  sees both sides changed and reports the conflict. Recorded, that write
  would read as agreed, and the next edit here would replace it unasked
  (#1162).
- **Equal files, new on both sides:** a `conflict` starts with a download,
  which finds out whether the contents differ at all. When the server lists a
  SHA-1 for the file, and the sizes agree, the survey hashes the local file
  instead (`SyncScanner.sameByChecksum`) and equal ones are a `record`:
  a full library met again on another server is not downloaded.
- **Renames:** a `deleteRemote` of A and an `upload` of a new B with A's
  agreed content become one `moveRemote` when the server has `MOVE`. Of
  several files with one content — the empty notes of a renamed folder —
  those whose paths end alike are paired, and an ambiguous one is not. A `trashLocal` of A and a `download` of a new B with
  A's `oc:fileid` become one `moveLocal`.
- **Mass-deletion guard:** a plan that would delete or trash more than
  10 files and more than half of the synced rows is more likely a wrong
  URL, an unmounted share or an emptied folder. The engine stops and asks
  before carrying it out.

**What syncs:** every file except dot entries (`.trash/`, `.history/`,
temp files, a user's `.git/`) and `Thumbs.db` / `desktop.ini` — with two
exceptions inside `.niman/`, the library state files above, which
belong on every device. Folders get no rows (see above).

Moving a note to the trash deletes it remotely; other devices then move
their copy into their own trash. `.trash/` and `.history/` never sync.

### Server capabilities

Probed on "Test connection" and stored; every optimization has a
fallback, because the target includes plain servers (the OpenMediaVault
WebDAV plugin over a VPN).

| Capability | Used for | Fallback ("compatible mode") |
|---|---|---|
| collection ETags that change with the subtree | skip unchanged folders | PROPFIND `Depth: 1` per folder, compare size + mtime |
| file ETags | change detection, `If-Match` | size + mtime, then hash on doubt |
| `If-Match` / `If-None-Match: *` honored | lost-update protection | PROPFIND the item right before writing |
| `MOVE` | renames without re-upload | DELETE + PUT |
| `oc:fileid` | detect remote renames | treat as delete + create |
| `MOVE` of a folder | a folder renamed here is one request | `MOVE` per file |
| `oc:checksums`, the SHA-1 a file was sent with | tell equal files on both sides apart from a conflict | download and compare |
| the ETag in the answer to a `PUT`, the same the listing gives | an upload is one request | `PROPFIND` the file after the `PUT` |
| `X-OC-Mtime` | keep mtime | record the server's mtime |

Also: explicit PROPFIND properties (no `allprop`), reused connections,
3–4 parallel transfers, `Retry-After` on 429/503, backoff on 423,
redirects that keep the method, download to a temp file then atomic
rename after the size/hash check. No `LOCK`.

#### The probe

"Test connection" runs it, and a sync re-runs it when the stored result
is older than 30 days, was measured by a probe that looked at less
(`WebDavCapabilities.currentRevision`), or a request contradicts it (an
`If-Match` PUT that should have failed and did not). It works in a scratch folder
`.niman-probe-<random>/` under the destination and deletes it at the
end, even on failure:

1. `OPTIONS` on the URL: records the `DAV:` classes. 401 → wrong
   credentials. When `OPTIONS` is refused or advertises no class 1
   (some proxies eat it), a `PROPFIND Depth: 0` on the folder decides:
   207 → usable, anything else → "not a WebDAV folder".
2. `MKCOL` the scratch folder and `sub/` in it (refused → unusable),
   `PUT sub/a.txt`, `PROPFIND Depth: 0` on the scratch folder and on
   the file, asking for `getetag`, `getcontentlength`,
   `getlastmodified`, `resourcetype`, `oc:fileid`, `oc:checksums`.
3. **file ETags**: the file carries a `getetag`, and a second `PUT`
   with different content changes it. **ETag on `PUT`**: both answers
   carry a strong ETag, letter for letter the one listed after.
4. **collection ETags**: the scratch folder's `getetag` changed after
   that second PUT — two levels up, with no entry added, so a server
   whose folder ETag is only the directory mtime does not pass.
5. **`If-Match`**: `PUT` with `If-Match: "niman-wrong"` must answer
   412. **`If-None-Match: *`**: `PUT` onto the existing file with it
   must answer 412.
6. **Checksums**: a `PUT` with `OC-Checksum: SHA1:…` is accepted, and
   the listing then shows that SHA-1. SHA-1 because it is what these
   servers know; Nextcloud keeps only what a client sent, so uploads send
   it from then on.
7. **`X-OC-Mtime`**: a PUT with it returns `X-OC-MTime: accepted`, or
   the next PROPFIND shows that mtime.
8. **`MOVE`** `a.txt` → `b.txt` with `Overwrite: F`: 201/204 and a
   PROPFIND finds `b.txt` and no `a.txt`.
9. **`MOVE` of a folder**: `sub/` → `moved/`, and the file is found there
   and `sub/` is not.
10. `DELETE` the scratch folder (in a `finally`).

The result is stored as JSON with a `probedAt` time, and each missing
capability is logged with the fallback it selects. A server that fails
step 1 or 2 cannot be used; everything after that only turns
optimizations off. A refusal of steps 6 and 9, whatever its status (a 403 or a
500 to a folder's `MOVE`), is a "no" and not a failed test
(`saysNothingOfSupport`).

**Compatible mode without ETags.** `getlastmodified` has a one-second
resolution, so two writes of the same size within a second look equal.
The row keeps `remote_mtime_ms` and `synced_at_ms`; when the remote
mtime is within 2 s of `synced_at_ms` the item is "doubtful" and the
next reconcile GETs it and compares sha256 instead of trusting size +
mtime. A clean result clears the doubt (the row's `synced_at_ms` moves
on).

### The client (`lib/src/sync/webdav/`)

`dart:io` `HttpClient`, no WebDAV package. The `xml` package (already
in the lock file through other packages) becomes a direct dependency
for multistatus parsing: servers pick their own namespace prefixes
(`D:`, `d:`, `lp1:`), which a hand parser gets wrong. The answer is read by
its events (`multistatus_reader.dart`), never as a document tree: a folder of
6,000 files is over 2 MB of XML, and the tree of it took more than twice the
time (270 ms against 120 ms on the development PC, compiled) and all the
garbage. The client:

- takes a base URL, user and password; Basic auth sent preemptively
  (no challenge round trip per request), never logged;
- speaks `PROPFIND` (Depth 0/1), `GET`, `PUT`, `MKCOL`, `DELETE`,
  `MOVE`, `OPTIONS`; paths are library-relative and percent-encoded per
  segment; hrefs in responses are decoded and made relative to the
  base, whatever mix of absolute URL / absolute path the server uses;
- reads a `response` as an item only when it answers for something:
  its own `status` (when it has one) is a 2xx and at least one of its
  propstats succeeded. `stat` takes an exact path, or a lone item of
  the kind asked for (a folder never stands in for a missing file);
- streams both ways: `PUT` from a file stream with `Content-Length`,
  `GET` into a sink with sha256 computed in flight, never a whole file
  in memory;
- follows 301/302/307/308 itself (at most 5), keeping method, body and
  auth while the origin stays the same: the host and the port the URL
  spells, an omitted port being the scheme's default. An `http` → `https`
  upgrade on the same host and port is that same origin and keeps the
  credentials; a downgrade to plain http, or another host or port, drops
  them for good (#349);
- guards a write with `If-Match` only when the validator is strong: a
  weak `W/"…"` (some servers hand one out) could never satisfy the
  strong comparison RFC 7232 requires, so it is dropped rather than
  412-ing forever (#349). The planner and the engine read the same rule
  (`ifMatchGuard`): a write whose ETag is weak is planned as unguarded
  and checks the remote first, exactly as on a server with no
  preconditions — dropping the header alone let it write over an edit
  made during the run;
- maps statuses to typed failures: `WebDavAuthFailure` (401/403),
  `WebDavNotFound` (404/409 on a missing parent), `WebDavPrecondition`
  (412), `WebDavRetryable` (408/423/425/429/500/502/503/504 and socket
  errors, carrying `Retry-After`), `WebDavUnsupported` (no `DAV:`
  header, a needed verb refused), `WebDavCertificateFailure` (the device
  refuses the server's certificate; it carries the host and, when the
  error exposes one, the fingerprint — the trust option itself is still
  open, #366; a certificate refused on a redirect target that is not the
  destination's host names that host and carries no fingerprint, since
  only the destination's host can be trusted),
  `WebDavProtocolFailure` (anything else);
- logs one line per request under `webdav`: verb, relative path, status,
  ETag (short), bytes, ms. It makes one attempt per call (plus
  redirects); retries and backoff belong to the queue, which logs them.

It knows nothing about libraries, the database or Flutter, so it runs in
any isolate and is tested against an in-process fake server
(`test/fakes/fake_webdav_server.dart`, `HttpServer` on loopback) whose
switches turn ETags (strong or weak), collection ETags, `If-Match`, `MOVE`,
auth, redirects and injected failures on and off.

### The transfers (`lib/src/sync/transfers/`, #1107)

The client's socket reads, its sha256 and the file writes of a download
cost per-chunk work, and on the app's own isolate they were measured at
about 5 MB/s where a bare Dart `HttpClient` read the same file at
68 MiB/s. So the engine does not call the client for a file's bytes: it
goes through `SyncTransfers`, which has four bulk operations — download a
path into a temp file, download a path with no local file straight to its
final name (see "How a new file is written"), download a path only to hash
it, upload a local file — and the counters and the cancel that go with them.

- `IsolateSyncTransfers` (production) runs them on **one worker isolate per
  run**, spawned at the first transfer (a run with nothing to move spawns
  none) and shut down in the run's `finally`. The worker builds its own
  `WebDavClient` from a sendable `WebDavClientConfig` (URL, credentials, the
  confirmed certificate fingerprint of #454, the timeout), so the
  certificate rule is the same code. A download is written and **closed in
  the worker** before it answers, so the main isolate can rename it on
  Windows (#103, #495). A failure crosses as the same `WebDavFailure`
  subtype (a local one as `FileSystemException`), so the engine's handling
  of auth, retryable answers, 413 and stalls does not know which side
  threw it. Every answer carries the worker's byte counters, and the
  worker's goodbye the final ones, so the report is exact. The worker's log
  lines are forwarded to the app log (`AppLog.forwardTo`).
- `InlineSyncTransfers` runs the same operations on the run's client, in the
  calling isolate: what a client over an injected `HttpClient` gets (a
  test's transport cannot cross an isolate), and what a conflict resolution
  outside a run uses — one file, nothing to gain from a worker.
- **Cancel.** A run that stops cancels the transfers: the worker closes its
  client, the requests in flight fail as retryable, and the downloads among
  them remove their temp files.
- The small requests of a step (`PROPFIND` of one path, `MKCOL`, `DELETE`,
  `MOVE`, the probe) stay on the run's own client. The listings of a scan are
  not small: they belong to the survey below.

### The engine (`lib/src/sync/sync_engine.dart`)

`SyncEngine.run` does one full sync of a library; a second call while
one runs joins it and gets the same report, saying that it joined.

1. **Destination:** row, password (a user without a stored password
   stops the run), client. Capabilities come from the store; missing or
   older than 30 days, the probe runs and stores them. Then, before
   anything looks at the files, the downloads an earlier run left
   unfinished are settled ("How a new file is written").
2. **Survey** (`lib/src/sync/survey/`): steps 3 and 4, with the reading of the
   agreed rows, run on **one worker isolate per run** (`surveyOnWorker`),
   full or quick. Their cost grows with the library and not with what
   changed, and on the UI isolate it was paid once a minute and at each
   pause of the typing: on a phone with 12,800 files each listing of a folder
   of 6,000 held the frames for 600 ms, reading the rows for 146, each
   planning for about 50, and the text the user was typing had to catch up
   (2026-12-24). The worker builds a client of its own from
   `WebDavClientConfig` and reads the sync state over the app's one database
   connection (`SyncStore.shareConnection`). What comes back is the plan and,
   of both sides, only the entries at the plan's paths (`SyncSurvey`), so a
   run with nothing to do brings back next to nothing. A failure crosses as
   the same `WebDavFailure`, the times and bytes spent are told also then,
   and the log lines are forwarded. A client over an injected `HttpClient`
   (a test's) surveys inline, through the same `SyncSurveyor`.
3. **Scan:** the local tree off the UI isolate (size + mtime, dot
   folders skipped except `.niman`), the remote tree with `Depth: 1` per
   folder, four at a time (`walkOverlapping`). A missing remote folder stops the run — it never reads as an
   empty one. Some servers (or the proxy in front of them) leave dot
   entries out of a listing while still serving them by path, so a walk
   that did not see `.niman/` asks for the library state files
   by name (`Depth: 0`): otherwise the look before the upload finds a file
   the scan said was not there, and the upload is skipped as "changed
   during the sync" on every run. Each of them is asked for: finding one
   once made the walk take `.niman/` for listed and leave the others out,
   so only `settings.json` ever synced on such a server (2026-12-24).
4. **Plan:** `planSync`, then up to three hashing passes (local files
   hashed streamed in an isolate; remote ones downloaded to a discarding
   sink, by the survey's worker) until nothing waits for a hash.
5. **Confirm:** a first sync (no rows, never synced) and a plan that
   looks like a mass deletion go through the caller's `confirm`. Without
   one, a first sync goes ahead — it cannot delete — and a mass deletion
   is refused.
6. **Apply**, the plan's decisions in order, except that **transfers
   overlap** (`sync_applier.dart`, `sync_step_pool.dart`, #1107): up to
   `kSyncTransferConcurrency` (4) uploads and downloads of distinct paths
   run at once, which is what hides the round trips between a library's
   many small files. Deletes on the server overlap in the same way, but
   only among themselves (`laneOf`): a delete after some uploads runs after
   all of them and before any later one. Every other step — a local delete,
   a move, a conflict, a recorded agreement — is a **barrier**: it waits
   until everything in flight has finished and runs alone. Local deletes in
   a row, rows dropped in a row and agreements recorded in a row are one step
   for up to a hundred of them: the trash's manifest, the index and the store
   are written once, not once a file. A failed path is recorded and the run goes on; a
   refused login, or no answer from a server that answers no other request
   either, ends the run, cancels the transfers in flight (their temp files
   go with them) and leaves the report and the phase times as they were
   reached. Two uploads into one new folder send one `MKCOL`. The remote
   hashing of step 4 is bounded the same way. Before touching a side, the engine
   checks it still is what the scan saw (local size + mtime; the remote
   with a PROPFIND when the decision has no precondition): a path that
   moved meanwhile is skipped and decided again next run. A listing
   without file ETags cannot tell a same-second rewrite of the same size
   from an unchanged file — size, mtime and the empty ETag all match — so
   when the listing cannot rule that out (the `remote_unverified` test,
   applied to the mtime the server shows now: not the row's flag, which
   for a merge describes the version being replaced) the check hashes the
   remote and compares it with the content the write is based on, and a
   mismatch skips the path (#350). The same check guards the
   two merge uploads, which otherwise carry no precondition on a bare
   server. That PROPFIND
   is only as good as the client's reading of "not there": some servers
   answer a missing path with a `207` holding a `404`, which the parser
   now drops rather than reading as the file (#163).
   - *upload*: missing remote folders are created (once per run), `PUT`
     streamed from disk with `If-Match` / `If-None-Match` and
     `X-OC-Mtime`, then, unless the answer tells it (`putEtags`), a
     `PROPFIND Depth: 0` for the metadata to record. Where checksums are
     kept the file is read once more before it is sent, for its SHA-1.
     A JSON state file (`settings.json`, `counters.json`, `reading.json`)
     that is not a JSON object is never written over the other side, in
     either direction: the upload of a local copy that does not parse, and
     the download of a remote one that does not, leave both sides as they
     are and report the path as a conflict (#336) — `.niman/` has no
     history to bring the good copy back.
   - *download* of a path with **no local file**: straight to its final
     name, no temp and no rename — see "How a new file is written".
   - *download* over a file that **exists**: `GET` into
     `.<name>.niman-tmp-sync-<µs>` next to the target, size checked against the listing (unless the ETag says the
     file was rewritten since), then `NoteOps.syncReplace`: in the note's
     save order, the replaced text becomes a `sync` version, the temp
     file is renamed over, the index follows. Replacing
     `.niman/settings.json` reloads the settings.
     A **note** takes the snapshot and the rename together on a short-lived
     isolate, because the snapshot is synchronous work. An **attachment**
     keeps no version, so it is swapped in by `swapFileIn` on the calling
     isolate: stat, mkdir and rename are async I/O the event loop does not
     wait on, and an isolate around async-only work buys nothing.

     **The Windows workaround**
     ([#103](https://github.com/Nihmar/Niman/issues/103), open). On
     Windows the third attachment of a run goes into `File.rename` and
     never comes out — not the first, not the second, the third, every
     run, whichever file happens to be third. So the rename gets three
     seconds (the ones that work take two milliseconds) and then
     `copyFileOver` copies the bytes to the target instead, checking the
     size before dropping the temp: a copy is not atomic the way the
     rename it replaces is. A temp that will not delete is left alone —
     hidden, skipped by the indexer, and the bytes are already in place;
     one a process killed mid-download left is swept at the next library
     open (#379).

     Ruled out, each by a run that still stalled: the worker isolate (the
     call was moved to the calling isolate and still hung), the event loop
     (the heartbeat never missed a beat through any stall), the filesystem
     being busy (stat, walk and note reload all answered in under a
     millisecond on that same folder throughout), and a handle left by the
     download's sink (owning and closing it first changed nothing). Linux
     runs the same code through without pausing. **Why it is always
     exactly two is still unknown**, which is why the issue is open and
     this is a workaround rather than a fix.
   - *deleteRemote*: `DELETE` with `If-Match`. *trashLocal*:
     `NoteOps.syncTrash`, which uses `.trash/` whatever the trash toggle.
   - *moveRemote*: `MOVE`, then the row moves; a server that turns out
     not to support it gets `move: false` stored.
   - *moveRemote of a folder* (`remote_folder_moves.dart`,
     `SyncStepRunner.moveRemoteFolder`): when every file the server has under
     A moves to the same place under a B it does not have, one `MOVE` of the
     folder does it, before the other steps. A is listed again right before,
     in place of a look at each file, and B right after, for the rows. Any
     doubt — a file added or changed there meanwhile, a file edited here as
     well as moved, a folder the quick scan saw a part of, a refusal —
     leaves the moves as they were, one a file; a refusal also stores
     `folderMove: false`. An interrupted one is settled by the next run,
     which finds the old rows gone on both sides and the new files equal.
     An empty folder, or one with a file sync leaves out, takes that along:
     it is the same folder.
   - *moveLocal*:
     `NoteOps.syncMove`, history included. A remote move carries the
     state sync cannot carry for itself — this device's own Home
     (`deviceHome`) and the home-screen note widgets (`carryOutside`),
     both local to this device — and nothing else: the settings,
     `home.json`, `reading.json` and the rewritten links arrive as
     writes of their own, and carrying them again would race them
     (#713). The planner pairs single files, so a folder renamed
     elsewhere arrives as one move per note, and none names the folder:
     the step reads it off the two paths (`Work/a.md` to
     `Projects/a.md` is `Work` to `Projects`), and when the scan shows
     that folder emptied out — no file under it on the server, none here
     that would go back up — the device Home's actions follow the folder
     too (`movedFolder`, #774). A folder whose only note moved elsewhere
     reads the same and is carried as a rename.
     **Known limit:** on a server without `oc:fileid` a rename made
     elsewhere is a `trashLocal` and a `download`, not a move, and
     carries nothing: this device's Home and widgets keep naming the old
     path.
   - *conflict*: the remote is downloaded and hashed. Equal content is
     recorded. A note whose bytes one side is not valid UTF-8 is not
     merged: a lossy decode would write U+FFFD over bytes nobody touched,
     here and on the server, so both sides stay and the path is reported
     (#350). The library state files merge as JSON
     (`lib/src/sync/state_merge.dart`), since a line merge could break
     them: `settings.json` key by key over `base_text` — a key one side
     changed takes that side, and without a base a key either side has is
     kept; a key both sides changed differently is left to the user,
     because the only tie-breaker was the file mtimes and the remote one
     is the uploading device's clock (`X-OC-Mtime`), which would let a
     device running fast decide every such key (#350); `counters.json`
     takes the highest value per counter; `dictionary.txt` merges word by
     word over `base_text` (case-insensitive, as the spell check reads
     it), and the shell reloads the `PersonalDictionary` when a run
     changed it; `reading.json` (#281) merges book by book like
     `settings.json`, except that a book both sides moved in keeps the
     later reading by the entries' own `at`, not the newer file — the file
     is written for every book read, so its date says nothing of any one,
     apart from a PDF's `language` (the winning entry keeps its own, else
     the other side's) and a comic's `comic` choice (#1420), which has an
     `at` of its own inside it: the later of the two sides' wins whichever
     place does, and a choice cleared is a choice with only that time, so
     it outdates an older one; one with no time is the epoch;
     `books.json` (#1521, where a downloaded book came from) merges book
     by book the same way, the later `at` winning a book both sides changed;
     `review.json` (#533) merges the same way card by card (a deck's cards
     are the entries inside its note's), the later review of a card
     winning by its own `at`;
     `activity.json` (#1576) merges entry by entry: an entry is a month of
     one device, which only that device writes, so both sides' are in and
     neither replaces the other. The `activity` answer in `settings.json`
     merges kind by kind, and keeps the earlier of the two sides' days.
     A side that does not parse is not merged either: both sides stay and
     the path is reported. Anything else is left untouched on both sides
     and reported, with the pinned base, for the merge (step 7).
6. **Rows:** every success records local sha/size/mtime, remote ETag/
   size/mtime/file id, `remote_unverified` (no file ETags and the mtime
   within 2 s of the server's `Date`, never this device's clock), and —
   for notes — the pinned base: the newest history version with the
   agreed content, kept as a new `sync` version when none has it
   (`NoteHistory.pinSyncBase`).
7. **Errors:** 401/403 and a lost connection stop the run; any other
   failure fails that path only and the run goes on. A connection lost
   on one path is checked first with a `PROPFIND` of the destination:
   when the server answers it, only that request was dropped — a server
   or proxy refusing a body past its size limit resets it (nginx's
   `client_max_body_size` is 1 MB unless set) — and the path fails
   alone, an upload's error giving its size and the likely limit; so
   does a 413 (#617). The outcome goes to
   `sync_destinations.last_error` (cleared by a clean run) and comes back
   as a `SyncReport`: counts per action, conflicts, failures, skipped
   paths, or why it stopped.

A **quick** run (`run(quick: true)`, step 6) works on the due hints of
the queue only; see "Queue and triggers". Either kind settles the hints
it read and keeps the server's longest `Retry-After` on the report.

Parallel transfers are built (#1107) and so is skipping unchanged folders
(#1492, below); not yet: pruning remote folders left empty.

#### A folder on this device as the destination (#1493)

The second backend is a **folder on disk that another tool keeps in sync**
(Syncthing, Dropbox, OneDrive, Google Drive). It goes behind the engine
without a second engine: the folder is served as the WebDAV server the engine
already speaks to, on the loopback, and everything else — the planner, the
conflict screen and merges, the record merges, the transfers' worker
isolates, the probe, the queue — runs unchanged. Decided with the user,
2026-12-11: a local folder first, not S3 or a cloud drive.

- **The address** is a `file:` URL of the folder in the destination row's
  `url` (`lib/src/sync/local/local_destination.dart`): no column, no table.
- **The server** (`local_folder_server.dart`) is `dart:io` on an isolate of
  its own (the disk is not the UI isolate's), bound to `127.0.0.1` with a
  Basic password drawn at random per server, kept by `LocalFolderHost` for the
  engine's life and restarted when the folder changes. It answers `OPTIONS`,
  `PROPFIND` 0/1, `GET`, `PUT`, `MKCOL`, `DELETE` and `MOVE`; `If-Match` and
  `If-None-Match: *` are honoured; `X-OC-Mtime` sets the file's time.
- **ETags** of files are size + mtime (microseconds) + a SHA-1 of the
  content, strong. The time alone fails on a FAT32 stick, which keeps it to
  two seconds: a same-size rewrite by the other tool inside that window keeps
  size and time, and would never be pulled. The hash is kept per server by
  (path, size, mtime) so an unchanged file is read once, but only when the
  file's time is more than 4 s older than the moment it was hashed; a younger
  file is read at every listing, since it can still be rewritten within the
  clock's resolution. **Residual limit**: a tool that rewrites a file of an
  old time and puts the old time back on it (same size, same time, different
  content) is not seen until the cache is dropped — the server is restarted
  when the library closes or the folder changes. Real edits move the time.
  Folders have none, so no collection ETags (#1492 does not skip them: a walk
  of a local disk is cheap).
- **Writes are whole**: temp file in the folder, `rename` onto the name; the
  temp (`*.niman-tmp`) is hidden from listings.
- **Missing folder = unreachable server**: `SyncAbort.offline`, retried with
  the scheduler's backoff, not `remoteMissing`, which pauses the sync. At
  connect (`LocalFolderMissing`) and mid-run (a `WebDavNotFound`).
- **Settings**: Settings → Sync has the choice, the folder picked with the
  library picker (so Android's all-files access, and iOS's container, apply);
  *Test* runs the same probe through a temporary server.
- **Not done**: S3-compatible storage and a cloud drive's own API.

A server of Niman's own was evaluated later and is in the backlog, with no plan
to implement it: [sync-server.md](sync-server.md). A second design, for shared
and encrypted libraries, is a plan not yet begun: [shared-sync-server.md](shared-sync-server.md).

#### Skipping unchanged folders (#1492)

On a server whose collection ETags change with the subtree (the probe's
`collectionEtags`), a full run does not list a folder whose ETag is the one
it remembers: it takes what was listed under it, and under that, from
`sync_folders` (`lib/src/sync/sync_folder_memory.dart`). The root is always
listed, since it has no parent listing to give its ETag; a quick run never
skips. What makes it safe:

- **The ETag is the one the parent's listing gave, read before the folder was
  listed**, so what is kept is at least as new as its ETag: a change in
  between shows as an ETag that differs next time, never as one that goes
  unseen.
- **What is kept is the listing, not the agreed rows.** A file the last run
  could not download is on the server and in no row; a skipped folder still
  shows it, so its retry goes on. The walk is then the same walk, which the
  tests assert by what they list, not only by where the files end up.
- **The ETag is stamped** with the destination's URL and `kSyncScanRules`
  (raise it when `isSyncablePath` or `syncDescends` change), so another
  server, or other rules, never match.
- **Our own writes move the ETags of the folders written in**, which are
  listed again at the next run and remembered again.
- **All or nothing**: a walk keeps what it learned only when it reached its
  end, in one transaction, and forgets the folders it did not reach (a
  folder deleted on the server, a destination changed). A listing that does
  not read, or a descendant of a skipped folder with no row, makes that
  folder walked.
- **No collection ETags, or a folder with none**: walked as before.

The table is `sync_folders` (schema 35): library, folder, stamped ETag,
listing as JSON.

The engine keeps the lock, the connection and the run loop; the rest is
in collaborators it owns, all in `lib/src/sync/` (#710):
`SyncScanner` (`sync_scanner.dart`: capabilities, scans, hashing),
`SyncSurveyor` (`survey/sync_surveyor.dart`: rows, scan and plan, on the
survey's worker),
`SyncStepRunner` (`sync_steps.dart`: one decision at a time),
`SyncConflictMerger` (`sync_conflict_merge.dart`: the conflict step and
its merges), `SyncResolver` (`sync_resolver.dart`: conflict texts and
resolutions, in the engine's turn), and under them `SyncSides`
(`sync_sides.dart`: the local stat and hashes, the still-as-planned
guards, fetch, upload and the agreed row). A run's state is a
`SyncRunContext`; `SyncReport`, `SyncConflict` and `SyncFailure` have
files of their own.

#### How a new file is written

A download of a path with no local file (`SyncNewFileDownload`,
`transfers/direct_write.dart`) writes no temp and renames nothing. A temp
keeps the version the user has whole until the new one is complete; a new
file has no such version, and a rename onto a name per file — thousands of
them on a first sync — is the pattern a ransomware monitor (Controlled
folder access, an EDR) flags. It also keeps every file a first sync brings
away from the Windows rename stall of #103.

- **Up to 16 MiB** (`kSyncDirectWriteMaxBytes`, by the listing's size) the
  body is received into memory and checked against the listing, and only
  then is the file created and written in one go: a download that fails
  leaves nothing. A body that outgrows the limit on the way — a stale
  listing — fails as retryable.
- **Larger**, or with no size in the listing, the file is created and the
  body streamed into it; a failure or a cancel closes and deletes it.
- The file is **created exclusively**: one that appeared at the path
  meanwhile is never written over (`DirectWriteRefused`); it is left as it
  is, the step is skipped, and the next run decides.
- The write runs inside `NoteOps.syncCreate`: in the note's save order, the
  path counts as written by the sync for as long as the write lasts (the
  watcher's reports of it are echoes, however long a large file takes),
  and the file is indexed as a new one. It is flushed and closed before
  the step records it.

What this costs is a run killed in the middle: a process stopped
mid-stream, or between the write and the record, leaves a partial file
under the real name, which the next scan would take for a new local file
and upload over the good copy. So the path is **marked** in
`sync_pending_downloads` (`AppDatabase` v33: library, path, when) before
the first byte, and the mark is cleared in the transaction that records
the item row. A run — quick or full — starts, after the capabilities and
before the scan, by settling every mark (`SyncDownloadRecovery`):

| File at the marked path | Outcome |
|---|---|
| none | the mark goes |
| the server's copy: its size, then its sha256 | kept; the mark goes and the plan records it (*new / new, same sha*) |
| anything else, or the server's copy gone | moved to `.trash/` — never deleted, it may be the only trace — and the mark goes; a full run downloads the path again in the same run, a quick one leaves it to the next full run |

A server that fails while the marks are settled ends the run with the
marks left for the next one. Pointing the library at another server
keeps the marks — a partial file is no less partial there, and must not
go up as a new one — and removing the library's sync drops them with the
rest of its state.

### UI (`lib/src/ui/sync/`, mockups S1–S11)

`LibrarySyncService` (`lib/src/sync/library_sync_service.dart`) is what the UI
drives, exposed as `LibrarySession.sync` for every open library. It
holds a `SyncStatus` (destination, capabilities, running stage and
count, the session's last `SyncReport`), notifies on every change, and
streams the local paths a run or a resolution changed, so the shell
re-reads the open note.

- **Settings → Sync** (`SyncSettingsScreen`): unconfigured or
  editing, a form (one URL field, user, password) whose **Save** is
  enabled only for the exact fields a successful **Test connection**
  measured; a password left empty while editing keeps the stored one.
  Saving a destination that never synced starts the first sync.
  Configured, an overview: status, **Sync now**, edit, **Test the server
  again**, **Disconnect** (removes the rows and the password, touches no
  file).
- **Status**, only with a destination: on a wide window a dot on the
  rail's library item and the sync rows of its menu (**Sync now**, the
  panel); on a phone the Sync row of More, which says the state and opens
  the panel. (Until the navigation redesign it was an icon,
  `SyncStatusButton`, in the Files app bar and the tree footer.) A progress strip sits under the
  tree while a run goes.
- **Panel** (`showSyncPanel`): the last result, conflicts with
  **Resolve**, failed paths, **Sync now** / **Try again**, and
  **Settings** (**Update password** after an authentication failure).
- **Conflicts** (`SyncConflictScreen`): `SyncEngine.conflictTexts`
  feeds a `MergeView` (see "Conflicts" below); **Keep this device's**
  uploads with `If-Match`, **Keep the server's** downloads with a `sync`
  snapshot. Both record the row and pin the base. Non-text files get the
  two buttons only.
- `runSyncFromUi` saves open editors, answers the engine's `confirm`
  with the first-sync summary or the mass-deletion question, and shows a
  snackbar only when there is something to say (files trashed here,
  conflicts, an abort).

- **When to sync** (mockups T1, T2), in the overview above Server:
  **Automatically** (`auto_sync`), **Check the server every** 1 / 5 /
  15 / 30 min or Never (`interval_seconds` 60 / 300 / 900 / 1800 / 0),
  **Wi-Fi only** (`wifi_only`, phones only). `SyncService.setTriggers`
  stores them and re-arms the scheduler.
- **Queue** (mockups T4–T6): `SyncStatus` carries `pendingHints`,
  `nextRetryAt`, `autoPaused`, `waitingForNetwork`, `network` and
  `background`. The overview card and the panel show "N changes waiting
  · retrying in 40 s" (the panel counts down), and a hint: how a pause
  ends, that the queue survives an outage, or that Sync now uses mobile
  data. An automatic run shows no progress strip; the icon turns, and
  reads `cloud_queue` while changes wait.

### Queue and triggers

`sync_ops` in `AppDatabase` persists across restarts; ops on the same
path coalesce (ten saves = one upload). Exponential backoff 5 s → 10 m,
immediate retry when the network returns. Triggers: manual, app resume,
5 s after the last edit, periodic (default every minute, only while the
app is open), optionally not on mobile data.

The queue holds **hints, not commands**: what `NoteOps` saw happen to
a path. The reconcile decides the action from disk, remote and the row,
so a stale or lost op can make a sync slower but never wrong.

| Column | Type | Notes |
|---|---|---|
| `id` | int, autoincrement | |
| `library_path` | text | |
| `path` | text | unique with `library_path`: a new hint replaces the old |
| `kind` | text | `changed`, `deleted`, `moved` |
| `from_path` | text, nullable | `moved` only: lets the sync issue a `MOVE` instead of DELETE + PUT |
| `attempts` | int | failed runs so far |
| `next_attempt_at_ms` | int | after the n-th failure: 5 s · 2^(n−1), capped at 10 min |
| `last_error` | text, nullable | |
| `created_at_ms` | int | strictly increases on every rewrite of the hint |

Coalescing (`SyncStore.enqueue`), one hint per path:

| Queued | New | Result |
|---|---|---|
| `changed` / `deleted` | `changed` / `deleted` | the new kind |
| `moved` from A | `changed` | `moved` from A (content is checked at the target anyway) |
| `moved` from A | `deleted` | `deleted`, plus `deleted` at A unless A has its own hint |
| anything at B | `moved` B → C | the hint at B goes; `moved` from B, or from A when B's hint was `moved` from A (and `changed` when that brings it back to A) |
| hints under folder B | `moved` B → C | they move to C with it |

A rewrite keeps the backoff: edits during an outage do not bypass it,
the network coming back (`retryNow`) does. A sync removes a hint only
if `created_at_ms` is still the one it read, so a save that lands while
its path is syncing is never lost.

**Where hints come from.** `NoteOps` calls its `syncHints` sink after
every user operation's disk change: create, save (after the write, so a
sync that reads the hint sees the new text), append, pin, rename and
move (`moved`), delete (`deleted`), restore from history or trash, and
every write of `.niman/settings.json` (through
`LibraryConfigRepo.onWritten`). The sync's own `syncReplace`,
`syncTrash` and `syncMove` report nothing and remember their paths for
10 s. The file watcher adds what changed behind the ops (another app, a
widget isolate, a hand edit): `LibrarySyncService.watched` queues
`changed` for a path that exists and `deleted` for one that does not,
dropping dot folders and the echoes of sync writes. Hints are hints:
a duplicate costs a PROPFIND, a missed one waits for the next full sync.

- **Quick sync** (`SyncEngine.run(quick: true)`) reads the due hints and
  reconciles only their paths and move sources: the destination folder
  is checked (`PROPFIND Depth: 0` on it: a missing one stops the
  run instead of reading as "every file is gone") together with one `PROPFIND
  Depth: 0` per path, a few at a time; a path that is a folder on either side (or has
  rows under it) is walked, locally and remotely. Only the rows at and under
  those paths are read (`SyncStore.itemsUnder`); the mass-deletion guard still
  measures against every row, which are counted. A quick sync is never a first
  sync, and leaves `trashLocal` and `moveLocal` to a full sync
  (`SyncReport.deferred`): a single 404 is not enough to trash a file.
- **Full sync** (manual, library opened, resume, periodic, after a quick
  sync that deferred something) walks both trees and reads every hint.
  It settles only the due ones: a hint still backing off keeps its
  backoff, and the decisions on the paths it covers wait with it
  (`SyncReport.waiting`). Before #163 the periodic full sync re-planned
  such a path every minute whatever its 600 s backoff said. A manual run
  calls `retryNow` first, so everything is due and nothing waits.
- **Settling** (both kinds): a hint is removed (`completeOp`, only if
  not rewritten meanwhile) when no path it covers — its path, its move
  source, anything under either — failed or changed during the run; a
  conflict settles it too (the report carries it). Otherwise `failOp`
  backs it off. A run that stopped backs every hint off; one that was
  not confirmed, had no destination or no password leaves them alone.
- **Stuck paths:** a hint whose path was skipped (changed during the
  run) `SyncEngine.stuckAfter` (3) runs in a row is added to the
  report's failures, "… (N runs in a row)". The run is then not clean,
  `last_error` is set and the status panel lists it, instead of the run
  calling itself a success while one file never moves (#163).

#### Triggers (`lib/src/sync/sync_scheduler.dart`)

`SyncScheduler`, one per open library, owned by `LibrarySyncService`
and started by `LibraryController` after `load()`:

| Trigger | Run | When |
|---|---|---|
| hint | quick | 5 s after the last one, at most 60 s after the first of a burst |
| app backgrounded (`paused`) | quick | right away, when something is due |
| library opened, app resumed | full | right away |
| periodic | full | every `interval_seconds` (0 = never); on phones only in the foreground |
| network back (offline → online, mobile → Wi-Fi) | full after a stopped run, else quick | after `retryNow` |
| quick sync deferred something | full | after it |
| manual (icon, panel, Sync now) | full | always; clears pause and backoff, `retryNow` |

Automatic runs are skipped (and logged) without a destination, with
`enabled` or `auto_sync` off, before the first sync, while paused, while
backing off, on a phone that is offline or on mobile data with
`wifi_only`, and — for a quick one — with nothing due. One run at a
time: a trigger during a run is remembered and served after it; hints
still due after a run arm the debounce again.

After a run: `offline` / `failed` back automatic runs off for
`syncBackoff(n)` or the server's `Retry-After` if longer, with a retry
timer; `authentication` / `missingPassword` pause them
(`SyncPause.authentication`), `remoteMissing` / `unsupported` too
(`server`), and a refused mass deletion (`confirmation`). A pause ends
with a manual run or a saved destination. One run is settled once, by
the caller that started it: a manual sync that joined an automatic run
reads its report but leaves the failure count and the backoff to the
scheduler (#391). Paths that failed back off their hints and arm a
quick retry.

The network comes from `NetworkMonitor` (`ConnectivityNetworkMonitor`
over `connectivity_plus`: Wi-Fi or Ethernet = unmetered, mobile, none =
offline, a VPN alone or no answer = unknown, which never blocks). Off
phones the network never blocks a run, since a desktop without a network
manager can read as offline; it only speeds up the retry.

Closing the library stops the triggers and waits up to 10 s for a run
going (`LibrarySyncService.close`), since it writes through the index
about to close.

### Conflicts

A path both sides changed differently goes through the three-way merge
(`lib/src/diff/three_way.dart`, issues #17 and #67) before it is called a
conflict:

- **The base** is the history version pinned as `syncBase` (the content
  of the last agreement). Without one — a file created on both devices,
  an attachment, a base that rotated away — nothing merges and the whole
  copies are the only choice.
- **`mergeThreeWay(base, local, remote)`** aligns each side with the base
  through `diffLines` and walks the base once, cutting it into regions:
  untouched, changed by one side, changed the same way by both (taken
  once), or **conflict**, which keeps all three sides. `MergeResult.text`
  builds the merged text with one `MergeChoice` per conflict (mine,
  theirs, both; mine by default) and keeps the local line endings and
  trailing break. It merges lines; with `words`, which the notes ask for
  and the record files do not, a region both changed is tried again word by
  word (`TextOp.mergedOver`, `lib/src/diff/text_op.dart`), since a paragraph
  of Markdown is one line. Words both changed differently overlap.
- **The open editor** does the same with unsaved text (`NoteSession.mergeDisk`):
  the pipeline keeps the text the note and the file last agreed on
  (`NoteSavePipeline.agreed`), and what the file did since enters the buffer as
  an edit — when the file is reported changed, and before every save, which
  looks at the file's stamp first. The undo steps, the caret, the composition
  and the scroll move past it (`EditHistory.outside`,
  `SourceEditor.takeOutside`). Up to 1 M code units; over it, or over the same
  words, the edits win as before (#1055).
- **The engine** merges during a run (`_tryMerge`, inside the `conflict`
  action): a clean merge is written with `NoteOps.syncMerge` (the
  replaced text becomes a `sync` version), uploaded with `If-Match`, and
  recorded — `SyncReport.merged` lists those paths and the editor
  re-reads them. A merge with overlaps changes nothing and reports the
  conflict, base included.
- **The task files** (`todo.txt`, `done.txt` at the root) always merge,
  with `mergeRecords` (`lib/src/diff/record_merge.dart`): the line merge
  first, then each region it would ask about settled line by line — a
  line either side added is in, a base line either side removed is out,
  a line both added lands once. Without a base (two devices that each
  started a list) it is the union, local order first. Their lines are
  records, so the overlaps the line merge sees there (both devices
  appending a task, adjacent tasks checked on different devices) are
  never real disagreements; before this, nearly every two-device task
  edit became a whole-file choice that dropped one side's tasks.
- **The screen** (`SyncConflictScreen` + `MergeView`) shows the merge
  region by region: what each side contributed is already in, and every
  overlap has a three-way segmented choice. **Save the merge** calls
  `SyncService.resolveMerged`, which writes the text here (again a `sync`
  version) and uploads it with `If-Match`. Keeping one whole copy stays
  one tap away, and is the only option for a file that is not text.
- **Without a base** the screen merges two ways (`mergeTwoWay`,
  `lib/src/diff/two_way_merge.dart`): the lines both copies share are
  `unchanged`, and every place they differ is a `conflict` with an empty
  base, since nothing says which side made the difference. `MergeView`
  labels an empty side of such a conflict "Not in this copy" rather than
  "Lines removed". The engine still never merges without a base on its
  own (the task files aside): that choice is the user's.
- **What the user saw is what gets resolved.** `conflictTexts` returns a
  `ConflictTexts` (`lib/src/sync/conflict_texts.dart`): the texts plus
  the sha256 of both sides and the listing's ETag. Every resolution
  carries it back, and the engine checks both sides before writing
  (`_stillAsShown`: the local hash; the ETag when the server has them,
  else a fresh download's hash). A side that moved fails as a `moved`
  `SyncFailure` with nothing written, and the screen reads the conflict
  again. Before this, the upload's `If-Match` used the ETag listed at
  resolve time, so a server edit that arrived while the screen was open
  was overwritten — and that edit existed nowhere on this device.

### Tests (#20)

- **Units** over the fake server (`test/fakes/fake_webdav_server.dart`,
  an `HttpServer` on loopback with a switch per capability, per failure
  and per refusal): the client, the probe, the store and its queue, the
  pure reconcile, the pure merge, the engine (full and quick), the
  scheduler on fake time, and the service.
- **Scenarios** (`test/unit/sync_e2e_test.dart`): two devices with their
  own libraries and databases over one server, driven the way the app
  drives them — `NoteOps` writes, hints, triggers, engine, service. A
  day of edits (create, edit, rename, delete, trash on the other side),
  a merge and a conflict resolved by hand, a queue written offline that
  survives a restart, a server without ETags or preconditions, and a
  write the server refuses with 412.
- **Transfers** (`test/unit/sync_transfers_test.dart`,
  `sync_step_pool_test.dart`, the `parallel transfers` group of
  `sync_engine_test.dart`): the transfer contract run against both
  implementations (failure kinds, counters, the file closed before the
  answer), the worker's cancel and certificate rule, the pool's width,
  barriers and fatal handling, and the engine overlapping transfers,
  keeping a delete between uploads in place and sending one `MKCOL` for a
  shared new folder (#1107).
- **Transfer speed** (`test/perf/sync_transfer_test.dart`, #1107): one 64 MiB
  file and 200 files of 40 KB, down and up, against a fake server in an
  isolate of its own, through the old path (transfers on the client, one
  step at a time) and the new (worker isolate, four at once); also with the
  client's isolate kept busy and with a pause per transfer. The numbers are
  printed; `NIMAN_PERF=1` holds the bars.
- **Round trips** (`test/perf/sync_round_trips_test.dart`): what a run asks of
  a server 30 ms away with no collection ETags, whose listings are 71 of the
  requests. The requests are asserted; the times are this PC's, debug
  (2026-12-29):

  | Run | Before | After |
  |---|---|---|
  | 60 folders, nothing to do | 71 requests, 2.3 s | 71, 0.8 s |
  | 100 notes edited | 271, 3.9 s | 171, 1.7 s |
  | a folder of 100 notes renamed | 372, 12.1 s | 74, 0.9 s |
  | 160 notes both sides hold already | 232, 8.1 s | 71, 1.6 s |
- **What a run costs the app's isolate** (`test/perf/sync_scan_perf_test.dart`):
  the longest time the calling isolate goes without a turn while a library of
  12,000 files syncs with nothing to do. On the development PC, debug: a full
  run 283 ms before the survey had its worker and 9 after, a quick one 47 and
  3. `sync_engine_test.dart` holds the reason without a clock: such a run
  opens no connection from the calling isolate.
- **On a device** (`integration_test/sync_e2e_test.dart`): the real app
  against a server in its own process — set the destination up from the
  settings screen, first sync, an edit that leaves by itself, then a
  conflict resolved in the merge screen. It needs a device: opening a
  real library uses isolates the headless runner does not give.

## Order of work

1. History: `NoteOps.saveNote` + per-path lock, callers moved over.
2. History store: snapshot policy, manifest, rotation, pins, following
   renames/moves/trash; settings key.
3. Line diff + `DiffView`.
4. History UI (H1–H7), strings in every locale, user docs.
5. Sync, one PR per step:
   1. WebDAV client + fake server + probe (#10, part of #20).
   2. Schema v22: `sync_destinations`, `sync_items`, `sync_ops` +
      secure password store (#12, #19 storage).
   3. Reconcile as a pure function over (local, remote, row) → action,
      unit-tested on every row of the table (#12).
   4. Engine: upload with MKCOL propagation, download with `sync`
      snapshot + temp + rename + hash, delete / trash, pin move (#14,
      #15, #16).
   5. Configuration UI + Test connection + status (#11, part of #28),
      strings in every locale, user docs.
   6. Queue hints from `NoteOps`, triggers, backoff (#18, #19).
   7. Conflicts: automatic non-overlapping merge + `MergeView`
      (#17, #67).
   8. End-to-end tests (#20).
