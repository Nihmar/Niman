# Bookmarks — the screens, and the decisions

The mockups #1569 was agreed against (2026-12-23), before any code, in
`html/`. They are drawn to look like Niman, in the Night
palette of `lib/src/ui/theme/niman.dart`, with invented content; where a mockup
and the app disagree, the app is what ships.
How it works is
[docs/records/bookmarks.md](../../records/bookmarks.md).

| Screen | Desktop | Phone |
|---|---|---|
| The reader: the ribbon beside the paragraph, the filled button, the ticks on the track, and the list beside the text with a bookmark's menu | [Desktop-1-Reader](html/Desktop-1-Reader.html) | [Phone-1-Reader](html/Phone-1-Reader.html) |
| A bookmark just removed, with **Undo** | — | [Phone-2-Removed](html/Phone-2-Removed.html) |
| The list, in the sheet of the contents | (in Desktop-1) | [Phone-3-List](html/Phone-3-List.html) |

## Decided with the owner

- **Kept in the companion note**, written as a highlight is, rather than in a
  file of Niman's own.
- **EPUB first, then PDFs and comics.**
- **One list with the contents**, not a panel more: the two are the ways to go
  somewhere in a book, and share the filter.

- **The switch takes the title's place at the panel's head** (2026-12-23, while
  building #1573). The mockup's head has the title, the switch and the filter
  in three rows; the panel has since had the pencil of the contents (#1539) in
  it. One row: `Outline | Bookmarks`, then the pencil on the contents and the
  close button; the count goes to the end of the filter. A file with no
  bookmarks to have keeps the title.
- **A row's menu is behind a ⋮ that always shows**, and a right click or a long
  press opens it too. The mockup showed the menu and not what opened it.

The key was first meant to be `Ctrl+D`, as in a browser. It is already *Look
up* in the readers, so it is `Ctrl/⌘+Shift+D`.
