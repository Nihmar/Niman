# Books and PDFs in the library search (#1510) — design, 2026-12-14

Phase 3 of the search rework (#1511).
Owner's decisions: off by default, a per-library switch; a hit opens the book or PDF at its place with the words found there.

## Where the words are kept

A database file of its own per library (`BookIndexDatabase`, beside the index file), opened only while the switch is on and
deleted when it goes off. Not tables of `IndexDatabase`, because:
- that file is dropped and rescanned at every schema bump and every "rebuild index": re-reading notes takes minutes, a shelf of PDFs hours;
- its one connection serves every keystroke (`_turn`), and a book's insert would hold it;
- switched off, nothing of it is left to be paid for or cleaned up.
It is rebuildable from the files like the index; its own version number, raised when what is extracted changes
(`epubConversionVersion` is part of it).

- `books(id, path unique, size, modified, parts, state)`; state: waiting / read / no text / failed (with the size and time it failed at,
  so a broken file is not retried until it changes).
- `book_parts(id, book_id, ordinal, place, label)`: `place` is the fragment `BookLocation` spells (`page=34`, `chapter=OEBPS/ch5.xhtml&line=0`),
  `label` the page number or the chapter's title.
- `book_parts_fts` contentless + the stems table of phase 2, rowid = part; text through the same token code (CJK bigrams, stems in the
  book's own language when the EPUB says one, else the library's).

One part per PDF page that has text, one per EPUB chapter; a chapter over 64 KB is cut at a paragraph, so a hit's place is near its words.

## What is read, and when

`.pdf` and `.epub` files the index already lists (`notes` rows), compared by path, size and modification time. Queue: newest first, one file
at a time, off the UI isolate (EPUB: the existing conversion on its isolate, reusing the cached conversion when there is one; PDF: pdfrx
`loadText` page by page, which runs on pdfium's worker — measure what reaches the UI isolate). Stops at once when the library closes or the
switch goes off; resumes at the next open from the rows. Follows the index's change signal: new, changed, moved (a move keeps the rows),
deleted files. Progress in Settings, under the switch ("12 of 240 books read"), and not in the tree's footer, which is the notes'.
A scanned PDF has no text: its OCR note is already searched. Words cut by a hyphen at a line's end are joined, in what is indexed and in
what the excerpt shows, by one function.

## What the search shows

A group of its own, **In books**, after the notes: bm25 of two different tables cannot be compared, and a reader of notes looks for notes.
A row is a book (title, best passage, how many places match); it opens to its other places, as a note's row opens to its other passages.
The query's words, phrases, `OR` and exclusions apply to a part; `in:`, `modified:`, `created:` to the file; a positive filter a file cannot
answer (`#tag`, `status:`, `has:link`, `type:`, `linksto:`) leaves the group out. Contains, the retry inside words and "Did you mean" stay
the notes'. Sort applies inside the group. The passage is read from the file when the row is built (EPUB from the cached conversion, PDF
from its page), never kept in the index.
A tap opens the reader at `place` with the find bar open on the words (#1498 / #1472), the first hit at or after the place current.

## Platforms

All five. The switch is in the library's settings (`searchBooks`), so it travels with the library; the reading and the file are each device's.

## To measure

Extraction: pages a second for PDFs, chapters a second for EPUBs, on a file of 1 000 pages; the size of the file per MB of text; query time
at 400 000 parts (bar 500 ms); memory while a 500-page PDF is read.
