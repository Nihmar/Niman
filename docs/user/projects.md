# Projects

A **project** is a folder with a note in it that says `type: project`. What is
in the folder, at any depth, belongs to the project, and its notes can have
kinds of their own — a scene, a character, a place, an event — each with its own
fields.

Everything is in the notes: a project moved, copied or synced as a folder is the
same project, and without Niman it is a folder of Markdown files.

Projects are one of the [Features](features.md). Switched off, or outside a
project, `type: scene` and the others mean nothing and the note is an ordinary
one.

> **Projects are under heavy development:** how they work may still change in
> future updates. Niman says so after every update, until they are declared
> stable.

## The place

**Projects** is a place like Study: in the rail on a wide window, under **More**
on a phone to begin with, in the command palette (*Go to: Projects*), and in
[Settings → Navigation](settings.md#navigation) as the others are.

- **On a wide window** its column lists the projects. A press on one opens its
  note and shows what is in its folder: the manuscript, the files, the folders,
  each note with the icon of its kind. A project inside another is in its
  folder.
- **On a phone** it is a page of the projects, one inside another under it, each
  with its type and, with a `goal:`, the words of its scenes against it.

Above every file of a project is **the project's bar**: **Overview**, the
project note; **Manuscript**, when there is one; and a button for each folder
the type's templates file notes in — *Characters* and *World* in a novel. Such a
button lists the notes of those kinds, wherever in the project they are, with a
field to filter them; **+** at the top of the list makes a new one from its
template, called what was typed. **Whiteboards** lists the
[whiteboards](whiteboard.md#in-a-project) in the project's folder, and makes new
ones in a folder of theirs.

## A new project

**+** at the head of the column, or **New project** on the phone's page, asks
for:

- **the type** — Novel, [Course](#a-course), [Research](#a-research),
  [Thesis](#a-thesis), [Software](#a-software), a [type of yours](#project-types),
  or *Empty*: the project note and nothing else;
- **the name**, and **the folder** it goes in: the library's projects folder
  (**Settings → Folders and paths → Projects folder**, *Projects* until you
  choose), or another for this one.

What will be created is listed before it is. Nothing is written over: a name
that is taken says so.

**Make this folder a project**, in a folder's menu, is for notes that are there
already: the folder gets the project note, and nothing in it is moved or
changed.

## The project note

```markdown
---
type: project
project: Novel
goal: 80000
author: Ada Rossi
calendar: "[[Calendar of the Tides]]"
---
A lighthouse goes dark, and the keeper's daughter goes to find out why.
```

`project:` is the name of its [type](#project-types). A note belongs to the
nearest folder up its path that holds a project note, so a project can be inside
another: a book in the folder of its series. `calendar:` is the
[calendar](#story-dates-and-calendars) its story is dated by.

Of two project notes in one folder, the one named as the folder counts.

## The Overview

A project note opens on its **Overview**; the pencil shows it as Markdown, and
the button in its place brings the Overview back. Under the title is the note's
own text, and then what the project holds, each part only when there is
something in it:

- **the words** of the scenes in the [Manuscript](#the-manuscript), against
  `goal:` when there is one. A project with no Manuscript counts all its scenes;
- **Pick up here**: the scene you changed last, with where it is in the
  Manuscript and its first line. A press opens it;
- **Chapters**, each with its words. A press opens the Manuscript;
- **Tasks**: the tasks of your [to-do list](tasks.md) that link the project note,
  and **Add task** for a new one;
- **Scenes** by status: how many have each of the choices of the type;
- **Characters**, with the number of scenes each is in;
- **To sort out**: the scenes in no chapter, the characters in no scene and the
  notes with a date their calendar does not have. A press opens the one there
  is, or asks which.

On a wide window it is in two columns, on a phone in one.

### Changing it

**Customise**, under it, shows its parts as panels, where they are. Each can be:

- **moved**, by its handle or with the arrows;
- made **half as wide** or whole, where there is room for two columns: panels
  half as wide that follow one another go side by side;
- given another **title**, with a press on the one it has;
- **changed**, with the pencil: a view opens in
  [its editor](view-block.md#making-one-without-writing-it), a text in a box;
- **taken off**, which removes no note.

**Add a panel** has the parts of the standard Overview, a panel for each kind of
note of the project — those you [added](#changing-a-type) too — and two to make
from nothing: a view of yours and a text. Every change is written as you make it;
**Undo** takes back the ones made since you pressed Customise, and **Back to the
standard one** takes off every panel but the texts. **Done** goes back to the
Overview, where the pencil of each view is too.

What is written is the project note: the panels are
[`view` blocks](view-block.md) in it, each with its title over it, after the text
there is, and can be written by hand as well. A project note with a `view` block
in it shows its text and nothing else; without one the Overview is the standard
one.

## A series

A project can be **part of** another: a book of its series. *Part of* says which:
in *New project*, and under the name of a project in its Overview, where an arrow
chooses another or none (it is there when the library has other projects). It is
this line of the project note:

```yaml
part_of: "[[The Orsa Cycle]]"
```

The series is a project like any other, with a note, a folder and a type of its
own. A book can be in the folder of its series or anywhere else in the library:
it is the line that counts, not the place.

- **The characters, the places, the events and the other notes of the series**
  are offered in each of its books, wherever a note is picked, with the name of
  the series beside theirs, and among the notes of a book's
  [whiteboards](whiteboard.md). There is one note for each of them, no copies.
  Its scenes and its Manuscript stay its own.
- **A character kept in the series** lists the scenes of every book it is in,
  with the name of the book.
- **The calendars** too: a book whose note names no `calendar:` is dated by the
  main calendar of the series.
- **The Overview of the series** has its books, with the words of each against its
  own goal; its words are those of all of them. Drag a book by its handle to put
  it in its place: the order is in the note of the series, in `parts:`, and a book
  it does not name comes after the others, by name. The
  Overview of a book says what it is part of, and lists the characters of the
  series that are in its scenes.
- **The timeline of the series** shows the days of all its books together, told
  in that order, and
  that of a book has the dated events of the series among its own. A book with a
  main calendar of its own is there only if that calendar says which day of the
  series' it starts on.

A project is part of one other at most: of several, the first is meant. The other
can itself be part of a third. A project that is part of itself, directly or
through others, or of a project that is not there, is part of nothing: its
Overview says so under *To sort out*.

A [`view` block](view-block.md) looks in the folder of the project it is in; for
the notes of the series give it `in:` with the folder.

## Project types

A type is a folder of [templates](templates.md) in `Templates/Projects/`, called
by its name: `Templates/Projects/Novel/` is the type *Novel*. Each template
makes one kind of note, the one its own `type:` says.

The **Novel**, [**Course**](#a-course), [**Research**](#a-research),
[**Thesis**](#a-thesis) and [**Software**](#a-software) types come with the app.
Each is copied into the library, in the language in use, when the first project
of it is made. From then on it is yours: change it, and an update of Niman does
not write over it.


### A course

For a course you follow, or one you teach. It has no manuscript: its lessons are
in the order of their days.

| Kind | What it says |
|---|---|
| **Lesson** | when, its topics, its materials, and whether it is to attend, attended or reviewed |
| **Assignment** | when it is due, its topics, how far it is, the grade |
| **Topic** | whether you understood it, and the topics it needs first |
| **Material** | the file, which a press opens, and who wrote it |

The Overview is made of [`view` blocks](view-block.md) in the project note: the
lessons by how far they are, the next five assignments, every lesson, and the ones
to review. Change them, or take them off, as any text.

The [timeline](#the-timeline) has the lessons and the days the assignments are
due, and views with a row for each topic or each material. The sheet of a topic lists the lessons and the
assignments on it.

Tasks, appointments and flashcards stay where they are for every other note. To
have them in the Overview too, write a [`todo` block](tasks.md) in the project
note, or this one, for the decks kept in the course's folder:

    ```view
    find: type:flashcard
    fields: title, deck
    ```

### A research

For a study, an inquiry, anything that starts from questions.

| Kind | What it says |
|---|---|
| **Question** | whether it is open, partly answered or settled, and the answer so far |
| **Source** | author, year, the [file](#the-sheet), the questions it is about, those whose answer it contradicts, and whether you read it |
| **Experiment** | the days it starts and ends, its questions, how far it is, the result |
| **Draft** | when it is due, its questions, the sources it cites, how far it is |

The Overview, made of `view` blocks as a course's is, has the questions with the
answer so far, the experiments under way, the drafts with their words, the sources
by how far you read them, those that contradict an answer, and the experiments
with no question. The sheet of a question lists the sources, the experiments and
the drafts on it.

The [timeline](#the-timeline) has the experiments, from the day they start to the
one they end, and the days the drafts are due.

### A thesis

A research whose text is a book: a thesis, a dissertation, a long essay.

Its notes are those of [a research](#a-research), and it has a
[Manuscript](#the-manuscript): the drafts go under its chapters, in the order one
reads them. What is said below of the scenes is true of the drafts
here, whose template says `type: scene`.

- **`goal:`** in the project note is the words you aim at, and the Overview has
  the words written against it, then those of each chapter. After them comes what
  a research has, and last *To sort out*, with the drafts in no chapter.
- **The whole** is read and converted as [one book](#reading-and-converting-the-book).
- **The timeline** is a research's: the experiments and the days the drafts are
  due.

### A software

For a program, and above all for why it is as it is.

| Kind | What it says |
|---|---|
| **Decision** | the day it was taken, why, whether it is proposed, in force or superseded, and which one it replaces; in the note, the alternatives rejected |
| **Version** | the day it is out, and whether it is planned, in progress or released |
| **Work item** | its version, the decisions behind it, and how far it is |
| **Problem** | how severe it is, the version it is in, and whether it is solved; in the note, how to repeat it and its cause |

The Overview, made of `view` blocks as a course's is, has the last versions, the
work as a board whose cards are moved from a column to another, the problems still
open by how severe they are, the decisions in force with their why, and those
without one. The sheet of a version lists the work and the problems of it.

The [timeline](#the-timeline) has the versions and the decisions. The project note
has a line for the address of the `repository:`. What takes a line and not a note
stays in your [to-do list](tasks.md).

### Changing a type

**Project types**, beside *New project* in the Projects place (at the end of the
list on a phone), shows the types, the kinds of note of each and the fields of
each kind. There:

- **Duplicate** makes a type of your own out of the one shown, under another
  name: its templates and its whiteboards are copied, and the new type is in
  *New project* from then on.
- **New in the app's type**, on the types that come with the app, is there to press
  when a version of the app has added something to a type after the library copied
  it: a kind of note, a field, a place a field shows in. It lists what is new, and
  adds what you leave ticked; what you changed or added yourself stays.
- **Overview**, before the kinds, is the [Overview](#the-overview) every new
  project of the type starts with, changed [in the same way](#changing-it) and
  shown with the notes of a project you have (**With the notes of** chooses
  which). The projects there are already keep theirs.
- **Add a kind of note** makes a template for it. It asks what one is called,
  which is the button that makes it, and what many are called, which is the
  folder their notes go in and the title of their panel. **Show them in the
  Overview** puts the panel in the Overview of the type; **Also in the projects
  you already have**, off until you say so, puts it at the end of theirs too.
- **A field** is added with **Add a property**, changed with a press, dragged by
  its handle to another place, and removed. A field has a name, a property, a
  type, the values to choose from or the kind of note it links to, and the places
  it shows in besides the note's sheet. Each choice says what it is for, the
  values are rows to drag in the order of their columns, and at the end is how
  the field looks in a note and how it is written there. These are the
  settings under [Fields](#fields).

**What is a project type?**, at the top, says what each of these is: it is open
until the type is in your library, and a line to press after. The question mark
opens this guide.

Every change is written in the template at once, and only its lines change: the
comments and the rest of the template stay as they were. **Open the template**
shows the file, which can always be changed by hand; one with a mistake in it can
only be changed so.

The notes already written are not rewritten. The property of a removed field
stays in them, among the ones the template does not declare. When a field is
given another property, Niman asks whether to rename it in the notes of that kind
in every project of the type, and says how many have it; a note that has the new
property already is left as it is.

A type can bring [whiteboards](whiteboard.md) too: a `.canvas` file in its folder
is copied into each new project, in its *Whiteboards* folder, or, if it is in a
folder of the type's, in the same one. In the paths, the texts and the names of
its groups [placeholders](templates.md) are replaced as in a template:
`{{project}}/Manuscript.md` is the new project's Manuscript, and
`{{project}}/{{title}}.md` its project note. Write them in the file with a text
editor: the app shows such a card as a note not found.

## Fields

A template declares the fields of its notes in its `niman:` block:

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
    wants:
type: character
role:
born:
home:
wants:
---
```

| Setting | What it says |
|---|---|
| `label` | What the field is called; its key when left out |
| `type` | `text` (the default), `number`, `date`, `story-date`, `boolean`, `picture`, `file` |
| `choice` | One of a list: `[idea, draft, done]` |
| `link` | A link to a note, of the kind named: `link: place` |
| `links` | The same, for several notes |
| `show` | Where it shows besides the note: `list`, `timeline`, `whiteboard`, or several: `[list, whiteboard]` |

The declaration stays in the template: it is not written into the notes, so
changing it changes every note of the kind at once, and rewrites none of them.
It can be written by hand or [on the screen of the types](#changing-a-type).

## The sheet

A scene, a character, a place or an event opens with its **sheet** in the place
of the [properties panel](organization.md): the fields its type declares, by their
labels, in the order of the template.

- **With room beside the text** the sheet is a column at its left; a press on
  its title folds it to a line above the text, and another brings it back. In a
  narrower pane, and on a phone, it is above the text.
- **Each field is changed as what it is**: a list to choose from, a calendar
  ([the story's](#story-dates-and-calendars) for its dates), a switch, a picture from the device, text and numbers typed in place.
- **A link** is picked among the project's notes of its kind, or made there:
  type a name, and the note is made from its template, linked, and the one you
  were writing stays open. A press on a link opens its note; one whose note is
  not there is drawn as a dead link.
- **A file** — the PDF or the book of a source — is picked among those of the
  library, or with **From this device…**, which copies it into the attachments as
  a file dropped on a note is. A press opens it. The path of a file or an address
  of the web, written there by hand, opens as well.
- **A value that is not what its field says** — a word where a number goes, a
  choice that is not in the list — is shown as it is written, and is changed as
  text.
- **The properties the type says nothing of** are under the fields, with
  **Add property**. Nothing the note says is hidden.
- **The notes that name it** in a property are listed at the end, kind by kind,
  what happens with its day: for a place the scenes and the events there, and who
  lives in it. A press opens one.

A change writes that property and nothing else in the note, and undo takes it
back. **Settings → Editor** has the switches of the properties panel
(`frontmatterPanel` and `frontmatterPanelInSource` in
[settings](settings.md)), and the sheet follows them.

A kind of note the type has no template for, or whose template has a mistake,
keeps its ordinary properties, with a line that says so and, for the mistake,
opens the template.

## Story dates and calendars

A field of type `story-date` holds a day of the story: `when: 312-08-17`, the
year, the month and the day in numbers, and `when: 312-08-17 14:30` with a time.
A year before the first is negative: `-12-03-01`. A press on the field opens a
picker: the year is typed, the month is chosen by its name, the day pressed.

Until you say otherwise the days are those of the real calendar. A story with a
calendar of its own has a note for it:

```yaml
---
type: story-calendar
months:
  - Sowing 36
  - Wind 36
week: [First, High, Dead]
era: "after the Founding"
era_before: "before the Founding"
---
```

It opens as a form: the months with their days, in order, the days of the week,
if it has weeks, and what is written after the year. Every year has the same
months. **New calendar…**, in the picker and in the form,
makes one, and so does *World* in the bar of a novel.

**Leap days** are days a month has more in some years. Tap the month and say how
many, and every how many years: `4` is one year in four, and `4/100/400` is the
rule of the real calendar, one year in four but not the hundreds, except the four
hundreds. In the note the month reads `Wind 36 +1 every 4`.

**The main calendar** is the one the project note names in `calendar:`; **Make it
the main calendar**, in the form, writes it. The dates in the notes are always
its, in numbers, so giving a month another name changes no note. Before another
calendar becomes the main one, the form lists the dates it would change and asks
whether to write them again as the same days: those of the project, and those of
the books of its series that name no calendar of their own.

**Another calendar** of the project is a way to read a date and to type it. It
needs one thing more, the main calendar's day its own first day falls on
(`day_one: 296-04-12`): pick it in the form, or give any day the two share and it
is worked out. The picker then offers both, and writes the main one's day. The
form shows the days of your notes in the two.

**Changing the months of the main calendar** can make a date name another day, or
none. The form lists those dates before it changes anything: leave them as they
are, or have them written again on the day they were. No note is changed without
that yes. A date the calendar does not have, and words where a day goes, are kept
as written, and are in *To sort out* in the Overview.

## The timeline

**Timeline**, in the bar of the project, shows the story twice: above, the scenes
and the events in the order they **happen**; below, the scenes in the order they
are **told**, under their chapters. A line joins the two places of each scene, so
a flashback is a line that crosses the others, and it has a colour of its own:
*Told out of order*. It is there when a kind of note of the type has a date with
`show: timeline`: in a novel, *When* of the scenes and the events. A second date,
such as the day a character is born, is on it under its own name.

In a type with no Manuscript, or whose scenes have no `when:`, nothing is told,
and there is the one order, that of
the days: every kind of note with a date on the timeline is on it alike, on its
`when:` or else on the first of its dates, under its own name.

- **Compact** gives every day that has something the same width; **To scale**
  gives time its true length, and the two lenses make it longer and shorter.
- **Drag a card above** and its note gets another day, with the time it had. On a
  day it takes that one; between two days Niman asks which. The Manuscript stays
  as it is.
- **Drag a card below** and its line moves in the Manuscript, before or after the
  scene it is dropped on. Its date stays as it is.
- **What has no date** waits at the side, with what has a date the calendar does
  not have. Drag it above to give it a day, below to put a scene in the book.
- **Press a card** and the side says its day, also in the other calendars of the
  project, its chapter and who is in it, and does all that a drag does: set the
  day or take it off, choose the chapter, move the scene earlier or later.
- **An event that lasts**, such as a war, has a second day, `until:`, and is a bar
  over the days it takes.
- With several calendars, the menu in the bar picks the one the days are read in.

Everything done here can be undone from the message that says it was done, and is
in the history of the note it changed.

**On a phone**, or in a narrow pane, it is one list at a time, *Chronology* or
*Plot*: a row is moved by its handle, and pressing it opens the same details.

### Who is where

Beside *Chronology and plot* the timeline has a view for each kind of note that
what happens links to: in a novel, **Characters** and **Place**. A link to a note
of the same kind, the one this takes the place of, makes no view. There is a
row for each of them and a column for each thing that happens, in the order it
does. A filled card is a scene told from that character's point of view, one with
no fill a scene they are only in. An event that names nobody is for everyone, and
crosses all the rows; the scenes that name nobody are in a row of their own.

- **A character in two scenes on one day**, with nothing that says which is first,
  is pointed out over the rows: **Set a time** gives one of the two its hour.
- **Rows…** chooses who has a row, and in what order; until then it is everyone
  who is in something, the most present first. The choice is kept in the project
  note, in `lanes:`, as a list of links; *All* takes it off.

On a phone, or in a narrow window, it is one character at a time, picked from the
menu beside the views; with none in the project there is no menu.

## The Manuscript

The **Manuscript** of a project is a note with `type: manuscript`: the order of
the book, chapter by chapter.

```markdown
---
type: manuscript
---

# Part one

## The keeper

- [[Arrival]]
- [[The lamp]]

## The harbour

- [[Port Cinder]]
```

- **`##`** is a chapter, and a list item that is one link is **a scene**.
- **`#`** over the chapters is a part, for a book that has them.
- Anything else — a line of your own under a chapter, an item that is no link —
  is shown where it is and stays in the file.

A new novel has one already. The note is ordinary Markdown: the button of its
bar shows the text, and what is changed there is in the views at once.

**On a wide window** it is seen in two ways:

- **Columns**: a chapter each, a scene a card, with its number in the book, what
  its note says of itself and its words. A press opens the scene. Cards are
  dragged, or moved with the keys and the menu of a
  [Kanban board](kanban.md)'s; a chapter is moved from the menu of its name.
- **List**: the scenes in a table, with a filter. A press on a head orders by
  it, and *Group by* puts together the scenes with the same status, the same
  point of view or another field. In the order of the book a scene is moved by
  its handle; filtered, ordered or grouped the list changes nothing in the note.

**On a phone** it is the list, two lines a scene. A scene is moved by its handle,
or with a long press, which lists the chapters; the menu of a chapter renames it,
moves it and deletes it.

What a scene says of itself is what its type declares with `show: list` or
`show: timeline`; the words of each chapter and of the book are added up.

- **New note**, in a chapter, makes the note from the scene template, in the
  folder the template names, and its line in the chapter.
- **Not placed** lists the scenes of the project that no chapter names. Drag one
  into a chapter, or pick the chapter from its **+**.
- **Take out of the book** removes the line: the note stays, and the scene is
  among those not placed. Deleting a chapter does the same with all of its
  scenes.
- A scene whose note is gone is drawn as a dead link; pressing it offers to make
  the note.

Every action is one edit of the note, and one undo. Two devices that move
different scenes merge as two edits of a text do.

### Reading and converting the book

**Read**, beside *Columns* and *List* — a button on a phone — shows the book as
a reader finds it: the parts, the chapters, and the scenes one after the other,
set apart by a break. **Convert…**, at the end of the same bar and in the menu of
the Manuscript, makes that text an EPUB, a PDF, an HTML page or one Markdown
file, named as the project. What you read and what you convert are the same text.

- The properties of the scenes are left out, and so are the lines of the
  Manuscript that are no scenes: they are notes to yourself.
- The title, the author, the language and the cover are those of the
  [project note](#the-project-note): the keys are the ones of
  [any book you make](export.md).
- The names of the scenes are not in the book. The button **Note titles**, in
  *Read*, puts them in, and writes `scene_titles: true` in the Manuscript.
- A heading inside a scene goes under its chapter; the footnotes and
  the reference links (`[text][1]`) of two scenes do not mix; pictures and links beside a scene are found from the book.
- Before converting, the scenes in no chapter and the lines whose note is gone
  are named, and you say whether to go on without them.

A mistake in a declaration is underlined in the template as the others are, with
[the hint](templates.md#checking-a-template) that says what is wrong. Until it is
right the notes keep their ordinary properties.
