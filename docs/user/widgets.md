# Home-screen widgets

On Android, and — written, never tried on a device — on iPhone, iPad and
Mac; see [on a Mac and an iPhone](#on-a-mac-and-an-iphone). On Linux and
Windows the **Pin to home widget** row just says the widgets are
unavailable.

A widget whose feature is switched off in [Features](features.md) says so, and tapping it opens Settings → Features.

Add one from the launcher: long-press the home screen, then
**Widgets** → **Niman Todos**, **Niman Note** or **Niman Study**. Placement walks a
short setup dialog: pick the library from the ones you have open
(or open the app first if there are none yet).

## Niman Todos

- **Filter:** the setup dialog asks, after the library, which tasks the
  widget shows: the `+project`, `@context` and `#tag` words a task must
  **all** carry — the list's own token chips, AND-ed — separated by
  spaces (`+work @desk`). Empty, or **All tasks**, shows every open task.
  The header's `N open` counts the tasks the filter lets through, and
  ticking one in the widget keeps the filter. Reconfigure the widget (see
  below) to change it; the setup dialog shows the filter it has. A saved
  filter, a due range and a sort are not offered yet.
- **Sections:** the open tasks are grouped as Todo does when
  sorted by due date — **Overdue**, **Today**, **Next 7 days**,
  **Later**, **No date** — each heading with its count. A section with no
  task is not shown. Within a section the order is the tab's: due date,
  ties broken by priority (`(A)` first). The widget has no Done section
  (open tasks only) and no sort of its own, and it always
  shows every section open: a heading is not a button, so folding a
  section in the app does not fold it here. The list scrolls and holds up
  to 100 tasks; a section's count is the number of tasks listed under it,
  so a heading never promises more than the widget shows, while the
  header's `N open` stays true even when the list is capped.
- **At midnight:** the sections depend on the day, so the widget
  re-reads your `todo.txt` when the day turns over — with the app closed —
  and moves a task due yesterday from *Today* to *Overdue* (and the rest
  of the buckets with it). The same refresh runs when the clock or the
  time zone changes and after a restart. It is an inexact system alarm,
  so it can land a few minutes after midnight, and it only runs while a
  Todos widget is placed.
- **Meta line:** each row names its priority, due date, the rule it repeats
  by (`↻ every 2 weeks`, see [tasks](tasks.md)) and
  `+project` / `@context` / `#tag` markers; rows without any of them
  hide the line so the text stays aligned. The section already says what
  it says, so a row under *Today* does not repeat its date; an *Overdue*
  row keeps it.
- **Tap a row:** toggles the task; works with the app closed. A task that
  repeats leaves its next copy in the list, as it does in the app.
- **Tap the header:** opens the app on that library.
- **"+":** opens the app with the task add field focused.

## Niman Note

- **Placement:** choose the library, then the note (a `.md` file) in
  the setup dialog — or choose **Pin to home widget** on a note's
  row menu and place the widget; the next placed instance adopts the
  pin.
- **Rows:** a prose note shows its text excerpt; a `type: list` note
  shows its checklist (up to 100 rows, scrollable) and a
  `type: shopping-list` note the same, each row's quantity folded into
  its text. Tap a row to toggle the item — with the app closed. **"+"**
  adds an item from a home-screen dialog. A note saved by the app while a
  row is written is read again, so the edit is kept; only a save in the
  same instant as the write can still be lost.
- **Tap the note:** opens it in the app.

## Niman Study

- **Rows:** the [flashcard](flashcards.md) decks with cards to study
  today, grouped by their `deck:` — the categories alphabetically, *No
  category* last — each with its due and new cards; the header names the
  library and today's cards.
- **Tap a deck:** opens it in the app.
- **Tap the header:** opens Study.
- **When it changes:** on a grade, on a deck edited, synced or reset, and
  when the app comes back after the day turned (the journal's *A new day
  starts at* applies). The app counts the decks; with the app closed
  across midnight, the widget shows yesterday's cards until it is opened.

A widget that points at another library than the open one switches to it,
saving the open notes first; a note that cannot be saved keeps the current
library open and says so, and the tap opens nothing.

All three wear the app theme (brightness, palette and, for the Overdue
heading, the palette's error color) and refresh when
the app resumes or the files they show change. To point an instance
at another library or note, **reconfigure it in place**: on Android 9
and later, long-press the widget and choose **Reconfigure** (some
launchers call it *Widget settings*), which runs the same setup dialog;
the widget keeps its place and size, and takes the new choice the next
time the app refreshes the widgets — when you next open it. A widget
moved to another library shows that library's data once that library is
open. (There is no reconfiguring on older launchers that do not offer it:
remove the widget and place it again.)

## On a Mac and an iPhone

The same three widgets, written in WidgetKit for iOS 17 and macOS 14, and
**not yet tried on a device or a Mac**: the project's CI builds them, nothing
more has run them. Add them from the widget gallery (an iPhone's or iPad's
home screen, a Mac's desktop and Notification Center): **Niman
Todos**, **Niman Note**, **Niman Study**, in a small, a medium or a large size.

What is the same as on Android: the rows, the sections and their counts, the
meta line, the app's colours (they follow the app, not the system), the
sentence a widget gives when its feature is off in [Features](features.md),
and a tap that opens the app on the library's Todo, on Study, on the note
or on Settings → Features.

What differs:

- **Choosing the library and the note** is the widget's own **Edit Widget**
  (touch and hold): a library from the ones Niman has shown a widget the data
  of, the one you have open first; for the Note widget, a note from the
  **pinned** ones and the twenty or so most **recently changed** of the open
  library. A note that is neither is not on offer: pin it first. A note a
  widget is already set to stays on that widget when it drops out of those
  (it is kept up to date for as long as the widget is set to it).
- **A tap on a row opens the app**, it does not complete the task, and the
  checklist rows of the Note widget are not buttons. Whether a widget's
  button may run Niman's code in the background on Apple is what a device
  answers first; until then the app opens where Android would have ticked.
- **The data is written by the app**, so a widget shows what Niman last
  wrote: open Niman after a change you made elsewhere. The widgets are drawn
  again each time the app has new data for them, and only the kinds on a
  screen are written.
- **Nothing re-reads `todo.txt` at midnight**: the *Overdue* / *Today* split
  is as of the last time the app wrote it.
- **Words**: the widgets' own sentences are in English and Italian, as
  Android's; the headings and the sentence a widget gives when its feature is
  off are written by the app, in its language.
- **The Mac's app is not sandboxed and its widgets are**: they meet in the App
  Group's folder (`~/Library/Group Containers/`), and in a copy under
  `~/Library/Application Support/group.dev.niman.niman/widgets/`. **A build
  signed ad hoc — the unsigned `.dmg` — may reach neither, or may not be shown
  at all by the Mac**: a sandboxed widget gets an App Group only from a
  provisioning profile or a team identifier, which needs an Apple Developer
  account (see [platforms](platforms.md#macos)). The widgets then say *Open
  Niman to load*. The Note widget's chosen notes cannot be kept published
  through the copy, as the widget cannot write to it.

The beta app (*Niman (Testing)*) has widgets of its own, reading its own data.

