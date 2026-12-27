# The diagram builder, next (#1572)

The plan, written before the code (2026-12-23), and how each phase was built.
All three phases are built. The screens are in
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

### As built

- **The model says more, the writer has one form.** A `FlowchartDraft` has
  steps, arrows, groups (`GroupDraft`: a step and a group each name the one
  they are in) and looks (`LookDraft`: the `style`, `classDef` and `linkStyle`
  lines). A `SequenceDraft` has one flat list of rows, in which a block is the
  row that opens it and the one that ends it (`BlockDraft`, `SectionDraft`,
  `BlockEndDraft`), so moving a row in or out of a block is only moving a
  row; `sequence_rows.dart` keeps the two in pairs. `A & B`, `A --> B --> C`
  and several statements on a line come back as one statement to a line.
- **The signature covers all a diagram says** (`diagram_signature.dart`): the
  shapes, groups, looks as resolved, blocks, boxes, activations and numbers of
  the parsed model, and the lines kept, in their order. `readDraft` refuses
  what does not read back to the same one, so a gap in a reader shows as a
  refusal and never as a changed note. The corpus test, thousands of random
  drafts and mutated diagrams hold it.
- **Kept as written**, besides comments, `click` and links: accessibility
  texts, a sequence's `title`, `%%{init}%%` directives and front matter, which
  the owner chose to keep locked rather than refuse. They belong to what they
  follow (`kept` on each part), and go to what is before it when that is
  deleted. In a sequence they are rows among the others.
- **`linkStyle` follows its arrow.** The arrows it names are known by identity
  when the diagram is read, and numbered again when it is written, so it
  survives an arrow added, moved or deleted. Only one that names an arrow
  there is not is refused. The plan had it refused as soon as the order
  changed.
- **Colour** is none, eight ready ones, the chart's own classes, or any other;
  a ready one is a `style` line of a fill, an outline and a text colour that
  reads on it. One written by hand is shown as *Custom* and left alone.
- **The engine draws what the forms offer**: `rect`, `box`, activations,
  `autonumber` and the figure of an `actor` were read and left out of the
  drawing, and are drawn now.
- **Frames are targets too** (`DraftTarget.isFrame`): a group, a block, a
  section or a box is taken only where no box or line is, the smallest first.
- **One action, three places.** A `SelectionAction` is made once and shown in
  the drawing's bar, in a row's menu and in the form.
- **Checked against Mermaid's own parser.** The signature is Niman's reading of
  a diagram, and Mermaid's differs in places, so some thousands of diagrams,
  as written and as rewritten, and as many edited at random, were read by
  Mermaid 11 too, by hand, outside the test suite. What came out is in the
  writer and its tests: a group's direction down is `TB`; every `#` in a
  sequence is `#35;`; each `linkStyle` stays a line of its own; a `click` comes
  after its step and nothing but participants and comments goes in a `box`;
  the word before a box's title is a colour wherever a browser would take it
  for one. A `click` or a `link` written before what it names is refused, since
  its meaning would change (`unmet` in the parsed models). In a sequence a
  `%%` after a text is part of it, as Mermaid has it, where Niman took it for
  a comment (`sequence_comment.dart`); after the colour of a `rect`, which is
  no text, it is still one.
- **Moving without dragging.** A row's menu has *Move up* and *Move down*
  (`row_moves.dart`), for the keyboard and a screen reader.
- **Two faults of the engine** came up on the way: a quoted subgraph title was
  drawn with its quotes, or cut at a `]`, and a subgraph inside one of the same
  name never finished laying out, which froze the app.

Still refused, each with its line: arrows longer than usual and the spellings
`<--`, `o--o` and `x--x`, a `direction` set apart from the chart's own, groups
that share a name with each other or with a step, a `click` or a `link` before
what it names, `create` and `destroy`, `<<->>`, and a note over three participants or more. A pie keeps nothing it
does not edit.

## Phase 3: more kinds (#1585)

In this order, a commit each. All start with undo and editing on the drawing.

1. **Mind map.** An outline: indent, reorder, add. The nearest to what exists,
   with *Convert list to mind map* beside it.
2. **Gantt.** Sections and tasks: start, length, what it follows, state. Its
   drawing model resolves the dates and loses `after` and the lengths, so it
   needs a reader of its own.
3. **Timeline.** Periods and their events. A form is enough.
4. **State.** States and transitions, on the flowchart's editor.

The other kinds keep the starter fence they have.

### As built

What the new kinds share is `RowsDraft` (`rows_draft.dart`): a draft that is
one list of rows, asked by a row's place for its text, its moves and its
deletion. The parts of the drawing, the history, the menus and the size limit
know that type once, not each kind.

**Mind map** (`mindmap_draft.dart`, `mindmap_reader.dart`,
`mindmap_writer.dart`, `mindmap_form.dart`).

- A topic is a label and a depth, in the order they are written; every edit
  keeps each topic at most one deeper than the one before it. All that is
  under a topic moves and is deleted with it, and a level out puts it after
  the one it was under, so that the topics that followed it stay where they
  were.
- How deep a topic is, the drawing parser says, so indentation is measured in
  one place. It read `id))text((` as text; that is mended too.
- The depth and the text are the diagram. The id before a bracket is not drawn
  and is written back; the key the builder knows a topic by is its own.
- `::icon(…)` and a class on its own line are kept after their topic, and are
  in the signature: the parser now says which lines it stepped over.
- A cloud and a burst, which Niman draws as a rounded box and a circle, are
  kept and not offered: the preview would not show what was chosen.
- The **+** dragged from a topic to another hangs that one from this one. There
  is no other dragging.

**Gantt and timeline** share `SectionedDraft` (`sectioned_draft.dart`): rows
under sections, in the order they are written, a comment or a statement that is
not drawn being a row too. A section moves with all it holds and lands between
two others; a period moves with its events; an event has to have a period before
it. `rows_form.dart` is the form of all three kinds that are a list.

**Gantt** (`gantt_draft.dart`).

- A task keeps its start and its end as they are written. The drawing parser's
  own `resolveGanttTasks` places them, for the line that says when a task runs
  and to tell whether the chart can be drawn: dates are reckoned in one place.
- The signature holds the starts and ends as written too. `after a` and the date
  it comes to draw the same and are two things.
- Mermaid gives an id only to a task whose start is written. So a task gets one
  when another first names it, and with it, where it waited for the task before,
  `after` and that one's id, back to the first with a date.
- No edit leaves a chart that cannot be drawn: a task whose start is gone — moved
  first, or waiting in a circle, or its task deleted — is written the date it
  had. Only a date typed wrong does, and it is marked.
- `dateFormat` is kept and not offered: every date in the chart is written in it.
  The axis' format is chosen by what it writes, not typed.

**Timeline** (`timeline_draft.dart`). The form, and on the drawing its texts and
deletion: periods have no arrows for a **+** to draw. The first event is written
on its period's line, the others under it.

**State** (`state_reader.dart`, `state_order.dart`, `state_writer.dart`). A
`FlowchartDraft` with `isState` on: its steps are states, its groups the states
that hold others, and the flowchart's form, arrow sheet, groups and **+** are
its own.

- The parser's lines are read in one place, `state_statements.dart`, for the
  drawing and for the builder.
- Where a line stands says what it means here: a state is of the group it is
  first named in, `[*]` is that of the group its arrow is in, and a group is
  written once. So the lists are kept in the order they are written, which
  `stateOrder` finds after each edit, as near as it can to the one before. What
  is added is therefore not always last.
- An arrow keeps the ends it was written with. The engine draws one to a group as
  one to a state in it, and the signature holds both.
- A start and an end have an id of the builder's, which no text has. One
  without an arrow cannot be written, and is dropped.
- A state's colours are not offered, since the engine draws none; `classDef`,
  `class` and `style` lines are kept as written.
