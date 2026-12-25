# Templates

Templates live in the library's `templateFolder` (default `Templates`).
Creating a note from a template substitutes `{{placeholders}}` and merges
the template's frontmatter into the new note. The note is made where the
library's setting for new notes puts it (**Settings → Folders and paths → New notes
and folders go to**: the library root, or the folder of the open note —
see [organization](organization.md#where-new-notes-and-folders-go)),
unless the template names a `folder` or the creation is *Create … here* on
a folder.

Templates are one of the [Features](features.md). Switched off, the menus offer no *new from template*.

On a desktop the template is picked the way the command palette picks
(#712): type to narrow the list, `↑` / `↓` to move, `Enter` to choose,
`Esc` to give up. The new note's name is then typed in a row of the tree,
where the note will be, as a new note's is (see
[organization](organization.md)); a phone keeps the list and the name in
dialogs.

A [Home](home.md#actions) action can make notes from a template with
some of its questions answered in advance: a fixed value named like a
question answers it, and the form asks only the rest.

## Inserting a template into a note

**Insert template** — in the command palette (**Editor**) and in the editor's
menu, under **Insert** — writes one of the templates at the caret of the open
note, in place of the selection if there is one. It picks the template the way
a new note does, asks the template's questions in the same form, and fills in
its placeholders and its [includes](#placeholders); one undo step takes it
back.

What only means something for a new note is left out: the template's
frontmatter — its tags and fields, and the `niman:` directives (`folder`,
`filename`, `append`, `open`) — is not written, so the open note keeps its own
properties. `{{title}}` is the open note's name, `{{folder}}` its folder and
`{{selection}}` the text the insert replaces; a `{{counter:name}}` hands out its
next number as it does anywhere, and `{{cursor}}` writes nothing: the caret
lands there, and after the text when the template has none. The command is there with the Templates feature on,
and in a note that takes text — not in a kind's own view of it.

## Commands in the editor

In a note under the template folder, the editor gives every `{{…}}` the
engine answers a color of its own (`template` in the theme), arguments and
filters included, so the placeholders stand apart from the Markdown around
them. A `{{…}}` that names no command stays plain, so a typo reads as one
before the template is used. A note outside the template folder colors
nothing.

## Placeholders

Substitution, not a language — unknown `{{…}}` is copied verbatim:

| Placeholder | Meaning |
|-------------|---------|
| `{{title}}` | The new note's name |
| `{{date}}` / `{{date:FORMAT}}` | Date, optional format (default `YYYY-MM-DD`) |
| `{{time}}` / `{{time:FORMAT}}` | Time (default `HH:mm`) |
| `{{now}}` / `{{now:FORMAT}}` | Date + time (default `YYYY-MM-DD HH:mm`) |
| `{{uuid}}` | A fresh UUID v4, one per occurrence |
| `{{cursor}}` | Where the caret lands in a new note (writes nothing). Only the first marker counts: any other, `{{cursor:2}}` included, is dropped — the number is ignored. An appended note gets no caret placed |
| `{{counter:name}}` | Per-library counter, hands out 1, 2, 3… (two creations at once never share a number; cancelling the name prompt, or a note that fails to be created, does not use one up) |
| `{{clipboard}}` | Paste contents (title-cased by filters below) |
| `{{selection}}` | The text selected in the editor when the note was created (empty when nothing is) |
| `{{ask:Label}}` / `{{ask:Label:default}}` | Prompt for a value when creating |
| `{{choice:Label:a,b,c}}` | Pick from a list when creating |
| `{{folder}}` | The folder the note lands in, relative to the Library (empty at the root); empty inside the `niman:` directives, which decide it |
| `{{project}}` | The folder of the [project](projects.md) the note is made in, relative to the Library; empty outside a project, where a `folder:` that names it is left out |
| `{{parent}}` | Reserved: answered by the creation flow (e.g. `[[{{parent}}]]`); never `{{ask:parent}}` |
| `{{include:name}}` | Paste another template's content (its own placeholders resolve too) |

Date formats use the tokens you already know: `YYYY MM DD HH mm ss`,
plus `YY` for the two-digit year, `D` / `M` / `H` / `m` / `s` without the
leading zero, `dddd` / `ddd` for the weekday's name, `MMMM` / `MMM` for
the month's (in the app's language), `WW` for the ISO week (`W` without
the leading zero) and `Q` for the quarter — and date arithmetic, see
filters. `{{title}}`-style self-references inside directives resolve
against the creation context.

## Filters

Append with `|`: `{{title|slug}}`, `{{date:YYYY-MM-DD|+7d}}`,
`{{counter:quest|pad:3}}`. Known filters: case (`upper`, `lower`,
`title`), `slug`, `trim`, numeric padding (`pad:3`), a fallback for an
empty value (`{{clipboard|default:nothing}}`), and date moves
(`+7d`, `+1y`, `startof:month`, … — applied left to right, before case
filters). Moves apply only to `{{date}}`, `{{time}}` and `{{now}}`, and
only as the first filters: `{{date|+1d|upper}}` works, while
`{{date|upper|+1d}}` and `{{title|+1d}}` are left standing. A move
in days or weeks counts calendar days, not 24 hours, so `+1d` is always
the next date — a clock change does not make it repeat a day.
`{{cursor}}` takes no filters.

## Checking a template

A template can be read before it is used, and what the tables above
accept is exactly what the checker accepts: it reads the engine's own
vocabulary — the placeholder names, the filter names and the date tokens
— and asks the engine's own rules whether a filter applies where it
stands, so a name added to the engine is a name the checker already
knows. It reports three kinds of mistake:

- braces that do not pair up: `{{title`, `{{ {{title}}`,
  `{{}}`, and a `|` with no filter after it: `{{title|}}`;
- a placeholder, filter or date token the engine does not answer:
  `{{titlex}}`, `{{title|upperr}}`, `{{date:YYYYY}}`;
- an argument the engine cannot read, or a filter where it does not
  apply: `{{title|pad:wide}}`, `{{date|+xd}}`, `{{time:HH'|mm}}`,
  `{{ask:}}`, `{{counter}}`, `{{date|upper|+1d}}`, `{{cursor|upper}}`.

Only an opening brace pair is reported. A `}}` with nothing open before it
is text the engine leaves exactly as written, so LaTeX (`$x^{2^{n}}$`) and
inline JSON (`{"a":{"b":1}}`) in a body are not mistakes.

Each mistake says where it is, what is wrong, and — where the correction
is deterministic and safe — the text that fixes it. A name within two
edits of exactly one known one is suggested: `{{titlex}}` → `{{title}}`,
`{{title|upperr}}` → `{{title|upper}}`, `{{date:YYYYY}}` → `{{date:YYYY}}`.
A stray `|` and the filters on a caret are dropped: `{{title|}}` →
`{{title}}`, `{{cursor|upper}}` → `{{cursor}}`.
A suggestion is only ever text to apply over the mistake it is on; the
checker rewrites nothing.

Where the fix would be a guess, there is no suggestion and the mistake is
reported alone: two known names equally close (`{{titel}}` is two edits
from both `title` and `time`), a `pad:` width that is not a number (only
the author knows the width), a date move whose count is not one
(`{{date|+xd}}`), a move out of its place (`{{date|upper|+1d}}` — before
or after the case is the author's call), a field with no label
(`{{ask:}}`), a counter with no name (`{{counter}}`), and an unclosed
`{{` with text after it — closing that one would swallow a sentence the
author wrote, so the checker points at it and stays quiet.

It reads the placeholders, and the [fields a project type
declares](projects.md#fields) under `niman: fields:` — a kind of field or a
setting there is none of, a field with no settings, a `choice:` with no list.
Nothing is said about the Markdown around them, about the rest of the
frontmatter, or about the other `niman:` directives, each of which has its own
parser.

The checker runs in the editor, on the templates folder alone: a `{{…}}`
in a note anywhere else is ordinary text. A template is read again a
quarter of a second after typing stops — never on the keystroke itself —
and each mistake is drawn as a wavy underline under the span it is on, in
the colour the spelling's own underline uses. Putting the caret in a
marked span opens the hint: what is wrong, and, where a fix was computed,
**Did you mean …?** with that fix as a single button. The tap applies it
as one undoable edit and nothing is ever rewritten without it; where no
fix is safe the hint says so and offers only **Dismiss**. A template with
problems also carries a quiet count in the status row, and a clean one
carries nothing at all.

A note being made from a template is not the template: the **Fill in the
template** dialog edits no source, so the checker is not there.

## File directives

A template's frontmatter may carry creation directives — under a `niman`
map of their own, so they never become properties of the note:

```markdown
---
niman:
  folder: Journal/{{date:YYYY}}/{{date:MM}}
  filename: "{{date:YYYY-MM-DD}} {{title}}"
---
```

`folder` / `filename` accept placeholders (resolved before the path is
used). Two more directives say what happens when the note is made:

- `append: true` adds to a note that is already there, instead of making
  a second file next to it. The filled-in template goes at the end of the
  existing note, after a blank line, and no `{{cursor}}` is applied.
  Without it, a name already taken gets a number. Pair it with
  `filename`, so every run names the same note.
- `open: editor`, `open: preview` or `open: none` says what happens once
  the note exists: the editor (the default), the preview, or nothing —
  the note is filed away and you stay where you were.

The remaining frontmatter merges into the new note. A `niman`
block that does not parse declares nothing: the note is still created —
in the folder the creation came from, under the name the template gives
it — and a message says what the block's problem is.
