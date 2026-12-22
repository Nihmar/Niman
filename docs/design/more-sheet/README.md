# More sheet — the screens, and the decisions

The mockups the phone's **More** sheet was drawn against (2026-12-21),
before any code: a thumb on Android, in the Day palette, where the app
shows More. The photos are rendered by the app's own theme and widgets.

| Screen | Mockup |
|---|---|
| Phone: the places under More and Settings as the New sheet's tiles, the library's actions as its smaller rows | [Phone](Phone.png) |
| Phone with a sync configured and cards due: the sync row and the due count | [Phone-States](Phone-States.png) |

## Decided with them

- **More is the New sheet's panel**, not a page of its own: a bottom sheet
  with the drag handle, the title, the three-column tiles and the
  two-column smaller rows. One gesture closes either sheet.
- **The tiles are the places under More and Settings.** Books, Study and
  Settings by default; a place put out of the bar joins them. A due count
  sits under Study's name once the decks have been read.
- **The library's rows are the smaller rows**: Switch library, Import and
  convert and Trash in two columns, under the library's name.
- **A choice closes the sheet and runs**: a place opens as its page, with
  More marked in the bar; a menu row opens its own sheet; Back from a page
  opened under More brings the sheet back over the place it came from.

## Where the app parts from the mockups

- **Sync spans the sheet's width when configured**, above the two-column
  rows: its state at the right has room to read without clipping, and a
  tick of the sync moves nothing else. Without a sync destination it is
  absent, as in the first mockup.
- **The tiles are what Settings → Navigation has under More, in its order**
  (2026-12-22): that page is one list in three sections, *In the bar*, *Under
  More* and *Hidden*, and the second is the sheet. Settings is a tile among
  the others, last until it is moved, and Search and the quick note are tiles
  too when they are put there. The library's rows stay fixed.
