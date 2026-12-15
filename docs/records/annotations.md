# Annotations (#284)

A PDF or a book is annotated in **companion notes**: plain notes naming
the file in their frontmatter, `annotates: "[[Books/Dune.pdf]]"`. Disk is
the source of truth: nothing about annotations is kept but in notes, and
the index only answers which notes declare the key.

## The model — `lib/src/annotations/`

- `Annotation`: the file (library-relative), the place (`BookLocation`,
  `lib/src/reading/`), a label naming it, the passage quoted, the comment.
  `toMarkdown` writes the section a companion holds: `## label`, the quote
  as a blockquote ending in `> — <link back>` (`placeLink`,
  `lib/src/links/place_link.dart`), the comment. The quote and the heading
  are escaped as a book's text is (`markdown/text_escape.dart`, shared
  with `HtmlMarkdown`), so a `#` in a PDF never becomes a tag. A place
  with no passage has the link on its own line.
- `CompanionNotes`: `of(path)` asks `FieldSource.fieldValues('annotates')`
  — every note declaring the key, with its values, one join — and resolves
  each value (a wikilink, a Markdown link or a bare path) through the
  `LinkSource`; the notes whose value resolves to the file are its
  companions, in path order. The number of rows is the number of
  companions in the library, not of notes. `write` appends to the first
  (`NoteOperations.appendToNote`), or creates `<folder>/<file> - <suffix>.md`
  with the frontmatter, and returns where the annotation starts in the
  note, for the note to open there.

A passage's place carries its characters: a PDF's in the page's text
(`PdfLocation.chars`, fragment `page=34&chars=120-180`), a book's in the
text of the paragraph it starts in, as a reader sees it
(`EpubLocation.chars`, `chapter=…&line=12&chars=3-40`, #283), for the file
to mark it (#285). A book's passage that runs on past its paragraph keeps
the paragraph's place, quoting all of it.

## The surface

- The read view's text is selectable when it is given `selectionActions`
  (#283, `markdown/render/read_selection.dart`): Flutter's `SelectionArea`
  over the blocks — handles and a toolbar on a phone, a mouse drag and a
  context menu on desktop — and a `SelectionListener` per block reporting
  the part of it selected to a `ReadSelectionScope`. The view's `selection`
  is the first block's line, the start in its text, the end when the
  selection ends in that block, and the text. The actions join the menu —
  the first before Copy, where a phone keeps it in sight, the rest after.
  `blockTextAt(line)` gives a block's text as a reader sees it
  (`plainTextOf`). The book's pane (`EpubPane`, its places in
  `EpubPlaces`) offers **Annotate** and **Copy link to this place** on a
  selection, and its row's annotate button annotates the selection, or
  the paragraph at the top of the view.
- `PdfDocumentView` adds **Annotate** to pdfrx's selection menu
  (`customizeContextMenuItems`) and tracks the selection
  (`onTextSelectionChange`) for the row's button, which annotates the
  selection, or the page when there is none.
- `ShellAnnotationFlow` takes the `Annotation` from either: asks for the
  comment (`showAnnotationSheet`: a bottom sheet above the keyboard on a
  phone, a dialog at `wideBreakpoint` and up), saves every open note
  (`UnsavedTracker.saveAll`, so an editor holding the companion does not
  write its copy back over the annotation), writes, bumps the shell's note
  reload token (a clean note on screen re-reads), and shows a snackbar
  whose **Open note** opens the companion with the caret at the
  annotation (the template flow's `_onTemplateNoteFiled`).

## Marks (#285)

Marks are read from the companions, never stored. `annotationLinksIn`
(`annotation_mark.dart`, pure, run in an isolate: a companion may be
long) finds the links of a note that name a place (`BookLocation.fromFragment`),
each with the section it belongs to: the heading above it, or its own
line. `CompanionNotes.marksOf` resolves their targets (once each) and
keeps the ones pointing at the file: `AnnotationMark` — the note, the
offset its annotation starts at, the place, the heading.

A pane asks an `AnnotationMarkSource` (the shell's `ShellAnnotationFlow`)
through `FileMarks`, which reads the marks when the file opens and again
half a second after the library's index changes (`LibrarySession.events`:
a companion edited, an annotation written). A tap goes through
`openAnnotationMarks`: one mark opens its note at the annotation, several
ask which.

- A book: `epubBlockMarks` maps the marks to lines of the book's text
  and a passage's characters; the read view (`marks`, `MarkedBlock`) tints
  a block marked whole, and only the characters of a passage
  (`RangeHighlight`, which paints the boxes of the block's paragraphs,
  their text read in order as the selection counts it), in the
  highlighter colour of `==mark==`, and reports a tap on one
  (`onTapMark`) with its lines, which `epubMarksBetween` turns back into
  marks.
- A PDF: `PdfMarkLayer` reads, per marked page, the page's structured text
  (the one pdfrx's selection indexes, so `chars=` means the same
  characters), turns each passage into one rectangle per run of text it
  covers (`passageRects`), and draws them with pdfrx's
  `pageOverlaysBuilder`, scaled to the page. A page annotation, or a
  passage whose characters the page no longer has, is pinned at the page's
  corner.

The file's pane moves to a link's place on its own counter of links
followed (`_linksFollowed`), not on the note reload token, which also moves
on a resume, a sync, and an annotation written.

Tests: `test/unit/annotation_test.dart`, `companion_notes_test.dart` (a
real index and `NoteOps`), `visible_text_test.dart`,
`test/widget/annotation_sheet_test.dart`, `shell_annotation_flow_test.dart`,
the `#284` group of `epub_pane_test.dart`. The PDF view has no widget test:
pdfium does not load under `flutter test`.

## Highlights (#626)

Agreed against the mockups in
[docs/design/highlights](../design/highlights/README.md). A highlight is an
annotation with a colour and nothing to say, kept in the same companion:

- **The model.** `HighlightColour` (`markdown/render/mark_highlight.dart`,
  beside the `==mark==` yellow it starts from) names four colours by id.
  `Annotation.highlight` writes the passage and its link alone, no heading,
  the colour as a key of the link's fragment, `&highlight=green`, which
  `BookLocation.fromFragment` passes over as it passes over any key it does
  not know — so a highlight's link opens its place, and every link written
  before is an annotation still. `annotationLinksIn` gives a highlight's
  link its quote (the run of `>` lines around it, start and end, the
  passage unescaped) instead of the heading above it, and every link its
  label. A link the tidying folded onto the end of its quote
  (`> passage — [[…]]`, #1183) is read the same way, its passage the
  line's text before the link. The tidying leaves an annotation's link
  back on a line of its own (`lint/line_join.dart`), so a companion note
  stays the shape `Annotation.toMarkdown` writes. `CompanionNotes` removes
  a highlight (its quote and the blank line keeping it apart), recolours it
  in its link, and turns it into an annotation in place
  (`annotateHighlight`: the heading added above the quote, the comment
  below, the colour taken off the link) — each after reading the note
  again and finding the highlight where the mark says, refusing otherwise,
  a CRLF note kept CRLF.
- **The colour last chosen** is the library's `highlightColour` setting.
- **Drawing.** A book's `MarkedBlock` layers one `RangeHighlight` per
  colour, the annotations innermost so they paint last, in yellow with a
  dotted underline (`annotationUnderlineFor`); `PdfMarkLayer` draws
  highlights first and hands a tap every mark whose rectangles overlap.
- **The surface.** `AnnotationMarkSource` grew `highlight`, `recolour`,
  `removeHighlight` and `annotateHighlight`; `ShellAnnotationFlow` runs
  each as an annotation is written (open notes saved first, the note on
  screen re-read after). A book's selection offers **Highlight** first, a
  PDF's beside Annotate; `openAnnotationMarks` opens a highlight's menu
  (`highlight_menu.dart`) — in the app's action sheet rather than the
  mockups' popover, as every menu of the app opens that way.

Tests: the `#626` groups of `annotation_test.dart`,
`annotation_mark_test.dart`, `companion_notes_test.dart`,
`range_highlight_test.dart`, `epub_pane_test.dart` and
`shell_annotation_flow_test.dart`, and the setting's in
`library_config_test.dart`.

## Gathering the marks of a file (#1474)

`AnnotationMark` carries, besides a highlight's quote, the `passage` an
annotation quotes and the `comment` under its link: `annotationLinksIn` reads
the comment from the end of the block quote around the link to the next
heading, the next mark's quote or a gathered section, whichever is first.
`gatherMarks` (`annotations/annotation_gather.dart`) groups the marks by what
the reader's `GatherGroup` says (`ui/gather_groups.dart`: the book's contents
entry, the PDF's outline entry, else the page), orders them by group, then by
place, then by characters, and writes them as Markdown between
`<!-- niman:gathered -->` and `<!-- /niman:gathered -->`.
`CompanionNotes.keepGathered` writes that section in the first companion, in
the place of the one it holds (`withGatheredSection`), else at its end. The
gathered links are not marks: `annotationLinksIn` leaves the links inside a
gathered region out, or every mark would be drawn twice.

## A file's rating, finish day and review (#1524)

The Shelf (#1518) keeps what the reader made of a book, PDF or comic in the
file's companion note, as plain Markdown: nothing is stored outside notes, so
it syncs and survives a rebuilt index.

```markdown
---
annotates: "[[Books/Dune.epub]]"
rating: 4
finished: 2026-12-02
---

The review: the body's first block, above the annotations.
```

- `rating:` is whole stars, 1 to 5; clearing it removes the key.
  `finished:` is the day, ISO; clearing it removes the key. A value that does
  not read (`rating: five`, `rating: 7`, `finished: soon`) reads as absent and
  is never rewritten by a write of another part. Both are ordinary
  frontmatter keys, so the index already holds them in `frontmatter_fields`
  and the search's field filters find them: no schema change.
- The review is the text from the start of the body to the first annotation,
  highlight or gathered section (`annotations/review_block.dart`: the
  boundary `annotationLinksIn` finds the marks by). Annotating appends at the
  end of the note, so the review stays on top. Writing it replaces that block
  alone, and a review that says what the note says writes nothing. A link to
  a place of a file inside the review would be a mark, and ends the block.
- `FileVerdict` (`file_verdict.dart`) is the value; `VerdictNotes`
  (`verdict_notes.dart`) reads and writes each part through
  `CompanionNotes.edit`, the one place a companion is found (the first in
  path order), rewritten with its line endings kept, or made in the
  annotations folder as annotating makes it. Reading never makes a note;
  clearing what is not there makes none. The callers save the open editors
  first, as the annotation flow does. The Shelf's page of a book is one
  ([shelf-book-page.md](shelf-book-page.md)).
- **Read** is `finished:` being set. The reader arriving at the end sets it,
  once: `ReadingPositions.write` compares the progress it replaces with the
  one it writes, and announces on `ReadingPositions.arrivals` only the write
  that crosses `readingFinished` (0.98, the line the Home's *Continue
  reading* and the tree's check already draw) from below it. A file opened at
  its end, rested at again, or marked as unread and rested at, announces
  nothing; going back and arriving again does. A book opened from outside a
  library keeps its place in `OutsideBooks`, which never announces.
  `FinishOnArrival` (`finish_on_arrival.dart`), started by the shell's
  annotation flow, writes today's local date when the note holds none, behind
  the reader and only while the library annotates.

Tests: `review_block_test.dart`, `file_verdict_test.dart`,
`verdict_notes_test.dart` and `finish_on_arrival_test.dart`.
