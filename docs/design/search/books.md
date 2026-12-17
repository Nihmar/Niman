# Books and PDFs in the library search (#1510) — design, 2026-12-14

Phase 3 of the search rework (#1511). **Built** (2026-12-14): this page says at
each part what was built and where it left the design; the record, with the
decisions taken while building it, the faults the reviews found and the
measurements, is
[the record](../../records/search-rework.md#pdfs-and-books-1510).

Owner's decisions: off by default, a per-library switch; a hit opens the book or PDF at its place with the words found there.

## Where the words are kept

A database file of its own per library (`BookIndexDatabase`, beside the index file), opened only while the switch is on and
deleted when it goes off. Not tables of `IndexDatabase`, because:
- that file is dropped and rescanned at every schema bump and every "rebuild index": re-reading notes takes minutes, a shelf of PDFs hours;
- its one connection serves every keystroke (`_turn`), and a book's insert would hold it;
- switched off, nothing of it is left to be paid for or cleaned up.
It is rebuildable from the files like the index; its own version number, raised when what is extracted changes
(`epubConversionVersion` is part of it). **As built:** the file is `<digest>.books.db` next to the index's, with two
connections to it, the queue's and the search's (each its own isolate, so a book's insert never holds a keystroke);
closing the library keeps it, forgetting the library deletes it with the index, rebuilding the index leaves it.

- `books(id, path unique, size, modified, parts, state)`; state: waiting / read / no text / failed (with the size and time it failed at,
  so a broken file is not retried until it changes). **As built:** also `name_key`, `created`, `title`, `lang` and `stems` (the
  stemmers the parts were made with, so a change of the library's languages reads the book again); the size and time of the row are
  the ones the index lists, and a failed file is a row whose size and time are those it failed at.
- `book_parts(id, book_id, ordinal, place, label)`: `place` is the fragment `BookLocation` spells (`page=34`, `chapter=OEBPS/ch5.xhtml&line=0`),
  `label` the page number or the chapter's title.
- `book_parts_fts` contentless + the stems table of phase 2, rowid = part; text through the same token code (CJK bigrams, stems in the
  book's own language when the EPUB says one, else the library's). **As built:** `parts_fts(body)` and `part_stems_fts(body_stem)`.

One part per PDF page that has text, one per EPUB chapter; a chapter over 64 KB is cut at a paragraph, so a hit's place is near its words.

## What is read, and when

`.pdf` and `.epub` files the index already lists (`notes` rows), compared by path, size and modification time. Queue: newest first, one file
at a time, off the UI isolate (EPUB: the existing conversion on its isolate, reusing the cached conversion when there is one; PDF: pdfrx
`loadText` page by page, which runs on pdfium's worker — measure what reaches the UI isolate). Stops at once when the library closes or the
switch goes off; resumes at the next open from the rows. Follows the index's change signal: new, changed, moved (a move keeps the rows),
deleted files. Progress in Settings, under the switch ("12 of 240 books read"), and not in the tree's footer, which is the notes'.
A scanned PDF has no text: its OCR note is already searched. Words cut by a hyphen at a line's end are joined, in what is indexed and in
what the excerpt shows, by one function.

**As built:** the EPUB is read with its pictures left in the zip (`readEpub(…, pictures: false)`, never cached), or from the reader's
cache when the book was opened; a chapter's paragraphs are `buildBookText`'s, the text the reader's find searches. The columns are made
on an isolate in chunks of 24 pages. A read that cannot be completed *now* (the file changed, a view holds it, the queue stops, a file
another program holds or a cloud has not brought, pdfium that cannot start) records nothing and is tried again after a minute and then
after twice as long each time, to an hour, by a timer the loop sets as it ends; one that cannot be completed *ever* (a format pdfium does
not know, a password, a security handler, a zip that is not a book) is `failed`. Windows' file holds
(`FileHolds`) make the read let the PDF go when a rename, move or delete of it is asked. The queue compares its rows with the index at
most once in two seconds and ten times what the last comparison cost, listing the shelf through the partial index `notes_books` (made by
the library's upkeep or by the first listing, before the first comparison; 15 ms at a million notes where the scan was 254 ms). Progress is "Books read: 12 / 240" and the count of those that could
not be read. The switch is `on`, `off` or `held`: a settings file that cannot be read, or Search switched off in Features, holds the
reading and keeps its file; only a file that was read and says off, or an edit that sets it off, deletes it.

## What the search shows

A group of its own, **In books**, after the notes: bm25 of two different tables cannot be compared, and a reader of notes looks for notes.
A row is a book (title, best passage, how many places match); it opens to its other places, as a note's row opens to its other passages.
The query's words, phrases, `OR` and exclusions apply to a part; `in:`, `modified:`, `created:` to the file; a positive filter a file
cannot answer (`#tag`, `status:`, `has:link`, `type:`, `linksto:`) leaves the group out. Contains, the retry inside words and "Did you mean"
stay the notes'. Sort applies inside the group. The passage is read from the file when the row is built (EPUB from the cached conversion, PDF
from its page), never kept in the index.
A tap opens the reader at `place` with the find bar open on the words (#1498 / #1472), the first hit at or after the place current.

**As built:** the first page is 30 books. The row and the tap open the same place in every order. The passages of EPUB rows come from
conversions made two at a time, never for a query that has gone, once for a book, and kept (48 MB, by path, size and time); a book the
queue wrote again is forgotten by its path alone. The word the bar opens on is the first one marked in the best passage, as the book writes it;
a tap never waits for the passage. The PDF's find starts at the hit's page (pdfrx's `startPageNumber`), the EPUB's from the line the view
is at. `type:` is not in the grammar yet; when it is, it is a filter a file cannot answer too.

## Platforms

All five. The switch is in the library's settings (`searchBooks`), so it travels with the library; the reading and the file are each device's.
**As built:** the same code on all five; macOS and iOS carry the gap everything new carries there (not tried on a device).

## To measure

Extraction: pages a second for PDFs, chapters a second for EPUBs, on a file of 1 000 pages; the size of the file per MB of text; query time
at 400 000 parts (bar 500 ms); memory while a 500-page PDF is read. **Done**, in the record: 450–580 pages a second and 350–550 chapters
a second in the JIT, 1.57 bytes of file a byte of text, 332 ms the slowest first page at 400 000 parts, +6 MB while 500 pages are read
(text-only fixtures: a lower bound for a real PDF).
