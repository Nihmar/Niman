# Flashcards

A **deck** is a note whose frontmatter says `type: flashcard`: questions
with their answers, studied with spaced repetition (SM-2), each card
coming back when it is about to be forgotten. It is still an ordinary
`.md` file — the cards are the note's own tables, lines and highlights,
and the pencil beside the ⋮ (on a phone, the first entry of the ⋮) opens the raw editor where they are written.

Flashcards and Study are one of the [Features](features.md). Switched off, a deck opens as plain Markdown with its `type:` kept, and `.niman/review.json` is left as it is.

```markdown
---
type: flashcard
deck: Lingue/Inglese
tags: [esame-giugno]
---

| Verb | Past · participle |
|---|---|
| begin | began · begun |
| choose | chose · chosen |

- thrive :: throve · thriven

The past of *to tread* is ==trod==.
```

## Making a deck

- **New flashcards** — in the phone's **New** sheet, the wide layout's **New** on the
  rail, or the command palette: a note with `type: flashcard`, an
  empty `deck:` and a two-column table ready for the first card. The
  **New flashcards here** entry of a folder's right-click menu makes it
  in that folder; the phone's **New** sheet and the **New** menu make it in the
  library root, and the command palette where the library's setting for
  new notes puts it (see
  [organization](organization.md#where-new-notes-and-folders-go)).
- **Make flashcards…** — in the ⋮ of any note of no `type`, and in the
  palette: the note becomes a deck without its text being touched. It
  counts the cards the note already holds, asks for the question and
  answer columns when a table has more than two, and for the `deck:` —
  the places your decks use are offered, a new one is typed — and shows
  the exact frontmatter it will write before **Make N cards** writes it
  as one edit, which Undo takes back. A note with nothing to make cards
  from says so and is left alone.

- **Cards from a book's highlights** (#1485) — what you highlighted in a
  PDF, an EPUB or a comic is what a card hides. On a highlight's menu,
  **Make a flashcard** makes the card of that one; the palette's **Make
  flashcards from this book's highlights…** (the book on screen, or the one
  selected in the tree) makes one of each highlight, and of each annotation
  that quotes a passage. The dialog asks where they go: by default a deck
  note of its own for the book, made beside the book's annotations note and
  named for the book, under the **Deck category** it shows (*Books*, the
  `deck:` the Study tree groups by); or **An existing deck…**, picked from the
  library. A card is a cloze, the passage between `==` marks, with its clue
  on the line — what you said under the annotation, or else the place,
  *Dune, p. 34* — and a link back to that place in the book:

  ```markdown
  ==The spice must flow.== — [[Books/Dune.pdf#page=34&chars=5-25|Dune, p. 34]]
  ```

  The link is what tells a card apart: a highlight whose link the deck
  already holds is not made again, so you can make a book's cards as you
  read, again and again. The cards need flashcards on in
  [features](features.md); no card is added to a note that is not a deck.

The first deck a library gets offers, once, to show
[Study](#study-the-decks) in the navigation.

## The note

- **`type: flashcard`** makes it a deck. Wherever it is opened from — the
  tree, search, a link, a tab — it opens as its cards.
- **`deck:`** is the deck's place in Study, categories separated by `/`:
  `deck: Lingue/Inglese` sits under *Lingue › Inglese*. Several notes can
  share one place. No `deck:`, or an empty one, is **No category**.
- **The deck's name** is its `title:`, else the file name.
- **`tags:`** filter Study: a tag chip leaves the decks that carry it.
- **`front:` and `back:`** name, by their header, the question and the
  answer columns of a table with more than two; without them the first two
  columns are read. **Question and answer columns…** in the deck's ⋮ sets
  them for you.

## The cards

Read from the note every time; there is no file per card. Nothing inside
a code block, a math block or the frontmatter is a card.

- **A table row** — every body row of every table is a card: the
  question column asks, the answer column answers. The header row is not
  a card.
- **A `::` line** — a paragraph or a list item of one line holding ` :: `:
  before it the question, after it the answer. The first ` :: ` splits.
- **A cloze** — in any other paragraph or list item, each `==highlight==`
  is a card that hides it, the rest of the sentence showing. In a deck, a
  highlight *is* a cloze.

Questions and answers are Markdown: emphasis, code, math and pictures look
as they do in the note.

**A card is known by its question**, as plain text. Its answer can change
and it keeps its progress; moving it, reordering the table, or turning a
row into a `::` line keeps it too. **A question changed is a new card**,
which starts over. The same question asked twice in one deck is two cards,
the second marked **Repeated** in the deck.

## The deck view

- **Desktop:** the deck's place and name, its counts — due, new, all the
  cards — and **Study N**, then the cards as rows: question, answer, and
  when each comes back (*Due*, *New*, *in 3 days*). A double click edits a
  row in place (`Enter` saves, `Esc` cancels); a right click offers
  **Edit card** and **Delete**;
  **+ Add card** at the end appends a row to the first table, making one
  when the note has none.
- **Phone:** the counts on top, the questions as a list with their
  answers, **Add card** and **Study** at the bottom. A long press on a
  question opens a sheet to change or delete it.

Every edit is an edit of the note — only that card's characters change —
and Undo takes it back. A card written as a `::` line needs an answer: the
editors do not save it without one (a table row may keep an empty cell).
The counts of an open deck follow the reviews you grade on another device
once they sync, and the turn of the study day, with no need to reopen the note.

The deck's ⋮: **Study this deck** (`F5`), **Edit as Markdown**,
**Question and answer columns…**, **Reset the review of this deck…** (the
cards become new again; the note does not change), then Rename, Move,
History, Export and Delete.

## Studying

**Study** — the deck's button, its ⋮ entry or `F5` — reviews the cards
due today, the oldest first, then new cards in note order, up to the
library's **New cards per day** for that deck. A new card counts against
the day it was first graded.

The question shows first; **Show answer** (`Space`) shows the answer — a
cloze shows its sentence with the gap filled in. Then grade how well you
remembered:

| Grade | Key | Comes back |
|---|---|---|
| **Again** | `1` | later in this session, until it is graded otherwise; tomorrow after that |
| **Hard** | `2` | a little later than last time |
| **Good** | `3` (or `Space`) | tomorrow, then in 6 days, then each interval times the card's ease |
| **Easy** | `4` | as Good, a third longer |

Each button says when its grade brings the card back. `Ctrl+Z` (or the
undo button) takes the last grade back, as many as the session has; `Esc`
or ✕ ends the session. On top: the cards left — due, new, again — and the
progress.

- **Desktop:** the review opens as a tab of its own, *Study · Irregular
  verbs*, in the pane beside the deck — splitting the window to the right
  when it is not split and has room — with the card under study marked in
  the deck and the deck's answers hidden until the review ends. A window
  too narrow for two panes shows the review over the deck. A note tab
  shown in its pane covers it; its chip brings it back.
- **Phone:** the review takes the screen, the grades in a row where the
  thumb is.

**Suspend and bury.** A card that does not belong in your study can be
**suspended** — out of every session until you **resume** it — or **buried**
until tomorrow. During a review they are in the ⋮ beside undo (and Undo takes
them back); in the deck, a right click on a row on a desktop, or the sheet a
long press opens on a phone. A suspended or buried card shows *Suspended* or
*Buried* where its due date would be, counts as neither due nor new, and a
card you suspend before ever studying it is still new when you resume it.

**Difficult cards.** A card you forget again and again — graded Again eight
times after having been remembered — is marked **difficult**, and the deck
shows *Difficult* beside its question. **Settings → Study → Suspend difficult
cards** also suspends it as it is marked (off by default); resuming it keeps
the mark.

**The end** shows the cards reviewed, the Again grades, the minutes, how
the grades spread, and when the next cards are due, with **Back to the
deck** and **Next deck** — the next deck with cards today.

**Today** is the journal's day: with **A new day starts at** set to 4, a
review at 1 a.m. still counts for the day before (see
[journal](journal.md)).

## Study, the decks

**Study** is a destination of the rail and, on a phone, of the bar or of
[More](platforms.md#the-phones-bar); hide it in
**Settings → Navigation** (see [settings](settings.md#navigation)) if you
have no use for it. `Ctrl+6` and the palette's *Go to: Study* reach it
either way.

It is the Study tree: the decks' tags as chips that filter, the categories
from `deck:` — folding at a click, *No category* last — and the decks,
each row with its **due** and **new** cards, summed up the categories.
Every row has its own Study: a category's studies every deck under it as
one session. A deck opens at a click — beside the tree on a desktop, which
keeps the tree in its left island as it keeps the search.

**Statistics** (the chart button above the tree) opens the numbers behind
your study: the **streak** of days in a row, today included or ending
yesterday, on which you reviewed a card; the share of reviewed cards you
**remembered** (the last review was not Again); the cards due on each of
the next 14 days (the first bar is today, with what is overdue); and the
cards reviewed on each of the past 14 days. Those days, and the streak,
come from the [activity record](statistics.md#what-is-recorded-if-you-say-so)
where it was on: every card you graded that day. Where it was not, they come
from the review state, which keeps each card's last review and not a log: a
card counts for the day it was last reviewed, so the day is a lower bound.
Nothing in your notes changes.

## Where the progress is kept

When each card comes back is not in the note — every grade would rewrite
it — but in the library's `.niman/review.json`, beside the reading
positions. It is the library's, so it [syncs](sync.md), card by card: two
devices studying different decks never conflict, and a card graded on
both keeps the later grade. A deck renamed or moved in Niman keeps its
progress; a deck deleted takes it along. Suspending, burying and the
difficult mark are kept there too, and merged per card, with their own time, so a
card suspended on one device and graded on another keeps both. Losing the file
loses only the dates and these marks: the cards are in the notes.

## Settings, Home and widget

- **Settings → Study:** **New cards per day** (per deck; 0 shows no new
  cards; 20 by default), **Suspend difficult cards** and, under **Start
  over**, **Reset all reviews…**, which asks first (see
  [settings](settings.md)).
- **Home:** the **Study** tile — today's cards and the decks that have
  some, Study on the first (see [home](home.md)).
- **Android:** the **Niman Study** home-screen widget — the decks with
  cards today, grouped by `deck:` (see [widgets](widgets.md)).
