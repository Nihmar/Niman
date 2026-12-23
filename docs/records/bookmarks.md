# Bookmarks in books, PDFs and comics (#1569)

The plan, written before the code (2026-12-23). Nothing is built yet. The
screens are in [docs/design/bookmarks](../design/bookmarks/README.md). The
readers remember one place per file (`.niman/reading.json`), and highlights
mark a passage; neither says "I want to come back here".

## Where a bookmark is kept

In the file's companion note, as a highlight is ([annotations](annotations.md)):

```markdown
> Marta counted the crates one by one. One was

[[Books/Archipelago.epub#chapter=ch02.xhtml&line=41&chars=0-44&bookmark=1|Grandfather's charts]]
```

- **The quote** is the paragraph's first words. It is what finds the place
  again when the book's text is edited (#1536), as for every mark.
- **The label** is the bookmark's name: the chapter's at first, and what
  *Rename* changes.
- **`bookmark=1`** is what makes it one. `BookLocation.fromFragment` passes over
  a key it does not know, so an older version of Niman shows an annotation
  without a comment, and loses nothing.

The alternative was `.niman/reading.json`, which would create no note. It was
not taken: it needs a merge of its own, it would have to learn to follow an
edited book, and nothing outside Niman could read it.

## What changes

- **The model.** `Annotation` gets a bookmark beside its highlight, and
  `AnnotationMark` says which of the three a mark is. `CompanionNotes` adds,
  renames and removes one, each time reading the note again and finding the
  mark where it was said to be, as for a highlight.
- **The rest must tell them apart.** Gathering the marks (#1474), flashcards
  from a book and the *With highlights* filter of Books leave bookmarks out.
- **The button** is in the reader's bar: in the marking group on a wide one, on
  the phone's row too. It is filled while a bookmark is on screen, and pressing
  it then removes that bookmark, with **Undo**. Several on one screen: the first
  goes.
- **The key** is `Ctrl/⌘+Shift+D`, in the readers. `Ctrl/⌘+D` is *Look up*
  there. The numbered list has `Ctrl/⌘+Shift+D` in the editor, which never has
  the focus at the same time.
- **The list** is a section of the reader's contents panel
  ([reader-contents](../design/reader-contents/README.md)), so it is there in
  full screen, in a split, and in the phone's sheet, with the filter the
  contents have.
- **The page** draws a ribbon beside the paragraph. In a PDF it is at the
  page's edge.

## PDFs and comics

The place is `page=N`, with the characters where a PDF has text. A comic has no
quote, and neither has a scanned PDF: they are named *Page N* until renamed. In
a spread the bookmark is on the first page shown.

## Limits

- **A book from outside a library** has no companion note. The button is
  disabled and says that adding the book to the library enables it, as
  annotating does.
- **With Annotations off** in Features there are no bookmarks; the notes stay.
- **The first bookmark creates the companion note**, if the book has none.

## Phases

| Issue | What |
|---|---|
| #1573 | EPUB: the mark, the button, the key, the list, the ribbon |
| #1574 | PDFs and comics |
| #1575 | Ticks on the progress track; the list in the book's page |

To be proved by tests in phase 1: a bookmark outlives a sync, a rename of the
book, and an edit of its chapter.
