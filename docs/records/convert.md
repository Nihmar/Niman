# Convert: the engine and the dialog (#1547, #1548, #1550)

The engine under the **Convert…** dialog (#1548): notes converted into Markdown,
HTML, PDF or EPUB, **one file each**, loose. It adds no conversion; it runs the
existing writers over many notes. Code: `lib/src/export/files/`.

## Decisions

- **The plan comes first** (`ConvertPlanner`, pure). Every target is decided
  before the first file is written, so a link between two notes can name the
  file the other becomes. A new folder takes the first free name
  (`freeFolderName`'s `name 2` rule); beside the originals, each file takes the
  first free `name 2` in its note's folder. Each folder is listed once, never
  asked per candidate per file. Two notes never share a target, case folded
  (`a.md` and `a.MD` are `a.html` and `a 2.html`). The plan is plain data and
  it is what a retry reuses (`ConvertRequest.retrying`): the same folder, the
  same names, for the failed notes only.
- **A name taken between the plan and the file** (a file made meanwhile) gets
  the next free one when it is published; nothing is overwritten. The links to
  that note then name the planned file. That race is accepted: a check and a
  rename are not one step, and a placeholder file would be a half-file after a
  crash.
- **One note at a time, on its own isolate**, constant memory: read, build,
  write whole under a hidden name beside the target (`atomicTempPath`, flushed
  by `publishTempFile`), rename in. A stop, a crash or a closed app leaves
  finished files and no half of one. Folders are made when their first file is
  about to be written, and the empty ones this run made are removed at the end.
  Markdown is a block-by-block copy of the file's bytes, not `Stream.pipe`: a
  file another process has locked never completes a pipe.
- **The relay.** The link index and the tasks are on the UI isolate. The job
  sends one `ConvertAsk` per note that needs it, with the picture and cover
  targets and the sources of the `todo` fences it took itself (never the
  note's text), and gets plain data back (`ConvertAnswer`): files and printed
  lists. A note that needs none sends nothing. The UI side is an injected
  `ConvertResolver` (`convertResolver` is the one over a `LinkSource` and
  `ExportTodoBlocks.ofSources`), so the engine does not know the session.
  Pictures and cover resolve as a single note's export does, not against the
  notes converted: attachments are usually not marked. PDF goes through the
  tree export's printer (`ExportTreePrinter.printTo`); where the system WebView
  prints, the page is relayed to the UI isolate (`TreeExportPrint`).
- **Links.** Between notes of the plan they point at the planned files,
  relative, with heading anchors, for HTML and PDF (`ConvertLinks`, over
  `ExportTreePages.linkUrls`). A note outside the set, and an attachment, read
  as on a single note's export. In an EPUB a link to another note stays text.
- **A failure belongs to its note.** Unreadable file, a print that fails, a
  question that cannot be answered: recorded with its reason (`ExportFailure`),
  the temp removed, the run goes on. Two things end the run: no print engine
  (`TreeExportNoEngine`, checked up front; if it goes mid-run, `ConvertAborted`
  with what was written) and a full disk (28, 112, 39: the run ends `diskFull`
  with the note in hand among the failures). The result lists the notes not
  reached (`unfinished`) so a retry can include them.
- **The stop.** Cooperative between notes, and prompt inside one: the isolate
  kills the engine process it started (`killRunningProcesses`, the processes
  `runProcess` has running on that isolate), stops waiting for an answer from
  the UI isolate, and the WebView print is cancelled as the tree export does. A
  stop takes about 100 ms on a printing desktop; if the isolate does not answer
  in 3 s (it is busy in a synchronous walk) it is killed, and the UI side
  removes the temp file, the scratch folder and the empty folders it knows of.
  `done` completes with `ConvertEnd.cancelled`; the finished files stay.
- **What the UI side keeps.** The files written, the failures and the plan are
  accumulated from the isolate's messages, so a killed or dead isolate loses
  nothing (`ConvertAborted.partial`). The index is told in batches
  (`ConvertWritten`, 32 files or 2 s, and at the end before `done`): a file in a
  folder the index has no row for is upserted with its folder chain, so
  `LibrarySession.wrote(root:, files:)` is all it needs.

## The zip too

A Markdown, HTML or PDF zip no longer ends at a note it cannot read, build,
print or open: it is left out and recorded (`TreeExportResult.failures`), each
entry made whole before the encoder is touched. Nothing written at all is still
a failure (`TreeExportNothingWritten`). The one book fails whole.

## Pause

`ConvertExport.pause` holds the isolate before the next note: the one in hand
is finished, so nothing is half written. The isolate says where it is
(`ConvertHold`: `heard`, `waiting` between two notes, `released`), and a caller
waits for that, not for a time. A note whose attempt saw a pause begin and
failed is not recorded as failed: the print was cut short by the system taking
the work away, and it is tried again once the run goes on. A stop frees a held
run. The zip's stop kills its engine process, as the loose conversion's does.

## The dialog and the run (#1548)

Code: the pure model and the run in `lib/src/convert/`, the widgets in
`lib/src/ui/convert/`. The mockup is `docs/design/convert/`.

- **Sources** (`ConvertSources`): what a tree selection or the files a drop, a
  share or a picker hands in are, by kind — notes, folders of notes, EPUBs, web
  pages — and the files with nothing to become. A pick inside a picked folder is
  that folder's; the library is the folder ''. A folder is counted on an
  isolate (`countNotesOnDisk`, as the conversion walks: no dot name, no link),
  never on the UI isolate, and the dialog waits for the count.
- **Choices** (`ConvertChoices`): pure, immutable. What is offered for the
  sources, the defaults, and `_fit`, which gives way each answer another change
  made impossible (a book for a format that is no EPUB, beside for a zip). The
  table of cases is `test/unit/convert_choices_test.dart`. PDF is offered where
  there is a print engine, and for one file always: it is drawn there, after
  the question a single note's export asks. The last choices are not
  remembered: the dialogs this replaces did not.
- **Jobs** (`ConvertSpecs`): the choices as plain data, a job for each engine:
  one note, loose notes, a zip or book, a book, a page as notes, a page as a
  file.
- **Steps and the runner**: each job is a `ConvertStep` over its engine —
  `ConvertExport`, `TreeExport`, `EpubConversion`, `HtmlConversion`, and a
  headless `NoteFileBuilder` for one note. `ConvertRunner` runs them in turn, but for the
  pages made EPUBs, each on an isolate of its own, which go up to four at once on
  a computer (`convertConcurrency`): one progress (the files
  done and the files in all, the larger of what a step guessed and what its
  engine says), `stop` (the step in hand is cut short, no next one starts,
  what is not reached is counted and named), `pause`/`resume` (told to the step
  in hand, and holding the next one). A step never throws; a full disk or a
  vanished print engine ends the run, the steps after it unstarted.
- **Failures** carry a kind (`ExportFailureKind`): the system's own words are in
  its language and say nothing a program can use. The report says it plainly.
- **Retry** runs `retry` of each step that did less than asked: the loose
  conversion by `ConvertRequest.retrying` (the same folder, the same names, the
  failed notes and, after a stop, the ones not reached), a book or page again.
  A zip or book that left notes out is not run again: nothing can be added to a
  finished archive; one that failed whole is.
- **The flow** (`ConvertFlow`): saves the open notes' edits, asks, asks the
  questions a format may ask (a book with no metadata, a PDF that would be a
  picture), asks the place outside the app once, runs, and says how it ended.
  One conversion at a time: a second request says so and does nothing. Leaving
  the app on a phone holds the run (`ConvertLifecycle`); the desktops do not.
  The index is told of files in batches (`LibrarySession.wrote`).
- **The stop** is prompt: a loose conversion and a zip kill the engine process
  in the middle of a page; a book or page conversion stops between two of its
  steps. A single note's PDF printed on the UI isolate by a process engine is
  waited for (about a second a note): that isolate also runs other processes,
  so none is killed from it; the system WebView's print is cancelled.
- **The bar does not go back.** A step that ran to its end counts for all the
  files it knew of — a zip of forty notes is forty, not the one file it made —
  and a web page made a PDF goes on from where its conversion left the bar (the
  PDF is the second half).
- **The run outlives its window.** What a run still has to say — the report, a
  failure, Retry — is shown over the screen it was asked from while that is
  there, and over the root navigator's after (`ConvertUi`): Settings' floating
  window, a sheet or a pane may be closed minutes before the end. The same
  holds for Export slides as PDF. The system Back does not close the progress
  sheet of a phone, which has the run's only Stop, and the sheet has no drag
  handle: to a screen reader a handle is a button that closes it. The run's
  progress is left to the collector, not disposed as the run ends, for a sheet
  not yet built.
- **The progress panel is one size** (`ConvertRunDialog`), card and sheet: every
  line keeps its place, and Stop is as wide as the longer of its two labels.

## A web page made a file, in memory (#1548)

A page made an EPUB or a PDF used to write, rename and delete a dozen files in
the system's temp folder: the pictures and the note staged and moved, the
pictures of the web, the container written and read back. It is made in memory:
the finished file, written whole under a hidden name at its destination and
renamed, is the only one.

- **One reading, two ends.** `makePageNote` (`html_page_note.dart`) and
  `readyHtmlBook`/`makeBookNote` (`book/html_book_note.dart`) read the page, keep
  its pictures and write the text. `convertHtml` and `convertHtmlBook` stage and
  move what they make into the library, all or nothing, as before;
  `convertHtmlInMemory` (`html_memory_job.dart`) answers it.
- **The seam is the picture sink** (`HtmlPictureSink`): `StagedPictures` writes
  into the hidden folder, `PicturesInMemory` keeps bytes. Names, limits and
  counts are the store's, over either.
- **`HeldPictures`** (`links/held_pictures.dart`) are a note's pictures that are
  on no disk, by the path its text names. For a PDF they go from the page's
  isolate to the one that builds the file as `TransferableTypedData`, through
  the UI isolate and never read there. That spends them, so a build a pause cut
  short starts from the page again.
- **The EPUB** is built on the page's own isolate (`exportPageEpub`,
  `page_epub_job.dart`), which takes them as bytes (`NoteEpubJob.held`): one
  isolate a page, and only the progress and the finished book cross to the UI
  isolate. A `todo` fence is asked of the UI isolate, where the tasks are.
- **The PDF, drawn** (no engine) takes them as bytes, and writes nothing.
- **The PDF, printed** still has a scratch folder (`niman-pdf-*`): an engine
  takes a `file:` page and `--print-to-pdf=<path>`, Android's and Apple's web
  view a page's path and a PDF's. It holds one `page.html`, its pictures inside
  as `data:` addresses (`HeldPictureMarks`), the `page.pdf`, and on a desktop the
  profile the browser makes for itself. To do without: on a desktop, the
  DevTools protocol over a pipe (`Page.setDocumentContent`, `Page.printToPDF`),
  which still leaves the browser's own profile; on Android,
  `loadDataWithBaseURL` and a pipe or a `memfd` for the file descriptor the print
  adapter writes to; on iOS, `loadHTMLString` and the PDF's data, which is in
  memory there already, sent over the channel; on macOS, the page can go in the
  same way, but the print operation saves to a file.

## Where it is found, and what went (#1548)

- **One entry, Convert…**, in the note's ⋮ menu, the row menu of a note, a
  folder, a book and a web page (list, grid and phone), the tree's empty space
  (the library's, or the grid's folder), the marked rows' menu and the
  selection's bar (every marked row goes in, books and pages too), the palette,
  Settings (Export; Maintenance for a book or a page picked there), the
  reader's ⋯ sheet, an outside book or page, and the drop, the share and the
  launch of one. `ShellConvertFlows` builds the flow once; the shell wires it.
- **The selection ends when the run starts** (`startedOrEnded`): the dialog
  confirmed and the questions answered. A dialog turned back from leaves it.
- **The command ids stay.** `exportNote`, `exportLibrary`, `convertEpub` and
  `convertHtml` are stored by name — shortcuts, pins, recents — so they are
  still the commands, and open Convert: the open note, the library, a book
  (the one on screen, else one picked) and a page. Their labels are new
  (*Convert…*, *Convert library…*, *Convert a book…*, *Convert a web page…*), and
  their old words — what they were called in the language of the app, and the
  formats — are search keywords, in the palette (`PaletteCommand.keywords`) and
  in Settings (`SettingsSearchEntry.keywords`). Searching *export* in the
  Export area needs no keyword: the area's own name is matched.
- **What stayed of the old flows.** Export slides as PDF has its own flow
  (`SlidesPdfFlow`), built by the same `NoteFileBuilder` as Convert's single
  files; `ExportDelivery`, `ExportDestination` and `ExportSeams` serve it, the
  diagram's export and the conversion's landing message. The folder import's
  progress dialog is `ImportProgressDialog`. The old flows, their dialogs, the
  tree export's progress dialog, `NoteExportBuilder` and the strings only they
  read are gone.
- **A share is told by its name.** A shared book or page whose cache copy has no
  extension is a book or a page by the name it came with, or by what the share
  found it to be (`ConvertSources.fromFiles`'s `name` and `kind`); the copy is
  deleted whatever happened, with no library open too.
- **A zip or book pauses** between two entries as the loose conversion does
  (`ConvertStop` in `TreeExport`'s isolate); a print a pause cut short is
  printed again, not left out.

## Not done here

- Slides notes are converted as plain notes, as in a folder's export.
- The folder count reads the disk, not the index: counting by the index would
  add a method to `LibraryTree` and to its fakes.
- The conversions have not been tried on a device: the pause on Android and
  iOS, the SAF folder pick for loose files, the WebView's print and its stop,
  and macOS and iOS as a whole.
