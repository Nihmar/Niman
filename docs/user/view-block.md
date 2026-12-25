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

## What it asks

One `key: value` to a line, every line optional:

| Line | What it says |
|---|---|
| `find:` | which notes, in the language of the [search box](search.md#searching): `type:scene -status:done`, `#work modified:2026-11`, `rating:>=4`, words. Left out, every note |
| `show:` | `table` (the default), `cards`, `columns` or `counts` |
| `fields:` | what a row or a card shows, in order, with commas between. `title` when left out |
| `group:` | a property: a heading over the notes of each value, the columns of `columns`, what `counts` counts. Those two take `status` when it is left out |
| `sort:` | a property, numbers by size and dates by the calendar; a minus in front, `-rating`, puts the greatest first. The notes without it are last |
| `limit:` | how many notes at most: 50 when left out, up to 500 |
| `in:` | where it looks: `project`, `library` or a folder |

`fields:` and `sort:` take any property, and also `title`, `name` (the file's),
`words`, `modified` and `created`.

**Where it looks.** In a note of a [project](projects.md) it looks inside that
project, leaving out the projects inside it; anywhere else, in the whole library.
`in:` says otherwise. Your templates are never found.

In a project the fields have the names its type gives them, a story date is read
by the project's calendar, and the values a field is picked from come in the
type's order.

The number in the head is how many notes it shows; `50+` says there are more.

## How it shows them

**A table** has a row for each note; a press opens it. When it is wider than the
note it scrolls sideways.

**Cards** put the picture first, when one of the fields is one.

**Columns** are a board, like a [board over a tag](kanban.md): a card is moved by
holding it and dropping it on another column, or from its **⋮**, and moving it
writes the property in the card's note. A note with several values is in each of
their columns and is not moved from here.

**Counts** say how many notes have each value, and list none.

With `group:`, a table and the cards have a heading for each value, with how many
of the notes shown have it.

## When something is wrong

A line that cannot be read is shown in the place of the answer, with the line it
is on and the nearest key when one is close (`field` → `fields`). A block never
shows half an answer.

## Printing and exporting

A page exported or printed has what the block shows at that moment, as a table:
cards and columns are its rows, with a line over each group, and a picture is its
name.
