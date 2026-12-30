# Getting started

Niman keeps notes as plain Markdown files. One note = one `.md` file on
disk; the app's SQLite database is only a rebuildable index.

## Core ideas

- **Library:** just a folder. Its settings live inside it as
  `.niman/settings.json`, so copying the folder to another machine moves
  them too; only how it looks on each screen (tree width, text size,
  editor) stays with the device (see [settings](settings.md)).
- **Disk is source of truth:** anything the app knows can be rebuilt from
  the files. Never edit the `.niman/` or `.history/` folders by hand,
  but everything else is yours.
- **Notes are UTF-8.** A note from elsewhere that is not — a Latin-1 file
  from an older app's folder — still opens, searches and exports with its
  accents: each byte UTF-8 has no place for is read as the Windows-1252
  character it stands for there (`café`, not `caf�`). Saving writes the
  note as UTF-8, so its words stay and its encoding becomes the app's.
- **Multiple libraries:** open several folders from a remembered list and
  switch anytime. Each library has its own settings. On a wide window the
  library item at the head of the rail, with the library's name under its
  `layers` icon, opens the library's menu: its name and folder, its sync,
  *Import a folder* and the conversions, the other known libraries to switch
  to in one tap, **Switch library** — the library window, with **Open
  existing** and **Create new** — and **Close library**, which goes back to
  the opening screen. Open notes
  are saved first; a note that cannot be saved keeps the library open
  and says why. On a phone **More** has them — **Switch library**, with the
  other known libraries, **Open existing**, **Create new** and **Close
  library**, and **Import and convert** — and so does the end of the
  Settings list; both save the open notes the same way.
- **Forgetting a library** takes it off that list; the folder, its notes
  and its settings stay where they are, and opening it again brings it
  back. It is in the row's own menu (⋯, right-click on a desktop, or a
  long press on a phone), and the library open right now closes first.

## The first run

A fresh install opens on a short **welcome**: six pages, each with a drawing,
on what one does with Niman — notes as files, writing them, the notes that are
lists, boards, cards or slides, projects and whiteboards, reading and
studying, tasks and the journal — and then one question:
**have you written Markdown before?** The answer only decides how your
first library starts. *Never* opens notes in the live editor and does not
offer the Markdown source; *A little* opens live with both editors
offered; *All the time* opens the source, as the app has always come.
Settings → Editor has the switches whenever you change your mind, and the
deck is shown once: it lives under Settings → Help and info as
*What Niman can do*.

The last page can ask for a **tour** instead (*Show me around*), and so
can the command palette later (*Take the tour*, which resumes a tour left
halfway and starts a finished one over). It points at the real controls
and ends by opening the **Markdown cheatsheet** (#265), every construct
written beside how a note shows it. On a wide window the walk is the
library's item at the head of the rail, the places, the column each place
has beside the notes, the **Search or run** box, **New**, the note and its
three modes, the toolbar and the dock; on a phone it is the Notes page, the
**+** and its New sheet, Search, the bar, **More**, then the note, its modes
and the toolbar. A step whose control is not on screen — a note that is not
open, a hidden rail — is skipped. Stop it at any step; nothing of it is
left in your library.

## An empty library

A library with no note and no folder shows an **invitation** where its notes
would be: on a wide window the pane with no note open, beside a tree that says
there are none; on a phone the Notes page. It says what the folder holds —
*every note is a Markdown file in the folder you chose* — and offers three
large buttons: **Write the first note** (the *New note* flow, named in the
tree on a desktop), **Import a folder** (an Obsidian vault too) and
**Import from Notion** (the `.zip` of its Markdown & CSV export), the same
imports as *Import a folder* in the library's menu and *Import Notion export*
in Settings → Import, convert, export. It shows only once the library has been read and
is empty, never while the index is still reading it, and goes as soon as the
first note or folder exists. A library with notes, none of them open, shows
the pane's launcher as before.

## First steps

1. Open (or create) a folder as a library.
2. Create a note with **New** — on the rail, or the **+** of a phone, which
   opens the **New** sheet: **Note** or **List**, and the rest (see
   [list notes](lists.md)).
3. Write in the source editor or the live (WYSIWYG) editor — switch per
   note or per library, and read the note in the read view (see
   [editing](editing.md)).
4. Organize with folders, [wikilinks](links.md), tags and frontmatter
   (see [organization](organization.md)), and let the
   [journal](journal.md) make one note a day for you.
5. Find notes with full-text [search](search.md).

## Next

- [Editing](editing.md) — Markdown, math, Mermaid diagrams, images,
  spellcheck, the read view.
- [List notes and shopping lists](lists.md) — checklists, quantities, and
  the ⋮ switch between the two.
- [Slide notes](slides.md) — a note as a deck: presented full screen, with
  speaker notes, and exported as a PDF of slides.
- [Flashcards](flashcards.md) — a note as a deck of cards: its tables,
  `::` lines and highlights, studied with spaced repetition.
- [Kanban boards](kanban.md) — a note as columns of cards, dragged on a
  computer, moved from a sheet on a phone.
- [Projects](projects.md) — a novel, or work of your own, with notes of its
  own kinds
- [Whiteboards](whiteboard.md) — a surface of notes, texts and pictures
  joined by arrows, kept in the open JSON Canvas format.
- [Books](shelf.md) — the library's books, and OPDS catalogs to browse.
- [Organization](organization.md) — trash, history, templates, tags — and
  reading pictures, PDFs and books.
- [Convert](export.md) — notes out as Markdown, HTML, PDF or EPUB, a book or a
  web page into notes.
- [Journal](journal.md) — one note per day, with a calendar and a template.
- [Tasks and reminders](tasks.md) — todo.txt plus `rem:` alarms.
- [Themes](themes.md) — the shipped palettes, and a theme of your own.
- [Home-screen widgets](widgets.md) — todo and note widgets (Android).
- [Platforms](platforms.md) — Android / iOS / Linux / macOS / Windows notes.
- [Sync](sync.md) — moving a library between machines today.
- [The Niman server](server.md) — a server of your own, encrypted: changes in
  seconds, sharing with other people, writing together.
- [Encryption on the device](encryption.md) — a library only Niman opens, with a
  password.
