# Whiteboards — the screens, and the decisions

The mockups #1607 was agreed against (2026-12-23), before any code, in `html/`. They
are drawn to look like Niman, in the Night palette of
`lib/src/ui/theme/niman.dart`, with invented content; where a mockup and the app
disagree, the app is what ships. How it works is
[docs/records/whiteboard.md](../../records/whiteboard.md), which numbers the
decisions.

| Screen | Desktop | Tablet and phone | Phase |
|---|---|---|---|
| The surface, a card selected | [Desktop-1-Whiteboard](html/Desktop-1-Whiteboard.html) | [Tablet](html/Tablet.html), [Phone-1-Whiteboard](html/Phone-1-Whiteboard.html) | 1 |
| Connecting two cards | from the points on a card's edge, in Desktop-1 | [Phone-2-Connect](html/Phone-2-Connect.html) | 1 |
| The List | — (the same rows, wider) | [Phone-3-List](html/Phone-3-List.html) | 1 |
| Adding a card | the bar, in Desktop-1 | [Phone-4-Add](html/Phone-4-Add.html) | 1 |
| The kinds of card, and what is seen near, midway and far | [Desktop-2-Cards](html/Desktop-2-Cards.html) | — (the same) | 1; types in 3 |
| A text rewritten on two devices | [Desktop-4-Conflict](html/Desktop-4-Conflict.html) | — (to draw with #1616) | 2 |
| In a project: the bar, the panel, the fields, *Turn into* | [Desktop-3-Project](html/Desktop-3-Project.html) | — (to draw with #1617) | 3 |

## Decided with the owner

- **The bar at the bottom** (2). The other form,
  [Alternative-Side-Panel](html/Alternative-Side-Panel.html), has the tools on
  the left and the panel always open. Its panel stays, as something to open: it
  is what a project starts with.
- **The same surface on a phone, and a List** (3).
- **Two texts in conflict are both kept** (6): the screen that chooses between
  them comes later and never holds the sync up.
- **One entry, Whiteboards, in a project's bar** (8): an entry for each would
  fill it.
- **Whiteboard**, never *board* or *canvas*, in what the user reads (10).

## Drawn, not yet discussed

- **The two ways to show a note**, side by side in Desktop-2: the start of the
  text (A), or the title and the fields (B). The record proposes one for notes
  without a type and the other for notes with one.
- **The grid of dots**, and whether cards snap to it.
- The dashed card of a note that is not there, with *Look for it*.
