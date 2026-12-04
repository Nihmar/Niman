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
