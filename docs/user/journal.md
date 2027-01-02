# Journal

One note per day, made the first time you open that day.

The journal is one of the [Features](features.md). Switched off, entries stay ordinary notes and the journal's rows leave Settings. The day's events need the Calendar feature and the day's due tasks the Todo feature.

An entry is an ordinary note: it lives in the library like any other,
syncs, is found by search and links to and from other notes. What makes
it an entry is where it is and what it is called, set in **Settings →
Journal and calendar** and kept in the library's `settings.json`, so they
travel with it (see [settings](settings.md)). The entry name shows today's
entry as you type it, and a name that cannot make one entry per day is
not saved:

- **Folder** (`journalFolder`, default `Journal`). The folder is taken
  as the library spells it: a library that holds `journal/` while the
  setting says `Journal/` files its entries in the one that is there.
- **Entry name** (`journalEntryName`, default `YYYY/MM/YYYY-MM-DD`):
  `YYYY`, `MM` / `M` and `DD` / `D` are the day's year, month and day; a
  `/` makes a folder; text in `'quotes'` is kept as it is. Numbers only,
  so an entry has the same name on every device whatever the app's
  language. The default files 23 September 2026 as
  `Journal/2026/09/2026-09-23.md`. A day whose entry is already there
  under other capitals of a folder in the name is opened, never made a
  second time beside itself.
- **Template** (`journalTemplate`): the template an entry is made from.
  None set, an entry starts with a heading holding its date.
- **A new day starts at** (`journalDayStart`, 0 to 6): for late nights,
  at 4 the journal's "today" stays on the day before until four in the
  morning.
- **Calendar → Open entries in a new tab** (`journalCalendarNewTab`, off):
  where an entry opened [from the calendar](#which-tab-an-entry-opens-in)
  goes when a note is open.

## Opening the journal

- **Today's entry**: `Ctrl/⌘+Shift+J`, or *Journal: Today's entry* in the
  command palette. It opens today's entry, and makes it first when there
  is none — no question asked, since it is the one you want every day.
- **The entries around it**: on an entry, `Ctrl/⌘+Shift+Page Up` and
  `Page Down` (or *Journal: Previous entry* / *Next entry*) go to the
  entry before or after it, skipping the days without one. With none
  left in that direction, previous offers the day before; next stops at
  today.
- **Another day**: a day with no entry is not made behind your back —
  Niman asks first, so leafing through the days never leaves empty notes.

## The calendar

A month with a dot under each day that has an entry, today ringed, a
**Today** button, the open [tasks](tasks.md) due on the day (from
`todo.txt`: tap one for the task list), and the latest entries with
their first words. In the side panel the day is the entry on screen's,
or today; on the Journal page, the day picked.

The week starts on the system's first day — the one its region uses,
whatever language the app or the system speaks (English set for Germany
starts on Monday; on Windows, the first day the region settings name) —
or on the day the library sets in
**Settings → Look and reading → First day of the week**; the task date panel
and the date picker follow the same day.

- **Desktop** (a window wide enough for the side panel): the *Journal*
  pane of the side panel, beside the note. Clicking a day with an entry
  opens it; an empty day is picked, and a row under the calendar offers
  **Create** — no dialog over a calendar that has the day in it. Opening
  another day, or turning the month, lets the pick go.
  Right-clicking one of the latest
  entries opens the same menu as its row in the file tree: open it in
  a new tab or beside the note, rename it, move it, and the rest.
- **Journal**, a destination of the rail and of the phone's bar (`Ctrl+4`):
  the same calendar on a page of its own. On a phone tap a day to pick it;
  its card opens the entry or makes it, and Back returns to the calendar.
  Out of the phone's bar, it is a place under More. On a wide window the
  Journal is a place of its own, with a column and a day page:
  [below](#the-journal-on-a-wide-window).
- Everywhere: the day in the strip over an entry, or *Journal: Show the
  calendar* in the command palette.

On a desktop or a tablet, a pane with no note in it (and a new tab) offers
**Today's journal** in its launcher: it opens today's entry in that pane,
making it first when there is none.

The phone's **New** sheet has *Today's journal entry* among its six tiles,
and a long press on the **+** in the Journal adds an event on the day it
shows.

### The Journal on a wide window

On a desktop or a tablet the Journal is a place like Notes and Todo: the
rail's **Journal** shows its own column beside a page for the day picked.

- **The column**: the month — its name and the arrows to the month before and
  after, at the height of the tabs beside it — with a dot under each day that
  has an entry and an amber one under each day with an event, a **Today**
  button, and **Recent**: the latest entries, a book, the day and the entry's
  first words if they fit. The month is always six rows tall, so Today and the
  entries stay where they are from one month to the next. A tap on a day shows
  that day's page; a row opens the entry, and a right click on it opens the
  tree's menu for it, as the dock's list does. The row of the entry on screen
  is tinted, and the calendar follows it.
- **The day page**: the day as a title ("Friday 18 December", *Today* beside it
  when it is), then **Day's entry** — its first words, with **Open**, or *No
  entry for this day* with **Create** — **Events**, with **Add event**, and
  **Tasks of the day**, with **Add task**; with a mouse the two are words
  beside their heading, and a click anywhere on the entry's row opens it, or
  makes it. Under them the streak, the
  **Weekly review** and *On this day*, which show once the entries are read,
  so nothing moves as they are. The page reads about 660 px wide and scrolls.
  A day is worked out when the day, the calendar file or the task list
  changes, not while you scroll. A library with the Calendar feature off has
  no Events section, one with Todo off no tasks.
- **The rail, F9 and the column**: pressing **Journal** while it is the active
  place shows or hides the column, as `F9` does; the choice is the one every
  place shares.

### An entry inside the Journal

An entry opened from the Journal's page, its column or its calendar opens as it
does everywhere (in the current tab, or in a tab of its own with the
[setting](#which-tab-an-entry-opens-in)), but the Journal stays the place: the
rail still marks it, the column is still the journal's with that entry's day
chosen, and the note has the pane, with its right panel beside it. The strip
over the entry keeps its arrows — they stay in the Journal — and its day goes
to that day's page.

- **Back to the day**: Back and the rail's **Journal** (`Ctrl/⌘+4`) show the
  entry's day page again; the entry stays open in its tab. A day chosen in the
  column does the same, and so does closing the entry's tab.
- **What the day holds**: at the right of the strip, how many events and tasks
  the day has; either goes to its page. A pane too narrow for them leaves them
  out.
- **It ends** when the note on screen is not one of those entries: a note
  opened from the tree, the search or a link, a tab of another note, or
  another place pressed. Notes then is the place, with its tree. An entry opened
  from Notes — the tree, the search, `Ctrl/⌘+Shift+J` — stays in Notes.

### Which tab an entry opens in

An entry opened from the calendar takes the place of the note in the
current tab. With **Settings → Journal and calendar → Calendar → Open entries in a new
tab** on, it gets a tab of its own in the focused pane and the note stays
open in its tab. The setting belongs to the library and travels with it.

- It holds for every calendar — the side panel's, the Journal page's and
  the [Home](home.md)'s — and for all they list: a day, **Today**, *On this
  day*, the weekly review, the latest entries. An entry just made follows it
  like one that was there.
- An entry already open is shown in the tab it has, and an empty new tab on
  screen is filled, whatever the setting says.
- *Today's entry*, the previous and next entry, and a tap on an event's
  reminder keep to the current tab: they are not the calendar.
- A phone has no tabs: an entry opened there always joins the
  [open notes](platforms.md#open-notes), so the setting changes nothing on
  it.

## Streak, on this day and the weekly review

Under the calendar — on a wide window, under the day's page — the journal says three things of the entries you have,
and keeps nothing new for them — they are read from the entries, the
calendar file and `done.txt`:

- **The streak**: the days in a row, ending today, with an entry. While
  today's entry is not written yet the streak still counts up to
  yesterday; a day without one ends it. Nothing shows at zero.
- **On this day**: the entries of the same date in earlier years, newest
  first (up to five), each with its first words; a tap opens it. A 29th of
  February finds only the leap years.
- **Weekly review**: a week at a time — the week of today at first, the
  arrows moving by weeks, the first day being the library's
  (**Settings → Look and reading → First day of the week**) — with each day's
  entry (its first words; a tap opens it), its events from
  [calendar.txt](#the-days-events) and the tasks completed on it
  (`done.txt`). Days with none of the three are left out; a week with
  nothing says so. The events and the tasks done appear only while the
  library has the calendar and the todo list on.

## The day's events

The **Events** section, event reminders and **Add event** need the Calendar
[feature](features.md) on; the day's **Due** tasks need Todo. With one off,
what it shows leaves the day, and the files stay as they are.

A `calendar.txt` at the library root (the plain-text calendar
[terokarvinen.com/2021/calendar-txt](https://terokarvinen.com/2021/calendar-txt/))
has its events shown where the day is read: in the dock's journal pane, on
the Journal's day page and in the phone's day card, in an **Events** section above **Due**, with the
day's goals — the week's, the month's, the year's — as a header over them
(`Week 42`, `October`, `2026`), in the goal green a goal's head wears in
`calendar.txt`. **Settings → Journal and calendar → Calendar → Event times** reads an
event's time as the file writes it (`9-12`) or as a clock (`09:00–12:00`,
in the device's own zone, a `Z` time included); the setting never changes
the file.

Each event reads as it is written: its time (`9-12`, `08:15`, `0600Z`),
its text with `+project`, `@context` and `#tag` picked out and a
`( … )` aside dimmed, and a bell with the time of its `rem:`. On the
calendar itself a day with events wears a second dot, amber beside the
entry's. Tapping an event in the dock or on a desktop window opens `calendar.txt`
at that line; on a phone it opens the event's sheet.

**Add event**, beside Today in the dock (a second row of the day card on
a phone), opens a form for the day — a sheet on a phone, a panel under the
button with a mouse, where `Enter` in the title saves it: the title first, then the start time and
an optional end side by side, the `+project`, `@context` and `#tag` tokens
both files already use a tap away, **Remind me** with its lead time, and the exact
line that will be written, so what is about to be added is read before it
is. **Add task** opens the task dialog with the day as its due date; the
task then shows under the day's **Due**. A day with no entry yet offers
**New journal** beside them, which makes the day's entry and opens it.

A reminder rides on the event's own line (`rem:16:30`), so moving or
deleting the event moves or deletes it, and it feeds the same alarms a
task's `rem:` does ([tasks](tasks.md)) — tapping the notification opens
the journal on that day. It is a clock time on the line's own day: an
event at `0600Z` with `rem:0530` reminds at half past five where the
phone is, whatever the `Z` says. On an event that repeats it fires on every
occurrence — see [Recurring events](#recurring-events) below.

The file is otherwise yours: `calendar.txt` opens in the source editor,
coloured, and a write touches only the line an event was written to —
every other line comes back byte for byte, its own line ending included.
A day line whose week number or weekday does not match its date is flagged
in the editor (a wavy underline) and never corrected: the date is what is
read.

The **Events today** tile on the Home shows today's goals over its
events, and opens the journal on that day.

## Import and export (.ics)

**Settings → Journal and calendar → Import events from an .ics file** adds the
events of a calendar file — from Google Calendar, Apple Calendar,
Outlook, Thunderbird — to `calendar.txt`; **Export events as an .ics
file** writes them out, all of them or the days of a range you pick (a
repeating event is in a range when one of its days is).

An import only adds. Every line of `calendar.txt` it does not need to touch
keeps its bytes, an event already in the file (the same day, time and
text) is not written twice, so importing the same file again adds nothing,
and a day with no line gets one in date order. What it reads of an event:
its day, its time and end, its title (a `.` or `;` that would close the
event early is dropped from it), the days it skips, and its first alarm
before the start as `rem:`. The description, the place and the guests are
not kept.

- **Times**: a time ending in `Z` is converted to this device's clock; a
  time with a zone name, or none, is read as the clock on the wall there —
  Niman has no time zone database, so an event in another zone keeps the
  hour it was written with. An event that ends on another day is written
  with its start alone; an all-day event of several days is one line a day.
- **Repeating events** become a `rec:` where the file has one for the rule:
  every N days, weeks (on listed weekdays), months (on the day it starts
  on, up to the 28th, or on its second Tuesday, last Friday…) and years,
  with `UNTIL` or `COUNT` as `until:` and `EXDATE` as `except:`; an
  occurrence the file changed takes its day out of the series. A rule the
  file cannot say — a day of the month other than the start's, several of
  them, the 31st — is **written day by day** over the next year (at most
  500 days), and the import says how many events that came to. A rule
  Niman cannot read at all (an hourly one, a position in the set, a week
  number) is kept on its first day, and the import says so too.
- **Export**: a time is written as the clock on the line, floating, or UTC
  when the line says `Z`; `rec:`, `until:` and `except:` are an `RRULE`
  and `EXDATE`, a `rem:` an alarm. Goals — a week's, a month's, a year's —
  are not events and are left out; every N business days (`rec:3b`) has no
  `.ics` rule and is written once.

## Recurring events

An event repeats when its line says so, with the same `rec:` a task uses:

```text
2026-10-21 w43 Wed  9-9:30 Standup @work rec:1w until:2026-12-31 except:2026-11-04. 17-18 jogging
```

The event is written once, on the day line of its first day, and Niman shows
it on every day the rule reaches from there on. It never writes those days
out. `rec:` takes the same values as on a task (the table is in
[tasks](tasks.md#recurring-tasks)): `rec:1d` every day, `rec:2w` every two
weeks, `rec:1m` every month, `rec:1y` every year, `rec:3b` every three
business days, `rec:1w;mo,we,fr` on those weekdays, `rec:1m;2tu` on the
second Tuesday of the month. Two things differ from a task:

- an event is never completed, so there is no completion day to count
  from: the rule is counted from the event's own first day, and `rec:+1w`
  means the same as `rec:1w`;
- the days are the first day plus whole steps, not each from the one
  before, so an event on the 31st with `rec:1m` falls on the last day of a
  shorter month and is back on the 31st after it.

Two more tags, written on the same event, bound the rule:

- `until:2026-12-31` is the last day an occurrence may fall on, that day
  included;
- `except:2026-11-04,2026-11-18` lists days the event does not happen on, a
  comma-separated list of dates (more than one `except:` on an event add
  up). Listing the event's own first day hides it there too.

An `until:` or `except:` whose date cannot be read is ignored, and, like a
`rec:` that cannot be read, is flagged in the editor with a wavy underline;
the event then shows only on the day it is written.

Where it shows: every occurrence is listed wherever an event is — the day
card, the dock's journal pane, the **Events today** tile on the Home — and
the days it falls on carry the events dot in the month. Each one has the
repeat icon and the rule in words (`every 2 weeks`), as a task's row has.
Tapping an occurrence does what tapping the event does: on a desktop the
file opens at the rule's line, on a phone the sheet opens. A lone `+project`
or `@context` in the search lists the rule's line once, with the rule in
words ([search](search.md#tasks-and-events)).

### Moving an event to another day

The event form's **Day** row is the day the event is written on. On an added
event it is the day you started from, and changing it writes the event there.
On an edit of an event that does not repeat it moves the event: it leaves its
line and is written on the new day's, which is made when the day has none, and
the two lines are the only ones that change. On an edit of *This event* of a
repeating one it moves that one occurrence: its day is added to the rule's
`except:` and a plain event goes on the day you picked. On *This and following*
the new series starts on the day you picked, and the old one still ends the day
before the occurrence you opened. On *All events* the series' first day moves,
and every occurrence with it. A desktop opens the calendar in place under the
row, a phone the system's date picker. The preview shows the exact line, or
the two lines, the write will make.

### Making an event repeat

The event form has two more rows under the times: **Repeat** — Never, every
day, every weekday, every week on this day, every month on this date, every
month on the 2nd (or whichever) weekday, every year, or **Custom** — and
**Ends**, which is *Never ends* or a date. Custom opens in place under the row
on a desktop and in a sheet on a phone: every N days, weeks, months or years,
on which weekdays, on the Nth weekday of the month. The date an Ends row asks
for is the last day an occurrence may fall on, and cannot be before the
event's first day. The row's choices write `rec:` and `until:` on the event;
the days it skips (`except:`) are not on the form and are never lost by it.
Ends is off until there is a rule to end. Changing the **Day** afterwards
keeps the rows true to it: an end before the new day is dropped (it would
leave an event that never shows), and *every week on this day* or *every month
on the 2nd Monday* becomes the same choice for the new day. A Custom rule you
built stays as it is.

### One occurrence, or the rest

Right-click an event in the dock's journal pane on a desktop (long-press it
on a touch screen that has the dock), or tap it on a phone for its sheet: **Edit**, **Skip**, **Delete** and **Open in
calendar.txt**. **Open in calendar.txt** goes to the rule's line, whichever
occurrence you opened it on. **Skip** leaves that one occurrence out; it is
there for every event and only works on one that repeats.

**Edit** and **Delete** on an event that repeats ask first which events they
mean — *This event*, *This and following events* or *All events* — in a sheet
on a phone and a small menu on a desktop. What each writes into `calendar.txt`:

| You choose | The file gets |
| --- | --- |
| Skip, or Delete → this event | the day added to the rule's `except:` |
| Edit → this event | the day in `except:`, and a plain event with your change on the Day you chose, this one by default (no `rec:`) |
| Edit → this and following | `until:` the day before on the rule, and a new rule event with your change on this day's line |
| Delete → this and following | `until:` the day before on the rule (from its first day on, the event is deleted) |
| Edit, Delete → all events | the rule's own event, changed or deleted |

On an edit of this event only, Repeat and Ends are off: it becomes an
ordinary event. On this and following, the days the old rule skipped before
this one stay with it; the ones after come along to the new rule, and so
does its end. An `except:` grows by a date for every skip, and a rule that
has run for years with many of them is best ended and started again with
*This and following*. Each action changes only the lines it must: every other
line of the file is as it was, byte for byte.

Two devices that skip different days of the same event, or one that ends
it while another skips a day, merge into one event on the line, with both
skips and the earlier end: nothing is asked. A rule edited in its text on
one device and its skips on another is two edits, and both events are kept.

A reminder (`rem:`) on an event that repeats goes off on each occurrence, at
the same time of day (`rem:16:30`) or, for a full `rem:2026-10-20T08:00`, the
same number of days before or after it. Niman schedules the next two weeks of
them — every occurrence in that window, with no count per event; only the
system's cap on alarms, for the whole app, trims the set, soonest first — and
renews them every time the app runs — and, on Android and on an iPhone or
iPad, in the background too (see [tasks](tasks.md#reminders)) — so on a phone
the window keeps sliding without opening the app. On a desktop open it at
least once every two weeks for them to go on. A skipped day (`except:`) has no reminder. How it works is in
[tasks](tasks.md#reminders).

Another tool that reads `calendar.txt` sees the event only on its first
day, with one more word in it: that is the price of keeping the file as
you wrote it, and `grep` finds the rule on that day.

## The strip over an entry

Any note that is an entry — wherever it was opened from — wears a strip
above it, on every platform: its day in full (with *Today* on today's),
and on either side the entry before and after it, by date. A side whose
day has no entry yet is drawn softer: tapping it offers to make one. The
next side stops at today.

## What an entry starts with

With no template set, an entry starts with its date as a heading
(`# Wednesday 23 September 2026`) and the caret under it.

With one, the template is filled in as for any
[template](templates.md), with one difference: the date is the entry's
day, not the moment it was made, so an entry made for last Monday says
Monday — and `{{date|-1d}}` links it to the Sunday before
(`[[{{date|-1d}}]]`), a calendar day back even across a clock change.
`{{time}}` still says when it was written. The
template's own questions are asked; its `niman:` directives are not
followed, since the journal already says where the entry goes and what
it is called. A template that cannot be read is said so, and the entry
is made without it. With the [Templates feature](features.md) off, the
template is not used: an entry starts with its date as a heading, and the
setting is kept for when Templates is on again.

