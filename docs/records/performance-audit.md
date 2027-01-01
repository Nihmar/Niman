# Performance audit: the baseline (2026-10-21)

Part of #1135, the umbrella for a measured performance baseline. This file
records the scenarios, the machines, what was measured on each and how, the
numbers, and the prioritized list the next optimization is chosen from. Each
gap has an issue of its own; a row with no issue is under its bar.

The [second pass](#the-second-pass-2026-12-26), at the end, reads every
module for work that holds the UI isolate, with what it fixed.

It extends [desktop-performance.md](desktop-performance.md) (the desktop
cold start and the animation inventory, #62) and
[huge-notes.md](huge-notes.md) (the 246 MB note), and stands beside
[index-reconcile.md](index-reconcile.md) (the scan, a directory at a time).

## The bars

A frame is held to **16.7 ms**, a 60 Hz display's, and that is the bar
every "over budget" below means. A 120 Hz display gives 8.3 ms; the app's
own instrumentation already reports a pane's frame past half of 16 ms
(`FrameCost.frameBarMicros`), which is that budget, so the 120 Hz count is
given beside the 60 Hz one where the data has it. Which of the two a
device's numbers are read against is in its log now (below).

## The machines and the builds

**Linux (the reference host).** Intel Core i5-13400F (6 cores, 12
threads), 32 GB, Linux 7.2 (CachyOS); Flutter 3.47.2 stable, engine
`a804b26164`; commit `2f02d613` (this branch, after #1132's changes).
Every Linux number here is from `flutter test` — the test harness, JIT, no
GPU — because this pass ran with no display: the app itself was not
launched. The ratios carry; the absolutes do not compare with a profile
build's (`desktop-performance.md` has those for cold start).

**Android.** The owner's devices, read off the exported debug logs in
`logs/android/` (seven exports, 2026-10-12 to 2026-10-20): a tablet of
2560×1600 and the libraries named in each header. Those headers said
nothing else — not the version, the commit, the model or the refresh rate —
so the numbers are not tied to a build. **That is fixed by this pass**
(`2f02d613`, `lib/src/core/build_identity.dart`): an exported log now opens
with the version and build number, the channel, the build mode, the commit
(`APP_COMMIT`, from `scripts/niman.sh`, `scripts/niman.bat` and the release
workflow), the system and its cores, the device's maker, model and Android
version, every display's size, density and refresh rate, and whether
`NIMAN_FRAMES` was built in. The next device run is comparable; these are
the last ones that are not.

Only the four exports of 2026-10-12 were made with `NIMAN_FRAMES`; the
three after it were not, so they have no per-region frame lines and no
slow-frame log, only the action timings every build logs.

## The scenarios

Each is repeatable from this list; the command is what produced the
numbers below.

| # | Scenario | Linux | Android |
|---|---|---|---|
| 1 | Open a note (6 KB, 1.5 MB, 21 MB) | `NIMAN_PERF=1 flutter test test/perf/note_open_frames_test.dart`, `note_open_large_test.dart`, `source_edit_timing_test.dart` | `[editor] note open first frame` |
| 2 | Open the read pane beside it | `note_open_frames_test.dart`, `read_view_timing_test.dart` | `[preview] read pane first frame`, `read pane open` window |
| 3 | Type, save, reindex | `save_reindex_quiet_test.dart`, `source_keystroke_path_test.dart`, `edit_history_timing_test.dart` | `[save] saved`, `[save] reindexed`, `[history] snapshot`, `[indexer] rescan` |
| 4 | Tree: flatten, page, refresh | `tree_queries_perf_test.dart`, `test/widget/tree_pages_widget_test.dart` | `[tree.ui] flatten` |
| 5 | Library open, first index, rescan | `index_scale_test.dart` (`NIMAN_SCALE=1000000` for the million) | `[session] open`, `[indexer] fullScan`, `first index` |
| 6 | Tab switch | — | `[shell] tab … first frame`, `tab … frames` window |
| 7 | Search | `index_scale_test.dart` (word search) | `[search.ui] results first frame` |
| 8 | Sync transfers | `sync_transfer_test.dart` | `[sync]` lines |
| 9 | Live editing: reveal, tables, columns, lists | `live_reveal_budget_test.dart`, `live_table_scroll_test.dart`, `columns_*_test.dart`, `list_drag_release_test.dart` | `[edit] frame` (`NIMAN_FRAMES`) |

Run the perf files **one at a time** (`flutter test -j 1 test/perf/`, or a
file per command): run together, the files share the CPU and four of them
miss their reference ceilings for that alone.

## Android: the baseline from the device logs

From the three exports of 2026-10-16 to 2026-10-20 (release and beta
builds, frames instrumentation off; 15 684 distinct lines; libraries of up
to 128 entries and a 1.5 MB note). Medians, 90th percentiles and maxima.

| Action | n | median | p90 | max | Over 16.7 ms | Over 8.3 ms |
|---|---:|---:|---:|---:|---:|---:|
| Note open, first frame | 60 | 7.2 ms | 16.1 ms | 20.6 ms | 4 | 28 |
| … of the 1.5 MB note | 7 | 9.1 ms | 20.6 ms | 20.6 ms | | |
| Note load (read and decode) | 60 | 20.5 ms | 38 ms | 81 ms | | |
| Read pane, first frame | 8 | 37.3 ms | 52.2 ms | 52.2 ms | 8 | 8 |
| Tab switch, first frame | 44 | 2.9 ms | 10.0 ms | 11.8 ms | 0 | |
| Tree flatten (≤ 31 rows) | 196 | 19 ms | 40 ms | 90 ms | | |
| Save, the write | 255 | 32 ms | 63 ms | 480 ms | | |
| Save, all of it | 255 | 53 ms | 116 ms | 486 ms | | |
| Reindex after a save | 262 | 34 ms | 59 ms | 995 ms | | |
| History snapshot, first save of a session | 29 | 85 ms | 131 ms | 219 ms | | |
| Full scan (≤ 128 entries) | 111 | 155 ms | 270 ms | 1 498 ms | | |

The frame windows (`FrameProbe`, 43 of them after tab switches and read
pane opens) counted 88 frames over budget in all, the worst build 49.5 ms
and the worst raster 24.8 ms. The background isolates peaked at **2** in
flight (`IsolateGauge`), in every export.

**The 2026-10-12 profile session** (`NIMAN_FRAMES` on, the 1 052-entry
`HelixNotes` library) is set apart: its slow frames — 391, median build
12.3 ms, the worst 285 ms — are dominated by a 6.8 KB note whose table was
measured again on every rebuild, 90–115 ms of layout a second while the
caret blinked. That was #722, fixed the same day (the theme handed to the
table cache by identity); `live_table_scroll_test.dart` holds it.

## Linux: the perf suite

`NIMAN_PERF=1 flutter test -j 1 test/perf/`, commit `2f02d613`. The
numbers each file prints, against the bar it holds.

| Area | Measurement | Number | Bar |
|---|---|---:|---:|
| Open | 1.5 MB note, the open's frame | 51.9 ms | 75 ms |
| Open | 1.5 MB note, the read pane's frame | 33.7 ms | 50 ms |
| Open | 21 MB note, to the first frame | 853 ms | 5 000 ms |
| Open | 200 KB note, cold (scan + tokenize) | 38.2 ms | 239.5 ms |
| Open | height map over 1 M lines, first screen | 0.1 ms | 5 ms |
| Read | first visible content: 50 KB / 200 KB / Geometria | 114–125 / 71–72 / 71–75 ms (was 341 / 83 / 74, #1140) | 250 / 120 / 120 ms |
| Type | a keystroke, data layers | 0.205 ms | 0.507 ms |
| Type | a keystroke to its frame, 20 000 lines | 6.86 ms | ×1 of 400 lines |
| Type | the reveal frame, 20 000 lines | 3.14 ms | 3 ms |
| Type | undo history, 160 000 keys typed / deleted | ×1.3 / ×5.2 of 20 000 | ×14 |
| Save | 1.5 MB, the second of two saves / the first | 0.94× | 2× |
| Save | 1.5 MB, its reindex | 57 ms | — |
| Tree | a page of 2 001 in a 200 000-row root | 13.2 ms | — |
| Tree | pinned notes over 200 000 rows | 0.45 ms | — |
| Index | 50 000 notes: open to ready / first tree read / word search | 115 / 1 / 2–9 ms | — |
| Index | first full scan of 2 000 notes on disk / rescan unchanged | 3 110 / 54 ms | — |
| Live | a fitted table scrolled down / up, median step | 12 / 10–11 ms (was 18–20 / 11, #1141) | 16 ms |
| Live | columns keystroke / read layout / scroll frame | 24.7 / 28 / 1.9 ms | ×1.5 / ×1.3 / ×1.5 |
| Live | list drag, a held frame at 5 000 items | 12.1 ms | ×1 of 500 |
| Sync | large download, busy isolate: the isolate's own work left it | 98 % (old path 29 %, #1142) | 90 % |
| Sync | large upload, busy isolate | 97–99 MiB/s (old path 24–25) | ×2 of the old path |
| Links | rewrite after 100 000 files moved | 389 ms | 1 000 ms |
| Spell | dictionary load / a screen of 60 lines | 7.6 / 0.95 ms | — / 12 ms |

Three bars did not hold on this host, on `main` as on the #1132 branch.
None was the code; each now holds, run twice, alone:

- `read_view_timing_test.dart`, the 50 KB fixture's first content: 341–348
  ms against 250. It was the file's first case, and its warm-up — a heading
  and a paragraph — left KaTeX, the table and the highlighter cold. Warmed
  on one block of each kind its first screen holds, it reads 114–125 ms
  (#1140).
- `live_table_scroll_test.dart`, the median step scrolling down: 18–20 ms
  against a 60 Hz frame. The down leg was the first a file scrolls and paid
  the JIT: a second round of the same note reads 7–11 ms, and a CPU profile
  of the steady state is the surface's rebuild per step, flat, 6.0 ms down
  against 5.4 up. Measured after a round thrown away, 12 ms down and 10–11
  up (#1141).
- `sync_transfer_test.dart`, a large download with the isolate busy: the
  bar asked twice the old path's speed, which a download — no hash, the
  disk's speed on either path — cannot show. What the worker buys a
  download is the isolate: the old path kept its speed by taking it, and
  the load it ran (the app's frames) got 29 % of its ticks; the worker
  leaves it 98 %. The download is held to that share and to its idle speed
  (#1142).

## The million

`NIMAN_PERF=1 NIMAN_SCALE=1000000 flutter test test/perf/index_scale_test.dart`.

All seven of its cases pass their bars. A million notes in one index
(671 MB on disk, built in 84 s by the test's own insert) open to ready in
**103 ms**, and every read the app makes of them stays where a frame can
wait for it:

| Read | 50 000 notes | 1 000 000 notes |
|---|---:|---:|
| open to ready | 115 ms | 103 ms |
| first tree read / top level / a folder's children | 1 / 0 / 12 ms | 5 / 5 / 5 ms |
| the tree with one folder open | 9 ms | 12 ms |
| word search, one hit / every note | 2 / 9 ms | 2 / 27 ms |
| the notes of a tag | 9 ms | 133 ms |
| a first full scan of 2 000 notes on disk / an unchanged rescan | 3 110 / 54 ms | 2 850 / 54 ms |

The notes of a tag is the one read that grows with the library — 15× for
20× the notes — and it is a list a screen asks for, not a frame's work.
A first index of a million notes on Android's FUSE is not measurable here;
it is part of #1145.

## I/O on the UI isolate

The rule is that no disk call runs on the UI isolate: on Android each
`statSync` or `listSync` is a round trip through FUSE. This pass counted
192 synchronous file calls in 58 files of `lib/`, most of them inside an
`Isolate.run`. #1143 moved the rest: since `4b423040` every one runs on a
background isolate, and `test/unit/ui_isolate_io_test.dart` lists the files
allowed one with the isolate each runs it on, so a new one elsewhere fails
the suite. Three of the calls it moved were more than a stat:

- **The trash, on every delete.** The manifest's upkeep stat-ed every item
  it names, twice: a trash of a thousand items cost two thousand round
  trips a delete. One asynchronous listing replaces them.
- **The watcher's batch.** Each changed path was stat-ed twice before its
  sync hint was queued; a folder copied in is hundreds. The batch is
  probed at once, on an isolate.
- **Every atomic write.** Its stamp was a `statSync`, and the free-name
  search of a create, a rename or a trash stat-ed every candidate.

The very_good lint `avoid_slow_async_io` asks for the synchronous calls,
and four places carried an `ignore` against it; it is off, with the
platform rule as the reason. The library picker's reachability check was
a `statSync`, which never throws: an unreachable folder passed it, and now
does not.

One was missed, because it is no file call of ours: **the settings
database** (`niman.db`) was opened with drift's executor on the calling
isolate, and sqlite is synchronous. The sync keeps its agreed rows and its
queue there, so on a phone with a library of 12,800 files every run, the
quick ones after an edit included, held the frames for as long as reading
them took: 146 ms in the median of 103 runs, 836 ms at worst (the log of
2026-12-24), and each queued hint was a commit on the UI isolate. It opens on
drift's background isolate now, like the index (`app_database_recovery.dart`).

## Background work

The logs show at most two background isolates at once. The scan's content
reads, the saves' writes and the reindexes run one per note, and a reindex
is never beside a write of its note (#1132). The tree's warm-up at library
open read the whole root — every row, sent to the UI isolate — to prepare a
statement the tree has not run since it pages (#1064): 850 ms for a root of
200 000 notes on this host. It now prepares the page the first flatten
reads (#1135, this pass).

## Memory

#511 owns the desktop's. For Android (#1144) this pass set what can be set
off the device and made the device run measure the rest.

**A million notes cost the open nothing.** The scale test now measures the
resident memory a library's open adds up to its first tree read: **1 MB at
fifty thousand notes, 2 MB at a million**, on the reference host. The tree
pages and the index stays on disk, so the open is constant in the
library's size, and that is the ceiling `index_scale_test.dart` holds: 32
MB under `NIMAN_PERF`, which an open that brought the rows into Dart (a
million notes are hundreds of MB there) fails many times over. A first
full scan of 2 000 notes on disk adds 8 MB, an unchanged rescan nothing.

**Every action's log line carries the memory.** The first-frame line of
each timed action (a note's open, the read pane, a tab, a search result,
a note's close), the frame window's summary, the library's open and every
rescan now end with `rss <now> MB (peak <max>)`. An exported log of the
#1145 session therefore gives each scenario its memory beside its time,
on a named device and build — opening the 1.5 MB note, the read pane
beside it, five tabs, a first index. The breakdown the log cannot give
(Dart heap, native heap with the bitmaps and PDFium, graphics) is
`adb shell dumpsys meminfo dev.niman.niman.beta`, taken at the same
points; Android Studio's profiler on the profile build shows the isolates'
peaks. Those numbers land here with the device run.

## Third-party surface

`flutter build apk --release --flavor beta --analyze-size
--target-platform android-arm64`: 92.5 MB, of which the native libraries
are 85 MB.

| Library | arm64-v8a | x86_64 |
|---|---:|---:|
| `libapp.so` — the Dart AOT: `package:niman` 12 MB, `flutter` 4 MB, `highlight` 1 MB, `katex_dart` 340 KB, `timezone` 264 KB, `html` 241 KB, `pdfrx` 193 KB, `drift` 188 KB | 28.9 MB | — |
| `libflutter.so` | 11.7 MB | — |
| FFmpeg (`libavcodec`, `libavfilter`, `libavformat`, `libavutil`, `libswscale`, `libswresample`, `libffmpegkit`, …) | ~15 MB | ~16 MB |
| `libpdfium.so` | 6.4 MB | — |
| `libwhisper.so` | 2.9 MB | 3.0 MB |
| `libsqlite3.so` | 1.7 MB | — |
| `libcnativeapi.so` | 1.6 MB | 1.5 MB |

An arm64-only build still carried **20 MB of x86_64 libraries**: the
plugins with prebuilt natives package every ABI they have, whatever
`--target-platform` asks. And the release workflow passed none, so the
release shipped the universal APK, 142.9 MB, with a whole x86_64 copy of the
Dart snapshot and the engine besides.

**After #1146.** A release build drops `x86_64` at packaging, as every build
already dropped `armeabi-v7a`, and the scripts and the release workflow build
for `android-arm64` alone. The beta APK is **71.5 MB**, its native libraries
`arm64-v8a` only (65.1 MiB uncompressed): 21 MB under the arm64 build above,
71 MB under what a release shipped. x86-64 is an emulator's ABI, and a debug
build keeps it, so `flutter run` still installs there; a release no longer
installs on an x86-64 device, a decision recorded in
`docs/user/platforms.md`. What FFmpeg's 15 MB is there for, and what each
plugin costs at startup, is the dependency inventory, #1136.

## What #1132 changed

The device log of 2026-10-20 is the before; the numbers after are this
host's until the next device run.

| What | Before | After |
|---|---|---|
| A reindex beside the next save of a 1.5 MB note | the save's write 123 → 480 ms | the reindex waits 2 s for the note to be quiet, and a save cancels one still reading |
| A reindex due while its note's save ran, and that save failed | dropped: the index stayed on the old text | owed, and run once the chain is idle |
| A note's title typed: the tree's refresh | every open folder read again, 21–35 ms for two | the note's folder and the pinned list alone |
| Opening a 1.5 MB note, its first frame | the whole note's block scan in it: 92 ms here, 20.6 ms on the tablet | its top 512 lines: 52 ms here |
| Opening the read pane | the frontmatter's YAML parsed at every build | parsed once per block text |
| Library open | the root's every row read to warm a statement | the first page's statement |

## The prioritized list

Ordered by what a user feels on the device, then by how much of the app
it reaches.

1. **A device run with `NIMAN_FRAMES` on the tablet** (#1145): a paced
   session through scenarios 1, 2, 4 and 6 on a profile build, the log
   exported with the new header. The read pane's first frame (37 ms
   median, every sample over) and the tree's flatten (19 ms median, 90 ms
   worst) are the two actions that miss the budget at the median; neither
   can be split into build, layout and paint without that run. Everything
   after this item is ordered by guess until it lands.
2. **The read pane's first frame** — 8 of 8 over 16.7 ms on the device.
   This pass took the frontmatter's parse out of it; the rest is the
   source pane re-laying its lines out at the new width and the read pane's
   first build, which the device run has to split.
3. **The history snapshot of a session's first save**: 85 ms median, 219
   ms worst, the same for 10 KB as for 1.5 MB — two flushed writes, the
   version and the manifest. The snapshot line now says which (#1132);
   the fix waits for the device's answer.
4. **Memory on Android** (#1144): the per-action numbers from the device
   run's log, and the `dumpsys` breakdown of the scenarios beside them.
   The million-note open is held (2 MB).
5. **FFmpeg's 15 MB** (#1136): what it is there for. The foreign ABI is
   gone (#1146, 142.9 → 71.5 MB).

Done in this pass's second round: the three bars that did not hold
(#1140, #1141, #1142 — none was the code), the synchronous calls on the UI
isolate (#1143) and the APK's x86_64 libraries (#1146).

## The second pass (2026-12-26)

The question of this pass was one: **what work of the app holds the UI
isolate**, and for how long. Every module of `lib/src/` was gone through for
it; what looked heavy was measured, and what measured heavy was fixed at the
place every caller goes through.

### How it was measured

- The reference host above, `flutter test` (JIT, no GPU), at commit
  `7fcdee9ec` and after each fix, the machine shared with other work. A
  number is good to a few milliseconds, and its ratio better than itself. A
  phone is several times slower: a stall of 60 ms here is a visible stop
  there.
- *Held* is the longest time the isolate gave nobody a turn
  (`test/perf/stall_meter.dart`), which is what a frame would have waited; an
  operation that hands its work to an isolate is judged by that and not by
  its own duration.
- `test/perf/ui_isolate_work_perf_test.dart` holds the fixes: one case each,
  with the backstop on every run and the bar under `NIMAN_PERF=1`.
- The fixtures are large on purpose: ten thousand items, a novel of 0.9
  million characters, ten years of events.

**Measured** below means a number was taken; **read** means the code was read
and the cost judged from it.

### What was found and fixed

Ordered by what the user would feel. Before and after are how long the UI
isolate was held.

| # | What the user does | Where | Before | After | The fix |
|---:|---|---|---:|---:|---|
| 1 | Opens or edits a list note of 10 000 items | `ui/kinds/list_parser.dart:73` | 2 754 ms | 13 ms | The text was split again for every item; it is split once |
| 2 | Opens a chat of 2 000 recordings | `ui/kinds/audio_parser.dart:54` | 1 171 ms | 9 ms | The same |
| 3 | Has a to-do file change, 25 000 tasks | `todo/todo_store.dart:462` | 431 ms | 6 ms | Reading, splitting and parsing in one isolate |
| 4 | Checks a task there | `todo/todo_store.dart:474` | 362 ms | 5 ms | The files are spliced in the isolate that writes them |
| 5 | Sees that list, or its columns | `todo/todo_sections.dart`, `todo/todo_filter.dart` | 301 / 72 ms | 26 / 3 ms | Days counted without a local date built for each comparison, which asks the system for its time zone |
| 6 | Syncs after studying on two devices, 10 000 cards | `sync/state_file_merge.dart` | 218 ms | 6 ms | The library's state files are decoded, merged and encoded in an isolate |
| 7 | Leaves a novel in which a heading was renamed | `links/heading_rename.dart`, `links/heading_naming.dart` | 170 ms | 2 ms | `core/text_work.dart`: a long text goes to an isolate, a short one stays |
| 8 | Formats a novel, or fixes it from the lint pane | `editor/markdown_format.dart` | 88 ms (305 at worst) | 2 ms | The same |
| 9 | Has a novel's links follow a note renamed or moved | `links/rewrite.dart` | 82 ms | 2 ms | The same |
| 10 | Opens the Overview of a project of 3 000 notes | `frontmatter/fields.dart`, `links/resolver.dart` | 91 ms | 20 ms (13 on a quiet machine) | Notes, then fields, 500 notes at a time; the resolver gives a turn every 500 links; a long manuscript in an isolate |
| 11 | Opens a folder of 20 000 notes as a grid | `db/dao.dart:45` | 87 ms | 11 ms | The order in one row, then the notes 500 at a time |
| 12 | Drags a folder of 20 000 notes, or picks among 5 000 folders | `db/dao.dart` (`filePathsUnder`, `folders`) | 60 / 17 ms | 5 / 5 ms | Pages of a thousand rows |
| 13 | Has ten years of events reload; adds one | `calendar/calendar_store.dart` | 63 / 86 ms | 5 / 11 ms | Parsed and spliced in the isolate |
| 14 | Has its reminders set | `todo/calendar_reminders.dart` | 36 ms | 4 ms | What is long past is left before its dates are worked out |
| 15 | Pastes a web page as Markdown (a long Wikipedia article) | `capture/paste/paste_markdown.dart` | 59 ms | 3 ms | A long selection is converted in an isolate |
| 16 | Deletes a note, 20 000 items in the trash | `library/trash_manifest.dart` | 25–56 ms | 5–9 ms | The manifest is read and written in an isolate |
| 17 | Saves a novel | `ui/note_save_pipeline.dart:746` | 25 ms | 5 ms | A slice handed to the writer is half a million characters, not four |
| 18 | Types with four blocks of code on the screen | `preview/code_highlight.dart` | 14 ms a key | 5 ms | The last colours are kept; only the block typed in is read again |
| 19 | Types: the tokens of a line | `editor/inline_token_scanner.dart` | 25 µs a line of prose | 10 µs | A pattern runs only where its opening character is; a 200 KB note's cold open went from 39 to 25 ms with it |
| 20 | Checks, moves or edits a card, 2 000 on the board | `kanban/board_parser.dart`, `editor/line_tokenizer.dart` | 39 ms, twice an edit | 5 ms | The board asks what each line is, not what is inside it; a card's tags and date are read when it is drawn |
| 21 | Sees the board after it | `ui/kinds/kanban/kanban_card_tile.dart` | 100 ms a frame (debug, 75 cards in view) | 35 ms | A card that says what it said keeps its tile |
| 22 | Sees an SVG of 2.5 MB and 40 000 paths | `preview/svg/svg_slices.dart`, `preview/svg/svg_drawing.dart` | 84 ms (160–180 on a loaded machine) | 12 ms at worst, on the loaded one | Cut in the isolate into drawings laid one over the other, with a turn between two |

Two causes were behind most of them, and are what to look for in a review:

- **Disk off the UI isolate, the rest on it.** The file was read in an
  isolate and its text came back to be decoded, split, parsed, spliced and
  encoded here. The answer should come back ready.
- **Rows by the thousand.** A read of the index runs on drift's isolate, but
  each row it answers costs this one some 3 µs, whatever its columns: 20 000
  rows in one answer are 60 ms. Page it, or pack a column of identifiers in
  one row (`group_concat`).

### What was checked and holds

| What | Measured |
|---|---|
| 20 000 notes on disk: first scan, scan again, 1 000 changed | held 8 / 4 / 3 ms (30 s, 0.4 s, 1.8 s of work beside it) |
| … 400 changed by another program, 20 folders moved, 10 000 notes moved with their folder, 10 000 deleted | 2 / 4 / 12 / 1 ms |
| A million files in one folder scrolled in the tree | a page of 2 000 rows 7 ms, two or three pages held |
| 50 000 notes: search by words, fields, tags, dates | 0–35 ms, on drift's isolate; the longest, two frequent stems by relevance, 59 |
| The vocabulary of 30 000 notes walked for a piece of a word | held 3 ms |
| Books: a PDF of 1 000 pages, an EPUB of 1 000 chapters, read into the index | held 4 / 3 ms |
| 3 000 books in the shelf beside a million notes | listed in 12 ms; a page of the grid 1–2 ms |
| 100 000 attachments: a page in any order, the unused | 1–5 ms, a name searched 46–101 |
| A dictionary of a million headwords | a look-up 0.3 ms, 0.8 at the 99th percentile |
| A comic scrolled, page 4 and page 19 980 | 0.4 ms a frame |
| A whiteboard of 1 000 cards panned; 100 cards moved | 0.5–0.8 ms a frame; 6 ms |
| A timeline of 2 000 scenes scrolled | 9 ms a step, 54 the first (debug) |
| The largest diagram of the fixtures, 2 000 nodes | 115 ms once, then kept |
| A key typed: data layers; to its frame in 20 000 lines | 0.2 ms; 7.5 ms |
| A 1.5 MB note opened; its read pane | 46 ms; 34 ms (the first frame, bars 75 and 50) |
| Find in a novel of 3 million characters | held 5 ms a slice |
| Sync: a large download with the isolate busy | leaves it 98 % |

Three bars asked for by `NIMAN_PERF=1` are missed by a hair on this host, on
`main` as on this branch, and none is felt: the list check of
`list_count_check_test.dart` (0.58 ms against 0.5), `columns_scan_test.dart`
(a column costs 7 % against 3) and `heading_references_perf_test.dart` (29–31
ms against 30, in an isolate in the app).

### Proposed, not done

Each changes what the app does, or rewrites more than a fix should.

| What | Where | Measured | Proposal | Risk |
|---|---|---|---|---|
| **A `todo` block with hundreds of tasks** builds every row at once, and again at every check | `ui/todo_block_view.dart:206` | in debug: 500 rows 1.8 s to build and 0.5 s to build again; 50 rows 0.1 s again. A release build is about a tenth | A `limit:` key, 50 rows when it is not written, as the `view` block has, with a line that opens the rest | A note that shows more than 50 today would show fewer |
| A folder's grid reads the whole folder at every change under it | `ui/folder_grid.dart:345` | no stall since #11 above; the read itself 90 ms at 20 000 | A window of rows, as the tree has | A rewrite of marking, dragging and the keyboard, which count on every row |
| The project's caches are dropped at every change of the index | `projects/projects_state.dart:47`, `ui/views/view_block_view.dart:102` | 1 ms held; the reads run again beside it | Wait for the index to be quiet, and drop what changed only | A sheet would show a change a moment later |

An SVG is still drawn in one go when a part of it would not come to the same:
one large group with an opacity or a mask of its own, one that says no size,
one that repeats with `<use>` what it also draws. `dart:ui` records on the UI
isolate only, so there is nothing else to give those.

### Not worth it

- **Replace all in a note of 4.4 MB, 120 000 matches**: 261 ms, once, on a
  command. `markdown/edit/source_find.dart:463`.
- **Tab on a list of 100 000 numbered items that renumbers half of them**:
  182 ms; ten thousand are 0.2.
- **Ten thousand new tasks matched with their links** at once: 20 ms, 7 when
  one changed (`todo/task_links.dart`).
- **The folder names of a search with `in:`**: 3 µs a folder, kept until the
  folders change (`search/query/folder_index.dart:42`).
- **Setting 2 500 reminders to come**: 12–18 ms (`todo/todo_reminder.dart:180`).
- **Merging duplicate attachments, a whiteboard's links when a note moves,
  a view that groups 2 000 rows**: 8–20 ms, rare or once.
- Lists built as `ListView(children:)`: they make the widgets of every row
  but lay out only what shows, a few microseconds a row, and none is long.

### Coverage

Every module was searched for the same things: file calls on the UI isolate,
index reads with no limit, text split or decoded whole, JSON, hashing, HTML
and XML, pictures decoded larger than shown, lists that are not lazy,
listeners and timers not let go, caches with no bound. *Read* adds the files
on the module's hot path read through; *measured* adds a number.

| Module | How | Outcome |
|---|---|---|
| activity | read | Recorded in memory, written every ten minutes, read in an isolate |
| annotations | read | Notes and links read in isolates; marks placed at 1.4 ms for 300 |
| attachments | measured | Paged; thumbnails decoded at their size; scans in isolates |
| calendar | measured | Fixed (13, 14) |
| capture | measured | Pages read in isolates; the paste was not: fixed (15) |
| comic | measured | A worker isolate, pages streamed. Left alone: the incognito work is in its pane |
| convert | searched | Jobs in isolates, with progress and stop |
| core | read | Caches bounded and given back under memory pressure |
| db | measured | Fixed (11, 12); the scan holds |
| diagrams | measured | Laid out in the build, 64 kept |
| dictionary | measured | A worker isolate |
| diff | read | An isolate from 20 000 characters |
| editor | measured | Fixed (8, 19) |
| epub | measured | Opening, conversion, edits, replace and save in isolates |
| export | read | Pages, PDF, EPUB and archives in isolates; drawing needs the UI's |
| flashcards | read | Decks and reviews read in isolates |
| frontmatter | measured | Fixed (10) |
| history | measured | Snapshots and packing in isolates |
| home | read | Previews and the layout file in isolates; reloads wait for quiet |
| import | searched | Archives and pages in isolates |
| journal | searched | Small texts; no disk call of its own |
| kanban | measured | Fixed (19, 20, 21) |
| library | measured | Fixed (16) |
| links | measured | Fixed (7, 9, 10); mentions read in batches off the isolate |
| lint | measured | The check in an isolate; the fix was not: fixed (8) |
| markdown | measured | Blocks scanned off the isolate, lines laid out as they show |
| ocr | searched | A worker isolate |
| opds | searched | Feeds parsed in isolates, covers bounded |
| preview | measured | Fixed (18, 22); math kept, pictures decoded at their size |
| projects | measured | Fixed (10); the refresh proposed |
| reading | read | Positions written through isolates. Left alone: incognito |
| search | measured | Everything on drift's isolate or its own |
| shelf | measured | Paged; covers made in isolates |
| spellcheck | measured | Dictionaries loaded in an isolate, a word asked once |
| sync | measured | Survey, hashes and transfers in isolates; the state files were not: fixed (6) |
| templates | searched | One note at a time |
| todo | measured | Fixed (3, 4, 5) |
| transcription | searched | Native code and an isolate for the sound |
| ui | measured | Fixed (1, 2, 17); the `todo` block proposed. The settings, statistics, study and theme screens were searched only |
| update | searched | The download checked in an isolate |
| views | measured | 50 rows unless asked, 500 at most |
| whiteboard | measured | One read a gesture; files in isolates |
| widget | searched | Payloads small; the notes read in an isolate |
| workspace | read | Small state, saved after a rest |

### What could not be measured here

- **A phone.** No number of this pass is from one: Android's FUSE, a slower
  core, its garbage collector and a 120 Hz display are #1145's run.
- **The app itself, built.** The host has no display for it: no AOT build, no
  raster time (what the slices of an SVG cost the GPU among it), no scrolling of the real windows, no `integration_test/`.
- **macOS, Windows and iOS.** The fixes are plain Dart and the same there;
  their file systems and watchers were not timed.
- **The platform's own work**: PDFium, the speech engine, the player, OCR and
  the home screen's widgets, past the point where they are called.

## Work the user waits for (2026-12-27)

Three jobs that hold no frame but take seconds, each measured before and after
on the host of the second pass. No number here is a phone's.

| Job | Before | After | What it took |
|---|---|---|---|
| Rename a note 1,000 others link to | 12.0 s | 4.9 s | The notes are rewritten four at a time; eight is no faster |
| Import a folder of 1,000 web pages | 3.3 s | 1.0 s | Up to four isolates convert the pages on a computer, one on a phone; one isolate writes, and keeps each picture once |
| First scan of 4,000 notes (9.4 MB), the database in the background | 9.1 s | 5.6 s | A note's rows go to the database as one message, not some thirty |

Two more were weighed for the scan and left out:

- Not deleting the rows a new note cannot have yet takes off another 6 %, and
  a note wrongly taken for new would keep stale rows.
- Reading a directory while the one before it is written holds two
  directories' text in memory, on the pass that is bounded for a phone's sake.

## What is built again (2026-12-30)

The passes above timed work; this one counted widgets. The whole app was
pumped over 30 notes, and `debugOnRebuildDirtyWidget` counted what was built
again at each step: an idle frame, a key, an arrow, a scroll, a resize, the
keyboard coming up. Widget tests on the host of the second pass; no number
here is a phone's.

| Step | Before | After | What it took |
|---|---:|---:|---|
| A frame of the keyboard coming up, on a tablet | 1,899 widgets | 683 | The shell was made where the whole of the window's data was read (`ui/library_home.dart`), so each frame made it again and read the library's settings again with it |
| The same, on a phone | 1,173 widgets | 317 | The same |
| The caret crossing to another word, 20,000 lines | 3.1 ms | 1.9 ms | Every line on screen was built at each move; now the one it leaves and the one it enters (`markdown/render/caret_spot_builder.dart`). The design's 3 ms holds |

An idle frame builds nothing, and nor does the tree scrolled within the rows
it has.

### The lines and the blocks an edit left alone (2026-12-31)

A key typed built every line on screen, 250 to 490 widgets, and a line added
laid out again every line under it. Median frame times on the same host, a
note of 2,000 lines of every kind, in debug; two rounds of each, in turns.

| Step | View | Before | After |
|---|---|---:|---:|
| A key | live | 6.8–7.3 ms | 4.8–5.8 ms |
| A key | source | 4.3–4.5 ms | 3.5–3.6 ms |
| Enter at the top of the screen | live | 15.3–17.1 ms | 9.6–10.6 ms |
| The same | source | 8.1–8.2 ms | 5.7–6.4 ms |
| Its undo | live | 15.3–17.2 ms | 9.7–10.7 ms |
| Another revision in the read view | read | 8.4–10.3 ms | 4.3–4.6 ms |

- **A line's key follows it** (`markdown/render/source_paragraphs.dart`). Lines
  were keyed by their index, so one added made each line under it another line.
  Now an edit moves the keys, and the paragraphs with them.
- **A line that would be drawn the same is the same widget**
  (`markdown/render/source_lines_kept.dart`), compared field by field: a key
  builds the line it is typed in. A test reads the fields off the source, so one
  added and not compared fails. A table's rows are always built: their columns
  are as wide as the other rows make them.
- **A block's reading outlives the revision** (`markdown/read_parser.dart`) while
  its lines, what the scan says of them and the note's definitions are the same,
  and its widget with it (`markdown/render/read_block_views.dart`).

Random edits hold both: what is kept is compared with the same page drawn anew.

Not done: a line that moved is still built, though not laid out, since what it
draws from says its index; and a block of the read view that moved is read and
laid out again. Scrolling was in its time already and is as it was.

### Tables and very long paragraphs (2026-12-31)

What the pass above left slow. Median times on the same host, in debug, `main`
and the change in turns, two rounds of each.

| Step | Before | After |
|---|---:|---:|
| A key in a cell, live, a table of 20 rows | 7.3–7.4 ms | 5.8 ms |
| The same, of 500 rows | 9.0–9.4 ms | 5.5–6.1 ms |
| The caret to the next row, live, 20 rows | 2.1–2.5 ms | 1.6–1.7 ms |
| A key in a paragraph of 3,000 words, live | 32.5–32.6 ms | 21.3–21.6 ms |
| The same, source | 29.4–29.9 ms | 18.4 ms |
| The read view opened on a table of 100 rows | 35–40 ms | 22 ms |
| The same, of 500 rows | 138–140 ms | 41 ms |

- **A table's row stands while it is laid out the same**
  (`markdown/render/live_table_layout.dart`, `source_table_row.dart`): over the
  same columns, the row laid out before is the one handed out, and a line whose
  row is the same is not built. A key in the cell its column is as wide as moves
  every row, and is about what it was.
- **A line's tokens are made in one walk of its pieces**
  (`markdown/line_tokens.dart`), where each stretch looked at all of them. What
  is left of such a key is the text engine's.
- **The read view draws a table of more than 50 lines in pieces of 25**
  (`markdown/render/read_pieces.dart`), as it does long code, its columns still
  measured over every row. A test holds them to the whole table's places and
  pixels. A text that can be selected or marked, a book's or an OCR's, keeps its
  tables whole, since a mark counts a block's characters from its start; so does
  a table with a formula or a picture in it, whose width no text says.
