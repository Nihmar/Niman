# Personal statistics (#1570)

The plan, written before the code (2026-12-23). Nothing is built yet. The
screens are in [docs/design/statistics](../design/statistics/README.md).

## What the files already say

| Number | From | Its past |
|---|---|---|
| Tasks done | `done.txt`, each with its day | Whole |
| Journal days | The journal's entries | Whole |
| Books finished | `finished:` in the companion notes | Whole, where the day is written |
| Cards reviewed | `.niman/review.json`, a card's **last** review only | A lower bound |
| Notes changed | The file's last change only | Not usable |
| Notes created | The file's creation, which Linux and Android do not report | Not usable |
| Reading time, study time, words written | Nothing | None |

The first three are counted from the files, always, and never copied. The rest
need a record that starts the day it is turned on: the past cannot be rebuilt.
That is why the record is in the first phase.

## The record

`.niman/activity.json`, a library state file (`LibraryStateFile`), synced:

```json
{
  "2026-12/7f3a": { "23": { "read": 42, "study": 10, "cards": 35, "words": 610, "notes": 2 } },
  "2026-12/c91e": { "23": { "read": 15 } }
}
```

- **The key is the month and the device.** A device is a random id, made for
  this file and kept with the device's settings; it is not derived from the
  machine and says nothing about it.
- **A device writes only its own entries.** Two devices therefore never write
  the same one, the merge takes both, and the totals are their sum. A device
  whose settings were cleared starts with a new id, and nothing counts twice.
- **Daily totals only.** No title, no path, no text. Reading time is one number:
  per book was considered and left out, since it would put the names of what
  is read in a file that syncs.
- **Written rarely:** when the app closes or goes to the background, when the
  day changes, and otherwise at most every 10 minutes. Each write is a change
  the sync has to carry.

This is an exception to weigh against the first rule, *disk is the source of
truth*: the record is on disk and is the only copy of what it says, as
`review.json` is. It is not in the index.

## What is counted

- **Reading:** while the app is in front and the reader moves (`ReadingTracker`
  already tells). After 3 minutes still, the count stops at the last movement.
  Reading aloud counts while it speaks, screen off included. It is an estimate,
  and the documentation says so.
- **Study:** a session's elapsed time, with the same limit on a card left open.
- **Words written:** a note's net growth between opening and leaving it, never
  below zero for a note. Pasted text, a template's text and what the sync
  brings are not writing, and do not count.
- **Notes created** in Niman, by hand.

A test drives all of it with a fake clock.

## Asked, not assumed

The page can be opened without recording. The first time, it asks, with a
switch for reading, study and words; *Not now* leaves the counts from the files.
The answer is a setting of the library, since the record travels with it, and
can be changed. In a library shared by several people the totals are everyone's
together, without names; the question says that they sync.

**Statistics** is a switch of Features. Off is inert, as for every feature:
nothing is recorded and nothing is deleted.

## The page

- Week, Month, Year. Each recorded number says since when it counts.
- The year's calendar is one colour in four steps, by how many kinds of thing
  were done that day, not by adding minutes to tasks. It has a text equivalent
  for a screen reader.
- `done.txt` is parsed on an isolate; journal days and `finished:` come from the
  index. The result is kept while the page is open.

## Phases

| Issue | What |
|---|---|
| #1576 | The record, the question and the page |
| #1577 | The Activity tile of the Home; Study's days from the record |
| #1578 | Optional goals: books a year, minutes a day |

Left out: notifications, streaks to keep, comparisons with others.
