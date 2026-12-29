# A sync server for shared, encrypted libraries: design

**Status: proposal, 2026-12-29, on 0.6.1.** Nothing is built and nothing is
approved. The decisions that are the owner's are at the end.

[sync-server.md](sync-server.md) (2026-12-22) asked whether one person with
several devices needs a server of Niman's own, and answered with a small
WebDAV server in Dart. The requirements are now different:

- the history of changes, kept on the server;
- several users;
- edits made at the same time;
- end-to-end encryption;
- one executable, or a Docker container. It need not speak WebDAV.

WebDAV and the local folder stay supported.

## In short

- **The server is an ordered log of encrypted commits.** It gives each commit
  a number, refuses one based on an old version, tells the other devices, and
  checks who may write. It cannot read a note, so it cannot merge or search:
  the devices do both, as they do today.
- **The app keeps its sync engine.** An adapter inside the app encrypts, and
  shows the engine the WebDAV server it already speaks to, as the *Local
  folder* destination does (#1493).
- **"At the same time" comes in two steps.** First, edits that merge within
  seconds. Later, and only if that is not enough, live typing with cursors.
  Neither needs a CRDT.
- **The first piece of work is in the editor and needs no server.** Today an
  open note with unsaved text does not take in a change that arrives: its next
  save goes over it. This is true with WebDAV too.
- **Go for the server**, in place of Dart: the server shares almost no code
  with the app once it cannot read the notes, and Go gives the one executable.
- **The price** is a second language, a cryptographic format that is hard to
  change once in use, and security releases for as long as anyone runs it.

## What still holds from the first evaluation

| Conclusion of 2026-12-22 | Now |
|---|---|
| The server never merges; it refuses a write based on an old version | **Holds**, and encryption makes it the only choice |
| A change feed, and a signal that only says "something is new" | **Holds** |
| Keep one engine in the app, not two | **Holds**, by another way: an adapter in the app |
| A million notes: the cost of the local walk is the app's | **Holds**: no server helps |
| Android and iOS with the app closed: little can be done | **Holds** |
| Each user hosts it on their own machine | **Holds** |
| It speaks WebDAV | **Falls**: a WebDAV client shows the server paths and text |
| Plain `.md` files on the server, disk as the source of truth there | **Falls** on the server. Each device keeps its plain files, and they stay the source of truth |
| The journal can be rebuilt from the folder | **Falls**: the server's data must be backed up |
| Dart | **Falls**: see [The language](#4-the-language) |
| One user, a token a device | **Falls** for the user, **holds** for the token |
| History on the server: later | **Falls**: the log is the history |

## 1. The four requirements and where they collide

### Encryption against the other three

| | Without end-to-end encryption | With it | What it costs |
|---|---|---|---|
| Plain files on the server | a folder one can open and back up | encrypted objects | To have them on the NAS, a device with the key must live there (below) |
| History on the server | can be compared there, stored as deltas | whole encrypted versions, compared on the device | More space; the device downloads a version to show it |
| Merging | server or device | device only | Nothing: it is already so |
| Search | could be on the server | device only | Nothing: it is already so (FTS5) |
| Web access | possible | no | Not asked for |
| Live editing | server may transform | server only orders | The device does the work (below) |
| Lost keys | the owner of the server recovers the data | the server's copy is useless | Every device still holds its plain files |

**Recommended: encryption always on, no plain mode.** Two modes would be two
storage formats, two history implementations and two threat models. Whoever
wants no encryption has WebDAV.

**Plain files on the NAS** are still possible with a *mirror*: a device that
belongs to the library and writes it to a folder. A desktop Niman does it
today. A mirror without a window is a later addition. A mirror on the same
machine as the server gives that machine the key: a choice the user makes
knowingly.

**Encryption alone needs no server.** An encrypting layer over WebDAV would
give it to one person, without the feed, the people or the history. It is the
fallback if the rest is not wanted.

### Edits at the same time

Three things in today's code decide what happens when two people write in one
note:

1. **An editor with unsaved text ignores the change.** `NoteSession.reload`
   returns when the buffer is dirty ("the disk converges on the next save
   instead"). That save replaces the version the sync just wrote; the other
   person's text survives only in this device's history (#1055, with a notice
   that the note changed on disk), and the save is then uploaded as the newest.
   At one check a minute this is rare. With changes arriving in seconds and two
   people typing, it would happen all the time.
2. **The merge works on lines, and a Markdown paragraph is one line.** Two
   edits in one paragraph, even at its two ends, are a conflict for
   `mergeThreeWay`.
3. **A save happens 0.5 s after typing stops** (5 s at most, longer for huge
   notes), and an automatic
   sync 5 s after that. The second wait is short enough to cut to one second
   when a run costs one request.

So "simultaneous" is proposed in two levels:

| | A. Merged within seconds | B. Live |
|---|---|---|
| What the user sees | the other's paragraph appears a few seconds later | letters and cursors as they are typed |
| Needs | the editor to merge what arrives into unsaved text; the merge to go down to words; the feed and the signal | level A, plus a live channel, operations, cursors, and undo that skips the other's edits |
| Works offline | yes: it is the same merge | no: it falls back to A |
| Same sentence, same moment | the conflict screen | both edits land, perhaps as nonsense |
| Cost | medium, half of it useful to WebDAV users now | large, most of it in the editor |

**Recommended: A, then use it, then decide on B.** For two or three people who
rarely write in one paragraph, A may be all that is needed.

### Live editing without a CRDT

The usual answer is a CRDT. It fits badly here:

- **The file is the truth.** Any program may rewrite the `.md`. A stored CRDT
  is a second truth beside it, to be reconciled at every outside edit.
- **It must be stored for ever**, for every note, or devices cannot merge.
- **The Dart libraries are young.** All of pub.dev's candidates come from
  single authors: [crdt_lf](https://pub.dev/packages/crdt_lf) (pure Dart,
  verified publisher, active), [yjs_dart](https://pub.dev/packages/yjs_dart)
  (unverified uploader, last push February 2026),
  [y_crdt](https://pub.dev/packages/y_crdt) (Rust through WebAssembly),
  [loro_dart](https://pub.dev/packages/loro_dart) (discontinued).
  [Yjs](https://github.com/yjs/yjs), [Yrs](https://github.com/y-crdt/y-crdt)
  and [Automerge](https://github.com/automerge/automerge) list no Dart binding.

With a server that puts edits in order, a CRDT is not required. The author of
CodeMirror chose operational transformation with a central authority
[for that reason](https://marijnhaverbeke.nl/blog/collaborative-editing-cm.html),
naming the extra data a CRDT keeps for every character. CodeMirror's own
authority [rebases or rejects late edits](https://codemirror.net/examples/collab/),
and a server that cannot read cannot rebase. The variant proposed:

- A device sends one encrypted batch at a time, with the number it was based
  on. The server **accepts every batch and numbers it**, reading nothing.
- Every device transforms a batch over the ones numbered between its base and
  itself. All do the same sum in the same order, so all reach the same text.
- The session starts from a committed version of the file and is **thrown away**
  when it ends. What lasts is the file and its commits.
- An edit from another program is compared with the last text written and
  becomes one more batch. A device that was away too long merges as in level A.

**Tried** with a throwaway simulation (Python, not in the repository): 26,195
random sessions of 2 to 5 writers, 5.2 million steps, with delays and writers
going offline while typing. Every session ended with the same text for all. It
proves the texts agree, not that the result reads well, and it had no editor,
no undo and no surrogate pairs in it.

The hard part of B is the editor: undo steps are ranges (`EditHistory`) that
must move under the other's edits, and a remote edit must wait while the
keyboard is composing a word.

### By kind of file

| Files | Level A | Level B |
|---|---|---|
| `.md`, `.txt` | merge by lines, then by words | yes |
| `todo.txt`, `done.txt`, `calendar.txt` | the record merges there are | no |
| `.canvas` | the merge by card there is | no; cards moving live is another project |
| `.niman/` state | the merges by key there are, after the split below | no |
| Attachments, books | whole files; both changed: the user chooses | no |

### The `.niman/` files assume one person

Shared as they are, two people's states would mix: `reading.json` keeps the
later place in a book, whoever was reading; `review.json` the later grade of a
card; `activity.json` adds up everyone's hours.

| One per person | Shared by all |
|---|---|
| `reading.json`, `review.json`, `activity.json`, `home.json` | `settings.json`, `counters.json`, `dictionary.txt`, `books.json` |

The adapter can do this alone: it stores the personal files on the server under
the member's own name and key, and the file on each device's disk stays where
it is. Nothing changes for WebDAV. Still open: reminders in a shared
`todo.txt` would ring for everyone.

## 2. People, sharing and keys

- **A library is the unit of sharing.** One key set, one member list. No
  permissions by folder: a folder to share is a library of its own.
- **Three roles.** *Owner* manages people, *editor* writes, *reader* reads. The
  server enforces who writes, encryption who reads. A reader needs a read-only
  mode the app does not have.
- **No passwords.** Each device makes its own keys (one to sign, one to
  receive secrets) and gets a random token for the server. Nothing to guess,
  nothing to reset.

| Event | What happens |
|---|---|
| **First start** | The server prints a one-time setup code; the first device uses it and becomes the owner |
| **A new library** | The device draws the library key and seals it to its own public key |
| **Another device of mine** | A QR code or a link from a device already in |
| **Another person** | A link with a role, single use, valid three days. It carries the secret and the owner's fingerprint, so the server cannot slip in a key of its own. Whoever holds the link can join: it travels by a channel both trust |
| **A device lost, a person removed** | The server refuses its token at once. An owner's device draws a new library key and seals it to those who remain. What was already read cannot be taken back |
| **Joining late** | The newcomer reads the past too: each new key carries the one before it |
| **Recovery** | A code to print, which is simply one more device kept on paper. All devices and the code lost: the server's copy is lost, the files on the devices are not |

**Not MLS** ([OpenMLS](https://github.com/openmls/openmls)): it makes past
messages unreadable to newcomers, the opposite of a shared history, and brings
Rust into every app.

### What is encrypted

Everything is encrypted on the device with XChaCha20-Poly1305. Files are cut
into pieces of 4 MiB, compressed first. An object's name is the hash of its
encrypted bytes, so the server can check it without the key. The entry of a
file (path, size, date, hash of the plain text, list of pieces) is encrypted
and signed by the device that wrote it.

A path becomes a keyed hash, so the server can tell "the same file" without
learning its name, and can refuse two files created at one path at once.

**What the server still sees:**

- how many files there are, and their approximate size;
- which hidden path changed, when, and from which device and address;
- who is in which library, with what role;
- which note is open on two devices, during a live session.

It does not see names, folders, text, tags, or the names of people and devices.
[Obsidian Sync](https://obsidian.md/help/sync/security) declares a similar list.
Padding sizes is left out of the first version.

### The libraries

- **In the app:** [sodium](https://pub.dev/packages/sodium), the bindings of
  libsodium: active, all five platforms, sealed boxes included. It compiles
  libsodium during the build, which has to be tried on all five.
  [cryptography](https://pub.dev/packages/cryptography) is the fallback: pure
  Dart, no sealed boxes, last release 13 months ago. Neither page mentions an
  audit of the Dart code.
- **On the server:** SHA-256, Ed25519 and TLS, all in Go's standard library.

## 3. The protocol

HTTP with JSON for the envelope and binary bodies; one WebSocket for the
signal and, later, the live batches. Everything under `/v1`.

| Call | Does |
|---|---|
| `GET /v1/info` | Protocol versions spoken, limits |
| `GET …/changes?after=N` | The commits after number N, in pages; an answer of its own when N is too old or belongs to another server state |
| `GET …/heads` | The current entry of every file, in pages: a new device |
| `POST …/commits` | One or more files, all or none. Each names the version it replaces. Small contents travel inside |
| `PUT` / `GET …/objects/<hash>` | One piece of a large file |
| `GET …/files/<id>/versions` | The history of one file |
| `GET …/live` | The WebSocket |

- **A commit that finds a newer version is refused whole**, and the answer says
  which files moved. This is `If-Match`, over many files.
- **A rename** is one commit: entries removed and added, no content sent. A
  folder of 6,000 notes is one request of about 1 MB (estimated).
- **Resuming an upload needs no protocol**: the device asks which pieces are
  missing. The commit comes last, so half a file is never visible.
- **The signal carries only a number.** Lost, it costs time, not correctness.
- **Each commit is chained by hash to the one before.** A device remembers the
  last it saw. A server restored from an old backup, or one that rewrites its
  past, is noticed: the device compares everything again and deletes nothing.
- **Versions.** The server speaks the current protocol and the one before. The
  encrypted format carries its own version. A device that meets something newer
  stops and asks for an update; it never skips it.

### How the app meets it

`LocalFolderServer` already shows the engine a folder as a WebDAV server on the
loopback. The adapter does the same with the server's state:

| The engine asks | The adapter does |
|---|---|
| a listing | answers from its copy of the file list, kept current by the feed: no network |
| ETags of files and folders | the number of the last commit under them, so unchanged folders are skipped (#1492) |
| `GET`, `PUT` with `If-Match` | downloads and decrypts; encrypts and commits, 412 when refused |
| `MOVE` | one commit |
| checksums | the plain text's hash, from the entry |

The planner, the merges, the conflict screen, the scheduler and the mass
deletion guard stay as they are. The scheduler gains one trigger: the signal.
The adapter gets a folder of its own beside `lib/src/sync/local/`. The work
under way on `feat/webdav-sync-faster` (a folder moved in one request,
checksums, overlapping listings) serves it too. What the engine cannot say
through WebDAV is one commit for a rename *and* the links it rewrites; that
comes later, if it matters.

## 4. The language

| | Go | Dart | Rust |
|---|---|---|---|
| One file to run, with SQLite | yes, with [SQLite free of C](https://pkg.go.dev/modernc.org/sqlite) | [no: a folder](https://dart.dev/tools/dart-build), since SQLite comes by build hooks | yes |
| Built for the others from one machine | yes: Linux arm64, Windows and macOS tried here | [Linux targets only](https://dart.dev/tools/dart-compile) | yes, with a toolchain for each |
| Docker, amd64 and arm64 | an empty image and the file | [an official small image, about 10 MB](https://hub.docker.com/_/dart) | as Go |
| Memory, bare HTTP server after 5,000 uploads of 20 KB | 14 MB | 12 MB | not measured |
| Cryptography the server needs | standard library | a package | packages |
| CRDT libraries | [ygo](https://github.com/reearth/ygo) | young | the best: Yrs, Loro, Automerge |
| Code shared with the app | none | little: the shapes of the messages | none |
| Known to the project | no | yes | no |

**Recommended: Go.** Three findings changed the answer:

- **There is little to share.** The planner, the merges and the encryption run
  only on the device. A server that cannot read needs none of them.
- **Memory does not decide.** Measured here, Dart uses slightly less. Any claim
  that Go is lighter on a small NAS did not hold in this test (no SQLite in it).
- **The one executable does decide**, and with SQLite only Go and Rust give it.
  Rust's advantage is its CRDT libraries, which this design does not use.

If a second language is unwelcome, Dart is workable: a folder to unzip instead
of one file, and Windows and macOS builds made on their own machines.

The two sides are kept in step by files of examples (messages and encrypted
entries) that the tests of both read, and by the app's sync scenarios run
against the real server. The server would live in this repository, in `server/`.

## 5. Storage, backup, moving

- **SQLite** for commits, members and versions; **files** for the encrypted
  objects, never rewritten. SQLite is
  [about 35% faster than files for 10 KB objects](https://www.sqlite.org/fasterthanfs.html),
  so small notes may go inside it: the prototype decides.
- **History.** Proposed: everything for a day, a version every 10 minutes for a
  month, one a day after that, and the ones named by hand for ever. The server
  can thin it blind, by time and hidden path. An owner can erase a file and its
  past. `.history/` on each device stays as it is.
- **Space.** Versions are whole, not deltas: a novel of 1.5 MB saved every few
  seconds is the bad case, to be measured. Deltas made by the device are
  possible later.
- **Backup** is a command that copies the database, then the objects, with the
  server running. The copy is as encrypted as the original. **A restore needs
  the devices' keys or the recovery code**, not a server password.
- **Upgrade**: replace the file or the image; the database migrates on start,
  after a copy of itself.
- **From WebDAV to the server** is a change of address: a first sync, which
  compares and deletes nothing. **And back** the same way: the files on the
  device are complete. The server's history does not come along.

## 6. What exists already

| Project | Close because | Not taken because |
|---|---|---|
| [Etebase](https://docs.etebase.com/overview) | **The nearest**: encrypted collections with revisions, a sync token, sharing, a [Dart client](https://pub.dev/packages/etebase) by a third party | Python and Django, [AGPL](https://github.com/etesync/server), no executable, no releases; the specifications of [items](https://docs.etebase.com/protocol-specs/items) and [invitations](https://docs.etebase.com/protocol-specs/invitations) read "TBD" |
| [any-sync](https://github.com/anyproto/any-sync) (Anytype) | Go, MIT, encrypted, shared, live | [Several services with MongoDB, Redis and S3 storage, about 1 GB of memory](https://github.com/anyproto/any-sync-dockercompose); objects of its own, not files; no Dart client found |
| [Keyhive](https://github.com/inkandswitch/keyhive) | Research on exactly this: encryption, groups, live | Rust, opened as a [pre-alpha](https://www.inkandswitch.com/keyhive/notebook/) and still changing; no Dart binding found |
| [SimpleSync](https://github.com/jirkacepelka/SimpleSync) | The same shape in Go: commits on a base, roles, versions, a signal | No encryption, by its own words; very young |
| [fast-note-sync-service](https://github.com/haierkeys/fast-note-sync-service) | Go, history, several users, active | The server reads the notes |
| [Relay](https://github.com/No-Instructions/Relay) | Live Markdown on real files, with Yjs | Its login and permission server is proprietary; no end-to-end encryption stated |
| [Obsidian LiveSync](https://github.com/vrtmrz/obsidian-livesync) | Encryption, near live | CouchDB, one person |

Nothing found has the four requirements, plain files on the device and a single
executable. Etebase deserves a day of trial before writing a server: it would
save the most work. SimpleSync and any-sync's member list are worth reading.
[Joplin](https://joplinapp.org/help/dev/spec/server_sharing_e2ee) shows the
trap to avoid: against a server that swaps keys, its users must compare
fingerprints by hand. Here the invitation carries the fingerprint.

## 7. Security on the internet

| Threat | Answer | What remains |
|---|---|---|
| Someone reads the disk, a backup or the traffic | Encryption on the device; TLS | The metadata listed above |
| The server's administrator is curious | The same | The same |
| The server is taken over | It cannot forge a commit (signatures) or a member (invitation) | It can delete, withhold, or show two people different pasts; the last is not detected |
| A server goes back in time | The chain of commits | None if the device has seen more |
| A removed person | Token refused, new key | They keep what they read |
| A stolen device | Removed from another device | Its files are plain: the device's own encryption protects them |
| A hostile member | Commits are signed, versions restorable | They can read and damage until removed |
| Guessing | 256-bit tokens, kept hashed; no passwords | — |
| Flooding | Limits by address before login and by device after; size of a request, space a library, open connections | A real attack needs the proxy or the provider |
| A flaw in the server | Go's memory safety, few dependencies, runs without privileges | **Someone must publish the fix** |

- **HTTPS** through the user's proxy, or by the server itself with a
  certificate it requests. Plain `http` only on a private network, with a
  warning: the notes are encrypted, the token is not.
- **Before other people use it**, someone other than its author should review
  the encryption. This is the part where a mistake is invisible.

## The phases

Each is useful if the next never comes. The estimates are guesses made before
any of it is written; for comparison, the present sync (`lib/src/sync/`) is
about 11,700 lines, comments included.

| Phase | What the user gets | Work | Estimate |
|---|---|---|---|
| **0. The editor merges** | Two devices on one note stop overwriting each other, **with WebDAV too** | Merge into unsaved text, by words inside a line, keeping the caret | about 1,000 lines, delicate |
| **Prototype** | Nothing: an answer | Below | about 1,500 lines, to throw away |
| **1. One person** | Encryption, changes in seconds, uploads that resume | Server, adapter, keys, a second device, recovery code, settings, packages | 6,000–8,000 lines, the largest |
| **2. History** | The versions of every device in the History screen, deleted files back | Versions, thinning, backup command | 1,500–2,500 |
| **3. People** | Shared libraries | Invitations, roles, read-only mode, removal, personal state, who wrote what | 3,000–4,000 |
| **4. Live** | Letters and cursors | Live channel, transformation, undo, presence | 3,000–5,000, most risk in the editor |

Phase 1 must already carry phase 3's format (signatures, member list, key
generations): changing the format later means encrypting every library again.

### The prototype

**The riskiest assumption is that the present engine can run unchanged over an
encrypted server.** If it cannot, a second engine is needed and phase 1 roughly
doubles.

- **Make:** a Go server with `changes`, `heads`, `commits` and the signal; the
  adapter, started from `LocalFolderServer`; one key in a file. No accounts, no
  interface.
- **Run:** the two-device scenarios of `sync_e2e_test.dart` on it, with nothing
  changed but the address.
- **Measure**, against the improved WebDAV client on the same machine, with a
  real library and one of 100,000 files: a run with nothing to do, one edit,
  a folder renamed, the time from one device to the other, the first sync,
  the encryption's speed on a phone, the server's memory with SQLite.
- **Go on if** the scenarios pass without changing the engine, and an edit
  reaches the other device in under 3 seconds, saving included.
- **Stop if** the engine needs changes in its planner, or if Etebase, tried
  beside it, does the same with less.

### Upkeep

- **Security releases.** Go published [five patch releases between 19 August
  and 8 December 2026](https://go.dev/doc/devel/release): each may mean a new
  executable and a new image.
- **Two versions to keep compatible**: people update the app and forget the
  server.
- **CI**: Go tests, builds for five targets, an image for two processors.
- **Support**: certificates, proxies, lost keys. For lost keys there is no help
  to give, and that has to be said before, not after.

## Not verified

- Every estimate of lines and sizes; every speed. Only the memory of two bare
  servers and the simulation of live editing were run.
- That `sodium` builds on the five platforms, and its speed on a phone.
- The memory with SQLite, on a real NAS, on arm64.
- How often two people collide in one paragraph: only use will say.
- That a merge by words reads well in prose.
- A million files: the first list alone is some 200 MB by estimate.
- Etebase's sharing, its key change on removal and its commits of several
  items: its public pages do not say. Its server was not run.
- What is said of the other products comes from their pages and repositories
  on 2026-12-29. None was installed.
- The law: a server with other people's notes, even encrypted, has duties that
  were not looked at.

## Decisions for the owner

| Question | Recommended | The other way |
|---|---|---|
| **Encryption always, with no plain files on the server?** | Yes | A plain mode as well: readable files on the NAS, and close to twice the server work |
| **What does "at the same time" mean?** | Merged within seconds; live decided after using it | Live as a goal from the start: the largest and riskiest phase becomes certain |
| **A second language, Go?** | Yes, for the single executable | Dart: one language, a folder instead of a file |
| **For whom?** | The owner and the people they invite, marked experimental; everyone after a review of the encryption | For every user at once: support and security from the first day |
| **Where to start?** | Phase 0, then the prototype | The prototype first, if the server matters more than today's overwriting |

Settled here unless the owner objects: no permissions by folder, newcomers read
the past, no passwords, a printed recovery code, the server in this repository.
