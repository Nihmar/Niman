# Projects — the screens, and the decisions

The mockups #1587 is planned against (2026-12-23), before any code, in
`html/`. They are drawn to look like Niman, in the Night palette of
`lib/src/ui/theme/niman.dart`, around an invented novel; where a mockup and the
app disagree, the app is what ships. How it works is
[docs/records/projects.md](../../records/projects.md), which numbers the
decisions.

| Screen | Desktop | Phone | Phase |
|---|---|---|---|
| The projects | the left column of [Desktop-1](html/Desktop-1-Overview.html) | [Phone-1-Projects](html/Phone-1-Projects.html) | 1 |
| The Overview: progress, chapters, scenes by status, characters, what to sort out | [Desktop-1-Overview](html/Desktop-1-Overview.html) | [Phone-2-Overview](html/Phone-2-Overview.html) | 1 |
| New project: the type, the name, what will be created | [Desktop-2-NewProject](html/Desktop-2-NewProject.html) | — (the same form, one column) | 1 |
| The Manuscript in columns, a chapter each, and the scenes in none | [Desktop-3-Manuscript-Columns](html/Desktop-3-Manuscript-Columns.html) | [Phone-3-Manuscript](html/Phone-3-Manuscript.html) | 1 |
| The Manuscript as a list | [Desktop-4-Manuscript-List](html/Desktop-4-Manuscript-List.html) | — (the same page) | 1 |
| A character's sheet: beside the text, or above it | [Desktop-7-Character](html/Desktop-7-Character.html) | [Phone-5-Character](html/Phone-5-Character.html) | 1 |
| The timeline: chronology above, plot below. Tap a scene or an event; change the calendar | [Desktop-5-Timeline](html/Desktop-5-Timeline.html) | [Phone-4-Timeline](html/Phone-4-Timeline.html) | 2 |
| The timeline, a lane per character | [Desktop-6-Timeline-Characters](html/Desktop-6-Timeline-Characters.html) | — (to draw with #1597) | 2 |
| The calendars of a story | [Desktop-8-Calendars](html/Desktop-8-Calendars.html) | — (to draw with #1595) | 2 |
| Changing a note type | [Desktop-9-NoteTypes](html/Desktop-9-NoteTypes.html) | — (to draw with #1601) | 3 |
| The `view` block: a table, cards, counts | [Desktop-10-ViewBlock](html/Desktop-10-ViewBlock.html) | — (to draw with #1599) | 3 |
| What is on disk | [Files](html/Files.html) | — | all |

## Decided with the owner

- **Two views of the manuscript and of the timeline**, both kept: they are the
  same data asked two questions (13).
- **A character's sheet beside the text on a desktop, above it on a phone** (13).
- **Events are drawn apart from scenes**: dashed, on the chronology alone (12).
- **Several calendars, one of them the main one.** The timeline has a picker for
  the calendar it is read in, and a scene shows its date in the other too (11).
- **The plot is a note**, so every screen of the manuscript is a view of lines
  that can be edited by hand (3).

## Drawn, not yet discussed

- *Not placed*, under the columns, for the scenes in no chapter.
- *Set a time*, offered when a character is in two scenes on the same day.
- *Compact* and *To scale*: only the first is drawn.
- **Part of** in *New project* belongs to phase 4 (#1602) and is not in the
  form before it. Of the types, only **Novel** and **Empty** are offered in
  phase 1.
- Statuses (Idea, Draft, Revision, Done) are the Novel type's own choices, so
  they can be changed as any field can.
