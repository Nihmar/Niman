# Convert — one dialog, and the decisions

The mockup the **Convert…** dialog (#1548) was agreed against (2026-12-15),
before any code: one page for a desktop window and one for a phone, in
`html/`, interactive — pick what is converted at the top and the dialog below
changes as the app's does. Drawn to look like Niman, in a light palette close
to the Day palette of `lib/src/ui/theme/niman.dart`, with the Italian strings.
Where a mockup and the app disagree, the app is what ships: the theme and the
components decide colours and sizes, the mockup decides content, order and
wording.

| Screen | Desktop | Phone |
|---|---|---|
| The dialog for a note, marked notes, a folder, books, web pages and a mix, and the report at the end | [Desktop-Converti](html/Desktop-Converti.html) | [Phone-Converti](html/Phone-Converti.html) (a sheet from the bottom) |

The progress is not drawn here: it is the card of the exports (#712) on a
desktop and a dialog on a phone, with the bar, *12 of 40*, the file's name and
**Stop**.

## Decided with the owner

- **One function, Convert…** in place of the export choosers and of the EPUB
  and HTML convert dialogs. It asks three things, each only when there is a
  choice: **Format**, **How**, **Where**.
- **Format** per kind: notes → HTML, PDF, EPUB, Markdown; a book → notes; a
  web page → note, EPUB or PDF. A mix shows a format for each kind, headed by
  how many there are of it.
- **How**: for notes alone, one file a note / one book (an EPUB only) / one
  zip; for a single note it is not asked. For a book — or a page that is a
  book — a note a chapter or one note. In a mix the notes are loose files.
- **Where**: outside the app (loose files go into a new folder at a place
  picked once, never a save dialog a file) / a library folder / beside the
  originals. Beside is not offered for a zip or a book, for a file from
  outside the library, for one file, or for Markdown (it would only copy the
  note beside itself).
- **The originals always stay.** A name taken gets the next free one.
- A file with nothing to become is named as left out; a folder's other files
  are not.
- **One run, one progress, Stop.** A failure never ends the run, except a full
  disk and a print engine that went away. Stop keeps what is finished.
- **On a phone, leaving the app pauses the run** between two files and coming
  back goes on, as text recognition does. No foreground service.
- **The report** says how many were converted and where, which were not and
  why in plain words, and what a stop did not reach, with **Retry** on those.
  One file that worked keeps the short message.
