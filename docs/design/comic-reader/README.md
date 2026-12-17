# Comic reader — the screens, and the decisions

The mockups #1420 was agreed against (2026-12-04), before any code: a comic
archive read on a phone and on a desktop, in `html/` (in Italian, as they
were discussed; [index](html/index.html)). The pages are drawn by
`html/comic-page.js`, panels of flat colour, not a real comic. Where a
mockup and the app disagree, the app is what ships. How the reader is built
is [docs/records/comic-reader.md](../../records/comic-reader.md).

| Screen | Mockup |
|---|---|
| Phone: one page at a time, the comic's row under it | [Phone-1-Reading](html/Phone-1-Reading.html) |
| Phone: the look sheet, *This comic* / *All comics in this library* | [Phone-2-Look](html/Phone-2-Look.html) |
| Phone: full screen, the hairline, the clock and the battery | [Phone-3-FullScreen](html/Phone-3-FullScreen.html) |
| Phone: the pages grid | [Phone-4-Pages](html/Phone-4-Pages.html) |
| Phone: an area drawn on a page and annotated | [Phone-5-Annotate](html/Phone-5-Annotate.html) |
| Desktop: the comic in the note pane, its row | [Desktop-1-Reading](html/Desktop-1-Reading.html) |
| Desktop: the width of the stream's pages, in the look sheet (2026-12-16) | [Desktop-3-Width](html/Desktop-3-Width.html) |
| Desktop: two pages side by side, the marks of the annotations | [Desktop-2-Spread](html/Desktop-2-Spread.html) |

## Decided with them

- **The comics' look is entirely their own**, apart from the books': no
  font, no text size; theme, brightness, how the pages are read, the
  clock and the battery.
- **Default: one page at a time, turned sideways, left to right**, in pairs
  on a wide window with the cover alone.
- **Both ways of choosing the direction and the mode**: what the comic says
  of itself (`ComicInfo.xml`'s `Manga`, a `Format` naming a webtoon, pages
  that are long strips) and a choice per comic, which comes first — the
  owner reads Italian comics, manga and webtoons in the same library.
- **Two-page spreads in the first round.**
- **Links to a page and annotations in the first round**, an area of a page
  included: its crop goes into the companion note as a picture.
- **All four archive types**: `.cbz`, `.cbr`, `.cb7`, `.cbt`.

## Decided later: the width of the stream (2026-12-16)

Agreed against [Desktop-3-Width](html/Desktop-3-Width.html), after a webtoon
read from a catalog filled a 1920 px window with one panel.

- **In the look sheet**, under how the pages are read: automatic, custom with
  a slider (400 to 1600 px), the whole window; for one comic or for all.
- **In pixels**, not a share of the window, since the choice is synced.
- **Automatic**: the note column in a library, as before; 700 px, a fresh
  library's, for a comic from outside or from a catalog, which filled the
  window.
- **`Ctrl` and the wheel** change it too, and it is kept; past the window's
  width they zoom, as they did.
- **Greyed** when the pages are read one at a time or in pairs.

The other way looked at was the sheet alone, with the wheel left to the zoom:
safer from a change made by mistake, slower to adjust while reading.
