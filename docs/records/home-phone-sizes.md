# The Home on a phone: sizes of its own, edited in place

The Home's tiles could be resized on the wide grid only. On a phone they
were all as wide as the page, and were edited in a list of names. This is
what changed, and why it is as it is. The user's side is in
[home.md](../user/home.md).

## What is kept

A tile's `phone` object in `.niman/home.json` had one key, `at`, its place
in the column. It has two more, both optional:

| Key | Values | Absent |
|---|---|---|
| `w` | 1 or 2 columns | the whole width |
| `h` | 1 to 4 rows | as tall as its cell on the grid; an actions tile, as tall as its buttons |

- A Home nobody sized on a phone is written byte for byte as before. A side
  put back at its default is forgotten again, not written as that value.
- The grid's cell gives a default to the phone and nothing goes the other
  way: sizing on a phone writes under `phone` only.
- Values out of range are clamped when read; what is not a number counts as
  absent. The keys of `phone` this build does not know are written back.
- The merge of a sync is key by key, down to `w` and `h`: a size set on the
  phone and a tile moved on the desktop meanwhile both stay.

### What an older build does

A build from before this reads `phone.at` alone and writes `phone` as
`{"at": n}`, for every tile, whenever it writes the Home: an edit there, or
a rename that an action follows. The sizes of **every** tile are then gone,
on every device once synced, and the tiles are back at their defaults.
Places, cells and settings are not touched, and an older build that only
shows the Home writes nothing.

Keys beside `phone` would have been kept by older builds, which write a
tile's unknown keys back. The sizes went under `phone` all the same, where
the rest of the phone's layout is.

## Where a tile goes

`placeHomeColumn` (`lib/src/home/home_column_placement.dart`) is a pure
function of the tiles' widths and heights, in the order of the column:

- a full one starts under everything before it;
- a half goes to the column that is free higher up, the left one when both
  are.

No tile starts above one before it, so the order read out is the order
seen. A hole is left open rather than filled with a later tile: filling it
would move a tile the user did not touch.

The heights are the laid-out ones, not the rows: an actions tile is as tall
as its buttons, at any width and any text size, and a chosen height only
ever makes it taller. That is why the column is a render object
(`home_column_render.dart`) and not a stack of computed rectangles.

## The least a tile is useful at

| Kind | Columns | Rows |
|---|---|---|
| Journal calendar | 2 | 2 |
| Actions | 1 | as many as its buttons take |
| Every other | 1 | 1 |

Half a 360 dp phone gives the calendar days of 19 dp, too small to press,
and one row no room for its weeks. The handle and the menu stop at the
least. It binds a size chosen on the phone; a calendar one row tall on the
grid is still drawn that tall, as before.

A tile with little room shows less of it, whole, rather than all of it cut
(`home_tile_room.dart`):

- the button stays, before the line over it, and that before the rows; a
  narrow tile's button is its icon, or its number, with the words read out
  and in the tooltip;
- the dates at the end of a note's row go, and the due date of a task turns
  from words into the date, then goes;
- the calendar's numbers shrink to their cell, and its weeks to the height.

What counts as narrow grows with the text size.

## Editing

- The real tiles, dimmed and inert, so a size is judged on what it shows.
  They keep their state going in and out of the editor.
- The corner takes a drag at once; the tile takes one after a long press,
  so a swipe scrolls. The recognizers are given the device's own touch slop:
  with the framework's larger one Android's scroll would claim the drag.
- A tile in the right column has its corner on the left. From the right one
  it could only be dragged off the screen.
- The outline is where the tile will be, in whole columns and rows, and the
  others make room as it moves. Nothing is written before the drop, nor by
  a drop that changes nothing, nor by a drag taken away. A second finger
  does not start another.
- Dropped, a tile takes the place in the order whose spot is nearest to
  where it is held (`nearestHomePlace`).
- The menu's *Taller* and *Shorter* on an actions tile skip the heights its
  buttons already exceed: each step shows.
- Back ends the editing, on the grid too. The phone's `+` is away
  meanwhile, as in the selection of notes: it lies over the corners.
