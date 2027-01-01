# Themes

Niman's colors have their own page: **Settings → Themes**. Brightness is
at the top, its three choices side by side — day, night, or whatever the
device says — and under it sit
the themes, each with its colors in front of you, resolved at the
brightness on screen so a row reads the way choosing it would.

The one in use carries a filled mark on the left and is tinted; tapping another wears it
at once, everywhere, and the choice is remembered on this device.

## The themes the app ships

| Theme | What it is |
|-------|------------|
| System | The device's own colors: the wallpaper palette (Material You on Android 12+, the accent color on Windows, macOS and GTK), falling back to Niman's own where the OS offers neither |
| Niman | The app's own colors, taken from the logo (the default) |
| Catppuccin | Latte by day, Mocha by night |
| Solarized | Schoonover's light and dark |
| Gruvbox | The medium light and dark variants |
| Sepia | Warm paper by day, a dimmed brown at night |

The Markdown colors — code, links, quotes, tags — travel with the theme:
the editor and the preview always agree with the interface around them.
The face is not one of them: the source pane's is its own setting
(**Settings → Editor → Source editor font**, see `editing.md`), and the
preview and `live` keep the note's own whatever it says.
So does the color of a template command: the `{{…}}` the engine answers
in a note of the library's template folder wears one of its own, and stays
plain where it is not a command. So do the colors of a task list
(`todo.txt`, `done.txt`), which the editor paints with roles of their own:
the priority `(A)`, drawn bold; the dates; `+projects`; `@contexts`;
`key:value` tags such as `due:`; and a completed task, struck through and
stepped back. And so do the calendar's (`calendar.txt`): the date and the
week of a head, an event's time, a `( … )` aside, the wavy flag under a
week number or a weekday that does not match its date, and the green a
goal's head wears — the same green as the marker beside a goal in the
journal, on the Home and in a search row.

## Themes of your own

*New theme*, at the end of the list, asks for a name and where the colors
start from: a theme already in the list, shipped or your own, or *Random
colors* — a whole theme invented around one random hue, complete at day
and at night. Nothing has to be filled in from a blank page. The new
theme is worn at once and opens in the editor, to be given its own
colors; back from it, it is in the list, marked as the one in use.

Each theme in the list carries a ⋮ menu:

- **Edit** (your own themes) opens the theme color by color: the interface
  roles first — background, text, accent, error — then the Markdown ones,
  the template command among them, then under *Task lists (todo.txt)* the
  six a task list is painted with (`todoPriority`, `todoDate`,
  `todoProject`, `todoContext`, `todoKeyValue`, `todoDone`), and last
  under *Calendar* `calendar.txt`'s six (`calendarDate`, `calendarHead`,
  `calendarGoal`, `calendarTime`, `calendarAside`, `calendarMismatch`) —
  each with the color it holds and the name the exported file uses. A
  color is opened in a picker with a saturation-and-value square, a hue
  bar and a `#RRGGBB` field, and **the whole app wears the colors as they
  move**, so a color is chosen by seeing it in place. The Light/Dark
  switch at the top picks which side of the theme is being edited, and
  previews that side, since editing the night colors in daylight would be
  editing blind. *Save* keeps the colors; leaving puts back what was
  there, after asking.
- **Duplicate** makes a theme of your own out of the one the menu is on,
  named after it (`Gruvbox 2`) and worn at once. The shipped themes offer
  only this: they can be copied, never renamed away.
- **Rename** and **Delete** act on your own themes. Deleting one asks
  first, naming it; deleting the theme in use leaves the app Niman's own
  colors.

On a wide window, `background` is the ground of the islands the tree,
the notes and the side panel sit on, and `surface` is the base around
them — the title bar's and the rail's color. A theme that gives the two
the same color still works; the islands just stop standing out.

Two themes cannot answer to the same name; a name already in the list —
shipped names included — is refused while it is typed.

## Moving a theme between installations

- **Export**, in a theme's ⋮ menu, writes that one theme into a single
  `.json` file wherever you say, through the system's own save dialog: the
  name, the format version, and the colors at day and at night. JSON and
  not an `.ini`, because a theme is two structured maps of thirty-three
  colors.
- **Import**, the row after *New theme*, reads such a file back. This is
  how a theme gets to another device: it is stored with the installation,
  not with the library, so it never travels in a synced folder. A file
  that is not a Niman theme, comes from a newer Niman, or is missing a
  color is refused with the reason — nothing half-imported lands. A file
  whose theme name is already taken is refused too, and offered to be
  imported under a name typed on the spot. A file exported before the
  template color existed still imports, reading `template` from the code
  color, so a command still stands apart. So does one exported before the
  task-list colors existed: each one it leaves out takes the color a task
  list was painted with then — the priority the task color, dates and
  completed tasks the markers' grey, projects the wikilink color,
  contexts the link color, `key:value` tags the code color — so the theme
  looks exactly as it did. Custom themes saved before them load the same
  way.

## Where they live

Custom themes live in the app's own database on the device, next to the
other app settings — not in the library. A copied library folder does not
carry them, a synced library does not spread them, and each installation
wears what it was given.
