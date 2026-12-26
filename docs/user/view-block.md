# The view block

A fenced block whose language is `view` asks your notes a question and draws the
answer where it stands:

    ```view
    find: type:scene -status:done
    fields: title, when, pov, status, words
    sort: when
    ```

In the read view and in `live` it is a table of the scenes still to finish, in
the order they happen. With the caret inside, `live` shows the lines again; a
press on the block's head puts it there. It works in any note, with or without
[projects](projects.md).

The note holds the question and never the answer. The block follows your notes as
they change, drawing it writes nothing, and another tool shows a code block.

## Making one without writing it

**Insert › View of the notes**, in the editor's menu and in the format panel of a
phone, opens the view editor: you choose, and beside your choices it shows what
the block finds among your own notes. Its lines are written for you.

- **How to show them**: a table, cards, columns or counts; in a project also its
  [ready parts](#the-parts-of-a-project). A line under them says what each does.
- **Which notes**: the kinds there are, and conditions on their properties, all
  to hold together: *is*, *is not*, *is there*, *is missing*. What a condition
  cannot say goes in **Other words to look for**, in the language of the search
  box. **Where to look** is the project, the whole library or a folder.
- **What to show of each note**: its properties, dragged into the order you want.
- **Group and order**: by a property, and how many notes at most.

The **pencil** in a block's head opens it again, in the read view and in `live`;
**Show the text in the note** goes from there to its lines. A block with a line
that cannot be read has **Fix with the editor**: what can be read is already
chosen, and the wrong line is there to be said again.

## What it asks

One `key: value` to a line, every line optional:

| Line | What it says |
|---|---|
| `find:` | which notes, in the language of the [search box](search.md#the-search-box): `type:scene -status:done`, `#work modified:2026-11`, `rating:>=4`, words. Left out, every note |
| `show:` | `table` (the default), `cards`, `columns` or `counts`; or a [part of a project](#the-parts-of-a-project) |
| `fields:` | what a row or a card shows, in order, with commas between. `title` when left out |
| `group:` | a property: a heading over the notes of each value, the columns of `columns`, what `counts` counts. Those two take `status` when it is left out |
| `sort:` | a property, numbers by size and dates by the calendar; a minus in front, `-rating`, puts the greatest first. The notes without it are last |
| `limit:` | how many notes at most: 50 when left out, up to 500 |
| `in:` | where it looks: `project`, `library` or a folder |
| `width:` | `full` (the default) or `half`: how much of a project's [Overview](projects.md#the-overview) it takes where there is room for two columns. A note has one column, and there it changes nothing |

`fields:` and `sort:` take any property, and also `title`, `name` (the file's),
`words`, `modified` and `created`. Three more are worked out for you, unless the
type has a field called so: `text`, the first line of the note, and in a project
`chapter`, where a scene is in the [Manuscript](projects.md#the-manuscript), and
`scenes`, how many scenes name a character, a place or an event. `sort: chapter`
is the order of the book.

**Where it looks.** In a note of a [project](projects.md) it looks inside that
project, leaving out the projects inside it; anywhere else, in the whole library.
`in:` says otherwise. Your templates are never found.

In a project the fields have the names its type gives them, a story date is read
by the project's calendar, and the values a field is picked from come in the
type's order.

The head says in words what the block looks for, and how many notes it shows;
`50+` says there are more.

## How it shows them

**A table** has a row for each note; a press opens it. When it is wider than the
note it scrolls sideways.

**Cards** put the picture first, when one of the fields is one.

**Columns** are a board, like a [board over a tag](kanban.md): a card is moved by
holding it and dropping it on another column, or from its **⋮**, and moving it
writes the property in the card's note. A note with several values is in each of
their columns: moving it changes the value of the column it is taken from, and
leaves the others.

**Counts** say how many notes have each value, and list none.

With `group:`, a table and the cards have a heading for each value, with how many
of the notes shown have it.

## The parts of a project

Five things no search can draw, for a note of a [project](projects.md):

| `show:` | What it draws |
|---|---|
| `progress` | the words of the book, against `goal:` |
| `projects` | the projects that are [part of](projects.md#a-series) it, with their words |
| `chapters` | the chapters with their words |
| `timeline` | the first days of the [timeline](projects.md#the-timeline), as many as `limit:` says; a press opens the scene |
| `checks` | what is left to sort out |

They ask nothing, so they take no `find:`, `fields:`, `group:` or `sort:`. With
`in:` and a folder they show the project that folder is in, from any note.
**Customise**, on a project's Overview, writes the whole of it with these: see
[the Overview](projects.md#the-overview).

## When something is wrong

A line that cannot be read is shown in the place of the answer, with the line it
is on and the nearest key when one is close (`field` → `fields`). A block never
shows half an answer. **Fix with the editor** opens it to
[choose again](#making-one-without-writing-it).

## Printing and exporting

A page exported or printed has what the block shows at that moment, as a table:
cards and columns are its rows, with a line over each group, and a picture is
small in its cell.
