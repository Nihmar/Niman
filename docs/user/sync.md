# Sync

Ways to have the same library on more than one device: let Niman sync it
with a WebDAV server, with [a server of its own](server.md), or with a folder
that another tool keeps in sync, or copy the folder with a tool of your own.

| | WebDAV | [Niman server](server.md) | Local folder |
|---|---|---|---|
| Needs | a server you have | a program or a container to run | another sync tool |
| Changes arrive | within a minute | in seconds, live in an open note | when the tool brings them |
| The server can read the notes | yes | no, unless you ask | — |
| Other people | whoever has the password | each with their own rights | — |
| Versions of every device | no | yes | no |

## WebDAV sync

Niman syncs a library with a folder on any WebDAV server: Nextcloud,
ownCloud, a NAS (OpenMediaVault, Synology, QNAP), Apache or nginx with
WebDAV. Each library has its own destination, set on each device — a
library at home can go to the NAS and one at work to the office server.

### Set it up

1. **Settings → Sync.**
2. **Folder address**: the address of the folder on the server, as the
   server shows it, for example `https://cloud.example.com/remote.php/dav/files/you/Notes/`
   or `http://10.8.0.1:8080/webdav/Niman/`. The folder must already
   exist. `http://` works too — fine over a VPN or on your home network,
   where nothing travels over the open internet.
3. **User** and **Password**, or leave both empty if the server asks for
   none. The password is kept in the device's keychain (Android
   Keystore, Windows Credential Manager, the Linux keyring, the Apple
   Keychain, which on a Mac whose build lacks the keychain entitlement is
   the login keychain), never in the library's files.
4. **Test connection.** Niman tries reading, writing, renaming and
   deleting in a temporary folder on the server, removes it, and tells
   you what the server can do. A server that lacks some features (no
   ETags, no protected writes — common on small NAS WebDAV plugins) runs
   in **compatible mode**: sync works the same, with a few more requests.
5. **Save.** The first sync starts with a summary of what it will upload
   and download. **The first sync deletes nothing**, here or on the
   server: files on both sides are compared by content, identical ones
   are left alone.

### Syncing

Once the first sync is done, Niman syncs by itself:

- **a few seconds after you stop editing**: only the files you changed
  are sent, one small request each (while you keep typing, at the
  latest after a minute);
- **when you leave the app**, if something is still waiting — on an
  iPhone or iPad, which stops an app it no longer shows, a sync under way
  then gets about half a minute to finish;
- **when the library opens and when you come back to the app**, and
  **every minute while it is open**: a full comparison with the server,
  which brings in what changed on other devices;
- **as soon as the network comes back** after an outage.

A full comparison asks the server for the files of every folder — unless
the server says a folder has not changed since the last time. Servers that
give their folders an ETag which changes with anything under them
(Nextcloud, ownCloud and the like; Settings → Sync → *Test connection*
finds out) let Niman skip such a folder, and everything under it, using what
it listed then; on a big library a quiet run is one request instead of one
per folder. A server that does not give them is walked folder by folder,
four at a time. Transfers go four at a time too.

What else a server can do is found out by the same test, and used only
there: a folder you rename is renamed on the server in one go, and not file
by file; files that are already the same on both sides are recognized
without downloading them. On a server that can do neither, sync gives the
same result with more requests. After an update that teaches Niman to use
more of a server, the next sync runs the test again by itself.

You can also sync by hand at any time: **Sync now** in the library's menu
on a wide window (the library item at the head of the rail), the **Sync**
row of **More** on a phone, which opens the sync's panel with its **Sync
now**, or **Sync now** in Settings → Sync. A manual sync shows a
progress bar under the tree; an automatic one only turns the glyph on the
library item. You can keep writing either
way. Open notes are saved before a manual sync, and a note that sync
updated is reloaded.

The **panel** — the status, what is queued or failed, the conflicts, *Sync
now* and the settings — is opened from the **Sync** row of **More** on a
phone, which says the state at its right (a conflict in the warning color).
On a wide window the library item of the rail carries the sync's state on its
corner: a dot in the status' color when the last run left something to look
at, a small turning glyph while one runs. Its menu has the status line, with
**Resolve** (or **Show**) opening the panel as a pop-up, and **Sync now**.
More carries the same dot on its bar item.

On a desktop the sync settings open as a floating window over the note,
so the tree and the open note stay where they are; on a phone they are a
page.

#### When to sync

In Settings → Sync:

- **Automatically**: off, Niman syncs only when you ask.
- **Check the server every** 1, 5, 15 or 30 minutes, or **Never** (then
  only after edits and when the app opens). Each check lists every
  folder on the server: on a large library over a slow VPN, 5 minutes is
  kinder to the battery.
- **Wi-Fi only** (phones): on mobile data nothing syncs by itself; the
  changes wait, and go out when you are back on Wi-Fi. **Sync now** still
  works on mobile data.

#### Offline

Changes made without a connection wait in a queue that survives closing
the app. Niman tries again after 5 seconds, then 10, 20… up to every 10
minutes, and right away when the network comes back. The panel shows how
many changes are waiting and when the next try is; **Try again** goes
now.

A single file the server refuses does not hold up the others: it is
listed among the failed ones, and the rest syncs. A large attachment
whose upload fails while everything else goes through usually means the
server limits the size of uploads — on a server behind nginx
(OpenMediaVault's WebDAV, for one) that is `client_max_body_size`, 1 MB
unless it is set: `client_max_body_size 0;` lifts it.

Some problems need you, and automatic syncing pauses until you act: a
rejected password (update it), a missing folder on the server (fix the
address), or a sync that would remove many files (tap **Sync now** to
see what and decide). Syncing by hand lifts the pause.

What travels: every note and attachment, plus the library's
`.niman/settings.json`, `.niman/counters.json`, its [Home](home.md)
(`.niman/home.json`), where each book and PDF
was left (`.niman/reading.json`) and personal dictionary
(`.niman/dictionary.txt`, the words added with *Add to dictionary*) and
the state of your flashcard reviews (`.niman/review.json`, merged card by
card) and the daily totals of your [statistics](statistics.md)
(`.niman/activity.json`, each device's own). What stays on each
device: `.trash/`, `.history/`, the place of a
[book opened from outside a library](organization.md#a-book-opened-from-outside-a-library)
(it is in no library), any other dot folder (a `.git/`, for
example), and the files the operating system drops into folders
(`Thumbs.db`, `desktop.ini`).

### Deletions and the trash

- A file you delete here (into the trash, or for good) is deleted on the
  server at the next sync.
- A file that disappeared from the server — deleted on another device —
  is **moved to this device's trash**, never deleted outright. After such
  a sync a message offers **Show**, which opens the trash.
- The library's own files (`.niman/settings.json`, `.niman/counters.json`,
  `.niman/home.json`, `.niman/reading.json`, `.niman/review.json`,
  `.niman/activity.json`, `.niman/dictionary.txt`) are never deleted by a sync: if one goes
  missing on one side, it is put back from the other.
- If a sync would remove more than 10 files and more than half of the
  library, Niman stops and asks first. That is what a wrong address, an
  unmounted NAS disk or a folder emptied by mistake looks like.

### Conflicts

A note changed both here and on the server since the last sync is merged
when the edits are in different places: your new line at the end and the
title someone fixed on another device both survive, and so do two edits in
one paragraph when they are in different words. You are not asked anything. The note's [history](organization.md#history) keeps the
text the merge replaced.

Only edits to the **same words** need you. Those files stay untouched on
both sides, the library item at the head of the rail (on a wide window) and
the **Sync** row of **More** (on a phone) get a dot, and **Resolve** in the
sync's panel opens the merge:

- everything that merged by itself is already there, marked with where it
  came from;
- each overlap shows both versions with a choice — **Mine**, **Theirs**
  or **Both**;
- **Save the merge** writes the result here and on the server;
- or keep one whole copy: **Keep this device's** uploads yours, **Keep
  the server's** replaces yours (which stays in the history).

On a desktop the merge opens as a floating window over the note, so the
tree and the open note stay where they are; on a phone it is a page.

If either copy changes while the screen is open (another device syncs
again, or you keep typing in the note), nothing is written: the conflict
is read again and you choose over what is there now.

A note with no version in common (created on both devices, or synced
so long ago that its history no longer has the shared version) still
merges, but nothing is taken on its own. The lines both copies share
stay, and every place they differ is a **Mine** / **Theirs** / **Both**
choice. An attachment cannot be merged: you keep one whole copy.

The task lists (`todo.txt` and `done.txt` at the top of the library)
never ask: each line is one task, so they merge line by line. A task
added on either device is kept, one removed or checked on either device
goes, and a task edited differently on both keeps both edits, for you
to tidy. Two lists started separately on two devices become one list
with the tasks of both.

The calendar (`calendar.txt`) never asks either, and it goes one further:
the two devices' **day lines are paired by their date**, and the events
of one day merge as a set. Two devices that each add an event to the same
day end up with one line holding both events, in time order — an event
added on either side is in, an event removed on either side is out, one
added on both is in once. Every line keeps its own line ending, so a file
written on Windows and Linux comes back with each line as it was. A goal
line is prose, not a set of items: two devices that edit the same goal
differently keep both lines, as two edits of one task do.

A [whiteboard](whiteboard.md) merges card by card and arrow by arrow, never by
lines: what the two devices did to different cards is all kept, and when both
rewrote the same text, both texts stay, on two cards. Where there is no
version in common, or a copy that is no JSON Canvas, you keep one whole copy, as
of an attachment.

Library settings (`.niman/settings.json`) never conflict: they merge
setting by setting. A setting changed on one device only is kept; the
same setting changed differently on both takes the device that saved
last. A settings file that is broken on either side — a half-written
copy from another tool, a hand edit here that is not valid JSON — is
not merged and not sent over the other: the sync reports it as a
conflict and leaves both copies where they are, so a good file is never
replaced by a broken one, on this device or on the server.
The Home (`.niman/home.json`) merges the same way, tile by tile: a
tile moved on one device and another hidden on the other keep both
changes.
Template counters (`.niman/counters.json`) keep the highest number
either device reached, so a number is never handed out twice. The
personal dictionary merges word by word: a word added on either device
is kept, one removed on either goes, and the spell check knows the new
words as soon as they arrive.

### When something goes wrong

The sync's panel says what stopped a sync, and nothing is
touched when it stops:

| Message | What to do |
|---|---|
| Server not reachable | Check the network or the VPN, then **Try again**. Your changes wait and go out by themselves. |
| Password rejected by the server | **Update password** in the WebDAV settings. |
| The folder on the server is gone | Recreate it or fix the address. |
| Waiting for your confirmation | An automatic sync would have removed many files: **Sync now** shows what, and asks. |
| Waiting for Wi-Fi | **Wi-Fi only** is on and the phone is on mobile data. |
| Not synced · N | Those files are tried again at the next sync (a full disk on the server, for example). |
| The certificate for *address* is not trusted | The server presented a TLS certificate the device cannot verify — an OpenMediaVault NAS, for one, ships a self-signed one — so the handshake stopped before anything was sent. The failure names the address and the certificate's fingerprint. **Trust this certificate** in the WebDAV settings shows that fingerprint and, when you confirm it, accepts **that one certificate, for that one server, on this device** — no other certificate is ever accepted, here or anywhere else in Niman. Trust it only if the fingerprint matches the one the server's owner gave you; if it does not, use `http://` on a network you trust instead (step 2). The trust lives in the destination's settings, and **Forget** on the same row takes it back. If your address redirects to another server and that one's certificate is refused, the failure names that other server and offers nothing to trust: fix the certificate there, or enter that server's address directly. |

### Change or disconnect

In Settings → Sync:

- **Address, user and password** changes the destination. A different
  address or user makes the next sync a first sync again (which deletes
  nothing). Leave the password empty to keep the saved one.
- **Test the server again** refreshes what Niman knows about the server
  (it also does so by itself every 30 days).
- **Certificate trusted** (only when a self-signed certificate was
  confirmed) forgets it: the next sync needs the certificate confirmed
  again. It is per device, so another device trusts it separately.
- **Disconnect this library** stops syncing on this device and forgets
  the password. No file is deleted, here or on the server.

Forgetting a library disconnects it too, from wherever it is done — the
home screen, the switch screen or the library window.

## A folder another tool syncs

If you already use Syncthing, Dropbox, OneDrive or Google Drive's desktop
app, Niman can sync the library with a folder of that tool instead of a
server: **Settings → Sync**, choose **Local folder** instead of *WebDAV
server*, pick the folder and test it. The library is synced with it the
way it is with a server — the same quick and full runs, the same conflict
screen and merges, the same trash — and the tool carries the folder to your
other devices, where Niman syncs that device's library with its copy.

- **It is a second copy, not the library.** Give the sync its own folder,
  empty or with a library's files in it (a folder of Niman's own other
  device, say), and keep the library itself elsewhere: syncing the library's
  own folder with another tool as well is the copy below, and the two would
  fight.
- **Files are written whole.** An upload goes to a temporary file
  (`….niman-tmp`) beside its name and is renamed onto it when complete, so
  the other tool never reads half a note. The temporary files are short-lived
  and Niman never lists them; if your tool syncs hidden files, they pass
  through it for a moment.
- **A change made by the other tool is a change on the server.** When
  Syncthing or Dropbox brings in another device's edit, the next run takes
  it — and when both sides changed the same note since, that is a conflict,
  as with a server. Edits are told apart by the file's size and modification
  time, so a tool that rewrites a file without touching its time hides the
  edit; those tools keep it.
- **Folders are looked at one by one** — there is no folder ETag to skip an
  unchanged one by — which on a local disk costs little.
- **The folder is not there** — a drive not connected, a folder moved —
  is treated like a server that cannot be reached: the run fails quietly,
  tries again a little later, and works once the folder is back.
- **Nothing leaves the device through Niman**, and nothing is listening to
  the network: the folder is served to the sync on the loopback only, behind
  a password drawn anew each time it starts, for as long as the library is
  open.
- **Android** needs the same *All files access* a library does, and the
  folder is picked the way a library is. **iOS** can reach only the folders
  in Niman's own storage (*On My iPhone › Niman*), so there the folder has to
  be one that another app puts files into there; see [platforms](platforms.md#ios).

## Copying the folder yourself

A library is a plain folder with its settings in `.niman/`, so any tool
that copies folders works too (Syncthing, a Nextcloud client, rsync, a
USB stick). Everything travels: notes, folders, templates, settings,
trash, history — except how the library looks on each device (tree
width, text size, editor), which stays with the device.

- Close the library on both sides before copying, to avoid half-written
  files (note writes themselves are atomic: temp file + rename).
- The search index is not in the folder; it is rebuilt from disk when
  needed.
- Unknown `settings.json` keys are kept, so a newer app version's
  settings survive a round trip through an older one.
- Don't combine the two: a folder synced by another tool *and* by Niman's
  WebDAV sync sees every change twice.
