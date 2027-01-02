# Attachments

Every file of a library that is not a note or a [whiteboard](whiteboard.md),
in one place: pictures, recordings,
documents, whatever was pasted, dropped, imported or synced in. The attachment
manager says what each one takes, which notes use it, and lets you act on many
at once.

Open it from:

- the library's menu in the rail, on a wide window: a window over the note,
  as the trash is;
- **More** on a phone, a page of its own;
- the command palette: *Manage attachments*;
- **Settings → Folders and paths**, under the attachments folder.

It is a tool, not a place, so it is not in
[Settings → Navigation](settings.md#navigation); attachments are part of the
core, so no switch in [Features](features.md) takes it away.

## What it lists

Every file, wherever it is in the library, not only the ones of the
attachments folder. Books, PDFs and comics are there too, so the space it
reports is the true one. Niman's own files are not: `todo.txt`, `done.txt`,
`calendar.txt` and what is in hidden folders.

Under the title are how many files are listed and what they take together. The
filters narrow it to **Images**, **Audio**, **Documents** (books, PDFs, comics
and office files) or **Other**, and the search box to the names that hold what
you type. The order is by size, the largest first, by last change or by name.

Two views show the same files, and the device remembers which one you left:

- the **list** has the folder, the uses and the size of each;
- the **grid** has the pictures, with the name, the size and the uses under
  them. A picture is made small once and kept on the device, outside the
  library. A file that is no picture, or one the app cannot draw, has an icon.

The list comes from the index and follows it: a file added, renamed or deleted
while it is open shows up by itself.

## Used in N notes

Next to each file is how many notes use it: a link, an embed, an `<img>` in
HTML, a file named in a property, or the note that annotates it. A
[whiteboard](whiteboard.md) that shows the file, has it behind a group or links
to it in a text card counts as a note does. Click it (on a
phone, **Used in** in the file's menu) for the notes, and one of them to open
it. *Not used* means that no note does. A book, a PDF or a comic never says so,
since being read is its use.

## Unused files

The **Unused** filter lists the files nothing uses, with how many there are and
what they take. A file is used by:

- any note or whiteboard, by any of the links above;
- `todo.txt`, `done.txt` and `calendar.txt`;
- a tile of the Home, the library's or this device's;
- a note in the trash, since you may restore it.

In the other lists such a file, used by something that is no note, says *Used
outside the notes*. Books, PDFs and comics are never here.

Nothing is listed until Niman has read every note, nor when a file it has to
look in cannot be read: the list then says so.

**Check first** has the files that no link names, but whose name is written
somewhere: in a sentence, a `<video>`, a whiteboard's text, a note in the trash. The row
says in which note, and a click opens it (on a phone, from the file's menu). They may be used after all, so
**Select all** leaves them out; select one yourself and it goes with the others.

When you delete, the open notes are saved, the library is read again and every
file is checked once more. One that turns out to be used, or named, stays, and
you are told how many did. The rest goes to the trash, with one **Undo**. With
the trash off, one question says how many files are lost for good.

Nothing is ever removed by itself. What another program uses, or what a note
used to say in its history, Niman cannot tell: look before you delete.

## Duplicates

**Duplicates** finds the files that are there more than once. **Find
duplicates** reads the ones of the same size and compares their content,
whatever their names and folders. A file whose size no other file has is not
counted: it cannot be a copy. It says how far it got, and **Stop** ends it with what was
found so far.

Each group says how many copies there are and what keeping one frees. The one
most notes use is picked; pick another if you like, then **Keep one**:

1. every link to the other copies is pointed at the one you keep: in the notes,
   on the whiteboards, in HTML, in properties, in the notes about a book or a picture, in the tasks,
   the calendar and the Home;
2. only then do the copies go to the trash.

One **Undo** brings the copies back and the links with them; a note you have
edited meanwhile is left as it is, and you are told. A copy that something still
names after that stays where it is, and the report says why.

Two copies of a book become one the same way; where you were reading is kept.
The same book in two files that differ, or in two formats, is not here: look in
the [**Duplicates** of Books](shelf.md#duplicates).

## Acting on files

A click or a tap opens the file, as from the tree. The rest is in its menu —
right-click, `⋮`, or a long press on a touch screen: **Open**, **Used in**,
**Rename**, **Move**, **Copy as wikilink**, **Show in file manager** (on the
desktops: see [platforms](platforms.md#attachments)), **Select** and **Delete**.
They are the tree's own: a rename or a move updates the links as
[there](organization.md), a delete goes to the trash with an **Undo**.

To act on several, **Select** in the menu and then tap the others; with a
keyboard, `Ctrl`-click adds one, `Shift`-click a run, `Ctrl+A` everything that
is listed and `Esc` lets go (`⌘` on a Mac). A bar along the foot says how many
they are and what they take, and moves or deletes them together. Another filter
keeps only what it lists of a selection, so nothing out of sight is ever acted
on.
