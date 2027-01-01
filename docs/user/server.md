# The Niman server

A server of your own for your libraries: changes reach your other devices in
seconds, you and other people can write in one note at the same time, every
version of every file is kept, and **the server cannot read any of it** unless
you ask it to. It is one program, or one Docker container.

> **It is new.** It works, and it is still being tried out. Your files stay on
> every device as they always have, and Niman copies the library before its
> first sync with a server. Keep a backup all the same. The way things are
> stored on the server may still change, which may mean uploading the library
> again. [WebDAV and the local folder](sync.md) are still there, and you can go
> back to them at any time.

## Run it

**With Docker.** Take
[compose.yaml](https://github.com/Nihmar/Niman/blob/main/server/compose.yaml)
and, in its folder:

```bash
docker compose up -d
```

```bash
docker compose logs niman
```

**As a program.** Take `niman-server-…` for your system from the
[releases](https://github.com/Nihmar/Niman/releases) (Linux, Windows, macOS)
and start it. It keeps its data in a folder `niman-data` beside where you
start it.

Either way it prints a **setup code** the first time. Whoever enters that code
owns the server, so do it at once.

| Option | Variable | What it says |
|---|---|---|
| `-data` | `NIMAN_DATA` | the folder of the data |
| `-listen` | `NIMAN_LISTEN` | address and port; `:8484` if you say nothing |
| `-domain` | `NIMAN_DOMAIN` | gets an https certificate for this name by itself; needs port 443 open to the internet. `off` for none, whatever the server's page says |
| `-cert`, `-key` | `NIMAN_CERT`, `NIMAN_KEY` | a certificate of yours |
| | `NIMAN_BACKUP` | where the backups go; `backup` in the data folder if you say nothing |

### Reaching it from outside

At home, over a VPN or on the local network, `http://192.168.1.10:8484` is
enough. From the internet use **https**: put the server behind the proxy you
already have (it must let WebSockets through, for the path `/v1/live`), or give
it `-domain`. Your notes are encrypted either way; what `http` leaves in sight
is the token your device shows the server.

## Connect a library

1. **Settings → Sync → Niman server.**
2. Enter the address, then the setup code and your name, as others will see it.
3. Say which library: this one, new on the server, or one that is there
   already. When both have files they become one: nothing is deleted, and where
   a file differs you choose.
4. Niman shows your **recovery code**.

### The recovery code

Fifty-six letters and digits, to **write on paper**. If you lose all your
devices it is the only way back in: neither the server nor anyone else can help
you. Whoever has it can read everything you have on the server. It is under
**Sync → Recovery code** whenever you want it, and it changes when you remove a
device.

### Your other devices

On a device already connected: **Sync → Your devices → Add a device**. Open the
link on the other one, or frame its QR code with the camera. The link works
once, for half an hour. It gives access to everything: send it to nobody.

**A lost device**: remove it from the same page. It can no longer sync, and
your keys and your recovery code are changed. What it had already stays on it:
see [encryption on the device](encryption.md).

## Share a library, a folder or a note

- **The library**: **Sync → People → Invite someone**.
- **A folder or a note**: its menu in the tree → **Share…**. It stays where it
  is in your library, and its people see nothing else of yours. A note takes
  the pictures it shows with it. If the notes of a folder show files that are
  outside it, Niman names them and offers to move them into it, or to share
  without them. A shared folder cannot hold another one.

**Moving a file into a shared folder shows it to everyone in it, and moving it
out makes it disappear for them.** Niman says so and asks, before it does it.
Its past versions stay where it was. What another program moves is not asked
about.

For each person you choose:

| | Reads | Writes | Decides who is in |
|---|---|---|---|
| **Can read** | yes | no | no |
| **Can write** | yes | yes | no |
| **Owner** | yes | yes | yes |

The invitation is a link for one person, good once and for three days. They
paste it in Niman under **Sync → Niman server**, and open what you shared as a
library of its own. Send it by a channel you both trust: whoever holds the link
can join.

You can change what someone may do, or remove them. Once removed they receive
nothing new; what they already have stays on their devices. A shared folder of a
library they are still in stays in its place too, to be read only. An owner can
make another owner a writer or a reader: those they let in stay, and the links
they made no longer work. Who joins later can read the past versions too.

Some files stay each person's own, even in a shared library: where you were in
a book, your flashcard reviews, your statistics and your Home.

## Write together

When a note is open on two devices, or by two people, each sees the other's
letters and cursor as they are typed, and the note says who is there. It works
for Markdown and text notes. Undo takes back your own edits, not the other's.

Offline, or in other kinds of file, edits are merged when the devices meet:
word by word in a note, record by record in tasks and the calendar, card by
card on a whiteboard. Only what cannot be merged asks you.

**Sync → Write together live** turns it off on this device.

## Versions and deleted files

- **A note's History → On the server**: its versions from every device, with
  who wrote them. Open one, compare it, restore it.
- **Sync → Deleted on the server**: files deleted from any device, to take
  back, or to delete for ever with all their versions.

The server keeps every version for a day, then one every ten minutes for a
month, then one a day, and always what a deleted file said last. The server's
page changes that, and can set a day after which old versions and deleted files
go for good.

## A readable copy on the server

**Sync → Readable copy on the server** makes the server write the library's
files in a folder too (`plain` in its data), to open them there and to back
them up with your own tools. Only the owner of the library can turn it on, and
everyone in it can see that it is on, because then **whoever runs the server can
read the notes**.

It is **read only**: a change made in that folder reaches no device, and the
server may write over it. Turning it off deletes the folder and gives the
library a new key.

## The server's page

Open the server's address in a browser: state, space and how much of it is new
in the last 30 days, devices, changes, errors, and a few settings: who may add a
library, space for each library, how long versions are kept, backups.

- **Look once a day for a newer version** asks GitHub, and says on the page when
  there is one. It is off until you turn it on, and it installs nothing.
- **Name on the internet** is the option `-domain`, written here: the server gets a
  certificate for that name at its next start. If you can no longer reach it,
  start it with `-domain off`. Choose it before you connect your devices:
  the address becomes `https://` and that name, and to a device a new address is
  a new server. Those already connected enter again, the first with your
  **recovery code**, the others with a link from it.

A code opens it, from **Sync → The server's page**
in the app of the server's owner, or from:

```bash
niman-server code
```

With Docker: `docker compose exec niman /niman-server code`. The page answers
on the local network only, until you say otherwise in it. It never shows a
note, and it does not know the names of encrypted libraries.

## Backups and upgrades

The server's data cannot be rebuilt from anywhere else, so back it up: from the
page, on a schedule, or with

```bash
niman-server backup /path/to/folder
```

while it runs, in a folder that is not the data folder itself. The copy is as
encrypted as the original. To restore it, put it
in place of the data folder. The devices notice that the server went back in
time, compare everything, and delete nothing.

To upgrade, replace the program or the image (`docker compose pull`, then
`docker compose up -d`). Keep app and server within a version or two of each
other: when they are too far apart, the app says which one to update.

## What the server knows

Even without reading anything, it sees how many files there are and about how
big, when each one changes and from which device and address, who is in which
library and with what role, and which file is open on two devices. It does not
see names, folders, text, tags, or the names of people.

Niman's encryption has not been reviewed by anyone other than its author.
