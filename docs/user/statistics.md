# Statistics

What you did in a library: tasks done, journal days, books finished and, if
you let Niman record them, the time you read and studied, the words you wrote
and the notes you created.

**Statistics** is a place like Study and Books: in the rail on a wide window,
under **More** on a phone, and in the command palette (*Go to: Statistics*).
[Settings → Navigation](settings.md#navigation) moves it or hides it, and its
switch in [Features](features.md) takes it away: with it off nothing is
recorded, and nothing recorded before is deleted.

There are no notifications, no streaks to keep and no comparisons with anyone;
[goals](#goals) are there if you want them.

## What is counted

| Number | From | How far back |
|---|---|---|
| Tasks done | The completed lines of `done.txt`, and those still in `todo.txt`, by the day they were completed | As far as the files go |
| Journal days | The [journal](journal.md)'s entries | As far as the files go |
| Books finished | The day a book, a PDF or a comic was finished, `finished:` in its [companion note](organization.md) | As far as the notes go |
| Reading time | The record | Since you turned it on |
| Study time and cards reviewed | The record | Since you turned it on |
| Words written and notes created | The record | Since you turned it on |

The first three are counted from your files every time and copied nowhere. A
completed task with no completion date is on no day, and is not counted. The
numbers of a feature that is off are not shown.

## What is recorded, if you say so

The first time you open the page in a library it asks **Record your activity
in this library?**, with a switch for **Reading time**, **Study** and **Words
written**. Until you answer, nothing is recorded; **Not now** is an answer too,
and leaves the numbers that come from your files. Closing the question without
answering asks again the next time.

The answer is the library's, and goes with it to your other devices. Change it
with the button at the top right of the page (**What is recorded**) or in
**Settings → Statistics**. Turning a switch off stops the count and keeps what
was counted.

- **Reading time** is the time with a book, a PDF or a comic in front of you.
  It stops three minutes after the last page turn or scroll, and those three
  minutes are not counted: it is an **estimate**. A book
  [read aloud](platforms.md#reading-a-book-aloud) counts while it speaks, with
  the screen off too. It is one total, not a time for each book.
- **Study** is the time in a [flashcard](flashcards.md) review, with the same
  limit on a card left open, and the cards you graded.
- **Words written** is how much your notes grew while you were in them, in
  words. What you delete is taken off, never below zero for a note. Pasted
  text, a template's text and what the sync brings do not count. The **notes
  created** by hand are counted with it.

What it does not count: a note read aloud; a book read
[in incognito](organization.md#reading-in-incognito); a
[book opened from outside a library](organization.md#a-book-opened-from-outside-a-library);
notes made by an import, a web capture, a transcription or the text
recognition. On Android, text pasted from the keyboard's own clipboard reaches
Niman as typing, and counts as written.

## The page

**Week**, **Month** and **Year**, and arrows to go back and forward. At the top
the totals, each recorded one with the day it is counted from.

- **The year** has a calendar of its days, fuller where more *kinds* of thing
  were done: minutes and tasks do not add up, so a day with a task, an entry and
  some reading is fuller than one with ten tasks. Point at a day, or tap it, and
  the line under the calendar says what it holds. A screen reader reads it a
  month at a time, with how many days were active.
- **The bars** are one for each month of a year, each week of a month, each day
  of a week. A dash is a time nobody was counting, which is not zero.

The page counts when you open it, and again when you come back to it.

The Home's **Activity** tile ([Home](home.md#tiles)) has this week's tasks,
reading time and journal days, and Study's own statistics take the cards of each
day from the record ([flashcards](flashcards.md)).

## Goals

Two, each off until you set it, with the flag at the top right of the page or in
**Settings → Statistics**:

- **Books in a year**: the books, PDFs and comics finished in the year the page
  shows (`14 of 20`).
- **Minutes read a day**: today's reading time (`12 of 30 min`). It needs
  *Reading time* to be recorded.

Each is a bar on the page and on the Home's **Activity** tile. Nothing reminds
you of them, and nothing happens when you miss one. They are the library's, and
go with it to your other devices.

## Where it is kept

In `.niman/activity.json`, in the library: for each day and each device, the
minutes, the cards, the words and the notes. No titles, no paths, no text, and
the device is a random id made for this file. It [syncs](sync.md), and each
device writes only its own part, so the totals are the sum of your devices and
nothing is counted twice. In a library shared by several people the totals are
everyone's together, without names.

It is written when the app closes or goes to the background, when the day
changes, and otherwise at most every ten minutes. If the app is killed, what was
not written yet is lost.

The day starts when the journal's does (*A new day starts at*, in
[Settings → Journal and calendar](settings.md#journal-and-calendar)).
