# Projects (#1587)

The plan, written before the code (2026-12-23). What is built is told under its
phase, as *As built*: so far the index (#1588). The screens are in [docs/design/projects](../design/projects/README.md).

A **project** is a folder whose notes work together: a novel with its scenes,
its characters, its places and its timeline; later a course, a piece of
research, a piece of software. The first type is the **novel**, and it is the
one designed in full. The others test whether the model holds.

One constraint shapes all of it: **the disk is the source of truth.** A project
is notes, links and frontmatter. Switched off, or opened in another program, it
is a folder of Markdown that still reads.

## Decisions (with the owner, 2026-12-23)

1. **A project is a folder that holds a note with `type: project`.** New ones
   are made in a *Projects* folder, whose name is a library setting, and the
   Projects place looks there. Not "every subfolder is a project": a series has
   to hold its books.
2. **A project type is a folder of templates** (`Templates/Projects/Novel/`).
   The fields of each kind of note are declared in its template's `niman:`
   block. A type of your own is an edited copy.
3. **The order of the plot lives in a Manuscript note**, not in the scenes. A
   number in every scene would rewrite many files to move one.
4. **A story's date is `when:`**, not `date:`, which Niman reads as a real date.
5. **Links in declared fields are real links**: indexed, and followed by a
   rename.
6. **A `view` block** asks the index a question in the search's own language
   and draws the answer as a table, cards, columns or counts. No formulas.
7. **The whiteboard is a work of its own**, in the open `.canvas` format
   (JSON Canvas). See [below](#the-whiteboard).
8. **Projects are linked with `part_of:`**, inside one library.
9. **A scene is a note**, never a part of one.
10. **No vague dates.** A story date is whole, or it is not there.
11. **A story can have several calendars**, one per culture say. One is the main
    one, absolute; the others are other names and other divisions of the same
    days, at an offset from it.
12. **Events** are a kind of note beside scenes, characters and places: on the
    timeline, never in the manuscript.
13. **Both views stay** where two were drawn: the manuscript in columns and as a
    list, the timeline as two rails and as a lane per character. A character's
    sheet stands beside the text on a desktop and above it on a phone.

## Where things stand

- `NoteKinds` (`lib/src/frontmatter/note_kind.dart`) draws a note by its `type:`
  and is gated by `LibraryFeature`. Both take new values.
- Templates are already listed from subfolders, and their `niman:` block already
  says where a note goes and what it is called (`templates/directives.dart`).
- The search already filters by `type:`, by any field, by folder (`in:`) and by
  link (`linksto:`).
- **A link in frontmatter was never a link**, on purpose and everywhere, until
  #1588 ([links](../user/links.md#links-in-properties)).
- Field values are stored as text (`FrontmatterFields.value`), so numbers and
  dates do not compare.
- The index did not know how many words a note has until #1588; the editor
  counts them live, and reads `goal:` (#1471).
- *One book* makes an EPUB of a folder in **name** order, with its metadata from
  `index.md` ([export](../user/export.md)). A manuscript needs its own order.
- The `todo` block (#1152) is a fenced query drawn in place: the pattern for
  `view`.

## On disk

The whole example is in [Files](../design/projects/html/Files.html).

```
Projects/
  The Orsa Cycle/
    The Orsa Cycle.md          type: project   (the series)
    The Tides of Orsa/
      The Tides of Orsa.md     type: project
      Manuscript.md            type: manuscript
      Scenes/  Characters/  World/
```

**The project note.** `type: project`, and `project: Novel`, the name of the
type's folder. `goal:` is the words the book aims at; on this note it is counted
over the manuscript, not over the note. `calendar:` names the main calendar.
`author:`, `cover:` and the rest are what the export already reads.

**A note of the project** has a `type:` (`scene`, `character`, `place`,
`event`) and its fields. Which project it belongs to is where it is: the nearest
folder up the path that holds a project note. Outside any project these types
mean nothing and the note is plain Markdown, so a library that already uses
`type: event` for something else is not touched.

**Links are written quoted**, `place: "[[Port Cinder]]"`: without the quotes
YAML reads two nested lists. Niman writes the quotes, and reads the unquoted
form as the link it was meant to be.

**The Manuscript:**

```markdown
---
type: manuscript
---
## The dead lamp

- [[The lighthouse goes dark]]
- [[Arrival at Port Cinder]]

## Low water

- [[The salt market]]
```

A `##` heading is a chapter, a list item that is one link is a scene. Any other
line stays where it is and is drawn as a note between scenes. An edit moves
lines and touches nothing else, as on a kanban board. Two devices that move
different scenes merge as any note does.

## Project types and fields

```yaml
---
niman:
  folder: "{{project}}/Characters"
  fields:
    role:
      label: Role
      choice: [protagonist, ally, antagonist]
    born:
      label: Born
      type: story-date
    home:
      label: Lives at
      link: place
type: character
role:
born:
home:
---
```

- **A field** is text (the default), `number`, `date`, `story-date`, `boolean`,
  `picture`, a `choice` from a list, a `link` to a kind of note, or `links` to
  several. `show:` says where it appears besides the sheet: the lists, the
  timeline.
- **`{{project}}`** is a new placeholder: the folder of the project the note is
  made in.
- As every `niman:` directive, `fields:` stays in the template and is not
  written into the note. The note is matched to its declaration by project type
  and `type:`.
- **The built-in types are copied into the library** the first time a project of
  that type is made, in the app's language. From then on they are the user's
  files, and an update of the app does not rewrite them.
- **A declaration that is missing or does not parse** leaves the note with the
  properties panel it has today, and says why.
- A value that does not fit its field (`age: many`) is shown as it is and kept.

## Phase 1: a novel that gets written

A novel can be planned, written and exported without the timeline.

**The index (#1588).** Two facts it lacks: the links in properties, and the
words of a note. Links resolve and follow a rename in the form they were written
in, as the ones in the text do, and show in *Links to this note* with the name
of the field. Words are counted as the editor counts them. It is one schema bump
and one rescan, **shared with the attachments** (#1579), which read the same
values for files, and with tasks (#1529): whoever starts first does all of it.

### As built: the index (#1588, 2026-12-24)

- **Every property whose value is a link**, as proposed, not only the declared
  ones: the index does not depend on the templates. `title`, `aliases` and `tags`
  stay names.
- One reader for the notes and the files of the properties,
  `links/property_links.dart`, which #1579 made for the files. A note has two
  kinds of edge of its own, `propNote` and `propNoteMd`: they resolve, wait for a
  missing note and are rewritten by the rules of the links in the text, while a
  file in a property is still looked for among the files alone.
- A `[[name.ext]]` is a file by its extension, as in #1579, so a note called
  `Dr.Who` is written `[[Dr.Who.md]]` there. An extension without a letter is
  none: `[[2026.12.23]]` is a note.
- *Links to this note* says the property in the line it shows,
  `place: [[Port Cinder]]`, so an item of a list has it too, and no row changed.
- A renamed heading is followed as well: the plan named only the rename and the
  move of the note.
- The words are `notes.words`, by the editor's own count (`WordCount.wordsIn`):
  about 2.5% of the time a note takes to parse.
- The bump is schema 16. #1579 had landed alone as 15, and the tasks (#1529) are
  still to do.

**The model and the types (#1589).** The project note, the types and the fields
above; the Novel type; the *Projects* switch in Features. Off is inert, as for
every feature.

### As built: the model (#1589, 2026-12-24)

- **A library's projects are two reads of the index**, the notes of `type:
  project` and the values of `project:`; the nearest one up a path is found in
  memory. A project note among the templates makes no project.
- **A type is a folder of templates**, `Templates/Projects/<name>/`, and its name
  is the folder's. Which template a kind of note has is told by its `type:`, so
  the files can be renamed. The project note and the Manuscript are templates of
  the type like the others.
- The keys of the fields and the `type:` of the notes are in English in every
  language; the labels, the choices, the names of the folders and of the
  templates are in the app's.
- **`{{project}}`** outside a project is empty, and a `folder:` that names it is
  left out: the note goes where other notes do.
- `show:` keeps a name this build does not know, for the ones to come.
- The template checker says what is wrong with a declaration through the reader
  the sheet uses. A declaration with one mistake is not used at all.
- **A note is told its fields are missing** only for the kinds the app's own
  types are made of. A `type: kanban` in a novel is a board, and nothing is
  missing from it.
- The switch is on, as proposed.

**The place (#1590).** *Projects* in the rail and in Navigation, with the
projects and what is in them in the left column on a wide window, a page of
projects on a phone. *New project* asks the type, the name and the folder, and
says what it will create before creating it. An existing folder can be made a
project: it gets the project note, and nothing in it is moved.

### As built: the place (#1590, 2026-12-24)

- **It is a sidebar view**, as Study is: a column on a wide window, a page on a
  phone. A project's screens are its notes, which open in the panes, so there is
  nothing to put in a page beside the column.
- **The bar** stands over every file of a project. Its entries after Overview
  and Manuscript are the folders the type's templates name in `folder:`, the
  scenes' left out, since the Manuscript is where they are. A type of one's own
  has its own bar with nothing to declare. Each lists notes by kind, not by
  folder: a character moved elsewhere in the project is still among them.
- **One read of the index** gives the notes of a project with their properties
  and their words (`FieldSource.typedNotes`); the bar, the page and the pickers
  share it, and it is read again when the index changes.
- **The words of a project** are those of its scenes.
- *New project* offers the types of the library beside Novel and Empty: they are
  folders, so finding them costs nothing. The mockup's Course, Research and
  Software come with their phase.
- **What will be created** and what is created are the same list: the plan is
  made first and then written.
- *Make this folder a project* is not offered on a folder that is one.
- **An eleventh place** did not fit the rail of a common tablet with its names:
  its items go down to 51 px, still a thumb's target, before the names go.

**The sheet (#1591).** The declared fields of a scene, a character, a place or
an event, instead of the generic panel: with labels, choices to pick from, and
links picked from the notes of the right kind, or made on the spot. Fields the
note has and the type does not declare are under them, so nothing is hidden. A
character also lists the scenes it is in, from the index's links.

### As built: the sheet (#1591, 2026-12-24)

- **It is the properties panel's stand-in**, under the same settings, and its
  edits go through the panel's one function: a line of the frontmatter changes,
  every other byte stays, one undo step each.
- **Beside the text from 776 px of pane**, 296 for the sheet and 480 for the
  text; above it below that. Folded, it is a line above the text either way. The
  fold is one answer for the session, for every note.
- `type:` is the sheet's title, not a row of it.
- **A value is edited as its kind only when it is one.** Anything else is text,
  as written; a list of lists can be cleared and not typed over.
- **A note in several links is added to and taken from** without touching how the
  others are written.
- Clearing a field leaves its key, which the template put there.
- The scenes listed are those that name the note in a property; a mention in the
  text is a link like any other, and is in the Links pane.

**The Manuscript (#1592).** Columns by chapter, and a list with filters,
order and groups. Scenes are dragged on a desktop and moved from a sheet on a
phone, as a board's cards are. *Add a scene* makes the note and its line. A
scene of the project that no chapter names is under **Not placed**. A line whose
note is gone is shown as a dead link, not dropped.

### As built: the Manuscript (#1592, 2026-12-24)

- **It is a board.** The reader, the moves of the cards, the drag and the keys
  are the kanban's; what makes it the Manuscript is a `BoardDress` that says how
  a card reads, what opening it does and what adding one is. So a move writes
  what a move on a board writes: the lines, elsewhere.
- **Parts are read.** `#` headings stay where they are. The board's parser now
  knows them, so what is added to the last chapter of a part goes before the
  title of the next, in an ordinary board too.
- A chapter moves with all that is under its heading and the blank lines that
  set it off: the file has the same lines after. A step past the start of a part
  changes the part and not the order.
- **The first press on a scene opens it.** On a board the first press takes a
  card and the second edits it, but the title of a scene is not text of the
  Manuscript.
- **The list is the phone's only view**; the choice between columns and list
  lasts for the session, as the filter and the order do for the note on screen.
- The words shown are those of the index, as elsewhere.
- *Add a scene* writes its line once its note is made. If the note changed in the
  meantime, the chapter is found again by its name, and the line goes at its end.

**The Overview (#1593).** What the project note opens on: the words against
the goal, the scene worked on last, the chapters, the scenes by status, the
characters, the project's tasks, and what needs sorting out (a scene in no
chapter, a character in no scene). The note's own text is under the title, and
*Edit as Markdown* is one tap away. In this phase its content is fixed.

### As built: the Overview (#1593, 2026-12-25)

- **It is a note kind**, as the Manuscript is: `type: project` has a body of its
  own, and the pencil shows the Markdown.
- **One read** makes all of it (`readProjectOverview`), over the index; the only
  notes opened are the Manuscript and the scene changed last. Three thousand
  notes of a project beside fifty thousand others take 166 ms.
- **The words are the Manuscript's**: a scene in no chapter is not in the book
  yet. The list of the projects counted every scene, and now says the same.
- **The tasks are a `todo` block** with nothing in it, so what links the project
  note is what shows, and #1600 can write it as one.
- The parts are widgets of their own, for the `show:` of the `view` blocks.
- Labels and numbers stand apart, so no language needs its plurals here.

**Reading and exporting (#1594).** *Read* shows the scenes one after the other
in the manuscript's order. *Export the book* makes the EPUB in that order: a
`##` is a chapter, the scenes in it are joined with a scene break, their
frontmatter is left out, and the metadata comes from the project note. The two
are built from the same assembly, so what is read is what is exported. PDF and
HTML follow from it.

### As built: the book (#1594, 2026-12-25)

- **The assembly is a Markdown text.** The scenes are joined into one
  (`bookTextOf`), and the reader and every format of *Convert…* take it as they
  take a note. So no exporter knows of projects, *One book* keeps its folders,
  and the two promised to be the same are one string.
- **What would clash in one text is made the scene's own**: headings go under
  the chapter's, footnotes get the scene's number, an open fence is closed, a
  relative link that names a file is written against the book's note.
- **Converting the Manuscript's note converts the book**, wherever it is asked
  from; there is no second command. Its raw lines are in the note's text.
- **The scene titles**: no, with a switch, as proposed. It is `scene_titles:` in
  the Manuscript, so reading and converting cannot disagree.
- **Parts are in the EPUB's contents**, their chapters under them. A manuscript
  is cut at every `#` and `##`; an ordinary note still at the level that repeats.
- *Read* makes the whole text at once, off the UI isolate, and the reader lays
  out what is on screen, as for any long note. The plan had the notes read as
  they came on screen; that would have been a second reader.
- The lines that are no scenes are not in the book: they are the writer's notes.

## Phase 2: the timeline

**Story dates and calendars (#1595).** `when: 312-08-17` is year, month and
day in numbers, and `when: 312-08-17 14:30` adds a time of day. It is **always in
the main calendar**. The month's name comes from the calendar, never from the
note, so renaming a month touches no scene.

```yaml
---
type: story-calendar
months:
  - Sowing 36
  - Wind 36
week: [First, High, Dead]
era: "after the Founding"
---
```

- The project's `calendar:` names the **main** one. Without it, the real
  calendar applies, leap years included.
- Any other calendar of the project adds **`day_one:`**, the main calendar's day
  its own first day falls on. That is the offset. A form takes any day the two
  share and works `day_one:` out.
- Another calendar is a way to **read** a date and to **type** it. What is saved
  is the main calendar's day. Changing its offset or its months moves no scene.
- **Order needs no calendar**: year, month and day compare as numbers.
  Distances do, and conversions: they go through a count of days.
- **Changing the main calendar's months** is the one delicate edit: a date can
  name a day that no longer exists. Niman lists those dates before saving, and
  rewrites none without a yes.
- A date outside its calendar (day 40 of a month of 36) is kept as written and
  listed in *To sort out*.

### As built: story dates and calendars (#1595, 2026-12-25)

- **A calendar is a note kind** whose body is a form, as the Manuscript's is; the
  pencil shows its Markdown. The Novel type has a template for one.
- **Days are counted from the first of the year 1** in every calendar, the real
  one included, and `day_one:` is the distance between two counts. Four hundred
  thousand days in a row go to another calendar and come back the same.
- **Changing the main calendar's months tells every date it moves**, not only
  those that would name no day: a month taken out or moved leaves the dates
  valid and wrong. *Move the dates* writes each on the day it was, the last there
  is in a shorter month; *Leave the dates* changes the calendar alone.
- **Another main calendar** can keep the days too, when it says its first day:
  the dates are written again by it, and the old one becomes one to read by.
- **A main calendar with no months, or with a line that says no days, counts
  nothing**, so the real one reads the dates until it is put right.
- **A year before the first** is negative, with `era_before:` for its name.
- **Leap days** are written on the month, `Wind 36 +1 every 4/100/400`: each
  number a multiple of the one before it, or the line is one to put right.
- The dates are read by their calendar in the sheets, in the Manuscript and on
  the cards of a whiteboard; they are ordered as days, not as text.

**Chronology and plot (#1596).** Two rails: above, scenes and events in the
order they happen; below, the scenes in the order they are told, by chapter. A
line joins the two places of a scene, so a flashback is a line that crosses the
others. *Compact* gives every day the same width, *To scale* gives time its true
length.

- **Dragging above rewrites `when:`** in that note, and only that. On a day it
  takes the day; between two days it asks which, offering the days between.
- **Dragging below moves the scene's line** in the Manuscript. The date stays.
- Notes without a date wait at the side, to be dragged in.
- Everything a drag does can be done from a menu and undone. The writes go
  through the normal save, history included.
- **On a phone** the same data is a vertical list, *Chronology* or *Plot*, moved
  by the handle or from the scene's menu.

As built:

- **The timeline is the project note seen another way**, in the place of its
  Overview: it has no file of its own, so it can keep nothing that is not in the
  notes. Which one shows is for the session.
- **Out of order** are the scenes outside the longest run of the book that goes on
  in time: a prologue from years after is one scene out of order, not all the rest.
- `when` is the day a note happens, and only its lack is *No date*. Any other field
  with `show: timeline` is a day more, under the name of the field.
- **A drop before the first day or after the last asks too**, from the day beside.
- An undo writes back only over what the drag wrote: a note changed since is left
  as it is, and so is a move on a Manuscript that is no longer the one on screen.
- Only the cards about the screen are built: with two thousand scenes a step of the
  scroll is under 10 ms in a debug build (`test/perf/timeline_scroll_perf_test`).

**Lanes (#1597).** The same days with a row per character, or per place: who is
where, and who is in two scenes at once. An event with no characters crosses all
the rows.

As built:

- **The views are the kinds the scenes and events link to** in their declared
  fields, so a type of one's own has its own rows. The field that holds one link
  is the point of view, the one that holds several is who is there; a kind that is
  only ever linked alone, as a place is, can have two scenes at once.
- A row has the scenes the sheet of that note lists: the links of every property,
  declared or not.
- **The rows chosen are links in the project note** (`lanes:`), so they follow a
  rename and the sync, and are the same on every device.
- A column for each thing that happens and not for each day: two scenes of one day
  are side by side, and *To scale* is not here.
- The phone has one character at a time, in the list of the *Chronology*.

## Phase 3: views and sheets of your own

**The `view` block (#1599).**

    ```view
    find: type:scene -status:done
    show: table
    fields: title, when, pov, status, words
    sort: when
    ```

| Key | What it says |
|---|---|
| `find` | a query, in the language of the [search box](../user/search.md) |
| `show` | `table` (default), `cards`, `columns` or `counts` |
| `fields` | what a row or a card shows, in order; `title` when left out |
| `group` | the field that makes the columns, the groups or the counts |
| `sort` | a field, `-` in front for the reverse |
| `limit` | how many, 50 when left out |

In a project it looks inside the project; anywhere else, in the library; `in:`
says otherwise. It follows the `todo` block in everything else: the block holds
the question and never the answers, an unknown key is marked and not guessed at,
the source shows with the caret inside. It is useful in any note, so it is not
gated by Projects.

As built:

- **A fence has a builder by its name** (`FenceScope`): the renderer, the export
  and the PDF drawn as pictures know neither tasks nor notes, and a third kind of
  block is one more entry.
- **The question goes to the search** (`ViewReader`), with a filter for where it
  looks; the rows' fields are one more read, of the notes shown and no others. One
  note more than the limit is asked for, to say `50+` without counting them all.
- The templates are never found, nor the notes of a project inside the one asked.
- The last answers are kept, so a note opened again is drawn at once and asked
  again behind it.
- A row with two values is in both groups; moved on a board, the value of the column
  it leaves is the one that changes, and the others keep the YAML they had. Moving a
  card is the board over a tag's own write.
- Its columns are as tall as their cards: a board in a page has no height to
  scroll in.
- Printed, every shape is a table. The pictures are read and made small where the
  library is, before the page: 320 pixels wide, inside the HTML.
- With Projects off a note is in no project, and a block looks in the library.
- At a million notes a block of 50 or 500 rows is under a tenth of a second, and
  counts over every one of them under two.

**Numbers and dates in the search (#1598).** `words:>1000`, `when:<312-08`,
`age:18..30`, for any field. The index keeps the text of a value; it has to keep
what the text is worth as a number or a date beside it.

As built:

- **Two columns beside the value**, `number` and `day`, and one index over both
  (`fields_key_worth`), which answers a range of either and walks a property in its
  order. A day is one number that grows with the calendar, whatever calendar: a year
  counts as a hundred months of a hundred days.
- `312` can be a number or a year: it is asked as both, and a value is only ever one.
- **The order is in the query** (`sort:when`), so a saved search and the `view`
  block have it with no setting of their own. A list walks the index and stops at its
  page; the notes without the property come after, by path.
- `words:` is the count the index has, whatever a note declares.
- A schema bump (17), one wipe with 16 for who comes from a release.
- At a million notes a comparison is under half a second and an order under a
  millisecond a page (`test/perf/search_query_perf_test`).

**An Overview made of blocks (#1600).** A project note with a `view` block in
its text draws its text; one without keeps the standard Overview. *Customise*
writes the standard one out as blocks, to move, change or delete. Four things a
query cannot draw get a `show:` of their own: `progress`, `chapters`,
`timeline`, `checks`.

As built:

- **The note decides**: with a `view` block in it, its Overview is its text, drawn
  by the same renderer; there is no setting and nothing to keep in step.
- **The four shapes draw the Overview's own parts**, from the same reading, shared
  by the blocks of a note; the timeline is a strip of days, and what is moved is
  moved on the timeline itself.
- The scene changed last and the characters are queries, for which the block has
  three fields no note writes: `chapter`, `scenes` and `text`. Their order is made
  of the first thousand notes found, not by the index.
- *Customise* shows the blocks as panels (`overview_panels.dart`: a `view` or
  `todo` fence with the heading right over it, and the text between two of them).
  The note is written at the first change, for the kinds its type has, after its
  text; what is not touched stays as it was, but for the blank lines between two
  panels.
- `width: half` is a line of the block, so the two columns survive a change: a
  run of halves fills them in turn.
- A key a shape does not read is an error there: a `find:` with `show: timeline`
  would otherwise look obeyed.

**Editing the types (#1601).** A screen over the templates: add, order, rename
and remove fields, add a kind of note, copy a type as one's own. It writes the
template, which stays readable and editable by hand. Notes already written are
not rewritten: a removed field stays in them, shown among the undeclared ones.

As built: a page of its own, *Project types*, opened from the Projects place. The
edits (`lib/src/projects/type_edits.dart`) are made on the template's lines: a map
inside the frontmatter is moved to the margin, edited by the functions that edit
the frontmatter, and put back (`frontmatter/edit_nested.dart`). Each is read back
before it is written, and one that does not read back as asked is refused, as is
any edit of a template with a mistake in it. Adding or removing a field adds or
removes the bare property of the template too. A property renamed is renamed in
the notes only when the owner says so, after the count. The Novel is shown before
the library has it, and copied at the first change. A type or a kind of note is
renamed and deleted as a folder or a file: there is no button for it.

The Overview of a type is the body of the template of its project note, edited by
the same panels (`ui/projects/types/type_overview.dart`) with a project of the
type to show them for. A change to a type never touches the projects there are;
the one exception is asked for: the panel of a new kind of note, added at the end
of their Overviews.

A type is copied once and never written over, so a library that copied one from an
earlier version has less than the app. `typeAdditions`
(`lib/src/projects/type_updates.dart`) is the difference, by `type:` and by
property, and only ever something more; it is added when asked.

## Phase 4: series, and a second type

**Linked projects (#1602).** `part_of: "[[The Orsa Cycle]]"`. The characters,
the places, the events and the calendars of the series are offered in each of
its books, and there is one note for each of them, no copies. The series'
Overview has its books and its words; its timeline can show all of them
together. A project can be part of one other. A loop is reported and ignored.

As built: `part_of:` is read with the projects (`lib/src/projects/project_series.dart`)
and is followed upwards, so a series can be part of a wider one. What is shared
is every kind of note but the scenes, the Manuscript and the project note. A
shared note is written nowhere in the book, and its sheet is that of the type of
the series: a series of no type has characters without fields. *Part of* is in
*New project* and in the head of the Overview. The order of the books is a list of
links in the series' note, `parts:`, as the order of the scenes is in the
Manuscript: a number in every book would rewrite many notes to move one. It puts
in order and nothing else; what makes a book part of a series is its own
`part_of:`. Dates of a book with another
calendar are converted where that calendar says a day the two have in common, and
written back in the calendar of their note.

**Course (#1603).** Taught or followed: lessons, assignments, materials. **This
is the test of the model**: if a course needs an exception in the engine, the
engine is too much of a novel and is corrected. The format of the types is
called stable only after this.

*As built.* The type is `course_type.dart`, templates in the app's language and
nothing else; its Overview is the text of its project note. What the engine had
to unlearn:

- **The timeline.** A type that has a Manuscript of dated scenes tells a story: its days are the
  scenes' and the events' `when:`, and any other date is a day of a note. One that
  has none has a single order, no events and nothing told out of order, and a kind
  of note happens on its `when:` or else on the first of its dates
  (`project_kinds.dart`).
- **The sheet** listed the scenes a note is in. It lists every note that names
  it, by kind.
- **The types the app brings** are a list (`built_in_types.dart`), not the Novel.
- **The search** ignored case in a property's value only from A to Z, so the
  Overview was empty in Bulgarian or Greek.

The Manuscript, the words of the book and the checks on scenes and characters
stay the story's: they are there when the type has those kinds.

**Research and Software (#1604).** Sources, questions, experiments and drafts;
decisions, versions, problems and tasks. Designed when Course has taught what it
can.

*As built.* Templates and nothing else, each type in a file of its own, tried
first as templates in a library. What the trial changed in the engine:

- **A field of a file**, `type: file`: a link, picked among the files of the
  library or of the device. The file of a source was text one could type over
  and not open.
- **The head of a block** says in words that a field is empty, or is not.
- **The timeline** has no rows for the notes of a kind that link to their own
  kind.

**Thesis.** Tried first as Research with a Manuscript, its drafts being the
scenes. It worked, but a Manuscript is in the way of a research that is not a book,
so it is a type of its own (`thesis_type.dart`): the notes of Research, the same
templates, with the Manuscript and `goal:`. What it changed in the engine:

- **The words.** The Manuscript, its book and its checks spoke of scenes: they say
  notes, and the Overview counts them under the name the type gives them.
- **A story** is a type with a Manuscript whose scenes happen on a day, `when:`.
  Drafts have only the day they are due, and so one order, as in a Course.

`type: scene` is still what puts a note in the Manuscript, whatever it is called.

## The whiteboard

A free surface with notes, pictures and arrows is as large as all of this, and
useful without projects, so it is planned apart. What the two owe each other: a
project can hold whiteboards and shows them among its views; a scene or a
character can be put on one; a note put on a board is a use of that note and
follows its renames. Moving a card on a board never changes a story's order or
its dates.

## Rules for the code

- **Nothing in `shell.dart` or `note_view.dart`** beyond the wiring: the module
  is `lib/src/projects/`, its screens `lib/src/ui/projects/`.
- **Everything is read from the index, inside the project's folder.** No view
  opens the notes one by one, except *Read*, which reads them as they come on
  screen. A project is expected to hold a few thousand notes in a library of a
  million: `test/perf/` gets a fixture of that shape, with the design's bars
  behind `NIMAN_PERF`, set when the first screen is measured.
- **Writes** go through `setFrontmatterKey` and the note writer: one line
  changes, the rest of the file stays as it was.
- **Every phase ships on Android, Linux, Windows, macOS and iOS.** It is all
  Dart. The shape changes with the surface; `docs/user/platforms.md` says what
  differs.

## Risks

- **Generalising too early.** The engine is built on the novel and judged on the
  course.
- **The index bump** rescans every library once. Hence one bump for everything
  that waits for one.
- **Dragging on a small screen.** The phone gets a list and a menu, not two
  rails.
- **The Manuscript edited by hand** into something unexpected: unknown lines are
  kept and shown, never dropped.

## To settle before the code that needs it

These were not put to the owner; each has a proposal.

| Question | Proposal | Before |
|---|---|---|
| Are links real only in declared fields, as decided, or in every property? | Settled (#1588): in every property whose value is a link. An index that depends on the templates has to be redone when a template changes, and the attachments (#1579) already read every property | #1588 |
| Is the Projects switch on in a library that never had a project? | Settled (#1589): on, as every feature is born, with the place under **More** on a phone | #1589 |
| Do scene titles appear in the exported book? | Settled (#1594): no, with a switch in *Read* | #1594 |
| Parts above chapters (`#`) | Settled (#1592) for the Manuscript: read, shown and never moved; in the book (#1594), the EPUB's contents have them over their chapters | #1594 |
| An event that lasts, such as a war | Settled (#1596): `until:` beside `when:`, drawn as a bar | #1596 |
| Years before the first | Settled (#1595): a negative year, with `era_before:` for the name of that era | #1595 |
| Leap days in an invented calendar | Built: `Wind 36 +1 every 4/100/400`, on the month, so it is renamed and moved with it | #1595 |

## Not planned

- Vague or partial dates, and scenes that share a note (decisions 9 and 10).
- Projects that span two libraries.
- Words written per day in a project: the statistics keep daily totals only
  (#1576).
- A Gantt chart: it belongs to the diagrams (#1585).
