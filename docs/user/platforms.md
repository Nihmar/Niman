# Platform notes

Supported today: **Android** (minSdk 30, Android 11), **Linux** (Wayland),
**Windows**, and **macOS** (14 and later) in **preview** — see
[macOS](#macos) for what it still lacks. **iOS and iPadOS** (17 and later)
run but are not released yet — see [iOS](#ios).
New tests must be portable too (see [conventions](../dev/conventions.md)).

Convert is one feature on every platform: Markdown, HTML, PDF and EPUB
are in its dialog, note and folder alike. EPUB is platform-neutral
Dart — no engine, no WebView — so a book is built the same way
everywhere; PDF goes through each platform's own printer (below).
Where the file goes is the same on all of them too: **into the library**
is plain files written into a folder of it (see
[export](export.md#where-it-goes)), and **outside the app** is the
system's own dialog or picker, which the sections below describe per
platform.

What differs, for [Convert](export.md#convert):

- **Its progress** is a card in the window's corner on the desktops, which
  holds nothing, and a sheet at the bottom on a phone or a tablet.
- **With the app in the background** the run goes on: on the desktops as if
  nothing were, on Android under a foreground service and its notification. A run
  that makes PDFs, or asks the system where one file goes, pauses there between
  two files until you come back, and so does every run on iOS, which gives about
  half a minute in the background. If the app is closed, the files finished stay
  (see [export](export.md#convert)).
- **Several web pages made EPUBs**, and the web pages of an imported folder,
  are converted up to four at once on the desktops, one after the other on a
  phone or a tablet, where memory runs out first.
- **Several PDFs at once** — loose files, one PDF of several notes,
  a zip of PDFs, several pages — need a
  print engine: a Chromium-family browser or Edge on Linux and Windows, the
  system WebView on Android, WebKit on a Mac and an iPhone. Where there is none,
  **PDF** is offered for one note or page, which is drawn after the question
  it has always asked.
- **One PDF of several notes** takes up to 24 MB of text where a browser prints
  it (Linux, Windows) and 6 MB where the system's web view does (Android,
  macOS, iOS), which has less memory to lay it out in. The links inside it are
  written by whatever prints: a browser keeps them, and a system web view
  that does not write links leaves them as text.
- **Marking rows** to convert them is the desktops' mouse and keyboard and, on
  a phone or a tablet, **Select** in a row's long-press menu — or the same
  clicks and keys, with a mouse or a keyboard attached.

Dictionaries (**Settings → Dictionaries**, [settings](settings.md#dictionaries))
are the same on every platform: one dictionary per language, downloaded
from inside the app into its data folder and read there by Niman's own
engine, with no system dictionary, no other app and no network involved in a
look-up. The catalog is downloaded per language — nothing ships in the
package — and a download is the same size on every platform. Android,
Linux, Windows, macOS and iOS all use the same files, so there is no
platform code in it. **Look up** ([organization](organization.md#looking-up-a-word))
is the same too, and only its shape follows the surface: a sheet at half the
height of the screen where a thumb is, a panel under the selection where a
pointer is, with `Ctrl+D` (`⌘D` on a Mac) for the keyboard.

Kanban boards ([kanban](kanban.md)) are on every platform, drawn to the
surface: columns side by side from a tablet's width up, one column at a
time under tabs on a phone, where a card moves from a sheet instead of
being dragged across columns (#1154). A touch screen on a desktop moves a
card with its menu or the keys; a finger's drag there would take the
column's scroll. A board exports as a board on every platform (#1170): a
wide one prints on A4 landscape through Edge or Chromium, Android's
WebView and WebKit alike, and through the drawn fallback.

The holiday decorations of the Home ([Home](home.md#holidays)) are on every
platform, with no platform code in them: only the shape follows the surface,
one length of the string in a phone's bar and several on a wide window.

Whiteboards ([whiteboards](whiteboard.md)) are on every platform, with no
platform code in them: the same surface under a mouse, a trackpad or fingers,
and the same file. Their history, their merge in the sync and the links of
their cards are the same everywhere, and so are the picture and the PDF made
of one.

[Projects](projects.md) are the same on every platform: they are read from the
notes, with no platform code in them. Their place is a column on a wide window
and a page on a phone, and picking a note of one is a dialog there and a sheet
here. The [sheet](projects.md#the-sheet) of a note is beside its text where the
pane is wide enough and above it elsewhere, and the
[Manuscript](projects.md#the-manuscript) has columns and a table there, and a
list on a phone. The [Overview](projects.md#the-overview) is in two columns
there and in one here, and *Read* is a button here. The
[timeline](projects.md#the-timeline) is the two orders one over the other there,
and one list at a time here.

Slide notes ([slides](slides.md)) present on every platform, the screen
kept on while they do: Android through the window's keep-screen-on flag,
Linux through GTK's idle inhibit (the desktop's own screen saver and
lock wait), Windows through `SetThreadExecutionState`, a Mac through a
power assertion. The presenter
view shares the one window with the slides: putting the slides on a
second screen and the presenter view on the first needs a second window,
which Flutter offers only behind an experimental flag on the desktops and
not at all on Android — a decision for now, not an omission (#534). On a
second screen, present from the window placed there.

A note's columns ([editing](editing.md#columns)) are on every platform,
in the read view, in live mode and in every export. A pane lays them out
by the width it has, not by the device: on a phone's pane they stack, in
the order they are written; a tablet or a wide window sets them side by
side. A PDF printed by the platform lays them out with the HTML page's
CSS, and the fallback that draws the pages itself by the app's own rule:
the two agree.

Undo and redo ([editing](editing.md#undo-and-redo)) are on every platform
and not only keys: they are the first two buttons of the editor's toolbar —
greyed when there is nothing to undo or redo — and, on a phone, also in the
overflow of the toolbar over a selection once there is something to undo (#1336). A phone or a tablet with no
keyboard has them there and nowhere else.

The format panel ([editing](editing.md#the-format-panel)) is on every
platform, with the same three sections — Format, Paragraph, Insert — and the
same commands, and only its shape follows the surface. Where a soft keyboard is, on
Android and iOS, a phone or a tablet, the panel takes the keyboard's place at
the keyboard's last height, from the **¶** button at the end of the toolbar
row, its sections turned by a swipe or, on a tablet with the room, side by
side; where a pointer is, on Linux, Windows and macOS, it is a popover under
that button, opened by `Ctrl+.` too (`⌃.` on a Mac). A tablet with a hardware
keyboard, or Samsung DeX, has no keyboard height to copy and opens the panel at
a default one. The tablet's tree stays aside while the panel is up, as it does
for the keyboard.

## Android

- **Android version:** Android 11 and later (minSdk 30, the oldest with
  "All files access"; #1178). Below it the storage model would differ
  (legacy storage permissions), so it is out of scope for now. Before
  Android 14 the web-capture service runs untyped, so it has no
  three-minute limit.
- **A sync folder** (the *Local folder* destination of
  [sync](sync.md#a-folder-another-tool-syncs)) is read by path, as a
  library is, so it needs the same *All files access*; Niman says so when
  it is missing.
- **Devices:** 64-bit ARM (`arm64-v8a`). The released APK carries that
  ABI alone: 32-bit ARM was dropped for size (the native libraries came to
  55 MB), and x86-64 is an emulator's, which runs a debug build from
  `flutter run` instead (#1146). A decision, not an omission: an x86-64
  device cannot install a release.
- **Storage:** plain `dart:io` file access, gated by
  `MANAGE_EXTERNAL_STORAGE`. SAF tree grants are not a substitute — they
  only open `content://`, never the filesystem.
- **FUSE cost:** every file stat/list is a round trip, so all disk reads
  run off the UI isolate (`Isolate.run`); Drift writes stay on main. The
  files allowed a synchronous file call, and the isolate each runs it on,
  are listed in `test/unit/ui_isolate_io_test.dart` (#1143).
- **A language per note (`lang:`, #1470):** spelling is the system's and the
  keyboard's here, not an engine of Niman's, so a note's `lang:` has nothing to
  choose with. The language an underline is checked in is the keyboard's own
  (the one the keyboard is typing in, or the system's); Niman cannot set it per
  note, nor read it, and the spelling panel — which needs an engine of its own —
  and its **Language of this note** menu are not on Android. What `lang:` still
  does here: the [smart typography](editing.md#smart-typography)'s quotation
  marks follow it. A decision about what the platform lets an app do, not an
  omission.
- **Reminders:** exact alarms fire with the screen off or the process
  killed. Grant notification permission and, in Niman's **App info** page
  (*Informazioni app*), turn on **Allow background usage** (*Consenti
  l'utilizzo in background*) — an app the system will not start in the
  background never fires an alarm. A periodic background job (WorkManager,
  twice a day) tops the alarms up with the app closed, so a library with more
  reminders than the system's cap goes on without opening Niman (see
  [tasks](tasks.md#reminders)).
- **Keep Niman open** (**Settings → General**, off as shipped): a phone closes
  the apps left in the background, some makers' sooner than others, and Niman
  then starts again from the beginning. With this on, a fixed notification
  tells Android that Niman is in use, so it is no longer among the first to be
  closed. It uses a little more battery; the sync still waits for Niman to be on
  screen. Swiped away from the recent apps, Niman closes, and after a restart of
  the phone the notification is back once Niman is opened. A maker's own battery
  manager may close it all the same: the [debug log](settings.md#help-and-info)
  says who did. The desktops have the tray for this, and a Mac its Dock; on iOS
  the system alone decides, and the setting is not there.
- **Launcher shortcuts:** long-press the icon (see
  [shortcuts](shortcuts.md)).
- **Home-screen widgets:** the Niman Todos, Niman Note and Niman Study widgets
  (see [widgets](widgets.md)). The *Home-screen widgets* switch in
  [Features](features.md) is shown on every platform, tagged *Android*: it
  travels with the library and acts where widgets exist.
- **PDF, EPUB and comics with the readers off:** the file goes to the system's app
  through a read-only `content://` grant for that one start, as the desktops
  hand over a path (see [features](features.md)).
- **No folder entries in the tree's menu:** *Show in file manager* and
  *Open in default app* are offered on a folder on the desktops only. A
  folder cannot be handed to another app as a file is: the FileProvider
  grant is a `content://` URI for one file and the app that opens its
  type, no file manager is promised to read one as a folder, and a `file:`
  URI is barred since Android 7. This is a decision (#1453), not a gap.
- **PDF export:** through the system WebView's print adapter, in-process:
  no browser is installed or run, and the PDF's text stays selectable.
  A folder's PDF zip prints each note the same way, one PDF per note.
  A WebView that refuses the print (a broken system component) falls
  back to drawing the note page by page, pictures included; that PDF is
  a picture and cannot be selected, and the app says so when the file is
  written.
- **Transcription** reads WAV and, decoded by the system, m4a, mp3, AAC,
  Ogg, Opus, FLAC, 3GP and WebM.
- **Text recognition:** the engine (64-bit ARM, or x86-64 for an
  emulator) is a 2.3–2.7 MB download, loaded from the app's private
  storage; nothing ships in the APK. A recognition pauses when Android
  freezes the app in the background and goes on when you come back; the
  strip under the top bar follows it on any note (see
  [text recognition](text-recognition.md)).
- **Web capture:** a page is captured with Niman off screen, under a short
  foreground service and its notification; a page with too little text is
  run in a hidden WebView of the app's own (see
  [web capture](web-capture.md)).
- **Link preview:** there is no pointer to hover, so a long press on a link
  in the **read view** opens the note it points at as a bottom sheet with an
  **Open** button (see [links](links.md#preview-a-link)). The editor has none:
  a long press there selects the word under the finger, and a tap places the
  caret. This is a decision, not an omission; Linux and Windows preview on
  hover.
- **Paste as Markdown:** in the editor's menu. Android's clipboard holds
  the HTML a browser copies but not the page it came from, so the paste
  is not linked to its page, and links written relative to it stay as
  the page wrote them (see
  [web capture](web-capture.md#paste-as-markdown)). **Convert HTML on
  paste** reads it the same way.

## Linux

- Wayland supported; window owns close-request handling (dirty-check on
  close rides it).
- The app draws its own title bar — sidebar toggle, window title, and the
  minimise / maximise / close buttons — in place of the system one. The
  close button meets the same unsaved-edits check the system close does.
- Closing the window ends the process there and then, skipping the
  library teardown libc runs on the way out: on NVIDIA that teardown
  segfaults inside the EGL driver and left a core dump behind every
  close. Nothing of ours is skipped — the dirty-check ran, the notes are
  written and the engine is down before the window goes.
- Spellcheck via hunspell (`spellDictionaries` in library settings), plus
  a per-library personal dictionary (right-click *Add to dictionary*,
  `<library>/.niman/dictionary.txt`). A note's `lang:` picks the dictionary
  for that note among the installed ones (see
  [editing](editing.md#spellcheck)).
- **The tray icon**, where the desktop provides one. Its menu has *Open
  Niman* at the top, the quick actions (today's journal entry among
  them), and *Quit*. By default the
  window's × **hides Niman to the tray** and leaves it running, so
  desktop reminders keep firing; Settings → General → *Close to the
  tray* turns that off, and then the × quits as it used to. *Quit* asks
  about unsaved notes exactly as the × does.
  On Linux the click on the icon **is** the menu — a StatusNotifier item
  has no right click of its own — and *Open Niman* is how the window
  comes back. On Windows the right click opens the menu and a left click
  brings the window back.
- Markdown files open in Niman: the desktop entry declares
  `text/markdown`, so Niman is offered for `.md` files and can be made
  their default app. Double-clicking one opens it in the Niman already
  running, or starts one.
- **Books (`.epub`) open in Niman too:** the entry declares
  `application/epub+zip`, so Niman is in a book's *Open With* list, and
  can be made its default app. A book opened that way is read, in the
  Niman already running or in one started for it: one inside the open
  library opens in the note pane, any other is
  [read on a screen of its own](organization.md#a-book-opened-from-outside-a-library),
  where it can be added to the library or
  [converted into notes](organization.md#converting-a-book-into-notes).
  The book itself is left where it is. A book dropped on the window is
  offered for conversion while a library is open, and read with none.
- **Comics (`.cbz`, `.cbr`, `.cb7`, `.cbt`) open in Niman too**, declared
  as `application/vnd.comicbook+zip`, `application/vnd.comicbook-rar` and
  the `application/x-cb*` types, and are [read as a book is](organization.md#a-comic-opened-from-outside-a-library), never
  converted, dropped on the window as well.
- **The `niman` command** is the package's, not the AppImage's. The Arch
  package installs it at `/usr/bin/niman`, so it is on `PATH`. The
  `.tar.gz` ships a `niman` launcher at its root beside the bundle: put
  the extracted folder on `PATH`, or symlink that launcher into
  `~/.local/bin`, to get the command. The AppImage puts nothing on
  `PATH`: run its own file with the same arguments —
  `./niman-<version>-linux-x64.AppImage --quick-note`, or
  `./niman-<version>-linux-x64.AppImage note.md` — or symlink the AppImage
  itself as `niman`. The flags are under
  [shortcuts](shortcuts.md#cli-launch-flags-desktop).
- **Updates** are not looked for: Settings → General → **Release page**
  opens the latest release. Download the AppImage, the `.tar.gz` or the
  Arch package again, the one you run now, and replace it (#1270): an
  AppImage left in Downloads beside the old one is not what the launcher
  you use starts.
- **Dropping files and folders on the window** is the window's own GDK
  drop destination, which takes the `text/uri-list` a file manager
  offers. The frame around the window says a drag is over it, and the
  drop opens, imports or attaches what it names
  ([organization](organization.md#dropping-files-on-the-window)); a web
  page asks whether to convert it, attach it or both. The
  portal's file-transfer target is not taken: it carries a one-time key
  to resolve over D-Bus rather than paths, and preferring it is what left
  a drop on KDE/Wayland doing nothing at all (#224). A drag from a
  sandboxed app that offers that target alone is therefore not taken
  either, and says so in the log.
- A tree row's right-click menu can show the note in the file manager
  (over `org.freedesktop.FileManager1`, falling back to `xdg-open` on
  the folder) or open it in the default app — see
  [organization](organization.md#opening-a-note-outside-niman).
- **PDF export:** printed headless by the first Chromium-family browser
  on `PATH` — Chromium, Google Chrome, Microsoft Edge, Brave, Vivaldi,
  Helium: one engine under many names. On a machine without one, a note
  is drawn as pictures of its pages — pictures included, but not
  selectable — and the export asks before it starts, because a long note
  is minutes of drawing; a folder's PDF zip is not offered.
- **Text recognition:** the distribution's Tesseract (4.1 or later) when
  it is installed, with no download; otherwise a 2.9 MB engine built for
  glibc 2.34 and later (see [text recognition](text-recognition.md)).
- **Web capture:** a page with too little text is run headless in the
  same Chromium-family browser, with a throwaway profile. Without one, such
  a page is saved as its title, description and picture, under a notice
  to open the link (see [web capture](web-capture.md)).
- **Paste as Markdown:** the clipboard's HTML is read through GTK, on X11
  and Wayland alike; the page it came from is the one Chromium-family
  browsers and Firefox name beside it (see
  [web capture](web-capture.md#paste-as-markdown)). **Convert HTML on
  paste** reads it the same way.

## Windows

- Ships its own SQLite (`sqlite3` package bundles the native library via
  Dart build hooks — Windows has no system `sqlite3.dll`). First build
  on a machine needs network to fetch the prebuilt binary.
- Ships the Visual C++ runtime too (`msvcp140.dll`, `vcruntime140.dll`,
  `vcruntime140_1.dll`, next to `niman.exe`), so the installer and the
  zip run on a Windows that never had the redistributable installed. A
  release build fails if they are missing.
- spellcheck through the system's own checker, not hunspell: it offers
  the languages installed in Windows, named by their tags (`it-IT`, `en-US`) in the same `spellDictionaries`
  setting, plus the per-library personal dictionary. A note's `lang:` picks
  one of those languages for that note (`it` takes `it-IT`).
- The app draws its own title bar, as on Linux. The window keeps its
  system behaviours — resizing from the edges, Aero Snap, `Win`+Arrow —
  because the frame is still there underneath; the app only paints over
  the caption.
- Hovering the maximise button opens the Windows 11 **Snap Layouts**
  flyout: the runner answers the hit test over the button's rectangle,
  which the title bar reports on every layout it takes, so the flyout
  follows the bar's real layout rather than a fixed spot (#169). The
  three buttons are non-client for that, so the app no longer draws
  their hover highlight on Windows; the × still meets the unsaved-edits
  check.
- **Shutting down, restarting or logging off** waits for the notes (#1364):
  when Windows ends the session, the runner asks the app to write every note
  with edits not yet on disk and lets Windows go once they are — Windows
  shows *Niman is saving your notes* for as long as it waits, which is at
  most 15 seconds. Ending the session is not a window close, so this is not
  the unsaved-edits dialog: nothing is asked, the notes are saved. On macOS
  a logout or shutdown goes through the quit the close guard already holds
  and asks (see [macOS](#macos)). **Linux** does the same (#1494): when
  logind announces a shutdown or a reboot, the app holds it back with a
  delay inhibitor, writes the notes and lets it go; a `SIGTERM`, `SIGHUP`
  or `SIGINT` writes them and quits as a close would. logind's own limit for
  a delay inhibitor is five seconds by default, so a very slow disk can
  still lose the end of the last edit; a session with no logind (a
  container, a desktop without systemd) is covered by the signals only. A
  `SIGKILL`, a crash or a power cut cannot be caught on any platform.
- The installer can associate `.md` and `.markdown` files with Niman
  (a checkbox, on by default). Niman joins the files' *Open with* list;
  Windows leaves the choice of default app to you, so it becomes the
  default only when nothing else claims `.md`, or when you pick it.
  Double-clicking one opens it in the Niman already running, or starts
  one.
- The installer can also offer Niman for **`.epub`** books (a second
  checkbox, on by default), the same way: in the *Open with* list, never
  the default unless you pick it. A book opened that way is read, in the
  Niman already running or in one started for it: one inside the open
  library opens in the note pane, any other is
  [read on a screen of its own](organization.md#a-book-opened-from-outside-a-library),
  where it can be added to the library or
  [converted into notes](organization.md#converting-a-book-into-notes).
  The book itself is left where it is. A book dropped on the window is
  offered for conversion while a library is open, and read with none.
- A third checkbox offers Niman for **comics** (`.cbz`, `.cbr`, `.cb7`,
  `.cbt`), the same way, on by default. A comic opened that way is
  [read as a book is](organization.md#a-comic-opened-from-outside-a-library), never converted, dropped on the window as well.
- **The `niman` command** is the `niman.exe` in the install folder
  (`%LOCALAPPDATA%\Programs\Niman` for the per-user install). The
  installer puts nothing on `PATH`, so call it by path or add that folder
  yourself; the flags are under
  [shortcuts](shortcuts.md#cli-launch-flags-desktop).
- **Updates** are not looked for: Settings → General → **Release page**
  opens the latest release, whose setup installs over this one (#1270).
- **Dropping files and folders on the window** goes through an OLE drop
  target the window registers (#224, #531), and the drop opens or imports
  what it names (a web page asks whether to convert it, attach it or
  both). The frame that Linux draws while a drag is over the window is
  drawn here too: the target reports a drag as it comes in over the
  window and as it leaves.
- A tree row's right-click menu can show the note in Explorer (selected)
  or open it in the default app — see
  [organization](organization.md#opening-a-note-outside-niman).
- **PDF export:** printed headless by Edge, found through the shell's
  App Paths key or its install folder. A note falls back to being drawn
  as page pictures where Edge is missing — asking before it starts, as
  on Linux — and a folder's PDF zip is not offered then.
- **Text recognition:** a 3.9 MB engine downloaded into the app folder,
  with the C runtime built in, so nothing else needs installing (see
  [text recognition](text-recognition.md)).
- **Web capture:** a page with too little text is run headless in Edge,
  with a throwaway profile (see [web capture](web-capture.md)).
- **Paste as Markdown:** the clipboard's `HTML Format`, which the
  browsers write with the page it came from (see
  [web capture](web-capture.md#paste-as-markdown)). **Convert HTML on
  paste** reads it the same way.

## macOS

**Preview.** The Mac is a desktop: what this page says of the Linux and
Windows window — the [density](#density), the tabs in the title bar,
renaming in a tree row, dragging into a note, opening a file outside a
library, previewing a link on hover — holds there too. The
[home-screen widgets](widgets.md#on-a-mac-and-an-iphone) are written
(Todos, Note and Study, in the Notification Center and on the desktop) but
have not been tried on a Mac, which keeps it a preview; the list at the end
says what else it lacks.

- **Getting it:** `niman-<V>-macos.dmg` on the release page — open it and
  drag Niman onto Applications. One app for Apple silicon and Intel Macs.
  The same release carries `niman-<V>-macos.zip`, the app itself zipped,
  for where a disk image is no use.
  It is not yet signed with an Apple Developer ID, so on the first launch
  macOS refuses it: open System Settings → Privacy & Security and choose
  **Open Anyway** (a right click → Open no longer gets past it since
  macOS 15).
- **Updates** are not looked for: Settings → General → **Release page**
  opens the latest release, whose disk image you drag onto Applications
  again to replace Niman (#1270).
- **A library is any folder**: the app is not sandboxed, so it reads and
  writes where the library is, as on Linux.
- **The window:** Niman's own title bar beside the system's traffic
  lights. The × hides the window and the app stays in the Dock — a click
  on its icon brings it back — and `⌘Q` quits, asking first about notes
  with unsaved edits. There is no *Close to the tray* setting: closing
  already does that.
- **The menu bar** holds every command, grouped as the command palette
  groups them, each with its key; Settings is `⌘,`. A menu item shows no
  key where the note needs that key first (`⌘B` stays bold). Niman's icon
  in the menu bar, drawn in the bar's own black or white, opens the quick
  actions menu. Keys use `⌘` (see [shortcuts](shortcuts.md)).
- **The format panel** is the popover of Linux and Windows, on `⌃.` because
  `⌘.` is the system's cancel (see [editing](editing.md#the-format-panel)). It
  is built and tested the way CI tests the other platforms' — widget tests and
  the key-binding tests — and has not been tried on a Mac.
- **Reminders** for `todo.txt` and `calendar.txt` are scheduled with the
  system, so they arrive with Niman closed, as on Android; macOS asks for
  permission the first time one is set.
- **Spell check** is the system's own (the one TextEdit and Mail use),
  in the languages the Mac has; the per-library personal dictionary
  applies on top. A note's `lang:` picks one of those languages for that
  note.
- **Line keys in the editor** (move, copy, delete, open and select lines,
  comment and join, see [editing](editing.md#line-commands)) cannot be `⌥↑` and `⌥↓`, which go to
  the line's ends there: move is `⌃⌥↑` / `⌃⌥↓` and copy `⇧⌃⌥↑` / `⇧⌃⌥↓`; a
  menu item shows no key for them, the note takes it first.
- **Text keys in the editor** are the Mac's: `⌥` for a word, `⌘` for the
  row's (and then the line's) and the note's ends, `⌥↑` and `⌥↓` to the
  ends of the line where Windows and Linux have `Ctrl+↑` and `Ctrl+↓` for
  a paragraph, `⌃⇧⌘→` and `⌃⇧⌘←` to expand and shrink the selection (where
  Windows and Linux have `Shift+Alt+→` and `←`), `⌥⌫` and `⌘⌫` to delete,
  and the system's own
  text commands (what a key bindings file maps to `moveWordLeft:` and the
  like) do what the same chord does. They are checked by key-binding tests,
  not yet on a Mac with a keyboard in hand (see [shortcuts](shortcuts.md)).
- **PDF export** goes through WebKit, the engine behind Safari: paginated
  A4 with real, selectable text, a note's or a folder's, nothing to
  install. **Web capture** runs a page with too little text in WebKit
  too, keeping nothing between captures (see [web capture](web-capture.md)).
- **Text recognition:** the engine comes inside the app — a Mac loads
  only libraries signed with the app — and the languages are downloaded as
  elsewhere (see [text recognition](text-recognition.md)).
- **Transcription** reads WAV and, decoded by the system, m4a, mp3, AAC
  and the other formats macOS plays.
- **Dropping files, folders and links** on the window opens, imports or
  captures them, with the frame Linux draws while a drag is over it; a
  web page asks whether to convert it, attach it or both. Niman is not in
  Finder's *Open With* for a page: drop it, or use the tree and the
  palette (a book is in it, below).
- A tree row's right-click menu can **show the note in Finder**, selected.
- **Opening a `.md` from Finder:** Niman is in its *Open With* menu, as an
  alternate — the default stays the app you chose. Double-clicking a note
  set to open with Niman, or dropping one on its Dock icon, opens it in the
  Niman already running, or starts one.
- **Opening an `.epub` from Finder:** Niman is in its *Open With* menu
  too, as an alternate. A book opened that way is read, in the Niman
  already running or in one started for it: one inside the open library
  opens in the note pane, any other is
  [read on a screen of its own](organization.md#a-book-opened-from-outside-a-library),
  where it can be added to the library or
  [converted into notes](organization.md#converting-a-book-into-notes).
  The book itself is left where it is. A book dropped on the window is
  offered for conversion while a library is open, and read with none.
- **Comics (`.cbz`, `.cbr`, `.cb7`, `.cbt`)** are in the *Open With* menu
  the same way, and are [read as a book is](organization.md#a-comic-opened-from-outside-a-library), never
  converted, dropped on the window as well.
- **The Dock icon's menu** holds the same quick actions as the menu bar's
  icon.
- **Paste as Markdown** reads the clipboard's HTML the browsers write:
  Safari, Chrome, Edge and Firefox, with the page it came from except from
  Firefox; so does **Convert HTML on paste**.
- **Slides** keep the screen on while they are presented.
- **Date created** is the file's own creation time, kept across saves
  (see [Date created](#date-created)).

Not tried on a Mac:

- the [home-screen widgets](widgets.md#on-a-mac-and-an-iphone): written, built
  by the CI, never run. **On the unsigned `.dmg` (signed ad hoc, as it is
  until there is an Apple Developer account) they may not reach their data,
  or may not appear at all.** A widget is sandboxed, and a sandboxed program
  reaches an App Group's folder only with the group named by a provisioning
  profile or by the signing team's identifier; an ad hoc signature has
  neither. Niman also leaves a copy of what the widgets draw in
  `~/Library/Application Support/group.dev.niman.niman/widgets/` (the
  widgets have a read exception for that folder), which may work where the
  group does not; a Mac may also decline to list a widget whose extension is
  not signed with a certificate. Neither has been tried. Signed with a
  Developer ID and a profile naming the group, the group is the way.

The formulas' smoother drawing that Linux and Windows get is off on a Mac
by design: its renderer already smooths their edges.

## iOS

**Not released yet.** The app runs on iPhones and iPads (iOS 17 and later),
but is not on the App Store or TestFlight: that needs an Apple Developer
account. An iPhone has the Android phone's layout and an iPad the Android
tablet's — the layout follows the window, not the device — so what this
page says of Android's screens holds there.

- **Libraries live in Niman's own folder**, which Files shows as *On My
  iPhone › Niman* (*On My iPad*): each folder there is a library, and you
  and other apps see its `.md` files. Creating a library makes a folder
  there; opening one lists them. A library leaves the device through
  Niman's [WebDAV sync](sync.md) or a copy in Files. A folder elsewhere —
  iCloud Drive, another app's storage — cannot be a library: iOS gives
  such a folder's files out lazily, which a large library cannot be
  scanned through. This is a decision for now, not an omission. Deleting
  the app deletes its folder, libraries included. The same holds for a
  [sync folder](sync.md#a-folder-another-tool-syncs): the *Local folder*
  destination can only be a folder in that storage, which another app can
  reach on an iPhone only through Files — so on iOS the WebDAV server is the
  way to sync, and the local folder a decision for now.
- **Updates** come from the App Store once Niman is there; the app does not
  look for them itself.
- **Reminders** for `todo.txt` and `calendar.txt` are scheduled with the
  system, so they arrive with Niman closed, as on Android; iOS asks for
  permission the first time one is set. iOS holds at most 64 at a time:
  Niman schedules the 64 soonest of all of them, repeating events' days
  included, and the later ones each time it runs after some of those have
  fired, and when the system grants a background refresh (twice a day at
  most, at its own discretion: Low Power Mode or a force-quit app holds it
  back; built, untried on a device).
- **Quick actions:** press and hold the icon (see
  [shortcuts](shortcuts.md)).
- **Share → Niman** is in the share sheet for text, a web page's address and
  a file (Markdown, a Notion `.zip`, an `.epub`, HTML). The extension only
  writes what was shared into a folder Niman and it share, and finishes:
  Niman takes it **the next time it runs** — when you open it, or bring it to
  the front — and then does what Android does with the same share: a text
  goes to the quick note, a page's address to the web capture, a file is
  imported into the library. Nothing is captured while Niman is closed, and
  a share sent to the beta app (*Niman (Testing)*) waits for the beta, not for
  the release. Untried on a device.
- **Opening a `.md` from Files** or another app's *Share* or *Open in*
  opens it in Niman, in place: a note outside a library opens on its own.
- **Opening an `.epub` from Files** or another app's *Share* or *Open in*
  offers Niman for it as an alternate, the default staying the app you
  chose, and the book is read: one inside the open library opens in the
  note pane, any other
  [on a screen of its own](organization.md#a-book-opened-from-outside-a-library),
  where it can be added to the library or
  [converted into notes](organization.md#converting-a-book-into-notes). The
  book itself is left where it is. This takes the way a `.md` arrives
  and is untried on a device, as everything on iOS is not yet released.
- **Comics (`.cbz`, `.cbr`, `.cb7`, `.cbt`)** arrive the same way from
  Files and *Open in*, and are [read as a book is](organization.md#a-comic-opened-from-outside-a-library),
  never converted. Untried on a device too.
- **Spell check** is the system's own, in the languages the keyboards
  have; the per-library personal dictionary applies on top. A note's `lang:`
  picks one of those languages for that note.
- **PDF export** goes through WebKit: paginated A4 with real, selectable
  text, nothing to install. **Web capture** runs a page with too little
  text in WebKit too (see [web capture](web-capture.md)).
- **Web capture** starts from **New ▸ Capture web page**; iOS gives a
  capture under way about half a minute once you leave Niman, and its end
  is a notification (see [web capture](web-capture.md)).
- **Sync** after you leave the app gets the same half minute (see
  [sync](sync.md)).
- **Text recognition:** the engine comes inside the app — iOS loads no
  code an app downloads — and the languages are downloaded as elsewhere
  (see [text recognition](text-recognition.md)).
- **Transcription** reads WAV and, decoded by the system, m4a, mp3, AAC
  and the other formats iOS plays.
- **Link preview** is a long press in the read view, as on Android.
- **The format panel** takes the keyboard's place, as on Android (see
  [editing](editing.md#the-format-panel)): the soft keyboard is hidden while
  the editor's input connection stays open, so the caret and the selection
  stay. That the connection survives the keyboard being hidden is **unverified
  on iOS**: the panel is built and tested in CI's way only — the suite on a
  Mac, the app in an iPhone simulator — and never tried on a device. If the
  connection drops there, the fallback is an input control of the editor's
  own.
- **Paste as Markdown** reads the HTML Safari and the other browsers put
  on the clipboard; so does **Convert HTML on paste**.
- **Slides** keep the screen on while they are presented.
- **A hardware keyboard** gets the keys with `⌘`, as on a Mac (see
  [shortcuts](shortcuts.md)), the editor's word and line motions among
  them (`⌥←`, `⌘←`; checked by key-binding tests, untried on a device).
- **Date created** is the file's own creation time, kept across saves
  (see [Date created](#date-created)).

Written but never tried on a device (the CI builds them and runs the app in
a simulator; no iPhone has run them):

- **Share → Niman** from other apps — text, files and pages — through a share
  extension (see [web capture](web-capture.md#on-a-phone) and below);
- the [home-screen widgets](widgets.md#on-a-mac-and-an-iphone): Todos, Note
  and Study.

Still missing on iOS:

- a release: TestFlight first, then the App Store.

## Navigation on each platform

The navigation is one piece of code on every platform, with no platform's own
parts in it: the places (Home, Notes, Todo, the Journal, Books, Study,
Projects, Statistics, then Search, the quick note and Settings), the one search, **New**, the empty
library's invitation and the [guided tour](getting-started.md#the-first-run)
are on all five. What differs is the shape the window gives it
([Window size](#window-size)) and what the hardware has:

- **Android phone and iPhone** — the phone's layout: a bar of four places and
  **More**, the other places as pages with a back arrow, one **+** that opens
  the **New** sheet, the magnifier of every app bar that opens the Search page,
  and the command palette by two fingers dragged down or the ⚡ of the Search
  page ([below](#the-phones-bar)). There is no rail, no place menu and no
  column beside the note. The keys (`Ctrl+1…8`, `F9`) answer where a keyboard
  is attached.
- **Android tablet and iPad** — the wide layout, a window whose shortest side
  is 600 dp or more: the rail at a thumb's size with the names under its icons,
  the library item shown as its initial, and **New** as the rail's menu. A long
  press on a place opens its menu (**Open**, **Open beside**, **Hide from the
  rail**). The place's column is beside the note, or lies over it where the
  note would have less than 360 dp. The **Search or run** box ends the tab row,
  as the magnifier alone where the row is short; the palette is also on two
  fingers. A tablet's window that is split down to a phone's size gets the
  phone's layout.
- **Linux and Windows** — the wide layout at any window the system allows,
  none narrower than 600 px, so never the phone's bar: the rail 80 px wide with
  the names (icons alone in a window too short for them), a right click on a
  place for its menu, the **Search or run** box in the title bar with the key
  of *Go to note* in it, `Ctrl+1…8`, `Ctrl+Shift+P` and `F9`.
- **macOS** (preview) — the desktops' layout with `⌘` where they have `Ctrl`.
  Nothing of the navigation is left out on a Mac; the preview's other gaps are
  listed [there](#macos).
- **iOS and iPadOS** (not released) — the layouts of the Android phone and
  tablet, by the same rule: the window's shortest side decides, not the device.
  A gap that the Apple platforms have is stated in their own section
  ([iOS](#ios)), not here.

## The phone's bar

A phone has one screen at a time and a bar along its foot with **four
places and More**: by default Home, Notes, Todo and the Journal. Which
ones, and in which order, is the library's to choose, four at most: the
section **In the bar** of [Settings → Navigation](settings.md#navigation). More
is always the last.

- **More** is a sheet, the shape of the **New** sheet: a bottom sheet over the
  place on screen. Its tiles are the section **Under More** of
  [Settings → Navigation](settings.md#navigation), in its order — Books, Study,
  Projects, Statistics and **Settings** by default, with how many cards are due under Study once the
  decks have been read; Search and the quick note too when they are put there.
  A place in neither the bar nor More is **Hidden** there. Under the library's
  name are the library's own
  rows: **Sync**, its state at the right (a conflict in the warning colour;
  it opens the sync panel), **Switch library**, **Import and convert**,
  **Attachments** and the **Trash**. A dot on More says the sync needs a look, as the corner of the
  rail's library item does. Back or a tap outside puts the sheet away;
  opening a row closes it first.
- **Books, Study, Projects, Statistics, Search and Settings** are *pages*: they open with a back arrow
  that returns to where they were opened from (Books carry it in the first
  row of their own header, the title's, not in a bar above it), and the bar
  stays under them —
  with More marked for what lives in More, and the place they came from marked
  for Search, which the magnifier on every place's bar opens. Back from a page
  opened under More brings the sheet back over the place More was opened over,
  and so does Back from the quick note opened there.
- **An open note keeps the bar.** It is the same bar the places have, marked
  on the place the note came from, and the line under the note's name says
  where Back goes (*back to Notes*; Notes shows the folder instead). Its own
  bar has the eye, the notes' button and the ⋮, which holds the rest, a kind's
  pencil included: a sheet, with **Outline**, **Tags**, **Links** and **Tasks**
  side by side at its head and **Delete** always in sight at its foot. A row's
  long-press menu in Notes has the same shape, with **Select**, **Pin**,
  **Rename** and **Move** at its head.
  On Android the note follows the back gesture: it shrinks under the finger
  over the page it goes back to, and is whole again if the gesture is taken
  back. iOS has no such gesture from the system.
  A press on a place goes to it, the note staying among the open notes; a
  press on the marked one closes the note. The keyboard hides the bar and the
  format panel takes the keyboard's place, so the editor's toolbar stands where
  it did; a book, a PDF or a comic whose controls are hidden, full screen and
  a slideshow cover it. Marking rows in Notes puts the selection's bar in its
  place.
- **The Search page** has a back arrow, its name, **Replace** and the
  bookmark of a saved search on its app bar, then the ⚡ of the palette; under
  its box the chips **Notes**, **Tasks**, **Commands** and **Filters** choose
  what it lists ([search](search.md#search-on-a-phone)). Desktop and tablet
  keep the Search column as it was.
- **Every place's app bar** has its name, then Search, the notes' button (with
  how many are open) and the place's own control — Notes' sort, Todo's menu with
  the filter, the sort and the help — in a slot of its own, so that none of them
  moves from one place to the next.
- In **landscape** the bar is lower (48), with each name beside its icon, and
  the app bars are as low.
- **One +** stands in the same corner of Home, Notes, Todo and the Journal, and
  nowhere else — not on a page or under a note (the More sheet covers it while
  open). In Todo it adds a task, and held it opens **New**; elsewhere it opens
  **New**, a bottom sheet: six tiles (*Note*, *From template*, *Task*, *Event*, *Today's
  entry*, *Quick note*), then smaller rows in two columns (*List*, *Voice note*,
  *Board*, *Flashcards*, *Slides*, *Web page*, *Folder*). What a feature that
  is off makes is left out and the rest close up. Held, the **+** of the other
  places makes their own thing at once: a note in Notes and Home, an event in
  the Journal. A note, a folder and the kinds go in the library root, as the
  Notes view's **New** does.
- The **quick note** is in neither the bar nor More unless it is put there; it
  opens as a page from **New** ([the quick note](organization.md#folders-quick-note-list-notes-voice-notes)),
  the launcher shortcut, the widget and the command, and Back leaves it.

## Home

On Linux, Windows and an Android tablet the [Home](home.md) is a grid
of tiles; on a phone, Android or iOS, it is a column of the same tiles, at
sizes of its own. One Home, one file: only the shape changes. Both are
edited in place, by dragging or by menu; a finger presses a tile a moment
before it drags it, a mouse does not. The grid asks for 640 px of room, and that is all
it asks: a phone turned to landscape is a phone still, with the phone's
bottom bar and one screen at a time, but its Home has the room and so is
the grid.

## Density

On Linux and Windows the note tree and its right-click menu are drawn
for a mouse: shorter rows, narrower slots for the folder chevron and
the row's icon, and a tighter menu. Every other menu is drawn the same
way — the ☰ menu, the note's ⋮ menu, the tabs' right-click menu, the
editor's and the reader's context menus, the pop-ups that stand in for a
sheet: 32 px rows, small icons and the label in body text. The rest follows:
dialogs are panels like the Settings window, with small corners and a light
scrim; buttons are rounded rectangles, and a page's own (**Add event** in the
Journal) are words beside what they act on; a new event's form is a panel
under its button; a setting picked from a list is a drop-down; the folder
picker is a tree; and the note's status row is a 28 px bar. A phone or a
tablet keeps the
thumb-sized rows and the long-press sheet. The choice follows the
platform's own density (compact on a desktop), not the window's width,
so a tablet in landscape keeps the touch sizes. That holds for the wide
layout's own chrome too (#849): on a tablet the rail's destinations, the open
notes' tab row and its buttons, the notes column's header buttons and the
grab strip of the dividers between the panels are at least 48 px, where a
mouse has them smaller (the rail's items at 76 by 48, the divider's strip
at 8).

## The folder grid

The grid of a folder ships on every platform; the shape adapts to the
surface. A wide window shows the breadcrumb where the tree's first row
would be, three or four columns in the sidebar — two at its 200 px
minimum — and the **List | Grid** pair in the column's header, beside the
sort control. A phone fills the screen with the same tiles, three or four
columns, puts the breadcrumb under the app bar, keeps the switch at the
top of the sort menu, walks up one folder with the system Back, and
opens the row sheet on a long press — renaming stays the dialog there,
as it does in the tree.

## Selecting several rows

The touch selection (#1549, see [organization](organization.md#the-tree))
ships on every platform; the shape adapts to the surface. On an Android or
iOS phone the bars take the places of the Notes app bar and of the bottom
navigation, at their heights, and the **+** button leaves. On a tablet, and on
any window wide enough for the tree beside the note, there is no bottom
navigation: the header lies over the column's header, and the action bar
stands at the column's foot, under the lines about indexing and sync; it takes
its height from the list above it, so the rows keep their places. A desktop
starts it from the row's right-click menu — **Select**, first — beside its own
marking by `Shift`+click, `Ctrl`+click and the keyboard, and a touch screen on
a desktop uses the same entry. On a phone or a tablet with a mouse or a
keyboard those clicks and keys start the selection itself, its bars being
where the actions are.

- **Android:** the system's Back, and the gesture that stands for it, leave
  the selection before they do anything else.
- **iOS:** there is no system Back button; the close button in the header
  leaves the selection.
- **Linux, Windows, macOS:** `Esc` lets the marks go, as it does for the
  desktop's own marks. **Settings → Look and reading → Checkboxes always visible**
  is theirs only (see [organization](organization.md#the-tree)): a phone and a
  tablet do not offer it, they have the selection, and its boxes come when it
  starts.

## Window size

The Linux and Windows window cannot be made narrower than 600 px — the
width at which the layout would switch to the phone's bottom bar and
full-screen note — nor shorter than 400 px. A window snapped that small
is still driven by a mouse, and the desktop keeps its rail, tree and
panes down to the floor. On Windows the floor counts the window's thin
frame on top of those 600 px, so the app's own area keeps all of them at
any display scale.

On Android the layout follows what the device is, not how wide it is
turned (#849). A window whose **shortest side is under 600 dp** is a
phone, and has the phone's layout on both orientations: the bottom bar
([above](#the-phones-bar)), one destination on screen at a time, a note as
a page whose Back closes it, and Settings as a page from More. Turned to landscape it is that same layout
with more width for the note — there is no third layout, and turning the
phone keeps the open note, its undo, the find bar and the search where
they are. A window whose shortest side is 600 dp or more — a tablet, a
phone in Samsung DeX or on an external display — has the wide layout:
the rail, the tree, the panes and the tabs. The line is the *window's*
shortest side, so a tablet in split-screen that leaves it a phone-sized
window has the phone's layout there, and the wide one again when it has
the room back. The tree's width, the side panel's width and the saved
split are the wide layout's alone; a phone leaves them as they are and
a library saved on a phone and opened on a tablet finds them untouched.

The wide layout on a touch device keeps what a touch device needs of
it: nothing under the status bar, the gesture bar or a camera cutout;
the system Back stepping inside the app (below); and the command palette
by two fingers, there being no key for it.

Its rail is the desktop's rail at a thumb's size (#1266, the
[mockups](../design/tablet/README.md)): one rail on every wide window, the
**library** at its top, **New** under it, the places, and the **trash** and
Settings at the foot. Each item shows its **name under its icon**, there
being no hover to read a tooltip by; a tablet's library item is its initial
on the accent. With the keyboard up, or wherever the rail is too short for
the names, they go and the icons stay, the rail keeping its width so the
note beside it does not move; what still does not fit scrolls, so the trash
and Settings stay within reach. A desktop's rail is 80 px wide with the
names under its icons; in a window too short for them it shows icons alone,
42 px wide, their names in the tooltips, and the panels, the tabs and the
title bar's toggle move with that width — nothing else on screen shifts. The
**active** place is the one with the accent-tinted fill and the filled icon;
**New** is filled with the accent.

On a tablet held upright, or in landscape where the tree beside the note
would leave the note less than 360 dp, the left column **lies over the
note** instead (#1266), whichever place's it is — the notes' tree, the
search, the decks, the task views: closed until the sidebar's toggle, or
**Notes**, **Search** or **Study** on the rail, opens it from the rail's
edge, a scrim over the rest; pressing the one that is already active opens or
closes it. A tap outside it closes it, and so do a note opened from it, a row
picked in the task views, and Back; the search in it keeps its query while it
is closed. Turned back to landscape, the column is beside the note again if
it was there. Writing is the note and the keyboard: while the keyboard is up
in a note, the column steps aside the same way, and comes back when the
keyboard goes — typing in the tree's own search leaves it where it is. A
desktop's column is always beside the note.

## Destinations

On a wide window (the desktops and an Android tablet; a phone is never
one, [turned or not](#window-size)) the rail's destinations are not all
the same shape.
Every place has the left column that suits it, in the one island beside the
panes: **Notes** the tree (or the grid), **Search** the search with its tag
tree, **Study** the decks, **Todo** the task views — **All dates**, **Overdue**,
**Today**, **Next 7 days** and **No date**, then the projects, contexts and
tags of the open tasks, each with how many it opens ([tasks](tasks.md#the-todo-column)),
**Journal** its month, **Today** and the latest entries
([journal](journal.md#the-journal-on-a-wide-window)), **Books** what is being
read, unread and read, and the catalogs ([shelf](shelf.md#the-shape-of-it)),
**Projects** the projects and what is in each ([projects](projects.md#the-place)).
**Home** and **[Statistics](statistics.md)** have none: their page takes the island's width, and the sidebar's toggle (and `F9`) stays where it is, disabled. A place's column is
built on its first visit and kept, hidden, behind the others: the tree keeps
its scroll and its open folders, the search its query, the task views their
place. The width and the divider are one for all of them.

Notes, Search, Study and the tag tree swap what the left column shows and
leave the open notes, the panes and the right panel where they are. Search
and the quick note have no item in the rail until they are taken out of
**Hidden** in [Settings → Navigation](settings.md#navigation): `Ctrl+Shift+F` (or the
overlay's last row) shows the search column with its own header, **Search**,
and a ✕ that closes it and gives the column back to the place it replaced —
the rail marks that place meanwhile, and Back closes it too — and **New**
offers the quick note. Home, Todo,
the Journal, Books and Statistics are content destinations: they open as a pinned tab in the
focused pane — the chip at the far end of its tab row, so opening or closing
it moves no note tab. Every one opened stays mounted behind the notes, its
filter, its scroll and its place kept, and going from one to another builds
none of them, nor the notes, again; the chip's ✕ lets its page go. A note
opened from the Journal's own page, column or calendar is the exception that
keeps the place: the Journal stays the destination while that entry is on
screen, with its column and the note's right panel
([journal](journal.md#an-entry-inside-the-journal)).

**A place beside the notes.** A right click on a place of the rail — a long
press on a touch screen — opens its menu: **Open**, with the key that goes to
it; **Open beside**, for Home, Todo, the Journal, Books and Statistics; and **Hide from
the rail**, which does what *Hide* in
[Settings → Navigation](settings.md#navigation) does (Settings itself and the
trash have no menu). *Open beside* puts the place's page in the **second
pane** — the window splits to the right when it is not split — with its chip
at the end of that pane's tab row, and changes nothing else: the rail keeps
its mark, the left column stays the notes', and the first pane keeps its note
and its focus. Unlike a pinned place, whose page shows only while it is the
place on screen, a page beside **stays** while you move about the rail, until
its chip's ✕ (or `Ctrl+W` in that pane, or Back with that pane focused) lets
it go; the split closes with it unless the pane holds notes. Pressing the
place's own rail item makes it the place — its column shows — and the page
stays where it is, mounted once; another place opened with the first pane
focused covers that pane and leaves this one, and opened with the second pane
focused takes its place. A note opened while the second pane is focused opens
in the first, so the page is never hidden under it, and a note that comes into
the second pane by other ways (a tab moved there) takes the pane from the page,
whose chip stays and shows it again. A page beside is the same page — its
scroll, its filter — wherever it moves, is not built again while the notes
change, and does no work while another covers it. The window needs room for
two panes (300 dp each, beside the tree and the right panel): without it the
entry is shown disabled. A narrow window or the phone's layout does not draw
it and does not lose it, and a restart brings back no empty second pane. The
phone has no rail, so no menu: its destinations are whole screens.

A library with nothing in it shows its
[invitation](getting-started.md#an-empty-library) in the pane with no note
open on a wide window, and on the Notes page on a phone, where the tree would
only say there are no notes; it scrolls where the window is low and wraps at
large text sizes.

The sidebar's choice — column shown or hidden — is one, kept across places: hide
it on Notes and it is hidden on Todo, and Home, which has none, does not change
it. Pressing the place that is active shows or hides its column, as the toggle
does (`F9`); pressing **Search** or **Study** shows theirs, which is the
place. Hiding the column mounts nothing again: the notes stay as they were.

The right panel (outline, links, history…) belongs to the open note: while a
content destination covers the window's one pane the panel gives its room to the
page, and comes back as it was with the notes. With the window split the
other pane still has its notes, and the panel stays. A command for the panel
meanwhile — `Ctrl+Shift+B`, an outline or links button, the status row's
counts — brings the notes back first, and then does what it says.

On a tablet Home, Todo, the Journal, Books and Statistics are pages that want the width (#1266):
the column steps aside while one shows, the sidebar's toggle lays it over the
page — the Journal's month included, and a day or an entry picked in it closes
it again — and a note opened from the tree takes the pane back with the tree
beside it again. One of them on screen when a window grows from narrow to wide
becomes that pinned tab. A phone keeps its one-screen-per-destination model,
and the Search sidebar's tag tree is the two-level list there
([settings](settings.md#navigation)).
A flashcard review opens as a tab of its own beside its deck on a wide
window and full screen on a phone ([flashcards](flashcards.md#studying)).
[Books](shelf.md) is a page in the pane, with its own column in the left
island in place of the tree: a heading with the library's name, and under it
the read states (**All**, **Reading**,
**Unread**, **Read**, each with how many books), then **Catalogs**, each
catalog and **Add catalog**. A row shows exactly that and nothing else. While
the column stands beside the page the page's header leaves out what the column
offers; with the column hidden, or lying over the page on a tablet, the header
has the read-state chips and a **Catalogs** button again. A phone has no
column: its page has the library's heading over the read-state chips, the
**Catalogs** button, and the filters that do not fit
open from a **Filters** button. On a tablet held upright the page is the same
and the column lies over it. A book's page stands in the pane, and is pushed
over the app on a phone and on a tablet held upright. It is the same on every
platform.

## Date created

The tree's **Date created** order reads the creation time Windows, macOS
and iOS keep for every file. A save writes the note to a temporary file and
renames it over the note; the system would give the note the temporary
file's creation time, so the save first copies the note's own onto it, and
an edited note keeps the date it was created. Linux and Android report no
creation time through the file API the app uses, so there **Date
created** is the last modification time — a decision, not an omission
(#726, #759).

## Renaming

On Linux and Windows a note or a folder is renamed in its tree row
([organization](organization.md#renaming-a-note-or-a-folder)). A phone
keeps the dialog: the tree and the note are not on screen together, and a
row is too short to type in comfortably. A decision, not an omission.

## Dragging into a note

On Linux and Windows a file dragged from the tree onto an open note
writes a link to it ([links](links.md#dropping-a-file-from-the-tree)). A
phone shows the tree or the note, never both, so it has nothing to drop
onto: there the link is written from the note, with the link button or
by typing `[[` and picking from the panel. A decision, not an omission.

## Searching PDFs and books

**Settings → Index and search → Search inside PDFs and books** ([search](search.md#pdfs-and-books),
#1510) is one feature on all five platforms, the same code and the same file
format: a PDF is read page by page through the PDF engine the reader uses
(pdfium), an EPUB by the book reader's own conversion, and the words are kept in
a file of their own beside the library's index in the app's private folder. What
differs is the speed of the device, not the behaviour; a phone reads a shelf
slower than a desktop, and the reading is a background task like the first index.

- **Windows:** the PDF being read is let go of before a rename, move or delete
  of that file, so a file is never held against a user's own action; the reading
  tries it again later.
- **macOS and iOS:** built from the same code and covered by the same tests
  where those run (pdfium and the EPUB conversion are in the tests on the
  desktop host); the reading of a shelf has not been tried on a Mac or an iPhone,
  which is the gap macOS and iOS carry for everything new.
- **Android:** the PDFs and books are read from the library's folder through
  plain files, as the notes are; a very large shelf is read slowly on a phone
  and the reading stops with the library.

## Words in Chinese, Japanese and Thai

Where a word ends in text written without spaces (Chinese, Japanese, Thai,
Lao, Khmer, Myanmar) is the platform's ICU word break iterator's to say,
through one service in the editor that the word keys, double click, long
press, drag by word, *Delete word*, *Expand selection* and the find bar's
*Whole word* all read ([editing](editing.md#selecting-with-the-mouse)), over
the run of that script around the caret only (at most 2 000 units either
side), so a very long line costs nothing more.

- **Windows** (10 1903 and later; 1703 through `icuuc.dll`): the system's
  ICU, called directly (`icu.dll`); an answer is immediate. Windows is the
  platform this was tried on, with `我们今天去北京` cut as
  `我们 | 今天 | 去 | 北京`.
- **macOS** and **iOS**: CoreFoundation's `CFStringTokenizer` (word
  boundary unit), a public API called through `dart:ffi`; ICU itself is not
  public there and is not used. An answer is immediate.
- **Linux**: the distribution's `libicuuc.so.NN`, whose functions carry the
  version as a suffix and so are probed (NN from 90 down to 44). A system
  without it keeps the fallback.
- **Android**: ICU is reachable from Java only, so the first look at a run
  is asked of `android.icu.text.BreakIterator` through a channel and the
  answer is kept for the next key press; until it arrives the fallback
  rule answers.
- **Without a segmenter** (or until it answers): a Chinese character is a
  word of its own, a run of hiragana or of katakana is one word (`ー`
  with the kana before it), and a run of Thai, Lao, Khmer or Myanmar is one
  word, as it was before.

macOS, iOS, Linux and Android are written to the same service but have not
been run on a device (macOS and iOS in particular: the tokenizer's calls are
unverified); the Windows build is the one that is tested against the
real ICU.

## Selecting with the mouse

Dragging a selection by words or lines, scrolling the note while a drag is
held past its edge, and moving or copying a selection by dragging it
([editing](editing.md#selecting-with-the-mouse)) are the mouse's, on Linux,
Windows, macOS and an iPad with a mouse or a trackpad. A finger on a phone
or a tablet keeps the selection handles and a long press, and its drag
scrolls the note: a decision, not an omission.

## The bar over a selection

A passage selected with a thumb in a book, a PDF or a scan's text has the same
[bar](organization.md#the-bar-over-a-selection) on Android and iOS, phone and
tablet, and the same **More** sheet. The end of the sheet is the platform's:

- **Android** has **Other apps**, every installed app that offers to take a
  text, by its icon and its name, with a pin for the ones to keep at hand.
  Niman asks the system for them and hands the passage to the one tapped.
- **iOS** has no such apps for one app to list: the sheet ends with the
  system's **Look Up** and **Search Web**, and *Share* reaches the extensions
  of the apps installed. The system's *Translate* is not there: Apple offers
  it to a native view only. A decision, not an omission. Not tried on a device
  yet.

With a pointer — Linux, Windows, macOS — a selection has the compact menu of
the right click.

## Moving the caret by touch

The **magnifier** over a handle, or a long press, being dragged is the
platform's own: Material's loupe on Android, Cupertino's on iOS. Linux,
Windows and macOS draw none, and a mouse never asks for one. The **floating
caret** of the space bar held down is iOS's keyboard; Android's keyboard
moves the caret with a swipe along its space bar, which needs nothing of its
own. Neither has been tried on a device yet: the tests drive the same events
the platform sends.

## Open notes

On Linux and Windows the open notes are **tabs** in the title bar, and
the ones you were working in come back when you open the library again
— see [editing](editing.md#open-notes-and-tabs). The desktop window
also splits into two panes, each with its own tabs.

On an Android tablet, or any wide window without the app's own title
bar, the same tabs head the notes instead of sitting in the title bar.
There the row also holds what the title bar and the keyboard give a
desktop: it starts with the **sidebar's toggle** and the **back** and
**forward** arrows, and ends with the **side panel's toggle** — with a
note open or none, each a thumb's size, filled while its panel shows.
The arrows are greyed at the ends of the history rather than hidden; a
row too narrow for them and the tabs (a small tablet with the tree and
the side panel open) leaves them out until there is room. The library's
name is on the rail's first item, on every wide window, and a line over
the notes column names the place — **Notes** — with the sort control and the
list/grid pair at its right; it stands as tall as the tab row beside it.
The row at the top of each note — its ⋮, and on a tablet its **Edit |
Read** pair in the place of the status bar's switch — is a thumb's height
there too (#1266).

On an Android phone the same open notes are reached from a **switcher** instead
of tabs: a count on the note bar opens the list. One note is on screen
at a time, and the phone has no split: a phone's width holds one note,
in landscape too. With no tabs there is no new tab either: the switcher's
*New note* makes a note, and a phone with no note on screen shows its
tree, which is its way in. For the same reason the journal's
[Open entries in a new tab](journal.md#which-tab-an-entry-opens-in) changes
nothing on a phone, where an entry always joins the open notes. The phone keeps at most 30 notes open: opening one more
closes the one shown longest ago that has no unsaved edits, and it opens
again where you left it. Going back to the list also ends the
[incognito](organization.md#reading-in-incognito) of a book, which on a computer
and a tablet's wide layout lasts until its tab is closed.

**Back and forward** through the notes looked at work everywhere from a
keyboard (`Alt+←` / `Alt+→`), and on a tablet from the tab row's arrows.
Over a page inside Books, Back first goes up to the library's books.
The mouse's side buttons do it on Linux, Windows and macOS; on Android a mouse's back button is the system's Back, which
keeps its meaning — closing the note, leaving a screen. On a phone that
is the note's page, a screen opened from the navigation, the folder the
grid is in; on a tablet's wide layout it takes the topmost thing off the
screen, one step at a time: a book out of full screen (or back from
its controls hidden), a pinned Home or
Todo, the search in the sidebar, the open note (the focused tab), and
last the grid's folder. With none of them left Back leaves the app.

The **command palette** is `Ctrl+Shift+P` on the desktop, and `Ctrl+O` opens
the same overlay on its **All** chip, the one search for notes, open tasks,
commands and settings ([search](search.md#one-search)). The *Search or run* box
at the top of the window opens it too: in the window's own title bar, at the end
of the last pane's tab row and before the menu — about 250 px wide, shrinking to
its magnifier when that row would have less than 360 px beside it, so that the
notes' tabs always have the larger part, and leaving the row altogether, in a
split window or a narrow one, rather than take what the tabs need — and, where the window has no title bar of the app's own
(an Android tablet, a window with the system's decorations), at the end of the
panes' tab row, a thumb's target on touch, whole where that row is at least
720 px wide and with its key left out where there is no keyboard; Zen mode has
none. Beside the sidebar's toggle the title bar has the two arrows that go
**back and forward** through the notes (the tablet's are the first ones of the
tab row, after the toggle), disabled in place when there is nowhere to go,
their tooltips naming their keys; with the tree hidden the tabs start past the
arrows, which the panes would otherwise be under. On a phone or a tablet it is
its own thing,
apart from the library's search page: **two
fingers dragged down** anywhere open it, and so does *Command palette* in
an open note's ⋮ menu, and on a phone the ⚡ on the Search page's bar. Either
way the palette offers only the commands that can run where you are;
**Commands**, in Settings → Help and info, lists them all, with their keys and
what each one needs to show
(an open note, a wide window, the desktop, and so on).

On a device that has never had a hardware keyboard, nothing mentions
keys you cannot press: the palette's rows and the Commands page drop
the key column (what a command needs is still there), and the palette's
footer says the pin is a tap. Plug a keyboard in and they come back.

Typing in the palette also finds **settings**, listed last: pick one and the
settings open on that row, the areas themselves and the actions on their
pages included, found as the [search in Settings](settings.md) finds
them; they are read once, the first time something is typed. The rows of
the commands and of their keys are left out, and so are the actions
that are commands, since the palette already lists those commands itself.

**Pinned commands** head the commands before anything is typed, above the
ones used lately. The pin on a command's row pins and unpins it, and
`Alt+P` does the same to the selected row. Pins belong to the device,
like the shortcuts, and a pinned command still shows only where it can
run.

**Line commands** (move, copy, delete, open and select lines) and the line
transforms (comment, join, case, sort) and Go to matching bracket are keys and
palette entries on every platform, and the palette is the way to them on a
phone or a tablet without a keyboard (see
[editing](editing.md#line-commands) and
[line transforms](editing.md#line-transforms)); the boxes around the bracket
the caret is next to show on all of them too, and
[matching bracket](editing.md#matching-bracket) says how. **Format table**,
and Tab between the cells of a table in the source editor, are the same on
every platform; Tab needs a keyboard, and without one Format table is in the
palette and the live table's context menu (see
[tables in the source editor](editing.md#tables-in-the-source-editor)).

**The overview ruler** along the editor's scrollbar (see
[editing](editing.md#overview-ruler)) is for the desktops — Linux, Windows and
macOS — where the editor has a scrollbar. A phone or a tablet scrolls by touch
and shows no bar, so it has no ruler; the outline and the find bar's counter
say there what the marks say here.

**Go to heading, Go to line and the next and previous heading** (see
[editing](editing.md#go-to-heading-go-to-line)) are keys and palette entries on
every platform. On a phone or a tablet without a keyboard the palette is the way
to them; the Mac and iPad keys are `⌃G`, `⌃⇧G`, `⌃⌘↓` and `⌃⌘↑`, since `⌘L` is
Select line and the Windows and Linux keys take `Ctrl` with `PageDown` and
`PageUp`.

**Folding** (see [editing](editing.md#folding)) — the arrows, *Toggle fold*,
*Fold all* and *Unfold all*, and the folds kept with the note — is on every
platform; on a phone or a tablet without a keyboard the arrows and the palette
are the way to it. The folds are kept on the device, beside the caret and the
scroll, and do not travel with the library.

**Keyboard shortcuts** can be changed wherever there is a keyboard: on
Linux, Windows and macOS, and on Android, iPadOS and iOS with a hardware
keyboard attached, the same screen under Settings — the editor's motions
and deletions too (**Cursor and selection**, see
[shortcuts](shortcuts.md#changing-a-shortcut)), each platform starting from
its own keys: `Ctrl` chords on Windows, Linux and Android, `⌥` and `⌘` on a
Mac and an iPad. Without a keyboard the screen says so instead of opening.

**Zen mode** (`F11`, `⌃⌘F` on a Mac, see
[editing](editing.md#zen-mode)) is for the desktops: Linux, Windows and
macOS. It needs the app's own title bar, which is where its thin
bar goes, and a phone is already one note on one screen. The window is
maximized for it; if the window manager declines, Zen still hides
everything but the note.

**Dropping files and folders on the window** (see
[organization](organization.md#dropping-files-on-the-window)) works on
every platform. On Linux, Windows and macOS the window takes files and
folders from the file manager, and draws a frame while a drag is over
it — on Windows the window's drop target is OLE's (#531). On Android and
iPadOS a drag comes from another app beside Niman (split screen, DeX,
ChromeOS, Stage Manager): there the drop takes files, which it attaches
to the note on screen (#1250), not folders or text; a web page saved as a
file asks first whether to convert it into a note
([organization](organization.md#converting-a-web-page-into-a-note)),
attach it or both (#1293). A passage selected in a browser is text, and
is not taken. A link dropped on a
desktop window is a [web capture](web-capture.md); on a phone, the
browser's Share does it.

**Importing a folder** (see
[organization](organization.md#importing-a-folder)) is *Settings →
Import, convert, export → Import a folder* on every platform, and a drop on the
window on Linux, Windows and macOS. What the picker gives depends on the
platform:

- On **Linux, Windows and macOS** it is the system's folder dialog.
- On **Android** it is the system's folder picker, read by path as a
  library is, so it needs the same *all files access*; Niman says so when
  it is missing. A folder dragged from another app is not taken (a
  drag there carries files, not folders): use the row in Settings.
- On **iOS and iPadOS** the picker lists the folders in Niman's own folder
  (*On My iPhone › Niman* in Files), as opening a library there does: put
  the folder there with Files first. iOS gives the app no access to a
  folder picked anywhere else — iCloud Drive, another app's storage — so it
  cannot be imported from where it is. This is a decision, not an omission.
  The library itself is in that list; picking it shows it, importing
  nothing.

**Opening a file outside any library** (`Ctrl+Shift+O`, see
[organization](organization.md#opening-a-file-outside-any-library)) is
only on the desktops — Linux, Windows and macOS — for now: Android's
picker hands over a copy of the file, which could be read but not saved
back.

**Sharing into Niman (Android)** goes the other way: another app's
**Share** menu offers Niman for text and for a Markdown file, and a file
manager's **Open with** does for a `.md` and for a book. A web page or a passage of one
shared from the browser opens the [web capture](web-capture.md) sheet,
saved in the background with Niman off screen. Other shared text is
appended to the
[quick note](organization.md#folders-quick-note-list-notes-voice-notes)
and the note opens; with no quick note chosen yet, the choose/create
screen opens and the text lands in whatever note it picks. A shared file
is copied into the library as a new note — its name kept, uniquified
like any other — where the library's setting for
[new notes](organization.md#where-new-notes-and-folders-go) puts it (the
root when no note is open), and opened. A copy, because Android hands the sender's
file as a read-only `content://` reference, not a path Niman could edit
in place. A Notion export (a `.zip`) shared the same way is
[imported](organization.md#importing-a-notion-export) instead of copied
as one note, a book (`.epub`) *shared* is
[converted into notes](organization.md#converting-a-book-into-notes),
and so is a web page (`.html`, `.htm`, `.xhtml`) —
[into a note](organization.md#converting-a-web-page-into-a-note) — told by
its name, or by how the file begins when the sender gave it none. That copy is made in the background, so the app stays
responsive while a large share is read, and it is capped at 512 MB: past
that the share is refused rather than copied — the sender's text arrives
instead, if it attached any.

**Opening a book (Android)** is not sharing one: a file manager's **Open
with** on an `.epub` [reads it](organization.md#a-book-opened-from-outside-a-library),
with or without a library, where **Share** converts it into notes. Android
hands over a `content://` reference rather than a path, so Niman reads a
copy it makes in its cache, and deletes it when the screen closes — or once
the book has been added to the library or converted, which are made from
that copy. A file manager that reports the book only as
`application/octet-stream` is still offered Niman for it, matched by the
`.epub` in its name; a share is told by its name, or by how the file
begins when the sender gave none. A comic (`.cbz`, `.cbr`, `.cb7`, `.cbt`)
opened with Niman is [read the same way](organization.md#a-comic-opened-from-outside-a-library), from the
same kind of copy; one a file manager hands over without its name gets the
extension of the type it reports.

The **side panel** (outline, the spelling review, tags, the notes that
link here, the tasks that link it, history beside the note, and the
[journal](journal.md)'s calendar) docks beside the note on any wide
window at least 1000 px wide: desktops and tablets. A narrower wide
window keeps the panel's button and opens the
panel over the note instead (see [editing](editing.md#open-notes-and-tabs)). A phone,
upright or turned, has no room for a note and a panel side by side, so
this is a decision rather than an omission (and a reader's own panel is a sheet there, never a column): the note's status row keeps
its outline and spelling buttons there — both open as sheets — and the
⋮ menu opens the outline, the tags, *Links to this note* and *Tasks for
this note* as sheets, the history as its screen. On a wide window the
status row also counts the notes and the open tasks that link the note —
a link icon and a task icon with a number each, beside the word count —
and a click on one opens its pane in the panel; a phone has no counts,
and the ⋮ menu's sheets are its way to the same lists. Where the panel shows,
its left edge drags to make it wider or narrower, like the tree's edge.
It stops growing before the note gets narrower than 360 px, and it
keeps its width for the next launch.

## Trimming a voice clip

On every platform, the same: a **WAV** clip (what the app records) is trimmed
in the audio note's ⋮ menu. A clip of another format (`.mp3`, `.m4a`, `.ogg`,
…) cannot be: the app has neither a decoder nor an encoder for them on every
platform, so the entry is there, greyed, and says so. It is no platform's
gap alone.

## Reading a book aloud

A book is read aloud on every platform (#1276, #1475), and a note too
([editing](editing.md#read-aloud), #1476: the same voices, in the same way), with the system's own
speech and a voice downloaded by Niman nowhere — see
[organization](organization.md#files-that-are-not-notes):

- **Android**: the device's text-to-speech engine
  (`android.speech.tts.TextToSpeech`, the one TalkBack speaks with), under a
  media notification and the lock screen's controls; the voice sheet leads to
  Android's text-to-speech settings.
- **iOS and macOS**: AVSpeechSynthesizer, and **Windows**: the system's
  speech API, through the `flutter_tts` plugin. The reading goes on while
  Niman is in front; there is no notification or lock-screen control, and no
  settings page to send you to: the voices are the ones the system has
  (Settings → Accessibility → Spoken Content on a Mac or an iPhone, Settings
  → Time & language → Speech on Windows). The voice sheet lists them when
  the system says which there are, and reads with its default when it does
  not. These three are not tried on a device yet.
- **Linux**: speech-dispatcher, through its `spd-say` command, which has to
  be installed (`speech-dispatcher`, with a module such as `espeak-ng`). With
  none, the reading pauses at the first sentence, unable to speak.

Pausing keeps the sentence and playing says it again, as on Android.

## Where an export's dialog opens

A library can have its exports' save dialog open in its own folder
(**Settings → Folders and paths → Export folder**, #1286):

- On **Linux and Windows** the dialog opens there, for a note and for a
  folder's zip alike.
- On **Android** the system's picker starts there when a note is saved,
  for a library on the shared storage — by whichever of its paths it was
  opened, `/sdcard` included, and a work profile's own — or on an SD card.
  A library in a folder no storage provider names opens where the system
  chooses. The folder picker a zip is placed with takes no starting place,
  so the system chooses for it.
- On **macOS and iOS** the system chooses: the picker Niman opens there is
  not told where to start. This is a decision for now, not an omission,
  and it may change later.

## Attachments

The [attachment manager](attachments.md) is one feature on all five platforms,
with the same filters, views and actions. What differs:

- **Where it opens:** a window over the note on a wide window, a page on a
  phone.
- **Show in file manager** is on Windows, Linux and macOS. On Android and iOS a
  file of the library cannot be shown selected in another app: the system has
  no call for it, and no file manager promises one. This is a decision, not a
  gap; the file's folder is written in the list and in the tree.
- **Selecting several** starts from a file's menu on a touch screen, and from
  `Ctrl`, `Shift` and `Ctrl+A` (`⌘` on a Mac) where there is a keyboard, a
  tablet's too.
- **The grid's pictures** are PNG, JPEG, GIF, WebP, BMP and SVG, which the app
  draws by itself everywhere. The others keep an icon on every platform.

## Recording your activity

The [statistics](statistics.md) are one feature on all five platforms, with the
same page and the same `.niman/activity.json`. What differs is when the app gets
to write what it counted:

- **Windows, Linux and macOS:** when the library or the window closes, when the
  window is minimized and as the session ends; in between every ten minutes at
  most. Reading and study count while the window is in sight, beside another
  one too, and stop when it is minimized.
- **Android and iOS:** when the app leaves the screen, which is the last
  moment the system promises. An app killed in front of you loses what it had
  not written, ten minutes at most.
- **macOS and iOS:** the counting and the page are the same code, covered by the
  same tests; recording has not been tried on a Mac or an iPhone.

## Saving a copy of a book

**Save a copy…** in [Books](shelf.md#a-books-menu) is on every platform, through
the dialogs an export uses:

- **One book** goes through the system's save dialog, with its name proposed:
  the desktops' own, Android's document picker, the iPhone's and iPad's Files.
  Every one of these takes the book's bytes and not a file, so the whole book is
  in memory while the dialog is up. A book over **512 MB** on Linux, Windows and
  macOS, or over **64 MB** on Android and iOS, where the bytes are copied to the
  system's side as well, asks for a **folder** instead and is copied there a
  piece at a time, under its own name.
- **Several books** ask for a folder on every platform. A name already taken
  there gets a number.
- On **Android** the folder is written as a path, with the access to all files
  the library itself needs: a folder of a cloud provider, which has no path,
  cannot take them. One book saved through the document picker can go there.
- On a **Mac**, an **iPhone** and an **iPad** this has not been tried on a
  device.

Selecting with `Ctrl/⌘+click` and `Shift+click` needs a keyboard; a phone or a
tablet starts from **Select** in the menu.
