# Editing a diagram on the drawing — the screens, and the decisions

The mockups #1572 was agreed against (2026-12-23), before any code, in
`html/`. They are drawn to look like Niman, in the Night
palette of `lib/src/ui/theme/niman.dart`, with invented content; where a mockup
and the app disagree, the app is what ships.
How it works is
[docs/records/diagram-editing.md](../../records/diagram-editing.md).

| Screen | Desktop | Phone |
|---|---|---|
| A step selected: its bar, an arrow being dragged from its **+**, a group, and the lines kept as written | [Desktop-1-Step](html/Desktop-1-Step.html) | [Phone-1-Step](html/Phone-1-Step.html) (the bar at the bottom, the forms under **List**) |
| An arrow selected | [Desktop-2-Arrow](html/Desktop-2-Arrow.html) | — |
| A mind map: its outline and the drawing | [Desktop-3-MindMap](html/Desktop-3-MindMap.html) | — |
| A Gantt chart: a task's start, length and what it follows | [Desktop-4-Gantt](html/Desktop-4-Gantt.html) | — |

## Decided with the owner

- **The drawing first, then reopening, then the new kinds**, so those start
  with undo and editing on the drawing.
- **The new kinds, in order:** mind map, Gantt, timeline, state.
- **Colour, groups and the lines kept as written** are drawn in the first
  screens but come with the second phase, which learns to read them back.
- **Boxes are not dragged around**: Mermaid has no coordinates to keep.
