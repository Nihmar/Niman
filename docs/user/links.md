# Links

## Wikilinks

Forms (target, heading, alias combine freely):

- `[[note]]` — link to a note
- `[[note|alias]]` — displayed as `alias`
- `[[note#heading]]` — jumps to the heading
- `[[note#heading|alias]]`
- `[[note\|alias]]` — the same inside a table cell, where a bare `|` would
  split the cell; renaming the note keeps the `\|`. An embed reads it the
  same way, so `![[photo.png\|200]]` in a table cell is the file
  `photo.png` — in the read view, the live view, a completion and an export
- `[[note#heading#subheading]]` — a subheading, by its path
  (see *Heading links* below)
- `[[note#^id]]` — jumps to a block (see *Block links* below)
- `[[#heading]]` / `[[#^id]]` / `[[|alias]]` — the current note

Click (or Ctrl+click in the source editor) to navigate. While the
opening modifier is held over a link the pointer becomes a hand, so the
click that would open it is announced before it is made; without the
modifier it stays the text caret, a plain click placing the caret. What
the editor highlights, the preview links, and the indexer records are
the same set: links inside code fences, math blocks and inline code are
never links, everywhere. A link to a note in a property is one too (see
[Links in properties](#links-in-properties)). A file named in a property, or
shown with `<img src="…">`, is no link, but renaming it is followed
there too (see *Updating the links to what moved* below).

An embed follows the same way, modifier held: `![[photo.png]]` opens the
file it names — the picture, the PDF or the book in the note pane, a
`#page=` or `#chapter=` landing where it says — and `![[A note]]` opens
the note, as its link would. `![[Trip.canvas]]` draws a
[whiteboard](whiteboard.md#in-a-note), and a tap opens it. This is the `![[…]]` embed's rule alone: a
Markdown image, `![alt](img.png)`, is not a link, so a Ctrl+click on it
follows nothing — by design, as *Markdown links* below says.

While a link is typed, a small panel lists what can go there, in both
editors, under the caret. Only typing opens it: a caret moved into a link
already written — an arrow key, a click — opens nothing, and the keys stay
the note's. The panel lists:

- after `[[` — the library's notes, the name shown and the folder dimmed
  (what tells two same-named notes apart). A note is matched by its name
  **and** by its frontmatter aliases: the name you typed in full first, then
  the names it starts (the shorter first), then those that hold it (from three characters on); a row found
  through an alias says which one. Choosing a note whose name another
  note shares writes as much of its folder as it takes to name that one
  (`[[Work/Meeting]]`), so the link opens the note that was picked. A note
  whose name holds `#`, `|`, `[` or `]` is not listed: a `[[…]]` target
  has no escape for them, and the row would write a link that reads back
  as another note — link to one of those with a Markdown link instead
  (`[C# tips](C%23%20tips.md)`);
- after `![[` — an embed — the attachments instead: the files of the
  attachments folder (**Settings → Folders and paths**) and its
  subfolders first — pictures, audio, video, PDFs, whatever is there —
  then the attachments kept elsewhere in the library (a picture beside
  its note), then the notes, which an embed transcludes. They are
  matched by the typed name as the notes are, and the row writes the
  file's name with its extension (`![[photo.png]]`), with as much of its
  folder as it takes when another file shares the name. A Markdown
  embed, `![](…)`, has no panel, as a Markdown link has none;
- after a `#` — the headings of the note just named, filtered the same
  way. `[[#` — no target — lists the headings of the note being edited.
  After a second `#` (`[[note#Part#`) the same list is filtered by the
  level being typed. A heading typed as the note writes it,
  `[[note## Part`, lists the same rows and is written with one `#`,
  `[[note#Part]]`;
- after `#^` — the block ids of the note just named, each with the first
  words of its block, filtered by the id or by those words. `[[#^`
  lists the ids of the note being edited;
- after `##` — `[[##` — the headings of **every note of the library**, each
  with its note dimmed beside it, filtered by what follows (`[[## team]]`
  lists the headings that hold the word *team*). Choosing one writes the
  whole link, `[[Team notes#Team plan]]`, with the note named as the note
  rows name it (as much of its folder as it takes to tell it from a note
  of the same name); a heading of the note being edited is written
  `[[#Team plan]]`, as Obsidian writes the link to the note it is in;
- after `^^` — `[[^^` — the block ids of every note of the library, with
  the same rows and the same choice: `[[^^idea]]` lists the ids and
  blocks that hold *idea*, and choosing one writes `[[Plan#^idea-1]]`
  (`[[#^idea-1]]` for this note). The library-wide lists show at most 50
  rows, from the library's word index, so they cost the same in a library
  of a million notes as in one of a hundred: type more of the heading to
  narrow them, as the word is matched by its start (`tea` finds *Team*)
  and without its accents (`resume` finds *Résumé*). When more notes hold
  the words than the list reads, it reads the ones where they weigh most
  — a short heading made of them before a long one that mentions them;
- after a `#` on a PDF or an EPUB — the place form to type, `page=` or
  `chapter=`. Once the form's key is written, what follows the `=` is the
  number you type: the panel is not offered again there, so `⏎` or `Tab`
  cannot write the form over it.

The panel does not open inside code or maths: a `[[` in a fenced or
indented code block, in display maths or in an inline code or maths span is
the code's own text, and completing it there would write a note name and a
`]]` into it. In a very long note whose colours are still being read, the
panel waits for them — the next keystroke in the link opens it.

`↑`/`↓` move, `⏎` or `Tab` complete the link, `Esc` closes the panel and
leaves the text as it was; a tap or a click on a row completes the link with
that row. The panel's footer names those keys only where there is a keyboard
to press them: on a phone or a tablet it shows once a physical keyboard has
been used, and the rows are taller there, to be tapped. Typed into a link already closed, the choice
replaces the whole name (or heading) up to its `#`, `|` or `]]`; what
follows is kept. The panel writes nothing but the link that was
chosen: no note is created from it, and a name that matches nothing is
left as typed (see *Dead links* below for where a new note comes from).
The rows come from the index the app already keeps; nothing is scanned to
fill the panel.

## Heading links

`[[note#heading]]` lands on the heading, whatever its case or punctuation
(`## A Heading!` is `[[note#a heading]]`). A heading that shares its text
with another one — two notes' worth of `## Details` in a long note — is
told apart by its parents: `[[note#Part one#Details]]` is the `Details`
inside the section of `Part one`, however deep below it, and
`[[#Part one#Details]]` is the same inside the note being edited. The path
is read by the outline's levels: `A#C` finds `C` only in the section of
`A` (up to the next heading as high as `A`), so a `C` under another
heading is not it. A single heading still lands on the first one of that
name. Moving or renaming the note rewrites the target and keeps the whole
path. A note already open — in a tab, or on a phone's screen — lands on
the heading too, each time the link is followed, from another note or
from a task's chip.

A `#` in a heading's own text is fine: `[[note#Issue #12]]` and
`[[note#C#]]` land on the headings `Issue #12` and `C#`. The path is tried
first (`Issue` and, inside it, `12`); when the note has no such path, the
whole text is read as one heading. The same rule is used when you follow the
link, in the link preview and in an exported page. A heading holding a `|` or
a bracket cannot be written in a link, so the panels do not offer it.

### Renaming a heading

Changing a heading's text leaves the links that named it pointing at
nothing, so Niman offers to follow it. The question is not asked while you
type: a heading changes on every keystroke, and no other note is touched
for it. It comes when the note is left — closed, or another one opened in
its place — after being edited: if a heading's text changed in place (the
headings before and after it are the same, and so is its level), a message
says *Heading "Old" is now "New": update the links to it in N notes?* with
**Update links**. Ignoring it changes nothing; a heading added, removed or
moved is not a rename, and neither is a change that keeps the heading's
slug (`Details` to `details!`), which still finds its links. The headings
it is measured against are the ones in the text the editor loaded — not the
file, which an autosave may have written already — and they follow the note if
it is renamed or moved while it is open.

The notes to look at are the ones the links index says link to the note — no
scan of the library — and the count is of the notes where a link really
names the heading: `[[note#Old]]` with its alias, `![[note#Old]]`, a path
`[[note#Part#Old]]` (the level that was renamed is the one rewritten, parent
or heading), `[](note.md#old)` and a reference link's `[label]: note.md#old`,
and the note's own `[[#Old]]`. A link by a name another note shares is
followed only if it names this note, and a link to a block, to a place in a
PDF or to another heading is left as it is. A Markdown link keeps its text
and title, and its fragment its form: percent-encoded text stays text, a
fragment written as a slug becomes the slug of the new text. The cards of a
[whiteboard](whiteboard.md) follow too: the part of the note a card shows, and
the links in the text of a card. A new heading
holding a `|` or a bracket cannot be written in a link and is left out.

The links are rewritten as a rename's are: each note keeps the text it had
as a version in its [history](organization.md#history), the index and the
sync follow, and the notes open in an editor have their unsaved edits saved
first and show the new text afterwards. A note longer than 4 MB is not
followed (it would be read in full twice for a question about its headings).

## Block links

`[[note#^id]]` links to one **block** — a paragraph, a list item, a quote —
instead of the whole note or a heading. The block carries a name at its
end, a space and a caret and the id (` ^37066d`); the id is letters,
digits and dashes, so a readable one works too (`^quote-of-the-day`).

- a paragraph, a list item or a heading ends with it:
  `This is the idea. ^37066d`;
- a quote, a callout, a table, or a whole list takes it on **a line of its
  own below it**, after a blank line:

  ```
  > A quote worth keeping.

  ^quote-of-the-day
  ```

  Only the whole block is a target: a part of a quote, a callout or a
  table is not (Obsidian's limit too). A line that is only an id is not a
  block itself: a second id on a line of its own right below it names
  nothing.

Choose an id from the panel (`[[note#^`) or write it. The id is matched
**literally**, case included; following the link brings the block into view
at its first line (for a paragraph of several lines, the one it starts
on, not the one that ends with the id). A link to an id the note does
not have says *Block not found*. The ids of a note are the same in the
editor and in the index; an id in a code block (indented code included), a
formula or the frontmatter is not one, an id in the middle of a block is
not one either, and if two blocks carry the same id the first owns it.

The read view leaves the ` ^id` out of the text, as Obsidian's reading view
does; the editor (`live` and `source`) keeps showing it, and the note's
file is never changed by hiding it. Renaming or moving the note carries
`#^id` along like any other fragment.

A heading that carries an id is still linked by its text: `## Title ^abc` is
reached by `[[note#Title]]` as well as by `[[note#^abc]]`; the outline, the
heading panels and an exported page's heading ids leave the ` ^abc` out.

An exported page (HTML, PDF, EPUB) leaves the ` ^id` out of the text of
headings, paragraphs and list items, as the read view does, and keeps the id
on the block as `block.abc` — so a `[[note#^abc]]` link into an exported page
still lands on the block. A line that is only an id (the form a quote, a
table or a list takes) draws nothing and leaves the anchor where it stands.

> **Only Obsidian reads them.** Block references are specific to
> Obsidian, not part of standard Markdown: in another editor `^37066d`
> is plain text at the end of a line, and a `[[note#^id]]` link is not
> followed there. Niman writes nothing of the kind on its own; a block
> link is only what you type or choose.

## Links to this note

Links go both ways in a library, and the open note shows the other one: the
notes that **link to it**, each with the line it says the link on. It is in
two places, one list, and a count on a wide window:

- **in the side panel** on a wide window (beside the note from 1000 px up,
  over it below), the *Links to this note* pane beside Outline, Tags,
  Tasks, Spelling, History and Journal (Tasks and Journal while those
  [features](features.md) are on), following the note in the focused pane;
- **as a sheet on a phone**, from the note's ⋮ menu — *Links to this note* —
  as the Outline and Tags are (see [platforms](platforms.md));
- **the count**, on a wide window: a link icon and a number at the right of
  the note's status row, just before the word count — the number of notes
  that link here, with a `+` when there are more than the first page. It is
  always in its place while a library is open (the number arrives once the
  index has answered, and a zero is dimmer), so nothing in the row moves when
  it changes; a note opened from outside a library has none. A click opens
  the *Links* pane. A phone has no count — its status row is full — and the
  ⋮ menu opens the sheet.

The tasks that link a note are listed the same way, with their own count: see
[Tasks for this note](tasks.md#tasks-for-this-note).

A row is the note's name, its folder dimmed, and the line it says the link
on, cut to two rows of the list (a long line is a window around the link, with
`…` where it was cut; a list or quote mark is taken off its head). A tap opens
the note that holds the link. A note that links to this one in more than one
way is one row, shown by its link; one that only **embeds** it (`![[note]]`,
`![](note.md)`) is one row too, marked *embed*. A [whiteboard](whiteboard.md)
is a row as well: when the note has a card on it, the row says the group the
card is in, or the note's name when it is in none with a name; when a text card
links to the note, the text around the link. A tap opens the whiteboard on that
card. The list is in path order and
holds the first 200 notes; the count says `200+` past that.

What is listed is what the index records as a link: a wikilink or a Markdown
link that resolves to this note, wherever the writer is in the library, and
embeds. A note's own link to itself is not a mention, and a link to a note that
does not exist yet (a [dead link](#dead-links)) is no one's mention — it
names no note — until the note is made: created from the dead link or by hand,
restored from the trash, or arrived by sync, it lists the notes that were
waiting to link to it, without any of them being saved again, and renaming it
then rewrites those links like any other. The list is one indexed lookup however large the library is;
the line of each row is read from the note that holds it only as the row is
drawn (so only the rows you scroll to), off the app's main thread, and kept
until that note changes. A note is read a slice at a time and only as far as
its first mention, up to 8 MB: a link on the third line of a novel-length note
costs a slice, and a mention that lies further down than that is not read,
the row says *Mentioned further down* instead. The list is read again a moment after the library's
index changes.

### Unlinked mentions

Below the notes that link here, **Unlinked mentions** lists the notes that
*say* this note's name without linking it. It is closed until you open it,
because finding them costs reading notes: the full-text index names the
candidates (the notes whose text holds the name, best matches first), and
each is read, off the main thread — a few notes to a background task, a few
tasks at once — to see whether the name stands in running text. A note that
links here already is a candidate all the same: it is listed when it also
names this note somewhere that is no link.

The names are the note's file name, its frontmatter `title:` and its
`aliases:`, written as whole words in any case (`celestia` is `Celestia`;
`Planning` is not `plan`). A name under three characters is not looked for:
a note called `A` would be mentioned by every other; two characters are
enough for a name with Chinese, Japanese or Korean characters, which is found
inside a sentence, where there is no space around it to be a boundary. What is running text is
what the note draws as text: a name inside a link, an embed, a code span, a
code block, a formula, the frontmatter or a link definition is not a
mention. The text cards of a [whiteboard](whiteboard.md) are read the same way,
and **Link it** writes the link on the card. The list shows the first 30 notes found, in the order of the
full-text match (the name in a note's title weighs more than in its text),
reading at most 200 candidates and notes up to 8 MB.

Each row is the note, the line it says the name on, and **Link it**, which
turns the first mention in that note into a wikilink: `[[Celestia]]` when the
words are the target itself, `[[Celestia|moon base]]` when they are another
case, an alias or the title, so the sentence reads as it did. The target is
the shortest name that finds this note alone. A mention in a table row takes
no alias (its `|` would end the cell) and is left for you. The note is
written as a rename's rewrite of links writes it — its text before the change
kept in its [history](organization.md#history), the index and the sync
following, the notes open in an editor saved first and re-read after — and
then leaves the row; the list read again shows that note only if it still
names this one somewhere that is no link.

## Markdown links

Standard `[text](href)` links, and reference links — `[text][label]` with a
`[label]: href` line anywhere in the note. `href` may be a relative path
to a note or any other file of the library (`Books/Dune.epub`), a
`#anchor`, or an external URL — `https://…`, but `mailto:` and `tel:` too,
which the system opens and which are never drawn as dead links. The path may be percent-encoded, as
Obsidian writes it: `[x](My%20Note.md)` is `My Note.md`. A path with no
extension is not followed. `![alt](src)` images are not links,
and neither is a footnote reference (`[^1]`); a link written inside a
footnote's own text is.

A path is read the way Markdown reads it, against the library:

- `/docs/a.md` is `docs/a.md` **from the library root**, and no other note
  whose path merely ends in it;
- `../Notes/a.md` walks **from the folder of the note it is written in**
  (in `Deep/Sub/b.md` it is `Deep/Notes/a.md`, in `Sub/b.md` it is
  `Notes/a.md`), and names exactly that path. One that climbs out of the
  library names nothing: the link is dead, it never falls back to a note of
  the same name elsewhere;
- a plain path (`a.md`, `sub/a.md`) is tried **beside the note first**:
  in `Sub/b.md`, `[x](a.md)` is `Sub/a.md` when there is one. When there is
  not, it is found as a wikilink is: by its name, and the note's folder
  qualifies it (`sub/a.md` matches `x/sub/a.md`), the picker offering the
  candidates when more than one fits.

A wikilink is a name, not a path, so a plain `[[a]]` is never read beside
the note; `[[/docs/a]]` and `[[../Notes/a]]` follow the same rules as the
Markdown forms. A note outside the library is not in the index and so is
not a link target. `\` in a path is `/`.

Moving a note, or a folder of them, moves what its relative links name: the
links to this note and its dead links follow the new folder at once,
without opening or editing the note. A link that names another note by its
name only (`[[a]]`) does not care where either note is. A link written
with a path *to* a note that moved, from a note that did not, is read
again when that note is next indexed.

### Links in properties

A property whose value is a link to a note, and nothing else, links to it:

```yaml
---
place: "[[Port Cinder]]"
characters:
  - "[[Ilde]]"
  - "[[Marn|the keeper]]"
source: "[the log](Logs/1911.md)"
---
```

- *Links to this note* lists the note with the property's name before the link,
  `place: [[Port Cinder]]`. The search's `has:link` and `linksto:` count it.
- A rename or a move of the note is followed, and so is a renamed heading. The
  value keeps its quotes, or the lack of them, and its `|alias`.
- A link to a note that is not there is muted in the properties panel, as it is
  in the text, and finds the note when it is made.

Write the quotes: without them YAML reads `[[Port Cinder]]` as a list in a list.
Niman reads it as the link it was meant to be, but its panel has no row for it,
and other programs may not.

A link in the middle of a sentence is text, and so is the name or the path of a
note without brackets (`place: Port Cinder`, `up: World/Port Cinder.md`).
`title`, `aliases` and `tags` are names, never links. A wikilink that ends in an
extension (`[[Dr.Who]]`) is read as a file: write `[[Dr.Who.md]]` for the note.
In the panel a value is edited, not followed.

### Updating the links to what moved

Renaming or moving a note, or a folder of them, also rewrites the links
*other* notes hold to it, so they keep finding it: a path link and a
Markdown link follow the new path (a reference link's `[label]: path` line
included), and a link by name follows a rename (see
[organization](organization.md) for what else follows the note). Only the
links that pointed at what moved are rewritten: with two notes of the same
name in different folders, a link to the other one is left as it is. A
link is what the note draws as one: a `[[Link]]` in a code block, an
indented code block, an HTML block or a comment is text, and a rename leaves
it as it is. A Markdown link's destination with a space in it is written
between angle brackets (`[x](<My note.md>)`), as in CommonMark; without them
it is not a link.

A file that is not a note — a picture, a PDF, a clip — is followed in two
more places, which *Links to this note* and the search's `linksto:` do not
count:

- **a picture in HTML**, `<img src="assets/map.png" width="300">`, in a line
  of text or in an HTML block, but not in code or in a comment. Its quotes
  and its other attributes stay;
- **a property that names it**: `cover: assets/dune.jpg`,
  `ocr: "[[Lease.pdf]]"`, an item of a list. The value has to be the file
  and nothing else, on one line and with its extension: a path in the middle
  of a sentence is text. `title`, `aliases` and `tags` are names, never
  files. The value keeps the form it had, with `[[ ]]` or without, and takes
  quotes when the new name needs them.

A path is read as a Markdown link's is: beside the note first, then from the
library's root, then anywhere it ends that way, so `cover: dune.jpg` is enough
for a file kept in `assets`. A `[[name]]` in a property is read as a wikilink.
When two files have the name, the one at the root or beside the note is meant;
if neither is there, the note names neither of them, and a rename of one leaves
it as it is. A `[[…]]` cannot name a file with a `#` in its name: write the
path without brackets.

The cards of a [whiteboard](whiteboard.md) are followed too. The path of a card,
or of the picture behind a group, is written anew from the library's root when
the file it named moved; the links in a text card follow as a note's do. A
card's path is looked for from the library's root, then as the end of a path —
the nearest to the whiteboard first — and then without the folders the library
itself is in, so a whiteboard made in Obsidian finds its notes when the library
is a folder above its vault, or one inside it. It is never relative to the
whiteboard.

**Settings →
Editor → Update links after rename or move** chooses what happens:

- **Automatically** (the default) rewrites every note that links to what
  moved. The rename or move is done at once and the rewrite follows in the
  background, a few notes at a time, so the rest of the app keeps working;
  when more than a few notes are rewritten a message counts them as it goes.
  A note saved in the meantime, here or by another program, is read again, so
  the edit is kept.
- **Ask each time** moves first, then asks one question for the whole move
  — a folder rename included, not one per note — naming how many notes
  would change: *Update* rewrites their links, *Leave as is* (or closing the
  question) leaves them as written. A move that would change no link asks
  nothing.
- **Never** leaves the links as written; the ones that no longer find their
  target show as dead links, which is what you may want after renaming a
  note on purpose.

The setting is about the links alone. Whatever the choice, the move still
carries the note's history, reading positions, the settings and the Home
that name it, and the index. The setting is the library's own, the same on
every device.

## Links into a PDF or a book

A link can point at a place inside a PDF or an EPUB book; following it
opens the file in the note pane **there**, instead of where you left it.
Wikilinks and Markdown links alike:

- `[[Dune.pdf#page=34]]`, `[p. 34](Dune.pdf#page=34)` — page 34 of a
  PDF, the form Obsidian and PDF readers use. Other parameters, such as
  an Obsidian embed's `height=400`, are passed over.
- `[[Dune.epub#chapter=OEBPS/ch5.xhtml&line=12]]` — line 12 of a
  chapter of a book, the chapter named by its file inside the EPUB (its
  name alone is enough, `chapter=ch5.xhtml`). Niman's own form: there is
  no common one for books, and Obsidian opens the book, ignoring it.
- `[[Orion 01.cbz#page=12]]` — page 12 of a
  [comic](organization.md#comics), counted as the comic's pages are read.
- `[[Orion 01.cbz#page=12&area=52,27,96,50]]` — an **area** of that page:
  its left, top, right and bottom edges, in percent of the page's width and
  height. Following the link opens the page and outlines the area for a few
  seconds (in a comic read as a stream, it scrolls the area into view). Draw
  an area on a comic and pick *Copy link to this area* to get one; the link
  an annotation of an area carries has it too, for the comic to mark where
  it was annotated.
- `&chars=3-40` after a PDF's or a book's names a passage: its characters in the PDF
  page's text, or in the text of the book's paragraph on that line. An
  annotation's link carries it, for the file to mark just the passage;
  following it goes to the page or the paragraph.
- `&highlight=green` makes the link a highlight's, in that colour
  (`yellow`, `green`, `blue`, `pink`; see
  [organization](organization.md#highlighting-a-pdf-or-a-book)); following
  it goes to the place as any other does.

You rarely write one by hand: the **link** button on the row under a PDF
or a comic (in a comic's **⋯** sheet on a phone),
or *Copy the link to this place* on a book's row or in its **⋯** sheet,
copies a link to the place you are reading — the page, or the
chapter's line at the top of the view — as the library writes links
(`[[Books/Dune.pdf#page=34|Dune, p. 34]]`, or
`[Dune, p. 34](Books/Dune.pdf#page=34)` with Markdown links), ready to
paste into a note. The button is disabled for a file opened from outside
a library.

A link to a file already open moves it to the place; the same link
followed again goes back there. A place the file no longer has (a page
past its end, a chapter it lost) opens it where you left it.

## Dead links

A link whose target note does not exist is a *dead link*, and a dead
link is where a note comes from.

**A dead link is drawn muted**, before it is clicked: in the editor (`live`
and `source`) and in the read view, a wikilink or a Markdown link to a file
the library does not hold takes the quieter colour of the markers around the
text, still underlined, in the light and the dark theme alike; a live link
keeps the link colour. So a typo, and a note you have named but not written
yet, are told from a link that works. Only a link to a *file* is judged: a
web address, a `#anchor` in the same note, and an href with no extension
(which Niman does not follow either) are never dead. A name that several
notes share is not dead, it is ambiguous. And it is the note that counts:
`[[Note#Nope]]` and `[[Note#^nope]]` stay live as long as `Note` exists —
Niman, like Obsidian, marks a link at the level of the note, not of its
heading or block. A label-first link, `[[a label|filename]]`, is dead only
if neither `a label` nor `filename` is a note.

The links of the open note are resolved against the library's index in one
batch, off the drawing: when the note opens, a short pause after you stop
typing (the same pause the word count waits), and whenever the library's index
changes — a note made, renamed or deleted anywhere turns the links to it live
or dead without touching the note. A link you have just typed is drawn as a
live one until the next resolution. Nothing is read from the disk for it, and
a note too long to read twice (over 32 MB) keeps its links drawn as they were.

In the editor, **Ctrl+click**
(**Cmd+click** on macOS), the same gesture that follows a link, is its
own confirmation: the note the link names is created on the spot and
opened, and the writer is left in it.

Anywhere else — a tap in the preview, or on a touch screen, where
there is no Ctrl — following a dead link *offers* to create it: a
dialog shows the proposed path with **Create** and **Cancel**. Create
makes an empty note there (no frontmatter) and opens it in the editor;
Cancel changes nothing — no file, no error, no second prompt. On a
desktop the offer is a small menu where the link was clicked, with the
path and **Create**; clicking away is the Cancel.

A link that more than one note answers asks which one: on a desktop in a
menu where it was clicked, on a phone in a sheet.

Where the new note lands is the library setting `newItemLocation`
(Settings → Folders and paths → **New notes and folders go to**), the one rule every
new note and folder follows (see
[organization](organization.md#where-new-notes-and-folders-go)); the note
open is the one the link was clicked in:

- `openNoteFolder` (default) — the folder of the note where the link was
  clicked: `[[Foo]]` in `Notes/Current.md` creates `Notes/Foo.md`
- `libraryRoot` — the library root: `[[Foo]]` creates `Foo.md`

A library written before the rule had its own setting for this,
`missingNoteLocation`; its value carries over (`currentFolder` is
`openNoteFolder`).

A target that names a folder (`[[Sub/Foo]]`) keeps that folder, whatever
the setting says, **and the folders are made with the note**:
`[[Projects/Three laws]]` creates `Projects/` if the library has none, and
the note inside it, as Obsidian does — a folder the library already has
under another spelling is that folder. The confirmation dialog names the
whole proposed path, so you see what is about to be made, and Cancel makes
neither the note nor its folders. Each name is cleaned the way a note's
name is, and an empty segment is dropped. A leading `/` or a `.`/`..`
segment is walked as a link is read (see *Paths* above): `[[../X/Y]]` in
`A/B/n.md` creates `A/X/Y.md`, `[[/X/Y]]` creates `X/Y.md`, and one that
climbs out of the library makes nothing, so a link never creates anything
outside the library. A segment that starts with a dot names a hidden folder,
and the link is refused rather than made there. If a name on the way is
already a file, or the disk refuses, nothing is made and the link stays dead.
Targets with an extension (`[[photo.png]]`) are attachments, not notes: they
are never created. External URLs keep their behavior.

Notes opened without a library (editor-only mode) keep the old
"link not found" outcome.

## Preview a link

A link can show what it points at before you go there. The card is the note,
rendered as the read view renders it, in a box of a fixed size that scrolls —
a note of any length — and it never navigates:

- **in the read view**, rest the pointer on a link for a moment (a sweep
  across the page opens nothing);
- **in the editor** (`live` and `source`), hold **Ctrl** (**⌘** on a Mac) over
  the link — the same key that follows it, so the card says *this is where it
  goes* — and the card opens at once. Without the key the pointer stays the
  text caret and nothing opens;
- **on a touch screen**, press and hold a link in the read view: the same
  note opens as a **bottom sheet** with an **Open** button that follows the
  link, as a tap does. A tap still follows it. The Android editor has no
  preview: it has no pointer to rest on a link, and a long press there
  selects text (see [platforms](platforms.md)).

The card stands at the pointer, inside the window. It stays while the pointer
is on it, so you can scroll it, and closes when the pointer leaves the link
and the card, on **Esc**, when the note scrolls, when you press anywhere, and
when the note is edited. A link to a `#heading`, a `#heading#subheading` or a
`#^block` opens the card scrolled to it. A link that names nothing — a dead
link, a name several notes share, a web address, a file that is not a note,
the note the link is written in — has no card.

It reads the first 256 KB of the note off the app's main thread, once for each
revision of it, keeping the last sixteen: moving across a page of links does
not read a note twice. A heading further down a longer note than that is not
found, and the card shows the top. A note that is open with edits the disk
does not have yet is shown as its buffer holds it, not as the file still is.

**Settings → Editor → Preview links** (on by default) turns the cards, and the
sheet, off for the library.

## Dropping a file from the tree

On Linux and Windows a row of the tree dragged onto an open note writes a
link to that file where it is let go: the caret follows the pointer while
the row is over the note, and the link goes in as one edit, undone in one
step. It is written in the library's link format, as the link button and
the panel write one — `[[Meeting]]`, with as much of the folder as another
file of that name makes it take, or `[Meeting](../Work/Meeting.md)`,
relative to the note. A picture or an audio file is embedded instead
(`![[photo.png]]`, `![photo.png](Media/photo.png)`), as one added from the
editor is; a PDF, a book or any other file is linked. A folder dragged
onto the note writes nothing, and the read view, with no caret, takes no
drop. So do several rows marked together (#996): that drag is a move, and
the link is one file's gesture. The note says so while they are over it
(#1027): it is tinted and ringed in the error colour, with a "no" sign, and the pointer
shows the "no" cursor — let go there and nothing is written. The tree's own
drops are unchanged: let go on a folder, the row moves into it.

## Links from a task

A task in `todo.txt` links a note with a wikilink in its text, and the
forms above all work there: a heading, a block, an alias. The Todo list
draws it as a chip, a tap opens the note, and a dead one offers to create
it; a renamed or moved note is followed there as it is in a note. See
[tasks](tasks.md#links-to-notes).

## Link button

The editor's link button inserts a wikilink by default; set the
library's `linkType` to `markdown` to insert `[…](…)` instead.
