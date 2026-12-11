# Search

Full-text search across titles, body, and tags, powered by SQLite FTS5.

Search is one of the [Features](features.md). Switched off, there is no search screen or command; the index is still kept, so switching it on again is instant.

On a wide window Search is a **sidebar view** beside the note: picking it
shows the field and the results in the left island, with the tree, the
panes and the dock where they were, and opening a result keeps the
results on screen while the note takes the pane (#712). The result you
opened stays highlighted in the list, and `F4` / `Shift+F4` step to the
next / previous one from wherever the keyboard is, wrapping at either
end. `Ctrl/⌘+Shift+F` shows the sidebar and puts the cursor in the field,
from any destination. Choosing *Files* brings the tree back. A phone
keeps Search as a tab of its own.

In the field, `↓` / `↑` move through the results without opening them and
`Enter` opens the one marked, or the first when none is (the search key of
a phone keyboard does the same). A new query shows its results from the
top; until they arrive the old list is dimmed under a progress bar, and
`Enter` waits for the new results instead of opening a row of the old ones.
Opening a result of a word or contains search lands on the match: the note
scrolls to the first occurrence of what you searched for, selects it, and the
find bar marks every other one (`Esc` closes the bar).
A right click on a result opens its menu:
*Open*, *Open in new tab*, *Open to the side*, *Reveal in tree*,
*Replace in this note…* and, from the same list as the tree row's menu
(#1454), what can be done to the note: *Pin*, *History*, *Export…*, *Show in
file manager*, *Open in default app*, *Copy path*, *Copy as wikilink* (on a
note), *Rename…*, *Move…*, *Duplicate* and *Delete*; a middle click or
`Ctrl`+click opens it in a new tab. On a phone a long press gives *Replace
in this note…* and those note actions.

**Replace.** The **Replace…** button at the right of the search bar's
mode row opens a panel under the field: a **Replace with** field, a
**Case-sensitive** toggle (off by default), a **Regular expression** toggle,
a preview of how many notes the replace reaches (*in 12 notes*) and a
**Replace** button that counts the occurrences it will change. Each note is
rewritten atomically and re-indexed at once, and the text it had is kept in
its [history](organization.md#history), so a replace is undone note by note.
*Replace in this note…*, from a result's menu, opens the same panel limited
to that one note. The button is there once there are results, and not while
the box holds a `key = value` filter. What the term means depends on the mode
(the panel says which, under the preview):

- **Words** replaces exact whole words — `art` is not touched inside `part` —
  in every note the search found.
- **Contains** replaces every occurrence of the text, inside words too (`ell`
  in `hello`), whatever its case unless **Case-sensitive** is on (accents are
  told apart: this is a replace, not a search). Which notes hold it is not in
  the index, so the preview reads the notes — the walk the Contains search
  takes, off the main thread, a few at a time — and takes longer the larger
  the library.
- **Regular expression** (on top of either mode) reads the box as the note's
  find bar reads its own: Dart's regular expressions, one line at a time (`^`
  and `$` are the line's), case-insensitive unless **Case-sensitive** is on. The
  replacement may put the match's groups in: `$1`, `$<name>`, `$&`, and `$$`
  for a dollar sign. An expression that does not parse says why under the
  panel and replaces nothing. So does an expression that can match no text at
  all (`x*`, `^`, `\b`, `\s*`): it would write the replacement between every
  two characters, so the panel asks for one that matches some text. Like
  Contains, it reads the notes. The preview's after line shows the replacement
  as typed, groups not yet put in.

**While the preview is read.** Under the panel the same bar the Contains search
shows counts the notes read, with **Stop**, which ends the read and keeps what
it found. Changing the case or the regular-expression toggle, or closing the
panel, ends the read too: one is running at a time, and a stale one never
runs on. The preview lists the first 200 notes that match and then stops
reading; the panel says so (*in the first 200 notes found: the preview stops
there, the replace reaches every note*) and the count of occurrences gets a
`+`. **Replace** waits for the read to finish — or to be stopped, and then the
replace still goes through every note, not only the ones listed. The replace
itself shows a progress bar as it goes through the notes.

**Replace all and the notes you have open.** A replace saves the notes open
with unsaved edits first, so it rewrites what you see; if one of them cannot
be saved the replace does not start. When it is done, the open notes show the
rewritten text at once — the editor never saves the old words back over it.

The index keeps the words of every note, not a copy of its text: it stays
small, whatever the size of your notes. The text shown under a result is
read from the note itself, when its row comes on screen.

A library opened for the first time shows its tree at once and reads its
notes behind it. While it does, the tree's footer counts the notes read
(*Indexing… 412 of 10000 notes*), and Search, Tags and a note's *Links to this
note* say that what they list may be incomplete. The tree's titles and pins
fill in as the notes are read.

## Word search

Type words; every token is matched literally (quotes, hyphens, FTS
operators in your input are text, not syntax). Only the last token gets
prefix matching, so search grows as you type. Accents do not matter:
`perche` finds `perché`.

A word search asks the index, so it stays fast up to ~1M notes.

**What a result shows.** Under each note's path is the passage where the
words you typed are most and closest — the stretch that has the most of the
different words, then the most occurrences, then the words nearest one
another — not just the first place one of them appears. At the right end of
the path is the number of matches the note holds (*7 matches*); when the note
has several passages, tapping it lists the others, up to 20, in the order they
are in the note. A note is read for this only as its row comes on screen, and
only its first 256 KB: a longer note's count reads *300+ matches* where the
part that was read ends before the note does, and a match that is further on
than that is still found and shown, as one passage, with *Matches further on*
in place of a number. A Contains search shows its passages the same way.

## Tasks and events

A query that is one lone `+project` or `@context` (`+thesis`, `@phone`)
also answers from `todo.txt` and the library's `calendar.txt`, in a
**Tasks and events** group above the notes (in Words mode; Contains reads
the text literally):

- the events whose line carries the token, with their time as written and
the day they are on; an event that repeats
([journal](journal.md#recurring-events)) is one row, on the day it is
written, with its rule in words (`every 2 weeks`);
- the week, month and year goals that carry it — `Week 42 goal`,
`October goal`;
- the open tasks that carry it, with their due date (`Due today`, `No
date`).

Each row names the day it is about and the file it comes from. Tapping one
opens it: a task opens the task list, an event or a goal opens
`calendar.txt` at its line. The group is read from the two files as they
are already in memory, never from the index, so it appears the moment you
type the token and follows the files as they change.

The notes are still searched below — `+thesis` finds the notes that say
*thesis*, in a **Notes** group of its own. Mixed input (`+thesis extra`),
a `#tag` and Contains all stay a note search.

## Contains

On a phone, **Words** and **Contains** are the two halves of the switch
under the search field. On a desktop, and wherever the search pane is
narrow, the switch is the **abc** button at the right end of the field:
lit means *Contains*, and its tooltip names the mode it is in. The field's
clear button appears to its left once something is typed, so the switch
never moves under the pointer.

**Contains** finds any piece of text, inside words too (`ell` finds
`hello`), ignoring case and accents. It reads the notes themselves, in
path order, each only as far as its first match — so it is slower than a
word search, and slower the larger the library. While it runs, a bar shows
how many notes it has read, hits appear as they are found, and **Stop** ends
it with what it has. Typing again stops the search in progress too.

## Tag search

A lone `#tag` token searches that tag (`#work`). Mixed input
(`#work extra`) stays a word search.

## Field search

`key = value` finds notes whose frontmatter declares it:

- `status = draft`, `status=draft`
- `status =` — every note declaring the key
- `author = "Ada Lovelace"` — quote values with spaces

Matching is case-insensitive on key and value. Anything that is not
`key = value` (e.g. `x = y + 1`, a second `=`) is a plain text search.
The filter applies in **Words** mode only: in **Contains** mode `x = y` is
the text to find, as typed.

## Short queries

A query of fewer than 2 characters does not run: the list says *Type at
least 2 characters*. In **Words** mode the last token — the one still
growing — has to be 2 characters too, whatever came before it, so a word
followed by a lone letter waits for the second one. A `key = value` filter
is exempt: `x = 1` runs.

A filter that matches many notes lists 500 of them, in path order, and says
how many there are in all; *Show more* reads the next 500.
