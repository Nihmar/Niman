# Duplicate books

The **Duplicates** of the Books, over [the books' index](shelf-books.md):
`lib/src/shelf/duplicates/`, shown by `lib/src/ui/shelf/duplicates/`. The
attachments have [theirs](attachments.md#phase-4-duplicates-1582), for any file
and for identical content alone.

## What makes two files one book

| | From | Sure |
|---|---|---|
| Identical | One fingerprint and one size in the index, then the whole of both files | Yes |
| Same identifier | The EPUB's ISBN, or its other identifier | No |
| Same title and author | What the book says, or its file's name | No |

`book_likeness.dart` compares them all at once on an isolate, by keys, and a
group is what the pairs join:

- An ISBN is compared without its check digit, in ten digits or thirteen. An
  identifier with no digit, of fewer than eight characters or all zeros tells no
  book apart.
- Title and author are one key of words, sorted, with no case, accents or zeros
  before a number; initials are one word (`J.K.`, `J. K.`, `JK`). There is a key
  for each author, since two editions seldom list the same ones.
- A file's name is a key too, and only matches what another book says of itself.
  Two names alone make nothing: every `slides.pdf` would be one book.
- Two places in a series, or two languages, are two books when both files say
  them. A language is left out when it is `und`, or written in two lengths.

In a library of 7,345 books, 1,143 of them not read yet, this finds 16 groups: 7 identical, 2 by identifier, 7 by title. 0.4 s on a desktop, a debug
build, and 0.14 s once the identical files were read.

## What is read

Nothing until the page is opened. Then the index, every row of it, and of the
files only those with one fingerprint and one size, whole, once as long as they
do not change. While the page is on screen it is searched again two seconds after
a change, one search for all that changed meanwhile.

## Keeping one

It is the attachments' *Keep one* (`library/duplicate_merge.dart`) with
`evenIfDifferent`: links, `annotates:`, tasks, calendar, Home and origin are
rewritten, and only then does a file go to the trash; one undo. The companion
notes all stay, and the verdict shown is that of the first by path, as for any
book with two: the question says so, and nothing is merged. Between files that
differ:

- the reading place passes only to a book of the same kind;
- a book with unsaved changes stays: they are changes to that file.

As when a book is deleted from the Books, the library is not walked first and the
texts are not searched for its name. It never deletes for good.

## Not duplicates

`.niman/book-duplicates.json` has an entry for each group set aside, its books by
path and by fingerprint, and syncs. A book is looked for at its path, and by its
content when it is not there: so a rename and a rewrite of its details both keep
the answer, and only the two together lose it. A group comes back when a book
that was not in it joins.
