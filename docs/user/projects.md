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

## The place

**Projects** is a place like Study: in the rail on a wide window, under **More**
on a phone to begin with, in the command palette (*Go to: Projects*), and in
[Settings → Navigation](settings.md#navigation) as the others are.

- **On a wide window** its column lists the projects. A press on one opens its
  note and shows what is in its folder: the manuscript, the files, the folders,
  each note with the icon of its kind. A project inside another is in its
  folder.
- **On a phone** it is a page of the projects, one inside another under it, each
  with its type and, with a `goal:`, the words of its scenes against it.

Above every file of a project is **the project's bar**: **Overview**, the
project note; **Manuscript**, when there is one; and a button for each folder
the type's templates file notes in — *Characters* and *World* in a novel. Such a
button lists the notes of those kinds, wherever in the project they are, with a
field to filter them; **+** at the top of the list makes a new one from its
template, called what was typed.

## A new project

**+** at the head of the column, or **New project** on the phone's page, asks
for:

- **the type** — Novel, a [type of yours](#project-types), or *Empty*: the
  project note and nothing else;
- **the name**, and **the folder** it goes in: the library's projects folder
  (**Settings → Folders and paths → Projects folder**, *Projects* until you
  choose), or another for this one.

What will be created is listed before it is. Nothing is written over: a name
that is taken says so.

**Make this folder a project**, in a folder's menu, is for notes that are there
already: the folder gets the project note, and nothing in it is moved or
changed.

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
