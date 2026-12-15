# Convert: several notes into one file each (#1547, #1550)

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

## Not done here

- The dialog and the report (#1548); until then the zip's landing lists the
  names left out with the export-failed string.
- Slides notes are converted as plain notes, as in a folder's export.
