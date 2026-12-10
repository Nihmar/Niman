# A diagram saved as an image

A Mermaid diagram drawn in live mode or in the preview carries a third
button at its top right, beside Edit (#1415) and Full screen: **Save as
image**, which writes that one diagram to a file of its own.

## The formats, and how each is made

| Format | Made by | Why |
|--------|---------|-----|
| SVG | `drawingSvg` — the export's own writer (#530), the same renderer walking the same layout through `SvgDiagramTarget` | Already there: the HTML, PDF and EPUB exports put every diagram in as SVG. Sharp at any size, text kept as text |
| PNG | The screen's `DiagramPainter` run into a `PictureRecorder`, `Picture.toImage`, `ImageByteFormat.png` | `dart:ui` encodes PNG itself: it cost nothing to add |
| JPG | The same picture's raw RGBA, encoded by `package:image` (`encodeJpg`, quality 92) in `Isolate.run` | The format asked for; `dart:ui` has no JPEG encoder, and `image` was already a dependency. Encoding a large picture takes a while, so not on the UI isolate |

All three live in `lib/src/diagrams/diagram_image.dart`
(`diagramImageBytes`).

The JPG is the format that costs memory: at the 4096-pixel cap the raster's
RGBA is 64 MB. It is handed to the isolate as a `TransferableTypedData`
(moved, not copied into the closure), turned there into the encoder's
three-channel image — a JPG has no use for the alpha — and let go before
the encoder starts, so one buffer is alive at a time (#1436). Peak of the
whole process for a 4096 by 4096 picture, measured: about 130 MB above the
source pixels before, about 65 MB after.

## Decisions

- **SVG colours are SVG 1.1's.** `#rrggbb`, and `fill-opacity` /
  `stroke-opacity` for what is not opaque (#1433): the radar, treemap and
  sankey fills are translucent, and a viewer outside the app does not read
  `rgba()` in an attribute.
- **The diagram as the note shows it.** The palette is the theme's (the
  dark one in a dark theme), drawn over `colorScheme.surface` — the surface
  the palette is chosen for, as the full screen view draws it on. A file
  of a dark diagram with a transparent background would show light lines on
  a white page in most viewers. So every format carries the background: the
  SVG as a `<rect>` first, the pictures as a filled rectangle.
- **A margin of 16 units** on every side: the drawing's size is tight to
  its outermost stroke. The SVG gets it from its `viewBox` starting at
  `-16 -16`; the picture from a translated canvas.
- **Three pixels to a unit, at most 4096 pixels a side.** Three is sharp on
  any screen and in print at the size a note shows it; 4096 is a texture
  every platform's GPU holds, the oldest Android ones included. A diagram
  too large for both is drawn at a smaller ratio, and its SVG is the one
  that keeps it whole.
- **The SVG's typeface** is the note's, followed by `system-ui, sans-serif`:
  a file opened in another program may not have the note's font. The labels
  were measured with the note's, so a substitute may run a little wider or
  narrower.
- **Where the file goes** is asked as a note's export asks
  (`showExportDestinationDialog`): outside the app through the system's
  save dialog (SAF on Android), or
  into a folder of the library, the note's own to start with. It is written
  by `ExportDelivery.deliverNote`, so the banner, the unique name in the
  library (`name_1.png`) and the hidden-name-then-rename write are the
  export's.
- **The save outlives the tab.** The flow asks and says what happened on
  the shell's context, not the note tab's: closing the tab while the
  picture is drawn does not drop the save. Every failure once the place is
  chosen — the picture, the write — is said with the failed-export banner,
  never lost; a folder the system's dialog cannot be told to open at leaves
  it at the system's own, as a hint is no reason to drop the save.
- **The name** is the note's, then the diagram's title from its parsed
  model (a pie's, a Gantt chart's, an xy chart's, …), or else its number
  among the note's diagrams (#1434): exactly the fences the read view draws
  as one (`ReadLeaf.drawsDiagram`, which the view itself asks), found by
  reading the scanner's blocks up to the fence as the view reads them
  (`lib/src/markdown/diagram_fences.dart`), not by a line pattern of its
  own. A fence inside a longer fence or an indented code block is text, an
  empty fence is code, a fence an item's marker line opens is code too; one
  in a quote or on the lines after an item's marker is drawn, and is
  counted. Only the lines up to the fence are scanned.
- **The button's place.** The row is Edit, Save, Full screen, aligned to
  the right. Edit shows on three kinds only, so it is on the side the row
  grows from: Save and Full screen never move.
- **Where it shows.** The view offers the button only under a
  `DiagramSaveScope`, as Edit is offered under `DiagramEditScope`: the read
  pane and the live editor put one there when the library lends
  `NoteServices.saveDiagram`. An export draws its diagrams with no buttons,
  and a file opened from outside the library has no library to lend it.
  The source mode shows the fence's text, and no diagram.

## Code

- `lib/src/diagrams/diagram_image.dart` — formats and bytes.
- `lib/src/diagrams/diagram_file_name.dart` — title, file name;
  `lib/src/markdown/diagram_fences.dart` — the number.
- `lib/src/markdown/render/diagram_save_scope.dart`,
  `diagram_save_button.dart` — the scope and the button with its menu.
- `lib/src/ui/note_diagram_save.dart` — the note's side: names the file
  from the buffer the asking pane draws.
- `lib/src/ui/diagram_export_flow.dart` — the shell's side: the destination,
  the bytes, the delivery.

## Platforms

Every platform: the bytes are made in Dart, and the file goes through the
export's own save dialog and library write, which every platform has.
