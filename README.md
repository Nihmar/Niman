# Niman

<img src="assets/branding/app_icon.png" alt="Niman app icon" width="140" align="right">

**Niman Is More (than) A Notebook.**

Write, plan, read and study in one place, on Android, Linux, Windows and
macOS, where your notes are just files. One note = one `.md` file on disk,
organized in folders however you like. The app's database is only a
rebuildable index — your files are always the source of truth. No lock-in, no proprietary format.

> **Status:** the project is under active development.

## Screenshots

From the app itself, in English, on a library of sample notes: a phone
(Android) and the Linux desktop.

**Android** — device captures:

<p>
  <img src="docs/images/android-files.jpg" alt="The files view: pinned notes, folders and the notes beside them" width="150">
  <img src="docs/images/android-editor-live.jpg" alt="Editing a note in live: headings, bold text and typeset maths" width="150">
  <img src="docs/images/android-preview.jpg" alt="The read view of the same note" width="150">
  <img src="docs/images/android-search.jpg" alt="Searching a library, with the match in its excerpt" width="150">
  <img src="docs/images/android-settings.jpg" alt="Settings" width="150">
  <img src="docs/images/android-widget.jpg" alt="The home-screen notes widget" width="150">
</p>

**Desktop (Linux)** — window captures:

<p>
  <img src="docs/images/desktop-panes.jpg" alt="Three panes open: a journal entry in source and in live, and a note beside them" width="300">
  <img src="docs/images/desktop-editor-live.jpg" alt="Editing a note in live, with line numbers and the outline pane" width="300">
  <img src="docs/images/desktop-read-view.jpg" alt="The read view of the same note, with the outline pane" width="300">
  <img src="docs/images/desktop-journal.jpg" alt="A journal entry, with the calendar and the recent days beside it" width="300">
  <img src="docs/images/desktop-settings.jpg" alt="Settings: the app's own sections and the library's" width="300">
</p>

## Documentation

Full guides live in [`docs/`](docs/):

- **Start here:** [getting started](docs/user/getting-started.md).
- **Your notes are files:** [organization](docs/user/organization.md),
  [attachments](docs/user/attachments.md), [search](docs/user/search.md),
  [export](docs/user/export.md), [sync](docs/user/sync.md).
- **Writing:** [editing](docs/user/editing.md), [links](docs/user/links.md),
  [templates](docs/user/templates.md), [web capture](docs/user/web-capture.md).
- **Notes of other kinds:** [list notes](docs/user/lists.md),
  [kanban](docs/user/kanban.md), [flashcards](docs/user/flashcards.md),
  [slide notes](docs/user/slides.md).
- **Something big:** [projects](docs/user/projects.md),
  [whiteboards](docs/user/whiteboard.md),
  [the view block](docs/user/view-block.md).
- **Reading and studying:** [books](docs/user/shelf.md),
  [text recognition](docs/user/text-recognition.md).
- **Your days:** [home](docs/user/home.md),
  [tasks & reminders](docs/user/tasks.md), [journal](docs/user/journal.md),
  [statistics](docs/user/statistics.md),
  [home-screen widgets](docs/user/widgets.md).
- **Setting it up:** [features](docs/user/features.md),
  [settings](docs/user/settings.md), [themes](docs/user/themes.md),
  [shortcuts](docs/user/shortcuts.md),
  [platform notes](docs/user/platforms.md).
- **Contributor:** [architecture](docs/dev/architecture.md),
  [building](docs/dev/building.md), [conventions](docs/dev/conventions.md),
  [memory](docs/dev/memory.md), [the documentation site](docs/dev/site.md),
  [releasing](docs/dev/releasing.md), and the design records under
  [`docs/records/`](docs/records/) — the unified Markdown surface, read/live
  parity and huge notes, the workspace (open notes and tabs), the EPUB
  reader, annotations, the note history, WebDAV sync and transcription.

## What you get today

### Your notes are files

- A **library** is just a folder. Its settings live inside it as
  `.niman/settings.json` — copy the folder to another machine and
  everything travels with it.
- Each library is independent: its own editor preferences, trash policy,
  template folder, journal, tree sort order, and so on.
- Open multiple libraries from a remembered list; switch anytime, and
  **forget** one from its row's menu without touching its files.
- **Search** across titles, body and tags, powered by SQLite FTS5: words and
  their other forms, `key = value` fields and `#tag`, in one box. Designed to
  stay fast at scale — the target is 1,000,000 notes. See
  [search](docs/user/search.md).
- **Frontmatter:** any YAML key is indexed and searchable. Known fields
  include `title`, `tags`, `date`, `pinned`, `aliases`.
- **Tags:** in frontmatter or inline `#tags` — both searchable.
- **History:** local `.history/` keeps past versions of each note; browse
  them, compare with the current text and restore from the note's menu.
- **Trash:** soft delete to `.trash/`, or hard delete — your choice per
  library — with an optional automatic empty.
- **Attachments:** every file that is not a note, with the notes that use it,
  the unused ones and the duplicates — see
  [attachments](docs/user/attachments.md).
- **A server of your own** ([server/](docs/user/server.md), new and still
  being tried out): end-to-end encrypted, changes in seconds, libraries, folders
  or notes shared with other people, live writing in one note, every version
  kept. One program or a Docker container.
- **Encryption on the device**: a library only Niman opens, with a password.
- **WebDAV sync** per library to Nextcloud, ownCloud, a NAS or any WebDAV
  folder, `http://` over a VPN included: automatic syncing after edits,
  on opening and every few minutes (Wi-Fi only if you like), an offline
  queue that retries by itself, a first sync that deletes nothing, remote
  deletions landing in the trash, and edits from two devices merged line
  by line when they are in different places.
- **Convert…** — one function, in the note's menu, the tree, the palette and
  Settings. A note becomes Markdown, a self-contained HTML page, a print-ready
  **PDF** or an **EPUB** book; several notes, a folder, the whole library or
  the rows you mark become **one file a note**, **one zip**, **one PDF**
  with a page of contents, or **one EPUB book** with a chapter per note, its cover and metadata from `index.md`, with
  the links between the notes rewritten to follow. The PDF is printed through
  the machine's own browser — Edge on Windows, a Chromium-family browser on
  Linux, the system WebView on Android — so its text stays selectable; where
  there is none, the app says so before it starts and draws the pages itself
  instead. A book (EPUB) or a saved web page becomes notes, in the same
  dialog; one progress with a **Stop**, and a report with **Retry** at the end.
- **Import a Notion export.** Notion's *Markdown & CSV* zip lands as a new
  folder of the library: the page ids off every file name, the links
  between pages rewritten to the names they now have, pictures and
  attachments kept. From *Settings → Import, convert, export →
  Import Notion export*,
  from sharing the zip to Niman on Android, or by dropping it on the
  desktop window.
- **Open an Obsidian vault.** Pick the vault folder as the library and
  Obsidian's own syntax reads as it stands — `[[wikilinks]]` and their
  aliases, `![[image.png]]` embeds, frontmatter and tags — with
  `.obsidian/` kept out of the tree.
- **Convert HTML into notes.** An `.html` file becomes a note, a book saved as
  HTML (Archive of Our Own first) becomes a note per chapter, and a folder's
  pages are converted with the rest — see
  [organization](docs/user/organization.md#converting-a-web-page-into-a-note).
- **Capture a web page** as a note, or a passage of one, with its pictures —
  see [web capture](docs/user/web-capture.md).
- **Share into Niman on Android** from any app's share menu: text lands
  at the end of the quick note (or waits for the choose/create screen
  when none is set), and a Markdown file — or a Notion export — is
  imported into the library and opened.

### Write the way you like

- **Markdown**, as CommonMark/GFM: tables, task lists, footnotes,
  strikethrough, `==highlight==`, callouts (`> [!note]`), fenced code
  blocks with syntax highlighting.
- **Math** with `$…$` and `$$…$$` (KaTeX).
- **Diagrams**: a `mermaid` fence is drawn as its diagram, in the read view
  and in live mode — flowcharts, sequence, class, state, ER, C4,
  requirement, Gantt, timeline, user journey, git graph, kanban, quadrant,
  XY, Sankey, block, packet, radar, treemap, architecture diagrams, pie
  charts and mind maps — by an engine of Niman's own in Dart, on every
  platform, and exported as SVG. A list turns into a mind map in one step.
  A **diagram builder** makes a pie, a flowchart or a sequence diagram from
  a form or on the drawing itself, reopens the ones already in a note —
  groups, colours, blocks and all — and a drawn diagram can be saved as an
  SVG, PNG or JPG.
- **One Markdown surface, three modes.** The source editor, the live
  (WYSIWYG) editor and the read view are one widget of Niman's own: the
  note on disk is the same text whichever you write in, and switching
  modes does not move the page.
- **Templates:** `{{placeholders}}` and filters, frontmatter directives,
  counters, includes and `{{ask}}`/`{{choice}}` prompts; the commands are
  coloured in the template folder.
- **Wikilinks** (`[[note]]`, `[[note|alias]]`, `[[note#heading]]`) and
  standard Markdown links — click to navigate, with a dialog to create a
  missing note. Links reach any file of the library, and can point at a
  page of a PDF or a chapter of a book.
- **Images** copied into the library on insert (no base64 blobs), and
  **voice notes** whose recordings stay plain audio files — a recording
  can be transcribed on the device, with nothing uploaded.
- **Spellcheck** on every platform (system/IME on Android, the system
  checker on Windows, macOS and iOS, hunspell on Linux) with a per-library
  personal dictionary.
- A **format panel** that takes the soft keyboard's place on a phone (a
  popover on the desktop), and an editor with find by regular expression,
  folding, Go to heading, line commands and an overview ruler — see
  [editing](docs/user/editing.md#the-format-panel).
- **Tidy the Markdown** in one action — list indentation, heading spacing,
  tight lists, a closed fence where the note forgot one — with each rule
  on or off per library, and the tidy run by itself when a note is closed
  if you want it.
- Find and replace, word count, heading outline and folding, **typewriter
  mode** on every platform, and **Zen mode** on the desktop.
- **Columns**: blocks side by side, written as Pandoc's fenced divs
  (`:::`), editable in live mode — see [editing](docs/user/editing.md#columns).
- The **command palette** and **remappable keyboard shortcuts**.

### A note can be more

A note's `type:` frontmatter key turns it into a view of its own; the file
stays plain Markdown.

- **List and shopping notes:** a checklist you tick, nest and drag, or a
  shopping list with a quantity per item — see [lists](docs/user/lists.md).
- **Kanban boards:** columns and cards kept as Markdown, edited by hand on a
  desktop and with *Move to…* on a phone, and exported as the board they
  are — see [kanban](docs/user/kanban.md).
- **Flashcard decks:** the table rows, `::` lines and `==cloze==` of a note
  are cards, studied with spaced repetition (SM-2) — see
  [flashcards](docs/user/flashcards.md).
- **Slide notes:** a note split by `---` into slides, presented full screen
  with speaker notes — see [slides](docs/user/slides.md).

### Take on something big

- **Projects:** a folder whose notes belong together — a novel, a course,
  research, a thesis, a piece of software, or a type of your own — with notes of
  its own kinds, each with fields you can change, and an overview. A novel has
  its scenes on a timeline and its manuscript — see
  [projects](docs/user/projects.md).
- **Whiteboards:** files of their own, not notes: a surface of notes, short
  texts and pictures in groups, joined by arrows, in the open
  [JSON Canvas](https://jsoncanvas.org) format Obsidian writes — see
  [whiteboards](docs/user/whiteboard.md).
- A **`view` block** in any note draws the notes a search finds, as a table, cards,
  a board or counts — see [the view block](docs/user/view-block.md).

### Read and study

- **Pictures, PDFs, EPUB books and comics** (`.cbz`, `.cbr`, `.cb7`,
  `.cbt`) open in the note pane on every platform, zoomed and paged where
  they need it; a comic reads page by page, sideways or downwards, in
  spreads, or as one continuous stream.
- **Books**, a place for the library's books with their covers, filters and
  details, and for the **OPDS catalogs** it browses and downloads from: a
  Calibre-Web, a Kavita, a Komga — see [books](docs/user/shelf.md).
- A **book, a comic or a PDF opens where you left it**; that place is kept in the
  library and syncs with it.
- **Annotate** a passage — or, in a comic, a page or an area of one — and it
  becomes a quoted section in a companion note, linked back to its place; the
  file marks where it was annotated.
- Books have a **look of their own** — theme, brightness, font and text
  size — apart from the notes, and on Android a book can be **read aloud**
  with the system's voice. Comics have a look of their own too.
- **Look up** a selected word in a book, a PDF, a scan or the editor: its
  meaning from a dictionary of the word's language, downloaded from
  *Settings → Dictionaries* and read on the device — see
  [organization](docs/user/organization.md#looking-up-a-word).
- **Text recognition (OCR):** the text of a scanned PDF or a picture, read on
  the device into a note beside it that search indexes — see
  [text recognition](docs/user/text-recognition.md).

### Keep track of your days

- A **Todo tab** over `todo.txt`, with priorities, due dates, projects,
  contexts and tags; the files are coloured as task lists in the editor.
- **Reminders** with `rem:YYYY-MM-DDTHH:MM`: exact alarms on Android that
  fire with the screen off or the app killed, and desktop timers with the
  tray kept open. The app warns about permission and battery settings
  that could block delivery.
- **Recurring tasks:** a `rec:` rule keeps a task coming back when it is
  ticked; see [tasks](docs/user/tasks.md#recurring-tasks).
- **Tasks and notes link both ways:** a task can link a note with `[[`, a
  note lists the tasks that link it, and a `todo` block draws the tasks it
  asks for; see [tasks](docs/user/tasks.md#links-to-notes).
- **Journal:** one note per day, made the first time you open that day,
  with a folder-, name- and template-pattern you set.
- **Calendar events**, recurring ones included, in the journal's calendar and
  the day's card — see [journal](docs/user/journal.md#the-days-events).
- A per-library **Home**: a page of tiles (today's journal entry, the tasks
  due, the notes you changed last) and the actions you set — see
  [home](docs/user/home.md).
- **Statistics** by week, month and year: what the library's own files tell,
  and, only if you say so, what is recorded as you write — see
  [statistics](docs/user/statistics.md).
- **Home-screen widgets** on Android: the todo list, a pinned note and the
  flashcards to study.

### The app around them

- **A welcome on the first run**, before anything is asked of you: what
  the app does, and one question — how much Markdown you know — that
  decides how your first library opens (live editor, or the Markdown
  source; change it whenever in Settings → Editor).
- **A guided tour** that points at the real controls, offered by the
  welcome and re-runnable from the command palette, ending in the
  [Markdown cheatsheet](docs/user/editing.md#markdown-support).
- A **Features** switchboard (Settings → Features) turns a library's
  features off, with nothing deleted — see
  [features](docs/user/features.md).
- **Tabs and split panes** on the desktop, an open-notes switcher on a
  phone, and a **tablet layout** with a labelled rail and the toolbar above
  the keyboard. The notes you had open, and where each was left, come back.
- A **side panel** with the note's outline, tags and history, and the
  **journal** calendar.
- **Themes:** brightness (day / night / system) and a palette: System (the
  device's own colours), Niman, Catppuccin, Solarized, Gruvbox or Sepia. Build a theme
  of your own, edit it colour by colour with the whole app wearing it as you
  move, and **export or import** one as a `.json` file to carry it to
  another installation.
- **Close to tray** with a tray menu, **one Niman per desktop session**,
  **drag and drop** of files and folders onto the window, and *Open file*
  for a Markdown file outside any library.
- **macOS and iOS in preview:** a Mac gets its own title bar, the menu bar's
  commands and a disk image in the release; an iPhone or an iPad keeps its
  libraries in the Files app — see [platform notes](docs/user/platforms.md).
- **Debug log:** exportable (last 5 000 lines in memory, mirrored to disk), it
  survives crashes, swipes, and reboots. Useful for diagnosing reminder
  delivery and other background behavior.

## What's coming

What is planned and what is in progress is tracked as GitHub issues — see
the [issue tracker](https://github.com/Nihmar/Niman/issues).

## Platforms

- **Android** (minSdk 30, Android 11), **Linux** (Wayland), **Windows**.
- **macOS** (14 and later) is in **preview**: a `.dmg` and a `.zip` come with
  each release. **iOS and iPadOS** (17 and later) run but are not released
  yet. See [platform notes](docs/user/platforms.md).

## Release

Releases are built by CI from version tags only.

### Cutting a release

1. Add the version's section to `CHANGELOG.md`, bump `version:` in
   `pubspec.yaml`, and raise the `+N` build number (Android's
   `versionCode`: an update that does not raise it is refused).
2. Commit those together.
3. Tag: `git tag v1.2.0` (must match `vX.Y.Z`, no suffixes).
4. Push: `git push origin v1.2.0`.

The workflow builds all platforms and publishes artifacts on the tag's
GitHub Release page.

### Artifacts

| Platform | Files |
|----------|-------|
| Android | `.apk` |
| Linux | `.tar.gz`, `.AppImage`, `.pkg.tar.zst` (Arch) |
| Windows | Inno Setup installer (`.exe`), portable `.zip` |
| macOS | `.dmg`, `.zip` (preview) |

iOS is built and tested by CI but not released.

### Signing

- **Android:** signed with the release key stored as Actions secrets
  (`ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`,
  `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`). Without them a build falls
  back to the debug key, which changes from run to run and makes Android
  refuse to update over the last install — do not ship a release that way.
- **Linux / Windows:** unsigned.
- **macOS:** signed ad hoc (no Developer ID yet): Gatekeeper asks for
  *Open Anyway* on the first launch.

### Building locally

```
./scripts/niman.sh apk beta     # Android testing flavor (the default)
./scripts/niman.sh linux beta   # Linux testing bundle
./scripts/niman.sh apk          # official Android APK
scripts\niman.bat windows beta  # Windows testing build (on a Windows host)
```

Every build has a **beta** (testing) flavor that installs beside the
official app, with its own application ID or support folder. It is the
default for a local build; the official artifacts are built only when
asked. See [building](docs/dev/building.md).

## Architecture

- **Framework:** Flutter + Dart with `very_good_analysis`.
- **State:** Riverpod.
- **Editor and preview:** one Markdown surface of Niman's own
  (`lib/src/markdown/`) in three modes — source, live (WYSIWYG) and read —
  over the `markdown` package's parser, with its own incremental tokenizer,
  `katex_dart` for math and `highlight` for code.
- **Index:** `drift` (SQLite + FTS5), one database per library.
- **Credentials:** `flutter_secure_storage` (the WebDAV password, and
  whatever secrets a feature needs).
- **Testing:** `flutter_test` + `integration_test`.
- **CI:** GitHub Actions — `check.yml` (the checks) runs on every pull request,
  `mac-suite.yml` runs the whole suite on a Mac, in three parts,
  on every pull request, `site.yml` builds the documentation site on every pull
  request, `pages.yml` publishes it from `main`; only `release.yml` is
  triggered by version tags.

### Key packages

| Package | Role |
|---------|------|
| [`markdown`](https://pub.dev/packages/markdown) | CommonMark/GFM parser the surface walks |
| [`katex`](https://pub.dev/packages/katex) / [`katex_dart`](https://pub.dev/packages/katex_dart) | Math rendering |
| [`highlight`](https://pub.dev/packages/highlight) | Code syntax highlighting |
| [`drift`](https://pub.dev/packages/drift) | SQLite index + FTS5 search |
| [`flutter_riverpod`](https://pub.dev/packages/flutter_riverpod) | State management |
| [`file_picker`](https://pub.dev/packages/file_picker) | Library/image picker |
| [`pdfrx`](https://pub.dev/packages/pdfrx) | PDF rendering |
| [`home_widget`](https://pub.dev/packages/home_widget) | Android home-screen widgets |
| [`flutter_local_notifications`](https://pub.dev/packages/flutter_local_notifications) | Task reminders |
| [`whisper_ggml`](https://pub.dev/packages/whisper_ggml) | On-device speech-to-text for audio notes |
| [`flutter_secure_storage`](https://pub.dev/packages/flutter_secure_storage) | Credentials + secrets |

## Contributing

Niman is open source and contributions are welcome — the work is tracked in the
[issue tracker](https://github.com/Nihmar/Niman/issues).
[CONTRIBUTING.md](CONTRIBUTING.md) carries what a change needs: the setup on each
platform, the checks it has to pass (`./scripts/niman.sh check`, the formatting
gate, `flutter analyze --fatal-infos`, the integration suite), how a change is
proposed (one logical change per commit, a pull request per issue), and the
platform-parity expectation that Android, Linux, Windows, macOS and iOS ship a
capability in the same round. It points at the full rules in [`AGENTS.md`](AGENTS.md) and
[`docs/dev/conventions.md`](docs/dev/conventions.md), and
[building](docs/dev/building.md) has the flavours, the scripts and the artifacts.

## Acknowledgments

- [Markor](https://github.com/gsantner/markor) — the offline Markdown editor
  for Android that keeps notes as ordinary files. A reference both for what
  a notes app owes its user (no lock-in, no database between them and their
  text) and for its visual design.
- Obsidian — a behavioral reference. Niman uses its own vocabulary (the
  root folder is the **Library**) and none of its code.

## License

Niman is open source under the [MIT license](LICENSE): use it, read it, change
it and ship it, with the copyright notice and the permission notice kept.
