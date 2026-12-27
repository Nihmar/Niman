# Personal statistics (#1570)

The plan, written before the code (2026-12-23), and what of it is built: the
three phases (#1576, #1577, #1578), whose choices are under
[As built](#as-built). The screens
are in [docs/design/statistics](../design/statistics/README.md).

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

## As built

#1576, 2026-12-23. `lib/src/activity/` and `lib/src/ui/statistics/`; for the
user, [statistics.md](../user/statistics.md).

**Decided with the owner while building it**

- The page is a **place**, visible from the start: in the rail, under More on a
  phone, in the palette. Navigation moves or hides it.
- Week and Month are the year's page **without the calendar**: the totals, and a
  bar a day in the week, a bar a week in the month. Arrows go through the
  stretches, the years too.
- The page also shows the **words written and the notes created**, which the
  mockups left out, and the study time. The notes follow the switch of the
  words, and the question says so.
- The switches are asked on the first opening and are then in **two places**: a
  button of the page, and Settings → Statistics.

**The record.** `ActivityStore` writes the file and `mergeActivityEntries` is its merge:
the entries of both sides, and of one that both have the side that changed it.
Where nothing says which did, each number is the larger. The answer to the
question is `activity` in `settings.json`, which syncs; the device's id is in the device's own settings.
A server's folders are walked afresh once (`kSyncScanRules` 2), so that a record
an older version left unread is found.

**The counting.** Nothing that counts knows the recorder: the readers, the
review and the editor tell `ActivityFeed`, and `ActivityRecorder` listens for the
library that is open. `StretchMeter` turns movements into time: it ends at the
last one once three minutes have gone by, and at once when the app goes out of
sight, unless something is being read aloud. A stretch over the end of a day is
split there. The last write is part of `ExitWork`, which closing a window and the
end of a session wait for.

**Words.** `WrittenWords` follows the edits of one open note: it counts the words
of the text around each edit before and after, so typing in a long note costs what
a line does. An edit that is not writing — a paste, a template, a version restored
— moves the base and not the count; undo and redo take each edit back with what it
counted, and what is cut and pasted back is where it was.

**The page.** `FileActivity.read` counts the files each time the page comes on
screen: `done.txt` and `todo.txt` parsed on an isolate, the journal's days and
`finished:` from the index. A file with several companion notes is counted once,
by the first, the one its verdict is written to. A stretch before a number was
recorded shows a dash and not a zero.

**Presets.** Statistics is on in Everything, Writing and Tasks & journal, and off
in Notes only.

**Known limits.** A paste the platform's keyboard delivers as text is counted as
typing. Words typed while a huge note is still being counted the first time are
not. A crash loses what was not written, ten minutes at most.

### The tile, and Study's days (#1577)

2026-12-27.

- The tile is **offered, not placed**: the Home a library starts with stays as it
  is, as for Study's tile. Its title says of what time it is (*Activity · This
  week*), so that a tile one row high is numbers only.
- It shows the tasks, the reading and the journal days, whichever are on; with
  none of the three, the first of what else is counted; with nothing counted,
  the page's question, which a tap opens.
- The time read moves no note, so the Home counts the tile again each time it is
  come back to, when a task changes, and when a sync brings the record.
- **Study** takes a day from the record when the record says more than the
  review state: a day on which recording was turned on halfway, or that another
  device did not record, stays the lower bound it was. The caption says *Cards
  reviewed* once a day shown is from the record.

### Goals (#1578)

2026-12-27.

- `activityGoals` in `settings.json`: `{"books": 20, "minutes": 30}`, each absent
  until set. The library's, so they sync; a sync that finds both changed takes
  the newer, whole.
- Set in Settings → Statistics and from the page (the flag), from a list of
  numbers; one written in the file by hand keeps its place in it.
- **Books** counts the year of the page shown, and is on the year alone;
  **minutes** is today's, on a stretch that holds today. A goal whose feature is
  off, or whose number is not recorded, is not drawn, and its row says why.
- Past the goal the bar is full and the numbers go on. Nothing else marks it.

## Phases

| Issue | What |
|---|---|
| #1576 | The record, the question and the page — built |
| #1577 | The Activity tile of the Home; Study's days from the record — built |
| #1578 | Optional goals: books a year, minutes a day — built |

Left out: notifications, streaks to keep, comparisons with others.
