# Projects

A **project** is a folder with a note in it that says `type: project`. What is
in the folder, at any depth, belongs to the project, and its notes can have
kinds of their own — a scene, a character, a place, an event — each with its own
fields.

Everything is in the notes: a project moved, copied or synced as a folder is the
same project, and without Niman it is a folder of Markdown files.

Projects are one of the [Features](features.md). Switched off, or outside a
project, `type: scene` and the others mean nothing and the note is an ordinary
one.

## The project note

```markdown
---
type: project
project: Novel
goal: 80000
author: Ada Rossi
---
A lighthouse goes dark, and the keeper's daughter goes to find out why.
```

`project:` is the name of its [type](#project-types). A note belongs to the
nearest folder up its path that holds a project note, so a project can be inside
another: a book in the folder of its series.

Of two project notes in one folder, the one named as the folder counts.

## Project types

A type is a folder of [templates](templates.md) in `Templates/Projects/`, called
by its name: `Templates/Projects/Novel/` is the type *Novel*. Each template
makes one kind of note, the one its own `type:` says.

The **Novel** type comes with the app. It is copied into the library, in the
language in use, when the first novel is made. From then on it is yours: change
it, and an update of Niman does not write over it. Copy the folder under another
name to have a type of your own.

## Fields

A template declares the fields of its notes in its `niman:` block:

```yaml
---
niman:
  folder: "{{project}}/Characters"
  fields:
    role:
      label: Role
      choice: [protagonist, ally, antagonist]
    born:
      label: Born
      type: story-date
    home:
      label: Lives at
      link: place
    wants:
type: character
role:
born:
home:
wants:
---
```

| Setting | What it says |
|---|---|
| `label` | What the field is called; its key when left out |
| `type` | `text` (the default), `number`, `date`, `story-date`, `boolean`, `picture` |
| `choice` | One of a list: `[idea, draft, done]` |
| `link` | A link to a note, of the kind named: `link: place` |
| `links` | The same, for several notes |
| `show` | Where it shows besides the note: `list`, `timeline` |

The declaration stays in the template: it is not written into the notes, so
changing it changes every note of the kind at once, and rewrites none of them.

A mistake in a declaration is underlined in the template as the others are, with
[the hint](templates.md#checking-a-template) that says what is wrong. Until it is
right the notes keep their ordinary properties.
