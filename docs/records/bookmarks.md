# Bookmarks in books, PDFs and comics (#1569)

The plan, written before the code (2026-12-23), and how the first phase was
built ([below](#as-built-epub-1573)): EPUBs have bookmarks, PDFs and comics not
yet. The screens are in [docs/design/bookmarks](../design/bookmarks/README.md). The
readers remember one place per file (`.niman/reading.json`), and highlights
mark a passage; neither says "I want to come back here".

## Where a bookmark is kept

In the file's companion note, as a highlight is ([annotations](annotations.md)):

```markdown
> Marta counted the crates one by one. One was
> — [[Books/Archipelago.epub#chapter=ch02.xhtml&line=41&chars=0-44&bookmark=1|Grandfather's charts]]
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

## As built: EPUB (#1573)

**The mark.** `Annotation.bookmark` and `AnnotationMark.isBookmark`; the section
is a highlight's, the link inside the quote, with `bookmark=1` in its fragment.
`BookmarkNotes` (`annotations/bookmark_notes.dart`) adds, renames, removes and
puts back, each reading the note again. A removal returns what it took out with
the note's text before and after: **Undo** gives the text back as it was if
nobody has written to the note since, else adds the bookmark at its end.

The quote is the paragraph's first words, 48 characters at most, cut between
words (`bookmark_quote.dart`), and `chars=` covers just them. Enough to find
the paragraph, and short in the note.

**Which paragraph.** The first on screen that has words, unless more than half
of it has gone past the top: then the one under it. A page with a picture alone
is marked by its line. Pressing the button reads the notes again first, so a
second press sees what the first wrote.

**Never lost.** `EpubBlockMarksCache.bookmarksOf` places bookmarks with the
other marks and keeps them apart: they are not tinted and a tap on their
paragraph opens nothing. A highlight whose words are gone is `lost` and not
drawn; a bookmark is a place before it is a passage, so it stays where it says,
and an edit in Niman takes it to the nearest paragraph left
(`epub/edit/epub_bookmark_moves.dart`), quoting that one now — unless the reader
has changed the quote in the note, which is theirs: then only the place follows.
The review before saving counts bookmarks apart. One in a chapter the book no
longer has is not listed, and its section stays in the note.

**A renamed book kept its bookmarks only once `annotates:` followed it**, which
it did not: every annotation was lost to a renamed book. Fixed on its own
([annotations](annotations.md), *A file renamed or moved*).

**The reader.** `EpubBookmarks` (`ui/epub_bookmarks.dart`) is the pane's
collaborator: the list, which one is on screen (`MarkdownReadViewState.
visibleLines`), the toggle, the menu's actions. The bar has
`EpubBookmarkButton`; the page draws `RibbonedBlock`
(`markdown/render/ribboned_block.dart`), which wraps every block of a view that
can have ribbons, so that putting one moves no block in the tree and keeps what
is selected.

**The list.** `ReaderPanelPart.bookmarks` is a third part of the reader's panel.
`ReaderContents` knows bookmarks as the interface `ReaderBookmarks`, which a PDF
or a comic can give it too (#1574). The filter and its keys came out of the
contents' view into `ReaderPanelFilter`, and both lists use it.

**Undo above everything.** The book in full screen, and a phone's book that
holds the screen, are drawn in the root overlay, over the shell's scaffold and
its snack bars; so is the sheet. `OverlayMessenger` gives each its own, or
**Undo** would be behind the book.

Tests: `companion_notes_test.dart`, `annotation_mark_test.dart`,
`annotation_gather_test.dart`, `highlight_cards_test.dart`,
`library_shelf_grid_test.dart`; `sync_engine_test.dart` (a sync, bookmarks
changed on two devices), `epub_edit_save_test.dart` (an edited chapter, a
replacement in the whole book, a rename), `epub_moves_test.dart`,
`epub_marks_test.dart`; `epub_pane_test.dart`, `reader_bookmarks_test.dart`,
`keyboard_shortcuts_test.dart`.
