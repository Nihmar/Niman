# Search

Full-text search across titles, aliases, headings, tags and text, with filters on tags, fields, folders, dates and links that combine with the words, powered by SQLite FTS5.

Search is one of the [Features](features.md). Switched off, there is no search screen or command; the index is still kept, so switching it on again is instant. The PDFs and books are not read either while it is off.

## One search

The box at the top of the window — *Search or run*, with the key of **Go to
note**, `Ctrl/⌘+O` — is the way to everything that can be found. It is not a
field: it opens one overlay under it, where the typing is, and so do
`Ctrl/⌘+O` (**Go to note**) and `Ctrl/⌘+Shift+P` (the command palette). The
overlay has a field and, at the field's right, a chip to keep to one kind (**All**, **Notes**, **Tasks**,
**Commands**; `Tab` and `Shift+Tab` move between them, and the line at the foot
says so). It lists, in this order:

- **Notes** — those that have the words in their *name* first, and, when only
  a few do, those that *hold* them in their text, found by the same search as
  the Search column below. The text comes in a moment after the names and is
  added under them: it never moves the row you have selected, and, when you
  have put the arrows or the pointer on a row below the notes, it waits and
  joins when you come back to them. `Enter` on the first row opens the note, as
  Go to note always did.
- **Tasks** — the open tasks of the Todo list whose text holds the words, with
  the due date at the right. One opens the Todo list, as a task found by
  `+project` does in the column. There is no chip and no group with the
  [Todo feature](features.md) off.
- **Commands** — as in the [command palette](shortcuts.md#the-command-palette),
  with their keys, pins and recents, the Home's actions, and **New note «text»**
  when no note has that name: one `Enter` makes it, where **New note** would,
  with that name, and opens it.
- **Settings** — the rows of the settings that hold the words.

With [Search switched off](features.md) the overlay finds notes by their name
alone, and has no last row.

The last row, set apart under the list and always there once something is
typed, is **Show all results beside** (`Ctrl/⌘+Shift+F`): it shows the Search
column on the text typed and puts the cursor in its field. With nothing typed
the overlay offers what was used lately. `Ctrl/⌘+O` opens it on **All**,
`Ctrl/⌘+Shift+P` on **Commands**; it hangs under the box, or in the window's
upper middle where there is none, and on a phone it is full width, and the last
row, *Show all results*, opens the Search page.

On a wide window Search is a **sidebar view** beside the note: showing it
puts the field and the results in the left island in place of whatever column
was there, with the panes and the dock where they were, and opening a result
keeps the results on screen while the note takes the pane (#712). The column
has its header, **Search**, at the height of the tab row, with the **Replace**
and the **saved searches** bookmark in it and a **✕** that closes it and gives
the left column back to the place it covered — to Notes once you opened a
result from it, so that no page covers the note; `Esc` in the field does the same
once the field is empty (with text in it, it clears the text first). Search
has no item in the rail unless you take it out of **Hidden** in
[Settings → Navigation](settings.md#navigation): while its column shows, the
rail marks the place it covers. The result you opened stays highlighted in the
list, and `F4` / `Shift+F4` step to the next / previous one from wherever the
keyboard is, wrapping at either end. `Ctrl/⌘+Shift+F` shows the column and
puts the cursor in the field, from any destination. Choosing *Notes* brings
the tree back. A phone keeps Search as a page of its own, described next.

### Search on a phone

The page has a back arrow, **Search**, then **Replace** (dimmed in place while
there is nothing to replace), the **bookmark** of a saved search and the ⚡ that
opens the command palette. The box has a **✕** to clear it and a **⋮** menu: the
order of the notes, **Words** or **Contains**, **Tags** and the search syntax.
Under the box one row of chips, which scrolls sideways when the screen is
narrow or the text large, chooses what is listed:

- **Notes** is the list of results described here, books and everything else
  it shows included, with the number of notes found;
- **Tasks** lists the open tasks that hold the words typed, with their number.
  They are read from the task list already in memory, so they are there as you
  type, and a tap opens the task as a task among the results does. The chip is
  not there with the [Todo feature](features.md) off;
- **Commands** lists the commands, the settings and the Home's actions that
  match, ranked as the command palette ranks them, and a tap runs one as the
  palette does;
- **Filters** is not a list: it opens the menu that writes a filter into the
  box, and wears the accent colour while the box holds one.

A count shows once it is known, and the chip keeps room for it, so nothing
moves while a late result fills it in. The chip stays chosen as you change the
text, and a Search page opened afresh starts on **Notes**. Under another chip
the notes are kept as they were, with their scroll. With the box empty the page
lists the saved and the recent searches whatever the chip. With a query in
the box the saved searches are not listed: the bookmark in the bar saves it,
or takes it out of them.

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
(#1454), what can be done to the note: *Pin*, *History*, *Convert…*, *Show in
file manager*, *Open in default app*, *Copy path*, *Copy as wikilink* (on a
note), *Rename…*, *Move…*, *Duplicate* and *Delete*; a middle click or
`Ctrl`+click opens it in a new tab. On a phone a long press gives *Replace
in this note…* and those note actions.

**Replace.** The **Replace…** button at the right of the search bar's
mode row (on a phone, on the app bar) opens a panel under the field: a **Replace with** field, a
**Case-sensitive** toggle (off by default), a **Regular expression** toggle,
a preview of how many notes the replace reaches (*in 12 notes*) and a
**Replace** button that counts the occurrences it will change. Each note is
rewritten atomically and re-indexed at once, and the text it had is kept in
its [history](organization.md#history), so a replace is undone note by note.
*Replace in this note…*, from a result's menu, opens the same panel limited
to that one note. The button is there once there are results, and not while
the box holds filters alone or alternatives (`sea OR mountain`): a replace
needs one text to put its replacement in place of. **A replace goes through the
notes the search found**: `#work budget` replaces *budget* in the notes tagged
*work*, `in:Projects budget` in that folder's, and a note the box leaves out
(`-draft`) is left alone. What the term means depends on the mode (the panel
says which, under the preview):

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
notes behind it. While it does, a line at the tree's foot counts the notes read
(*Indexing… 412 of 10000 notes*), and Search, Tags and a note's *Links to this
note* say that what they list may be incomplete. The tree's titles and pins
fill in as the notes are read.

An update that changes what the index keeps — the weighted columns below were
one — has the library read once more on its first start, the same way and with
the same line at the tree's foot; the library is usable meanwhile, and Search answers from
what has been read.

## The search box

One box takes words and filters together. Type words and they are looked for;
add a filter and it narrows them; a filter alone lists the notes it names. The
**Filters** button under the box (a chip under the box, on a phone) adds a
filter without the typing, and **?** (on a phone, in the box's ⋮ menu) shows
this grammar. Every filter you type
appears as a **chip** under the box, with a cross that takes it out of the
text.

| Type | Finds |
|---|---|
| `meeting budget` | notes with both words |
| `"agenda item"` | the exact phrase |
| `-draft` or `-"old plan"` | notes without the word or phrase |
| `sea OR mountain` | notes with either |
| `#work` | notes with the tag |
| `status:draft` or `status = draft` | notes whose frontmatter says it |
| `in:Projects/2026` | notes in that folder or under it |
| `modified:>2026-11-01`, `created:2026` | notes by date |
| `words:>1000`, `age:18..30`, `when:<312-08` | notes by the number or the date in a property |
| `has:link` | notes that link to another note |
| `has:task` | notes with a task still to do |
| `type:kanban` | notes of that kind |
| `linksto:[[Note]]` | notes that link to *Note* |
| `sort:when`, `sort:-words` | nothing: it puts the results in that order |

Words, filters, exclusions and phrases go together in any order:
`#work in:Projects status:draft -old "agenda item" plan`.

**Words.** Every word has to be there, in the title, an alias, a heading, a
tag or the text. The last
word you type also matches the words that start with it, so the search
grows as you type: `budg` finds *budget*. A word with anything after it is
complete, and is looked for whole. Accents and case do not matter: `perche`
finds `Perché`. A phrase in quotes needs its words next to each other, in
that order. `OR` has to be in capitals and joins the words around it, and
it is looser than the space: `sea hotel OR mountain hut` finds the notes with
*sea* and *hotel*, or *mountain* and *hut*. There are no parentheses, and `|`
is not an operator.

**Other forms of a word.** A word also finds the notes that hold another form
of it: `casa` finds a note that says `case`, `running` one that says `runs`.
The notes with the word itself come first, then the ones that hold only
another form. Every word of the query has to be in the note, as itself or as
one of its forms: `gatto casa` finds a note with `gatti` and `casa` too. The
word still being typed goes on matching the words that start with it. A
phrase in quotes and a word left out with `-` are exact, and so is Replace:
it never touches a note for a form of the word. A result found by another form
shows that form marked under its title, counts it, and opens the note at it.
See [the languages](#the-languages-of-the-forms) for which forms are found.

**Tags.** `#work` finds the notes with the tag `work`, in the frontmatter or
in the text. The tag is exact: `#work` does not find `#work/plans`. A hash
followed by no letter (`#1502`) is text.

**Fields.** `status:draft` and `status = draft` are the same filter, for any
key of the frontmatter, the ones you invented as much as the known ones:
case is ignored, and a value with spaces is quoted (`author:"Ada Lovelace"`
or `author = "Ada Lovelace"`). `status =` finds every note that has the key,
with any value. A key is lowercased, and a nested one is dotted
(`author.name:Ada`). The short form `key:value` is a filter only for a key
that some note of the library has: `error:404`, `re:budget` or `c:\temp` are
text, and so is a web address or a time (`12:30`). `key = value` works for
any key, so a field nobody has used yet is `key = value`. `type:` is the kind of a note — the `type:` line of its frontmatter — and is a
filter in any library: `type:kanban`, `type:flashcard`.

**Folders.** `in:Projects/2026` finds the notes in that folder and in the
folders below it; a name with spaces is quoted, `in:"My Notes"`. `path:` is
the same filter. Capitals and accents do not matter: `in:projects` is `Projects`, `in:ete` is
`Été`. A name with a quote in it is quoted too, and the quote is typed twice
(`in:"say ""hi"""`); *Search in this folder* writes all this for you.

**Dates.** `modified:` is when the note last changed, `created:` when it
was made. A day (`2026-11-03`), a month (`2026-11`) or a year (`2026`) names
that whole span: `modified:2026-11` is November. In front of it, `>` is
after the span, `>=` from its start, `<` before its start and `<=` up to its
end: `modified:>2026-11-01` is from 2 November on, `created:<2025` before
2025. Two dates make a range, both of them in it: `modified:2026-01..2026-06`;
leave one out for no limit on that side.
`created` is the file's creation time where the system keeps one; on Linux
and macOS it is the last change.

**Numbers and dates of a property.** The same signs, and the same range, work on
any property of your notes: `rating:>=4`, `age:18..30`, `due:<2026-07`. A date of a
[story](projects.md#story-dates-and-calendars) is compared the same way, by its
year, its month and its day: `when:312-08-17..312-09`. A note whose property is
not a number, or not a date, is not found and is no error. `=` in front is that
whole span (`when:=312-08`), where without a sign the property has to say just
that. `words:` is how many words the note has, with no property to write.

**Order.** `sort:` and the name of a property put the results in its order,
numbers by their size and dates by the calendar; with a minus, `sort:-rating`, the
greatest come first. The notes without that property are last. `sort:words`,
`sort:modified`, `sort:created` and `sort:name` need no property. It takes the
place of the **Sort** button for that search.

The same query draws a table, cards or a board in a note: see
[the view block](view-block.md).

**Links.** `has:link` finds the notes with a link (or an embed) to another
note of the library: a link to a web address, or to a note that is not there,
does not count. `linksto:[[Note]]` finds the notes that link to *Note* — by its name,
or by its path when it is in a folder (`linksto:[[Projects/Plan]]`) — and
sees an alias as the note's name. A link in a
[property](links.md#links-in-properties) counts too. The cards and the texts of a
[whiteboard](whiteboard.md) link too, so both list the whiteboards.

**Tasks.** `has:task` finds the notes with a box still to tick, `- [ ]`, in a list
or in a quote; one in a block of code does not count. A note whose boxes are all
ticked is not found, and `-has:task #work` lists the notes tagged *work* with
nothing left to do. The tasks of the [to-do list](tasks.md) are in files of their
own and are searched there.

**Leaving out.** A minus in front of a word, a phrase or a filter leaves its
notes out: `budget -draft`, `-#archive`, `-in:Archive`, `-has:link`,
`-status:done`. A search of nothing but exclusions lists the notes that do
not have them. A left-out word is asked of the index once, so a
word that nearly every note has costs no more than a rare one, a fraction of
a second in a million notes.

**Alternatives of filters.** `#work OR #home` finds the notes with either
tag; `OR` between filters is read like `OR` between words. Between a word and
a filter it is only the word *or*: `meeting OR #work` finds the notes tagged
*work* that say *meeting* and *or*.

**What is text.** Anything the box does not recognise is searched as text,
and a query never gives an error: a date that is not one
(`modified:2026-13`), `has:` of something else, a quote that is not closed, `*`, `^`, `NEAR(` and
`title:` as a column. A word between quotes is always text: `"re:meeting"`
is not a filter.

A search asks the index, so it stays fast up to ~1M notes. A search of
filters alone lists 500 notes, in path order until you sort them, says how many there are in all,
and *Show more* reads the next 500.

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

**Did you mean.** When a word search ends with fewer than three results and
you stop typing for a moment, the words of the query are looked up among the
words your notes hold. A word the notes do not hold, and that is one or two
letters off one they do (`recieve` for `receive`), is offered in a line over
the results — *Did you mean receive?* — with the whole query as it would be
corrected, the replaced words in bold. Tapping it puts that query in the box
and runs it. Only the words are checked, not the phrases in quotes, the filters
or the exclusions; a word the notes hold is never corrected, and neither is a
word of fewer than three letters or one whose first letter is mistyped. The
suggestion is the word as the index holds it — lowercase and without accents,
so `résumé` is offered as `resume` — the nearest first and, among equals, the
one more notes hold. The corrected query still finds the notes that write the
word with its accents and capitals, because a search folds both the same way;
only the line shows the folded form. The next key you type takes the line
away.

## The languages of the forms

Forms are found in Italian, English, French, German, Spanish and Portuguese.
A note is read in the language it says it is written in (its `lang:` property,
`lang: en`), and a note that says none in the library's languages: the
spell-check dictionaries chosen in **Settings → Editor**, or the language of
the system when none is chosen. A note in a language without forms (`lang: ru`)
is found by the words it holds. A word you type is looked for in the library's
languages and in the languages its notes say, so an English note in an Italian
library is found by the forms of its English words.

The forms are made when a note is read into the index, so a change of the
spell-check dictionaries that changes the languages with forms has every note
read again, in the background: the line at the tree's foot counts them as it does for a
first index, and Search keeps answering, with the forms of the notes read so
far. Closed or interrupted, it goes on at the next start. Adding a language
with no forms (Russian) changes nothing. A note of more than 8 MB is found by
its words alone.

## Chinese, Japanese and Korean

Text written without spaces is found by the words inside it. Each run of
Chinese, Japanese or Korean characters is kept in the index as the pairs of
neighbouring characters it holds, so `天気` finds `今日は天気がいいです`
wherever it stands in the sentence, and a longer word — `天気予報` — finds the
notes where its characters stand next to each other in that order. One
character is a word by itself: `猫` runs from the first character, where the
two-character floor still holds for the other scripts (a lone `a` says *Type
at least 2 characters*). The same goes for the words of a title, an alias, a
heading and a tag, with the weight each has, for Contains, for the `[[` and Go
to note panels, and for a result's marked passages, which mark a word inside a
sentence. A word that mixes scripts (`iPhone手机`) needs the note to have both
parts; a phrase in quotes keeps its words next to each other.

A Contains piece that is only CJK characters is answered by the index too; one
with other characters beside them (`e手机`) reads the notes, as a piece the index
cannot answer always does. There are no other forms of a word in these
scripts, and "Did you mean…" offers nothing for them. **Replace**'s *Words*
mode still means whole words: a term inside a sentence has no space around it,
so it is *Contains* that rewrites it there. A note of more than 32 MB is found
by the words of its title, aliases, headings and tags, not by the ones inside
the sentences of its text. The first start after
the update that brought this read every note once more, as the weighted columns
needed, so the library is searched this way from then on; nothing else has to
be done.

## Search in a folder

A folder's menu — a long press on a phone, a right click on a pointer, in the
tree and in the folder grid, and the grid's empty space inside a folder — has
**Search in this folder**. It shows Search (the sidebar, on a wide window) with
the box holding `in:<the folder> ` and the caret after it, ready for the words.
A folder with a space in its name is quoted for you, `in:"My Notes" `. Nothing
else is behind it: the scope is the text `in:…` of the grammar, so it shows as
a chip, a cross takes it out, it can be saved and run again like any query,
and `-in:Archive` or a second `in:` work beside it as they do anywhere. The
entry is not there when the Search feature is off. A folder whose name has a
backslash in it cannot be named by `in:`, which reads a backslash as a slash.

## Recent and saved searches

While the box is empty, the results area lists what you searched for before:
your **Saved searches**, then the **Recent searches**. A tap on a row puts its
text in the box and runs it. A phone and a desktop show the same list; the rows
are tighter under a pointer. With nothing saved and nothing recent, the box
shows the syntax hint instead.

**Recent searches** are kept on this device only: they are never written to the
library, so they are not synced and another device's are its own. A search is
recorded when it was meant, never while it is typed: when you open a result of
it (a tap, `Enter`, *Open in new tab*) or press `Enter` on it, even when it
found nothing. A query too short to search is not recorded. The newest is at
the top, the same text (compared trimmed) is there once, and the list keeps
the last 20. The cross at a row's end removes it, and **Clear** next to the
heading empties the list.

**Saved searches** are kept in the library, in `.niman/settings.json` (the
`savedSearches` key, see [settings](settings.md)), so they travel with the
folder and the sync and are the same on every device. The **bookmark** button
saves the query in the box (in the row under the box on a pointer, on the app
bar on a phone): outline when the query is not saved,
filled when it is, and a tap on a filled one takes it out. It is dimmed while
the box is empty, and never moves. A saved search is the query text, with an
optional name that is shown in its place (the query is shown under it). The
menu at a row's end has **Rename**, **Move to top** and **Remove from saved
searches**. A new one goes to the end of the list, and *Move to top* is how one
is pinned: the order of the list is the order in the file. Saving the same text
twice keeps one.

An older version of the app writes the file back with the saved searches it
did not understand, so opening the library there loses none of them.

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
a filter and Contains all stay a note search.

## Contains

On a phone, **Words** and **Contains** are two entries of the ⋮ menu at the
end of the search field, the one in use checked. On a desktop, and wherever
the search pane is narrow, the switch is the **abc** button at the right end of
the field:
lit means *Contains*, and its tooltip names the mode it is in. The field's
clear button appears to its left once something is typed, so the switch
never moves under the pointer.

**Contains** finds any piece of text, inside words too (`ell` finds
`hello`), ignoring case and accents. It asks the index first: the index
knows every word the notes hold, so the words that contain `ell` are found
among them and the notes that have any of those come back ranked like a
word search, with their best passage and match count — with no note read.
A piece across two words (`lo wor`) works the same, and also finds the words
when a comma or a line break stands between them. Up to a few hundred words
can hold the piece; a rarer piece takes a pass over all the words of the
library, a fraction of a second on a thousand notes and some seconds on a
million, while a bar says *Looking through the index's words* and **Stop**
ends it.

When the index cannot say — a piece with punctuation the index does not keep
(`C++`, `a.b`), spaces at its ends or twice in a row, more than four words,
a piece so short that thousands of words hold it (`e`), or an index that
cannot be read — Contains reads the notes themselves instead, in path order,
each only as far as its first match: slower, and slower the larger the
library. While it runs, a bar shows how many notes it has read, hits appear
as they are found, and **Stop** ends it with what it has. Typing again stops
the search in progress too, whichever of the two it is.

**No whole word found.** A word search that finds nothing is run again
inside words by itself, from the index alone, and says so in a line over the
results: *No whole words found — showing matches inside words*. Each word of
the query is looked for inside words on its own — `ricett panet` finds the
notes that have a word with `ricett` in it and a word with `panet` in it,
wherever they stand — and the filters and exclusions still apply. A short
word that hundreds of words hold, such as `di` or `the`, is looked for as a
whole word beside the others. A bar and
**Stop** show while the words are looked through, and the next key you type
ends it. It never reads the notes by itself: when the index cannot say for one
of the words (it has punctuation the index does not keep, such as `C++`) the
line reads *No whole words found* with a button,
**Search inside words (reads every note)**, which switches Contains on and
runs it — slow on a large library, so it is yours to ask for. The Contains
switch itself keeps the text as one piece. The retry is not run for a query of
alternatives (`a OR b`), and Replace stays off while the line is there: a
replace of whole words would not be the notes on screen.

Contains applies to the words of the box. The filters and exclusions are
still filters: `#work ell` reads only the notes tagged *work* for `ell`, and
`in:Projects ell` those of a folder, which makes it faster, since the
other notes are not read. A phrase in quotes is looked for without its
quotes, and a text that is not a word or a filter is looked for as typed:
`"x = y"` finds that text. With no words in the box, Contains lists the
notes of the filters.

## Whiteboards

With [Whiteboards](whiteboard.md) in the library, a search looks in them as
well: in the texts of the cards, the names of the groups and the labels of the
arrows, and in the whiteboard's own name. What the file has around them, such
as `width` or a colour, is not text and is never found. A `#tag` in a card's
text is a tag of the whiteboard.

A result shows the card with the most of the words searched for, and opens the
whiteboard on it; a label opens the card its arrow leaves. A whiteboard found
by its name, or by a filter alone (`#work`), opens where you left it.

**Replace** changes the same texts, on the cards, the groups and the arrows, and
nothing of the file around them. `has:task` finds a whiteboard with a box still to
tick in one of its cards.

## The order of the results

With words in the box the best match comes first. What counts, from the most:

- a note whose whole title, file name or alias is what you typed goes first,
  whatever its text says (accents, capitals and dashes aside: `caffe del
  mattino` is `Caffè-del-mattino`);
- the notes that hold your words come before the ones that hold only another
  form of them;
- a word counts by where it stands: in the title ten times what it counts in
  the text, in an alias eight, in a heading four, in a tag three; and a rare
  word counts more than a common one;
- between notes about as good, the one with your words close together, the
  one modified lately and the one many notes link to come a little higher.

The **Sort** button under the box (the top of the ⋮ menu, on a phone) puts the
results by **Last modified** or by
**Name** instead, as the tree orders names. A query of filters alone has no
best match: *Relevance* lists it in path order. While Contains reads the notes
themselves the button is off, because the hits come as they are found.

## PDFs and books

Search can look inside the library's **PDFs and EPUB books** as well (#1510).
It is off until you ask for it, library by library: **Settings → Index and
search → Search inside PDFs and books**. The switch is a setting of the library, so
it travels with it and with the sync; the reading it starts is each device's
own.

With it on, Niman reads the text of the PDFs and EPUBs in the background,
one file at a time, the newest first, and the Settings row says how far it has
got (*Books read: 12 / 240*, and how many could not be read). A first read of a
big shelf takes minutes to hours; Search answers meanwhile with what has been
read. The words are kept in a file of their own on the device, which is deleted
when the switch goes off, and which a library you close keeps for the next
time: Niman goes on from where it was. A file added, changed, moved or
deleted is followed; a moved file is not read again. A file that cannot be
read (damaged, protected) is tried again only when it changes; one that is
busy for now (held by another program, not downloaded yet) is tried again
after a minute, then after longer and longer, to an hour. A PDF with
no text (a scan) is not read at all: the note its [text recognition](text-recognition.md)
made is searched already.

The results have a second group, **In books**, under the notes. A row is a
book: its title, its file, how many places hold your words, and the best of
them with where it is (*Page 34*, or the chapter's title) and the words marked.
A tap on the count opens the other places, and a tap on the row or on a place
opens the book there, with the reader's find bar open on the word found and
the first hit at or after the place the current one. A book is a different
kind of result from a note, so its group is never mixed into the notes and
**Sort** applies inside it.

What a query means for a book is what it means for a note, applied to a page
or a chapter: every word has to be on the same page or chapter, a phrase in
quotes has to be there whole, `OR` and `-word` work, and another form of a word
finds a page as it finds a note. A filter of the file works: `in:`, `modified:`
and `created:`. A filter a file cannot answer — a tag, a field, `has:link`,
`has:task`, `linksto:` — asks the notes alone: with one in the box there is no *In books*
group (and `-#draft` changes nothing for a book). Contains, the search inside
words, the retry of a query that found nothing and *Did you mean…* are the
notes' alone.

A word cut by a hyphen at the end of a line of a PDF is read as one word, in
what is searched and in what the row shows. A real compound at a line's end
(`well-` / `known`) is joined too, since a PDF does not say which a hyphen is.
A long chapter is cut into pieces at a paragraph, so a place is near its words.

## Short queries

A query of fewer than 2 characters does not run: the list says *Type at
least 2 characters*. In **Words** mode the last word — the one still
growing — has to be 2 characters too, whatever came before it, so a word
followed by a lone letter waits for the second one. A filter alone is
exempt: `#a` and `x:1` run, and so does one Chinese, Japanese or Korean
character, which is a word of its own (see
[above](#chinese-japanese-and-korean)).

A word of one to four letters matches a very large part of a big library, so
the best of its matches are found among the first 20,000 the index gives. A
longer word, or a word with a filter that narrows it, is ranked over every
match. The notes found by another form of a word are always ranked among the
first 20,000 of them.
