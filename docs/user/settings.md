# Settings reference

Three levels. Library settings travel with the folder
(`<library>/.niman/settings.json`, hand-editable, unknown keys
preserved). How a library looks on this screen — the tree's width, the
text size, the editor and its toggles — is per library too, but kept on
the device, so a phone and a desktop each keep their own. App settings
(language, theme, layout, debug log) stay on the device for every
library.

## The Settings screen

Settings is split into areas, in two groups that say what they apply to.

**App** applies to every library: general, themes, keyboard shortcuts, text
recognition, transcription, dictionaries, help and info.

**Library**, under the open library's name, applies only to it: sync, features,
look and reading, editor, folders and paths, navigation, journal and calendar,
study, statistics, catalogs, trash and history, index and search, and import, convert,
export. Its pages carry the library's name under their title. Where a page has
settings that stay on this device beside others that travel with the library,
the heading of each section says which: *only on this device*, or *for this
library, on every device*.

After the areas come **Switch library** and **Close library**; in the settings
window they are left out, since the rail's library menu switches and closes.

The search at the top looks through the areas and the settings in them, and
takes you to the page or the row it found. A result says under its name where
it is and what it is set to. Capitals and accents do not count, and a word is
found from its start; inside a longer word only from four letters on (*log*
does not find *chronology*). The areas whose name has the word come first,
then the settings that have it in their name, then what other words lead to:
*dark* finds Themes, *spell check* the spelling, *webdav* or *backup* Sync,
*monday* the start of the week, in the words of the app's language. A result
found that way shows the word that found it. When nothing is found, two ways
on are offered: **Features** and **Help and info**.

- **Wide windows** (desktop and tablets; a phone is not one, in landscape
  or not): Settings
  opens as a floating window over the note, from the gear at the foot of
  the rail or its key, and closes back to it. The note, its tabs and the
  tree stay where they were. `Esc` or a click outside closes it; from a
  screen an area opened, `Esc` steps back first. Inside are two columns:
  the search and the areas on the left, the selected area on the right,
  so nothing navigates. What an area opens, such as the toolbar
  arrangement or the trash, stays in the window with a way back. A
  search result shows its row on the right and flashes it; the results
  stay, one click from the next. The window is at most 960 × 680 and
  shrinks with a small window.
- **Phones**, upright or turned: the list of areas, each opening a screen
  of its own. **Keyboard shortcuts** opens once a physical keyboard has
  been seen; until then its row is greyed and says so under its name.

Every setting reads the same on both: its name, a line saying what it
does, and the control beside them, in a column that stays readable in a wide
window. A switch flips in place, from a tap anywhere on its row; anything with
more than two choices shows its current value at the end of the name's line,
or under the text where both do not fit, and opens the choices: a dialog on a
phone; on a desktop the value is a drop-down field, and its list opens under
it on the one picked (#712). A chevron says that the row opens a dialog or a
page instead. A size or a width is
a slider in the row itself, the value at its end and kept when you let go.
A row that cannot be used at the moment stays in its place, greyed, and says
why where its description was: *Turn on “Readable line length” first*.

### Features

**Settings → Features** switches the
macro features of the open library on and off: search, quick note,
templates, web capture, todo, journal, calendar, the note kinds, the PDF,
EPUB and comic readers, annotations, text recognition, Home, the Android
widgets and the statistics. Four presets (Everything, Writing, Notes only, Tasks & journal)
set the switches in one tap. An area of a feature that is off is not listed
here, nor found by the search at the top (Journal and calendar goes only
when Todo is off as well as the two it is named after), and neither is a row of it inside an area that
stays, such as the templates folder. Nothing in the library's files is changed by a
switch. The whole story is in [features.md](features.md).

### Look and reading

**Settings → Look and reading** has five sections: **Interface** (the size of
the interface's text and, on a desktop, *Checkboxes always visible*),
**Holidays** (the drawings the Home wears on a holiday, their animation and the
days, see [Home](home.md#holidays); kept on the device, for every library),
**Calendars** (the first day of the week, the one section that travels with the
library), **Books** (*Book appearance*, and the time and the battery in full
screen) and **Comics** (*Comic appearance*). See
[organization](organization.md) for the readers.

### Journal and calendar

**Settings → Journal and calendar** is three sections, each there while what it
serves is on: **Journal** (the entries' folder, their name, their template and
when a new day begins), **Calendar** (which tab an entry opens in, how the times
of the events read, and the import and the export of the events as `.ics`), and
**Reminders** (the tags in a notification), which Todo and Calendar share. See
[journal](journal.md) and [tasks](tasks.md#reminders).

### Statistics

**Settings → Statistics** has the three switches of what the library records of
your activity: *Reading time*, *Study* and *Words written*. They are the ones
the page asks about the first time it is opened, and they travel with the
library ([statistics](statistics.md#what-is-recorded-if-you-say-so)). Under them
are the two [goals](statistics.md#goals), *Books in a year* and *Minutes read a
day*, each off until set.

### Index and search

**Settings → Index and search** holds *Search inside PDFs and books*
([search](search.md#pdfs-and-books)), there while the search is on, and, under
*If the search misses a note*, the two ways of reading the notes again:

- **Re-index now** reads the notes from the disk into the index there is. It is
  the one to try first.
- **Rebuild the index** deletes the library's index file and reads every note
  into a fresh one: the repair for an index a full disk or an interrupted
  update left unreadable, which a re-index over the same file could not fix.
  The library itself is untouched: it stays on the list, with what was open in
  it, its settings and its sync.

### Import, convert, export

**Settings → Import, convert, export** has three sections. **Import** brings
notes in: *Import Notion export* and *Import a folder* (see
[organization](organization.md#importing-a-folder)). **Convert** starts a
conversion:

- **Convert…** converts the note on screen: it asks the format and where the
  file goes, as the note's ⋮ menu does. The row names the note; with none on
  screen it stays in its place, greyed, and says to open a note first.
- **Convert library…** converts the whole library, as the palette's
  *Convert library…* does: one file a note, one book, one PDF or
  one zip.
- **Convert a book…** and **Convert a web page…** ask for a file outside the
  library. One in it is converted from its row menu in the tree
  (**Convert…**), as a folder is.

Searching *export* — or *markdown*, *epub*, *pdf*, *html*, or what the entry
was called in your language — still finds these rows: the conversion took the
place of the exports.

**Export** holds what a PDF is made on, the same for every library:

- **PDF paper**: the sheet a PDF export is printed on: A0, A1, A2, A3,
  **A4** (the default), A5, Letter, Legal or Tabloid. A note prints on it
  standing up; a kanban board on its side when its columns fit one row
  of it. A slides note keeps its own 16:9 sheets. The HTML export's page
  asks a printer for the same paper.

### Editor

**Settings → Editor** is in five sections, and says beside each
heading where its settings are kept. **Editor look** stays on this device:
the toolbar, the two editors, the text size, the source editor's font, the
readable line length and the column width, the line numbers, typewriter mode,
converting HTML on paste and, on a phone or a tablet, the keyboard on opening
a note. **Writing** (indent width, smart typography, nested checkboxes, the
properties panel), **Links** (previews, the format, what a move does to them)
and **Markdown tidying** (on close, and its rules) belong to the library and
are the same on every device that opens it, with or without a sync.
**Spelling** has one of each: the switch is this device's, the dictionaries
are the library's.

### Catalogs

**Settings → Catalogs** lists the library's OPDS catalogs, with
**Add catalog** under them; tapping one, or its ⋮ menu's **Edit**, changes
it, and **Remove** takes it away. Above them, **Download folder** shows where
the books go (the default name, in the language of the app, until the first
download names it) and picks another folder of the library, as the other
folder settings do; it is in the settings search too. It works with
[Books](shelf.md) hidden too; the list lives in
`settings.json` (`catalogs`, an object keyed by each catalog's id, with its
name, address and user) and travels with the library, while the password and
a trusted certificate stay on the device. It follows the **Catalogs** switch
in [Features](features.md): off, the area is not listed.

### Navigation

**Settings → Navigation** is one list of the places, each in it once, under
where it ends up on a phone:

- **In the bar** — the places of the [bottom bar](platforms.md#the-phones-bar),
  four at most and one at least; the count is at the title's right (*4 of 4*).
- **Under More** — the tiles of the bar's **More** sheet, Settings among them.
- **Hidden** — in neither. A hidden place is still in the command palette.

On a computer or a tablet the rail, the column on the left, shows all but the
hidden ones, in the order of the list; it keeps Settings at its foot, under the
trash, and the library, **New** and the trash are on it whatever the list says.
(A quick note that an earlier version left in the bar but off the rail stays so
until you move it.)

Drag a row by its handle, within a section or from one to another. The **⋮** at
its end has the same moves without a drag: *Move to the bar*, *Move under
More*, *Hide*, *Move up* and *Move down*, the ones that cannot be made greyed
with the reason under them. Dropping a fifth place in the bar is refused — the
row goes back, and a message says to take one out first — and so is taking the
last one out. Search cannot stand in the bar (the magnifier on every place is
its way in there), and neither can Settings, which has a lock: it can be moved
about under More, never hidden. Hiding a place of the bar, or moving it under
More, leaves the bar with one less: no other place takes its room by itself.

Over the list, a phone shows the bar it makes, and a wide window has the rail
beside it. The list is the same on every device, since the choice is the
library's: a desktop can arrange the bar of the phone. **Only on this device**
keeps an arrangement of its own here, and **This library** goes back to the
shared one.

**A place is missing from my phone: where is it?** Look for it in the list. In
**Under More**, it is behind the bar's **More**; in **Hidden**, drag it out, or
use *Move to the bar* or *Move under More* in its **⋮**; in the group at the
end, *Off in this library*, its feature is switched off, and **Features ›** goes
to the switch. A place hidden from the rail of a computer (below) is hidden on
the phones that share the library too.

They start in this order: Home, Notes, Todo and Journal in the bar;
[Books](shelf.md), Study, [Projects](projects.md), [Statistics](statistics.md) and Settings under More; Search and Quick note
hidden: the [search box](search.md#one-search) in the title bar and **New** are
the way to them (Search is also `Ctrl+Shift+F`, Quick note `Ctrl+8`). Until you
choose, the bar is the first four places of the order that are shown. An
arrangement you saved keeps what you chose; a destination it does not know yet
takes the default and shows after the one that comes before it here.

A destination whose feature is switched off in [Features](features.md) is not
in the three sections: it stands apart at the end, greyed, under *Off in this
library*, with **Features ›** at its right. Nothing is written for it, so
turning the feature on restores what you had.

On a wide window the rail's own menu — a right click, or a long press, on a
place — has **Hide from the rail**, which is the same as *Hide* here (in this
device's arrangement when it has one, else the library's): the place on screen
gives way, and the row is greyed, saying why, when the place cannot be hidden
([platforms](platforms.md#destinations)).

The places mean different things on a wide window: Notes, Search (and the tag
tree behind it), [Study](flashcards.md#study-the-decks) and
[Projects](projects.md#the-place) are **sidebar
views** — they swap what the left panel shows while the open notes and the
right panel stay — and Home, Todo, the Journal, Books and Statistics are **content
destinations**, opening as a pinned tab in the focused pane; each has the left
column that suits it — Todo its task views, the Journal its month and its latest
entries, Books the read states and the catalogs, Home and Statistics none —
([platforms](platforms.md#destinations)).

A hidden destination is still in the command palette (*Go to: …*) and
keeps its key. On a phone it opens as a page, with a back arrow to where you
were; on the desktop the rail simply has nothing selected — except for the
search column with Search off the rail, which marks the place it covers, and
whose ✕ gives the left column back to it.

**Opens on** picks the destination the app opens on: where a library
opens, and where the app comes back to after a restart. Any destination
shown can be it but Settings and the quick note (a note, not a place);
without a choice it is Notes. Hiding it makes the app open on Notes
again — or, with Notes hidden too, on the first destination shown — and
the row says which; showing it again brings the choice back. Something
that names a destination of its own still wins: a widget, a
notification, a shared item, a reminder, the palette. The back arrow of
a hidden destination whose way back has been hidden since returns to it
too.

The layout belongs to the library and travels with it. **Only on this
device** detaches it: the device keeps its own copy, starting from what
it shows, and the library's is left as it was; back on **This library**,
the device drops its copy and follows the library again.

## Library settings (`LibraryConfig`)

These describe the library itself, and travel with it (and with the
sync) in `.niman/settings.json`.

| Key | Default | Meaning |
|-----|---------|---------|
| `trashEnabled` | true | Deletes move to `.trash/` (**Settings → Trash and history → Use the trash**, under the row that opens it); false = deleting is permanent |
| `trashAutoEmptyDays` | 0 (= never) | Days an item waits in `.trash/` before the library opening deletes it for good (1–3650; anything else reads as never) |
| `historyVersions` | 10 | Kept `.history/` versions per note (0–100, 0 = none) |
| `historyIntervalMinutes` | 5 | Least minutes between two versions kept while editing (1–60) |
| `quickNotePath` | null (= `Quick note.md` at root) | Quick-note target, library-relative |
| `listNoteFolder` | `Lists` | Where new list notes go |
| `templateFolder` | `Templates` | Where note templates live |
| `attachmentsFolder` | `assets` | Where copied-in images and voice clips live, under the library root (**Settings → Folders and paths**; under it, **Manage attachments** opens the [attachment manager](attachments.md)) |
| `annotationsFolder` | `Annotations` | Where a note annotating a PDF or a book is made, when the file has none yet (see [organization](organization.md)) |
| `captureFolder` | `Clippings` | Where a web page or a quote captured as a new note goes (**Settings → Folders and paths → Web captures folder**), whatever `newItemLocation` says; the capture can still pick another folder for one page. Its pictures go in `attachmentsFolder` (see [web capture](web-capture.md)) |
| `projectsFolder` | `Projects` | Where a new [project](projects.md#a-new-project) goes (**Settings → Folders and paths → Projects folder**); the form can pick another for one |
| `booksFolder` | none (= named by the first download) | Where books downloaded from a catalog go, one folder per author (**Settings → Catalogs → Download folder**, see [shelf](shelf.md#downloading)): the app's word for *Books* in its language the first time, kept from then on, and following the folder when it is renamed |
| `catalogs` | none | The library's OPDS catalogs, an object keyed by each catalog's id: `{"name", "url", "user"}`; the password and a trusted certificate stay on the device (see [shelf](shelf.md#catalogs)) |
| `highlightColour` | `yellow` | The colour a passage of a PDF or a book is highlighted in: the one last chosen (`yellow`, `green`, `blue`, `pink`; see [organization](organization.md)) |
| `linkType` | `wikilink` | What the link button inserts (`wikilink` or `markdown`) |
| `exportFolder` | `system` | Where an export's save dialog opens (**Settings → Folders and paths → Export folder**, #1286): `system` (wherever the system opens it) or `library` (this library's folder); see [export](export.md#where-it-lands) for what each platform's dialog takes |
| `linkUpdate` | `automatic` | What a rename or a move does to the links other notes hold to what moved (**Settings → Editor → Update links after rename or move**): `automatic` rewrites them, `ask` asks once per move how many notes would change and rewrites on a yes, `never` leaves them as written. History, reading positions, settings and the Home follow the move whichever it is (see [links](links.md)) |
| `weekStart` | `system` | The day every calendar starts the week on (**Settings → Look and reading → First day of the week**): `system` — the system's region's first day, not the app language's (on Linux `LC_ALL`, `LC_TIME`, `LANG`; on Windows the region settings' first day) — or `monday`, `saturday`, `sunday`, the same on every device of the library |
| `newItemLocation` | `openNoteFolder` | Where new notes and folders go (**Settings → Folders and paths → New notes and folders go to**): `libraryRoot`, or `openNoteFolder` — the folder of the note open at the time, the library root while none is open. One rule for a new note, a new folder, new slides, a voice note, the quick note's *create*, a note from a template, the note a dead link creates and a shared text file imported as a note; the Notes view's own *New* (the phone's **New** sheet, the rail's **New**: always the library root), the tree's *Create … here*, a link that names a path, the journal's folder, list notes (`listNoteFolder`) and web captures (`captureFolder`) do not ask it (see [organization](organization.md#where-new-notes-and-folders-go)). It replaced `missingNoteLocation` (`currentFolder` reads as `openNoteFolder`), which is read when `newItemLocation` is absent and no longer written |
| `indentWidth` | 2 | Spaces per indent (2–8, clamped) |
| `newCardsPerDay` | 20 | New flashcards each deck shows per day (**Settings → Study → New cards per day**; 0 = none, up to 1000, clamped). **Reset all reviews…** there, under **Start over**, makes every card of every deck new again; no note changes |
| `suspendLeeches` | off | Whether a card marked difficult (graded Again eight times after being remembered) is also suspended (**Settings → Study → Suspend difficult cards**) |
| `tidyOnClose` | true | Tidy the Markdown of a note closed after an edit (**Settings → Editor → Tidy the Markdown on close**); notes over 4 MB are left as they are, and a `type: audio` note's clip document is never tidied |
| `deleteCarriesNotes` | true | Which answer the delete question emphasises when the file's own notes (annotations, an OCR sidecar) could go with it (#717): the last one given, so the usual choice is one Enter away. The notes are never taken without the question |
| `cascadeChecklist` | true | Ticking a checklist item ticks the tasks nested under it (**Settings → Editor → Tick nested checkboxes**); clearing a parent leaves its children as they are |
| `smartTypography` | false | Whether typing sets quotes, dashes and ellipses typographically (**Settings → Editor → Smart typography**, #1469; see [editing](editing.md#smart-typography)) |
| `searchBooks` | false | Whether the text of the library's PDFs and EPUBs is searched (**Settings → Index and search → Search inside PDFs and books**, #1510): read in the background into a file of its own on each device, deleted when this goes off; the switch syncs, the reading does not. See [search](search.md#pdfs-and-books) |
| `linkPreview` | true | Whether hovering a link previews the note it points at (**Settings → Editor → Preview links**): a card at the pointer in the read view, with Ctrl (⌘) held in the editor, and a sheet from a long press on a touch screen (see [links](links.md#preview-a-link)) |
| `frontmatterPanel` | true | Whether a note's frontmatter is drawn as the properties panel above it (**Settings → Editor → Properties panel**): closed until it is opened, scrolled off with the note's first lines. Off, a note is its own text everywhere (see [frontmatter](organization.md)) |
| `frontmatterPanelInSource` | true | Whether the properties panel stands over the note in source mode too, where the block it draws is on screen as text (**Settings → Editor → Properties panel in source mode**). Greyed out while the panel itself is off |
| `lintRulesOff` | [] | The #72 rules on by default turned off, by id (`tight-lists`, `task-marker`, `list-spacing`, `closing-fence`, `fence-language`, `join-wrapped-items`, `join-paragraph-lines`, `split-paragraph-lines`), chosen in **Settings → Editor → Markdown rules**; a rule added in a later build runs, or not, as it ships |
| `lintRulesOn` | [] | The #72 rules off by default turned on, by id (`hard-breaks-as-paragraphs`), chosen in the same place |
| `spellDictionaries` | [] (= locale default) | Spellcheck dictionaries, selection order: hunspell's on Linux, the system's languages (`it-IT`) on Windows, macOS and iOS. They are also the languages whose [other forms of a word](search.md#the-languages-of-the-forms) Search finds |
| `reminderShowTokens` | false | Keep `+`/`@`/`#` markers in reminder notifications |
| `activity` | none (= never asked) | What the library records for its [statistics](statistics.md), and the day each thing was first turned on: `{"reading": {"on": true, "since": "2026-12-23"}, "study": …, "words": …}` |
| `activityGoals` | none (= no goal) | The library's [goals](statistics.md#goals), each absent until set: `{"books": 20, "minutes": 30}` |
| `journalFolder` | `Journal` | Where the [journal](journal.md)'s entries go (empty = the root) |
| `journalEntryName` | `YYYY/MM/YYYY-MM-DD` | An entry's name: `YYYY` `MM` `M` `DD` `D`, `/` for a folder, `'quoted'` text |
| `journalTemplate` | none (= a heading with the date) | The template an entry is made from, library-relative |
| `journalDayStart` | 0 | The hour a new day begins (0–6): at 4, until four in the morning is still yesterday |
| `journalCalendarNewTab` | false | Whether an entry opened from the calendar gets a tab of its own instead of taking the open note's place (**Settings → Journal and calendar → Calendar → Open entries in a new tab**); a phone has no tabs, so it changes nothing there (see [journal](journal.md#which-tab-an-entry-opens-in)) |
| `journalClockTimes` | false | Read an event's time as a clock (`09:00–12:00`, in the device's zone) rather than as `calendar.txt` writes it (`9-12`); the file is never touched by it (**Settings → Journal and calendar → Calendar → Event times**) |
| `features` | none (= every feature on) | The switches that are off, by id: `{"todo": false}` (**Settings → Features**); an absent id reads as on, so a feature a later build adds is born on, and an id this build does not know is kept. Written only once a switch has been flipped (see [features](features.md)) |
| `savedSearches` | [] (key absent) | The searches saved in Search (#1462), in the order they are listed: `[{"query": "#work in:Projects", "name": "Work"}]`, the `name` optional. The query is the text of the search box. An entry may be written as the bare query text; an entry this build cannot read (no query) is dropped, and the keys of an entry it does not know are kept. Written only once there is one (see [search](search.md#recent-and-saved-searches)) |
| `renameRecipes` | [] (key absent) | The recipes of [rename rules](organization.md#renaming-many-files-by-rules) you saved: `[{"name": "Minutes", "rules": [{"rule": "clean"}, …]}]`. One with a rule this build does not know is not offered, and is kept as it is |
| `featuresReviewed` | false | Whether the Features introduction has been through its screen: written when the screen is left, never when it opens, and synced with the library |
| `navigation` | none (= every destination, in the shipped order) | The bar's and the rail's order, hidden destinations and start (**Settings → Navigation**): `{"order": [names], "hidden": [names], "start": name, "bar": [names]}`, where `order` is the sections one after the other, `hidden` the third of them, and `bar` (**In the bar**) is absent for the first four places in the order, with the names, as shipped, `home`, `files`, `todo`, `journal`, `shelf`, `study`, `search`, `quicknote` and `settings`, where `search` and `quicknote` start hidden and `start` (**Opens on**) is absent for Notes (`files`); a destination a later build adds goes in after its default neighbour, shown, and a name this build does not know is kept |

## Library settings kept on this device

Per library, but in the app's own storage rather than the folder: what
suits a desktop's wide window does not suit a phone. The first time a
library is opened by a version with this split, the device takes these
values from `settings.json`; after that, it keeps its own, and they
leave the file at its next write.

| Key | Default | Meaning |
|-----|---------|---------|
| `editorKind` | `source` | `source` or `wysiwyg` |
| `enabledEditors` | both | Which editors the settings screen offers (never none) |
| `treeSort` | `nameAsc` | Tree order and the way (`nameAsc`, `nameDesc`, `modifiedAsc`, `modifiedDesc`, `createdAsc`, `createdDesc`, `sizeAsc`, `sizeDesc`). Names order without regard to case or accents, and numbers by value: `note 2` before `note 10`, `apple` before `Zebra`, `Émile` among the e's |
| `recentSearches` | [] (key absent) | The last 20 searches meant on this device (#1462), newest first, as the text of the box: never in the library file (see [search](search.md#recent-and-saved-searches)) |
| `todoCollapsedSections` | `{done}` | The todo list's sections folded on this device, by section id (#1003): Done starts folded, and an empty set leaves every section open |
| `treeView` | `list` | How the Notes pane shows a folder: `list` (the tree) or `grid` |
| `attachmentsView` | `list` | How the [attachment manager](attachments.md) shows the files: `list` or `grid` |
| `treeBoxes` | false | A check box at the end of every row of the Notes list, on a desktop (**Settings → Look and reading → Checkboxes always visible**, #1549); kept on the device, and not offered on a phone or a tablet, which have the selection (see [organization](organization.md#the-tree)) |
| `pinnedCollapsed` | false | Tree's pinned section rolled up |
| `lineNumbers` | true | Editor row-number column |
| `readableLineLength` | true | Keep a note's text in a centred column |
| `noteColumnWidth` | 700 | That column's text width, px (490–1400, clamped); Settings shows it as a share of 700 px (70%–200%) |
| `typewriter` | false | Keep the line being written in the middle of the editor |
| `editorAutofocus` | false | Raise the keyboard on note open |
| `editorToolbar` | "" (= shipped) | Arranged toolbar layout |
| `convertHtmlOnPaste` | false | Whether a plain paste whose clipboard carries a web page's HTML goes in as Markdown (**Settings → Editor → Convert HTML on paste**, #1397); `Ctrl/⌘+Shift+V` then pastes the plain text (see [web capture](web-capture.md#convert-html-on-paste)) |
| `findOptions` | "" (none on) | The note find bar's options that are on, comma separated: `case`, `regex`, `word`, `preserve` (#1394); flipped on the bar itself |
| `uiTextScale` | 1.0 | Interface text size (0.8–1.8) |
| `noteTextScale` | 1.0 | Note text size, editor + preview (0.8–1.8); the list and quote columns, the spacing, the bullets, checkboxes and numbers grow with it; also set by the zoom keys (`Ctrl+=`, `Ctrl+-`, `Ctrl+0`) and commands, in steps of 0.1 |
| `sourceFont` | `monospace` | The source pane's face (**Settings → Editor → Source editor font**): `monospace`, `sansSerif` or `serif`; the preview and `live` keep the note's own face |
| `treeWidth` | 340 | Tree pane width, px (200–600) |
| `dockWidth` | 280 | Side panel width, px (200–600); drag its left edge |
| `spellCheck` | true | Underline misspelled words (**Settings → Editor → Check spelling**); the dictionaries it checks with travel with the library (`spellDictionaries`) |
| `epubTheme` | none (= the app's) | The theme the EPUB books wear: a theme id, a shipped one or `custom:…` |
| `epubBrightness` | none (= the app's) | The books' brightness: `system`, `day` or `night` |
| `epubFont` | `literata` | The books' face: `literata`, `serif`, `sans` or `mono` |
| `epubProgress` | `chapter` | What the books' progress line shows: `chapter`, `book` or `time` (the time left); also set by a tap on the line |
| `epubTextScale` | 1.0 | The books' text size (0.8–2.5, wider than the note's); also set by a pinch over a book and, with a book on screen, by the zoom keys and commands |
| `epubWeight` | 400 | The thickness of the books' text (300–700), with Literata only (**Aa** sheet) |
| `epubLetterSpacing` | 0 | The space added between letters (0–0.1 of the text's size) (**Aa** sheet) |
| `epubWordSpacing` | 0 | The space added between words (0–0.5 of the text's size) (**Aa** sheet) |
| `epubLineSpacing` | 1.5 | The books' line spacing (1.2–2.2) (**Aa** sheet) |
| `epubParagraphSpacing` | 1 | The space between paragraphs, in lines (0–2) (**Aa** sheet) |
| `epubIndent` | 0 | The indent of a paragraph's first line (0–3 of the text's size) (**Aa** sheet) |
| `epubMargin` | 16 | The books' margins, px (16–96): at the sides, and above and below a page (**Aa** sheet) |
| `epubColumnWidth` | none (= the notes') | The width of the books' column of text, px (**Aa** sheet) |
| `epubJustify` | false | Whether the books' text is justified (**Aa** sheet) |
| `epubHyphenate` | false | Whether words are divided at the end of a line, by the rules of the book's language (**Aa** sheet) |
| `epubPages` | false | Whether books are turned a page at a time instead of scrolled (**Aa** sheet) |
| `epubTwoPages` | true | Whether two pages are side by side where there is room, for a book turned a page at a time (**Aa** sheet) |
| `epubShowClock` | false | Full screen shows the time of day over the book, in a small line at the top, where the status bar was (**Settings → Look and reading**, or the **Aa** sheet while reading, #1414) |
| `epubShowBattery` | false | Full screen shows the battery level beside the clock, on its own switch; a device without a battery, or one that cannot read it, shows none |
| `comicTheme` | none (= the app's) | The theme the comics wear (#1420): a theme id, a shipped one or `custom:…` |
| `comicBrightness` | none (= the app's) | The comics' brightness: `system`, `day` or `night` |
| `comicMode` | `pages` | How the comics are read: `pages` (one at a time) or `stream` (a continuous vertical strip) |
| `comicAxis` | `horizontal` | How the pages turn: `horizontal` or `vertical` |
| `comicDirection` | `leftToRight` | Which way they turn sideways: `leftToRight` or `rightToLeft` |
| `comicSpreads` | `wide` | Two pages side by side: `never`, `wide` (on a window wider than tall) or `always` |
| `comicCoverAlone` | true | The cover stands alone, so the pairs start on page 2 |
| `comicWidth` | `automatic` | How wide the pages are in the continuous stream: `automatic` (the notes' column), a number of pixels, or `window` |
| `comicShowClock` | false | Full screen shows the time of day over the comic |
| `comicShowBattery` | false | Full screen shows the battery level beside the clock |
| `deviceNavigation` | none (= the library's `navigation`) | This device's own navigation, same shape as `navigation`, set by **Only on this device**; while there, it wins |
| `deviceHome` | none (= the library's Home) | This device's own Home, the object `.niman/home.json` would hold, the phone's sizes with it, set by **Only on this device**; while there, it wins |

The six folder keys — `listNoteFolder`, `templateFolder`,
`attachmentsFolder`, `annotationsFolder`, `captureFolder`, `projectsFolder` — are paths
under the library root, created the first time something is written there: the
page says so once, over the rows, and a folder that is not there yet is not
marked. One that cannot be used is, with a warning on its row: a file has its
name, or it cannot be read. Their picker lists the folders
the library actually holds, so a default naming one it has never had
(`assets`, until an image or a voice clip is copied in) starts out
unselected: *New folder* then builds it at the library root, and only
nests it inside a folder you selected yourself.

A missing, unreadable, or malformed file reads as defaults — it never
takes the app down. Writes are atomic (temp file + rename).

## App settings (on device)

The app's own settings are the same for every library of the device.

### General

**Settings → General** holds the app's language, *Close to the tray* on Linux
and Windows (default on: the window's × hides Niman and leaves it running),
[*Keep Niman open*](platforms.md#android) on Android (default off), and the
[updates](#updates), under a line that says the version installed.

### Help and info

**Settings → Help and info** has two sections. **Help** holds:

- **Commands**: a page of its own, the palette's reference, with each
  command's keys and what it needs to show (see [shortcuts](shortcuts.md)).
- **Markdown cheatsheet**: every construct Niman reads, written and shown (see
  [editing](editing.md#markdown-support)); from here its examples are copied,
  since no note is open to insert them in.
- **What Niman can do**, which reopens the welcome deck (#266) read-only, and
  **Take the tour**, the guided tour: resumed where it was left, or started
  over once finished.
- **Changelog**: the full list of shipped versions, newest first. Each entry's
  bullets are Markdown, and their bold, code and links read as they would in a
  note. The same changelog appears as a dialog on the first launch after an
  update, listing only what is new since the version you last saw. Until
  [projects](projects.md) are declared stable, that dialog opens with a notice
  that how they work may still change.
- **Version**: the version installed.

**Diagnostics** holds the debug log switch (default on) and **Export debug
log**. A test (beta) build lists one more row, *Text input probe*: a tool of
the developers, in English only, that shows what a keyboard sends.

An exported debug log starts by naming what it came from: the version and
build number, the channel (release or test), the build mode and the commit
it was built from, the system and its cores, the device (Android: maker,
model and Android version), and every screen's size, density and refresh
rate. A log handed over for a bug or a slow screen is then comparable with
the next one, and a frame time can be read against the screen's own
budget — 16.7 ms at 60 Hz, 8.3 ms at 120. The log also says, at every start,
how long the app took to show its first screen and, on Android, why the system
closed it the times before, and how long each place, note, sheet, dialog, menu
and page took to show.

### Elsewhere

Brightness (day / night / system) and the theme the app wears are on
**Themes** (below); the last opened
library, the keyboard shortcuts and the formatting keys and the commands
pinned in the palette are the app's too.

### Themes

The app's colors have their own area: **Settings → Themes**. Brightness —
day, night, or whatever the device says — is its first row, and under it
sit the themes, each with its colors in front of you: the palettes Niman
ships (System, Niman, Catppuccin, Solarized, Gruvbox, Sepia) and the
themes of your own.

Making one, editing its colors, renaming it, deleting it, exporting it
into a `.json` file and importing one back are all there. The whole story
is in [themes.md](themes.md); the themes do not live in the library — they
are the installation's, so a copied folder does not carry them.

### Dictionaries

**Settings → Dictionaries** holds the dictionaries that meanings are looked
up in, one per language, downloaded to the device and read there: a
look-up never goes online (#1382). The personal dictionary, the words you
teach the spell checker, stays under Spelling in the editor's settings.
The packs are the installation's, not the library's: they live in the app's
data folder (`dictionary/`), do not sync and are not notes, and a copied
library does not carry them.

- **Installed** lists a row per dictionary: the language's own name, where
  the words come from (Wiktionary), the language its definitions are
  written in, its licence and its size on disk, and a delete button that
  asks first. A dictionary this version of Niman cannot read (a format it
  does not know, a file missing) says why on its row, and can be deleted
  all the same. Deleting closes the dictionary first; if the system will
  not let a file go, the page says so and the dictionary stays as it was.
- **Download a dictionary** lists the dictionaries that are not installed,
  with a search over the languages' names (in themselves and in English).
  A row says the language its definitions are in and its size before you
  download. Croatian, Serbian and Bosnian share one Serbo-Croatian
  dictionary, as Wiktionary does, and the row says so. While none is on
  offer — as before the first dictionaries are published — one line says
  so, and nothing else changes.
- A download shows its progress with a cancel button, then *Unpacking* and
  the index's progress, in the row where it started: it moves up among the
  installed dictionaries and stays there. It goes on when you leave the
  page, and one a lost connection cut off resumes where it stopped. A
  dictionary is installed only when all of it is: the download is checked
  by its size and its SHA-256, and unpacked into place in one step, so an
  interrupted install leaves nothing that looks like a dictionary.
- The index of a dictionary is built once, when it is downloaded, and sits
  beside its files; if it is deleted, it is built again by itself.
- Below the lists, a note says how a PDF's language is chosen: a PDF does
  not say what language it is in, so the library's first spelling language
  is used until you change it in the look-up panel, and the choice is kept
  for that file; and the notice that the texts are Wiktionary's,
  CC BY-SA 4.0 and GFDL, extracted with wiktextract.

### Sync

**Settings → Sync** holds the open library's sync destination: folder
address, user, the password (in the device keychain), what the server
can do, when to sync (automatically, how often to check the server,
Wi-Fi only on phones), and Disconnect. It is per library *and* per device — not in
`settings.json`, so a copied folder never starts syncing into the
original's server. See [sync.md](sync.md).

### Updates

On a computer — Linux, Windows, macOS — Niman does not look for new
versions and does not offer them (#1270). The **Updates** section of
**Settings → General** holds one row,
**Release page**, which opens the latest release on GitHub in the browser:
download the new version there and install it as you installed this one.
A desktop install takes too many shapes (an AppImage run from anywhere, a
tarball, a package, a setup, a disk image) for the app to replace the one
that runs.

On iOS it holds one line, and it only says that the App Store
keeps Niman up to date: there is nothing to check or download.

On Android, `Automatic updates` (default off) checks GitHub Releases
shortly after launch and then every 6 hours, quietly: a failure (offline,
no network) is a skipped check, never an error dialog. When a newer release
is found, a banner offers the download: the `.apk` goes into the app's own
folder and the system installer opens, where you confirm. The first time,
Android has to let Niman install apps: the app explains it and opens the
**Install unknown apps** page; turn on *Allow from this source*, come back,
and the install goes on — without downloading again (#900). If the
installer cannot be opened, the message offers the release page instead. A
downloaded APK is cleared at the next launch.

`Check for updates` runs the same check on demand, and only checks: it
says in the card at the top of the section whether a newer release is out,
and when one is, the card's **Download** turns on. Nothing is fetched until you press it. It works even
with automatic updates off, and an update the automatic check already
found is ready to download when you open the page.

While an update downloads, the banner and the card show how
far it got, with a bar; **Cancel** there stops it and leaves nothing behind, and a
second Download is not started over one already running. **Later** puts the
banner away for this run.

A test (beta) build has no updates of its own, on any platform: the
section says so, and the next one is installed by hand.
