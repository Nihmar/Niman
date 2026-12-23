# The diagram builder, next (#1572)

The plan, written before the code (2026-12-23), and how each phase was built.
Phase 1 is built; the others are not. The screens are in
[docs/design/diagram-editing](../design/diagram-editing/README.md).

## Where it stood

The builder of #1415 makes and reopens a pie, a flowchart and a sequence
diagram, from forms with a drawing beside them. Niman draws 22 kinds.

- There is no undo in the builder.
- The drawing selects a step or a participant, and its **+** adds a step beside
  it. Everything else is in the forms.
- A step has five shapes to choose from; Niman draws more.
- A comment, a colour, a subgraph, `A & B`, an `alt` or a `loop` keeps the
  diagram from opening. The refusal names the line (`DraftIssue`).

## What does not change

- **The note holds Mermaid and nothing else**: no sidecar, no hidden comment.
- **Boxes are not dragged around.** Mermaid has no coordinates, so a box moved
  by hand would go back at the next drawing.
- **Nothing is rewritten silently.** What cannot be written back with the same
  meaning opens as text.
- **The forms stay**, as the accessible form of the diagram and the easier one
  on a small screen. Whatever the drawing does, the forms do.

## Phase 1: edit on the drawing (#1583)

- **Undo and redo.** `BuilderController` already replaces its draft whole at
  every change, and drafts are values, so the history is a list of drafts with
  their selection. Typing in one field is one step. The note still gets one undo
  step, on **Save**.
- **Text in place.** A double click, or a tap on what is already selected, puts
  a field over the label.
- **Connect by dragging** from the selected step's **+**. Only the **+** starts
  it, so a finger anywhere else still pans. Let go on a step, it connects; on
  empty space, it adds one there, as a tap on the **+** does today.
- **Arrows are selected** along their path, which `LaidOutEdge` carries; the
  target is wider than the line, for a finger.
- **A bar beside the selection**: text, shape, colour, delete; for an arrow,
  label, line, ends, delete. On a phone it is at the bottom.
- **The layout moves boxes at every change**, so the view follows the selection.

Colour comes with phase 2, which reads it back: until then the bar has no
colour, since a diagram the builder wrote must always open in it.

### As built

- **A part, not an id.** What is selected is a `DraftPart`: a box by its id, a
  row (an arrow, a message, a note, a slice) by its place, or a pie's title. A
  row's place changes under it, so `followPart` finds it again in the next
  draft, by identity.
- **The history** keeps drafts with their selection
  (`DiagramBuilderController`). Edits given the same `typing` key are one step
  until `seal`, which a focus that moves calls. Text typed back to what it was
  leaves no step.
- **Targets.** `draftTargets` turns the engine's layout into the parts and
  where they are drawn; taps, the outline, the field and the connecting all
  ask it. A line is taken from 22 px away by a finger and 8 by a pointer,
  whatever the zoom, and a box wins over a line.
- **The drawing lags behind the draft** by the preview's pause. A tap is read
  against the draft that was drawn and carried to the present one.
- **The + never covers the box.** Where the preview ends before it, it stands on
  the opposite side. Kept in sight on its own side it took the second tap of a
  double one.
- **The view** is held while the text is open, so that the field stays over it,
  and otherwise either shows the whole drawing or follows the selection.
- **On a phone** the bar is always there, off with nothing selected, so nothing
  moves when a tap selects. With the keyboard up the switch and the bar make
  room. A pie keeps its drawing over its form: its values are only there.
- **The confirmations stay** before a step goes with its arrows, or a
  participant with their messages, though both can now be undone.

What it leaves out: an arrow from a step to itself is made in the form, since a
**+** let go on its own step is a change of mind; and the view does not scroll
under a **+** dragged to its edge, so on a zoomed drawing a step out of sight is
joined from the form, or after the fit button.

## Phase 2: reopen almost everything (#1584)

| Kind | Read and edited | Kept as written | Still refused |
|---|---|---|---|
| Flowchart | subgraphs, `style`, `classDef`, `:::`, every shape drawn, `A & B`, several statements on a line | comments, `click` | `linkStyle`, which names arrows by their order, once that order changes |
| Sequence | `alt`, `opt`, `loop`, `par` and the like, `activate`, `autonumber`, `box`, `rect` | comments, links | what the reader does not know |

*Kept as written* is a row in the forms, locked, tied to the statement it
follows, and written back after it. If that statement is deleted the row stays
where it was, and can be deleted by itself.

The proof is the signature that exists (`diagram_signature.dart`), extended to
what is new: read, written and read again, a diagram draws the same. Every
diagram of the corpus passes it or is refused with its line.

## Phase 3: more kinds (#1585)

In this order, a PR each. All start with undo and editing on the drawing.

1. **Mind map.** An outline: indent, reorder, add. The nearest to what exists,
   with *Convert list to mind map* beside it.
2. **Gantt.** Sections and tasks: start, length, what it follows, state. Its
   drawing model resolves the dates and loses `after` and the lengths, so it
   needs a reader of its own.
3. **Timeline.** Periods and their events. A form is enough.
4. **State.** States and transitions, on the flowchart's editor.

The other kinds keep the starter fence they have.
