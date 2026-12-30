# Encryption on the device

A library can be encrypted on a device: its files can then be opened by Niman
only, with a password. You choose it on each device, for each library. It
changes nothing on your other devices or on the server, and it needs no server.

## Turn it on

**Settings → Encryption on this device**, a password of at least eight
characters, **Encrypt the library**. Niman closes the library, encrypts its
files one at a time (each is read back before the plain one goes), and opens it
again. If it is stopped half way, nothing is lost: it goes on the next time.

> **Without the password nobody can open these files again**, on this device.
> Write it down. If the library syncs, its other copies are as they were.

## Every day

- When you open the library Niman asks for the password.
- **Open without asking on this device** leaves the key with the system's own
  keychain. It protects the files if the disk is taken or copied, not from
  someone who can use your device.
- **Lock now** closes the library and forgets the key.
- **Change the password** is at once: the files are not encrypted again.
- **Remove the encryption** gives every file back as it was.

## What it covers

The text of notes, attachments, books, the trash, the history, and what Niman
keeps about them outside the library: the search index, thumbnails, covers and
drafts.

## What it does not

- **The names of files and folders** can still be read, and so can their dates
  and about how big they are.
- **What was there before.** Files you had in the clear may be recovered from
  the storage, on an SSD or a phone above all, until it is written over. Copies
  made by other programs stay as they are.
- **A file you open in another program**, and a few that Niman hands to the
  system to show (a video, a recording), is a readable copy for as long as it
  is needed. It is deleted when the library is locked and when Niman starts.
  What another program changes in it does not come back to the library.
- **Names in Niman's settings and log**: the folder of the library, the notes
  you had open.
- **An open library.** While it is open, whoever uses the device can read it.

## What works differently

- **Other programs** see files ending in `.sealed` and cannot open them. A sync
  tool of your own would copy them encrypted; Niman's own [sync](sync.md) sends
  the notes as they are, or encrypted for [the Niman server](server.md).
- **Widgets** show nothing of an encrypted library.
- **Reminders** ring without saying what they are about, and only the ones set
  before the library was last locked.
- A file put in the folder by another program is encrypted the next time the
  library opens.
- Do not delete `.niman-sealed.json` in the library's folder: it holds the key,
  under your password.
