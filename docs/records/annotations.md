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
- **A file renamed or moved** (#1573): `annotates:` is a property, so no
  link edge leads from the companion to the file and `rewriteMovedLinks`
  does not read it; until #1573 a renamed book lost its companion.
  `library/companion_moves.dart` asks the index before the move which notes
  declare a file that moves, and `NoteRelocator` writes them with the
  referrers, under the same setting (*Update links after rename or move*).
  Only the value changes, in the form it was written in.

A passage's place carries its characters: a PDF's in the page's text
(`PdfLocation.chars`, fragment `page=34&chars=120-180`), a book's in the
text of the paragraph it starts in, as a reader sees it
(`EpubLocation.chars`, `chapter=…&line=12&chars=3-40`, #283), for the file
to mark it (#285). A book's passage that runs on past its paragraph keeps
the paragraph's place, quoting all of it.

## The surface

- The read view's text is selectable when it is given `selectionActions`
  (#283, `markdown/render/read_selection.dart`): Flutter's `SelectionArea`
  over the blocks — handles and
  [a bar](epub-reader.md#a-selections-bar-under-a-thumb) on a phone, a mouse
  drag and a
  context menu on desktop — and a `SelectableBlock` around each block, known
  to a `ReadSelectionScope` by its first line. The view's `selection`
  is the first block's line, the start in its text, the end when the
  selection ends in that block, and the text. The actions join the pointer's
  menu — the first before Copy, the rest after — and the thumb's bar by their
  kind. A right click on the selection keeps it by the boxes `ReadSelectedArea`
  (`read_selected_area.dart`) reports: Flutter's own are none for a selection
  over several blocks dragged from its end, which such a click dropped. A
  quote keeps no line break: `Annotation.toMarkdown` writes one line.
- **What is selected is told from the text** (2026-12-23). Flutter's selection
  knows the blocks that are built, and the view builds those around the page:
  *Select all* took about twenty paragraphs of five hundred, and a click
  followed by a `Shift`+click far away left out every block never drawn between
  the two. So the scope keeps the two edges itself, each a `ReadSelectionEdge`:
  a block's line, and whether it is over, in or under that block. What lies
  between them (`ReadSelectionParts`) is read from the note by `copiedTextOf`,
  and only a block with an edge inside is read from its drawn text
  (`drawn_selection.dart`). Both write a paragraph on a line of its own and a
  tab between a row's cells, and a test holds one to the other over every kind
  of block.
  - A block built later is told where the edges are by the scope
    (`SelectedBlock`), not by the point Flutter remembers: that one is a
    distance from the top of the note, and moves as the blocks above are
    measured.
  - Blocks kept alive out of sight have a place (`KeptAlivePlace`). Flutter
    gives them none, so their order in the selection was lost.
  - *Select all* takes `selectAllRange` around the selection when it is in
    sight, else around the line at the top. A book answers with its chapter
    (`EpubDocument.chapterLinesAt`); a scan's text gives no range, and all of
    it is taken. Taking the whole book was the alternative, and rarely what a
    reader who asks for *all* on a page wants.
  - The text is read when a command needs it, a few milliseconds at a time
    (`gather`), and not as a menu opens or a drag goes on: a book in one file
    is one chapter.
- **The view tells places**:
  `blockTextAt(line)` gives a block's text as a reader sees it
  (`plainTextOf`). The book's pane (`EpubPane`, its places in
  `EpubPlaces`) offers **Annotate** and **Copy link to this place** on a
  selection, and its row's annotate button annotates the selection, or
  the paragraph at the top of the view.
- `PdfDocumentView` adds **Annotate** to pdfrx's selection menu (a thumb's
  bar has it too, `pdf_selection_bar.dart`) and tracks the selection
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

## Marks follow an edited book (#1536)

A book's text can be edited (#1532), and a place of it is a line of its
chapter and the characters of the paragraph there. The write-back of #1534
knows where the words went, so the notes follow the text instead of guessing.

**The text a place is counted in** (`epub/edit/epub_moves_blocks.dart`).
`DrawnChapter` runs the reader's own scanner and `ReadParser` on a chapter's
Markdown without a view, so it can be done on an isolate, and gives each
block (the unit `line` names) the text it is drawn as: the leaves' inline text
in order, as `InlineSpans` writes it. It is **not** `ReadBlock.plainText`
(made for a quote): a note's reference is its number (`note1`), a run of
spaces stays, a soft break is `\n`, a table is its cells one after the other
and a quote of two paragraphs their texts with nothing between. A picture
counts one character (`drawnPlaceholder`) and an inline formula none. Proven
against a selection of the read view in
`test/widget/epub_drawn_offsets_test.dart` (paragraph, heading, item, quote,
table, code, footnote number, picture, formula). Two things that test found:
the end a selection reports over a picture is one short of the text it holds,
and `RangeHighlight` counts a formula's placeholder where a selection does
not; both are as they were, and why a mark's quote, not its characters, is
what is believed (below). The editor's text and the reader's differ in the
targets of links and pictures only; neither is in the drawn text, so the
lines and characters do not depend on which is given.

**Where a place went** (`epub/edit/epub_moves.dart`, `ChapterMoves`). From
the old and new Markdown of one chapter, plain data, built by
`ChapterMoves.compute` on an isolate and asked many times: `move(line,
chars, quote)` answers a `PlaceMove` (`kept`, `moved`, `edited`, `gone`,
`unknown`, with the new line, characters and quote), `nearestLine` is the
reading position's, which is never gone. Blocks that read the same are kept
(`alignBlocks`, wherever they moved); the blocks between them are laid end
to end, old and new (`MoveGroup`), and the characters that stayed are found
(`keptRuns`, `chapter_align.dart`: words first, then letters inside the words that
changed). Rules:

- A passage covers what was typed inside it and what took the place of what
  it held; text typed at its edges stays outside. Its new quote is the new
  words, collapsed as `Annotation.toMarkdown` writes them.
- A passage is **gone** when fewer than a third of its words stayed (a word
  stays with two thirds of its letters, and one at least whole when it has
  several): the letters two different words share are not the words.
- A paragraph **split** keeps the passage on the piece that holds it. One
  the split cuts in two becomes a mark of the first piece's paragraph with no
  characters, quoting all of it, as a selection over several paragraphs is;
  its words are not lost for a line break. Paragraphs **joined**, and a
  paragraph **moved**, work. A paragraph moved *and* changed, or moved into
  another that was joined and changed, is past what a diff in order can
  follow: the words are found where the new text has them once and the old
  text had them once, else the passage is gone. Every changed block, old and
  new, is also one pool (up to 200 000 characters) asked when the stretch a
  passage left does not have it.
- A mark with **no characters** quotes a paragraph or a run of them: the
  quote is found in the old text from its line on and moved as a passage is.
- **The characters are believed unless the quote contradicts them**
  (`epub_quote_match.dart`). A quote is a line of the user's note: a
  callout's title above it, a comment under it, emphasis, a `[...]` for words
  left out, a remark of theirs after it are ordinary and move nothing. So the
  words at the characters (case, punctuation, emphasis and white space
  ignored) are compared with the quote's, and stand when they are the same;
  or two or more of them come one after the other in the quote; or one word
  is in a quote of at most 8 (a single word is little to go by: a stretch of
  a longer quote is not it); or the quote, two words at least, is the passage
  with words left out; or three words at least are in both and three fifths
  of the longer. Only a passage none of those holds for is something else:
  the quote is then looked for in the old chapter, and used when it is there
  once, else the mark is `unknown` and left alone.
- **A quote is rewritten only when it is exactly the old passage.** One the
  user touched is never overwritten: its link follows, `quoteKept` says so,
  and the plan counts it (`quotesKept`) so the review can say the quote was
  theirs and was left.
- **Moving twice.** A mark made against the new text, or already followed,
  has its characters read the new text better than the old (a score of the
  words they share with the quote, `quoteScore`) and is `kept`. That holds
  whether the quote is the passage or the user's own, and is what keeps a
  note followed once from moving again when the plan is made anew.
- A line (a link, the reading position) follows its paragraph's first
  surviving character; inside a paragraph of several lines it keeps its
  offset. A link to a paragraph that is gone is `gone` and kept; the reading
  position goes to what came after it.

`keptRuns` (`chapter_align.dart`) does not take white space as a piece of its
own: matched as one, it aligned a run of short words of one shape by its
spaces, one word along. Two words that stayed are what match, and the space
between them is matched in the characters that lie between. It is the one
function of its kind: the review's `keptText` and the moves both use it.

**The notes** (`annotations/epub_place_rewrite.dart`, pure, `\n` text).
`epubPlaceSpotsIn` finds the links to a place of an EPUB — in a companion, a
deck, any note, a gathered section too — and the block quote each closes;
`rewriteEpubPlaces` rewrites `line=` and `chars=` in their fragments (every
other key, `highlight=` among them, is the bytes it was) and, in a companion,
the quote of a mark whose words changed, written with the line's own marks (an
indent, a nested `>`), so a quote in a list item stays in it. Nothing else is read or written: not
a comment, a heading, `rating`, `finished`, the review, the words of a
gathered section around its links and quotes (they are a copy of the marks,
followed like them), a link to another file, a card's `==passage==`. A card's
history is keyed by its question, in which the passage is a gap, and by no
link, so it is kept (`epub_place_follow_test.dart` compares the keys).

**Plan and apply** (`annotations/epub_place_follow.dart`, `epub_place_plan.dart`).
A note that cannot be read when the plan is made (a file error) is listed in
`unread`, not left out unsaid, and `apply` tries it again; nothing else is
caught. The caller closes or reloads the pane open on the book around `apply`
(it writes the reader's place back as it moves), after the book is saved and
the open notes are flushed.
`EpubPlaceFollow.plan(book, moves)` reads and writes nothing: the notes are
the book's companions and the notes the index has an edge from to the book
(`MentionSource.referrersOf`), never a scan. The plan says per note what each
link does, how many highlights, annotations and links change, the passages
that have no place left (`lost`, for the review before saving) and the marks
left alone (`unplaced`). `apply` goes through `NoteOperations.rewriteNotes`
(open editors saved first, the old text a version, CRLF kept, a note with
nothing to change not written) and moves the reading position
(`ReadingPositions.relocate`: the same time, progress, language and comic
choice, so it is no arrival at the end). It returns which notes were
written and which not; asking the plan again does the rest and no note
twice, and a mark with a quote that a crash left half done is found by its
quote. A plain link has no quote: only the plan's own record of what it wrote
keeps it from moving twice, so a retry after the plan is lost (the app
closed) can move such a link a second time.

**A passage that is gone** keeps its quote and its link in the note, and no
marker is written: the reader derives it (`epub/epub_mark_places.dart`) — the
characters of a mark are not the words it quotes, and the words are in no
place of the chapter — and does not draw the mark. A marker in the note
would be an edit the user did not make and a second thing to keep true.

**Finding a place by its quote in the reader**. `EpubBlockMarksCache` looks
once, on an isolate, at the marks that name characters and quote a passage:
only the paragraph a mark stands in is read when its characters are its
words (the chapter whole only for one that does not match), so a book whose
marks all match costs that look and nothing on a build. A mark whose words are
in its chapter once is drawn there; in none, not drawn (`MarkPlacing.lost`);
twice, where it says (conservative). The characters are believed there as
above, and a mark is `lost` only when its quote is in no place of the chapter
and nothing of it — a word of four letters, or any when it has no longer one
— is at the place the mark names. A link of a companion opened from a note
goes to where the words are (`followed`). Quotes compare as they are
written: white space collapsed, the placeholder and the characters that draw
nothing left out (`QuoteKey`).

Tests: `epub_moves_test.dart`, `epub_moves_random_test.dart` (random edits of
generated chapters: a passage whose words were not touched is found with
exactly the same text), `epub_place_rewrite_test.dart`,
`epub_place_follow_test.dart` (a real index and `NoteOps`),
`epub_mark_places_test.dart`, the reading positions' group in
`reading_positions_test.dart`, and `test/widget/epub_drawn_offsets_test.dart`.
