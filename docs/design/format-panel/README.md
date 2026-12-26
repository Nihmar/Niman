# Format panel — the screens

The mockups for the format panel (#1413), drawn before any code: one button
on the formatting toolbar swaps the soft keyboard for a panel of formatting
controls in the keyboard's place, and the same button brings the keyboard
back. They are drawn on a 412 × 915 dp phone (the keyboard and the panel are
300 dp tall) and a 1280 × 800 desktop window, in the Day palette of
`lib/src/ui/theme/niman.dart` (one screen in the Night palette). The note is
the same in every screen: the caret sits inside a **bold** word of a
bulleted list, so the panel shows what "on" looks like — Bold and Bulleted
list lit, the heading row on Body. Where a mockup and the app disagree, the
app is what ships.

Three directions were drawn; **B** was chosen (2026-12-03). The panel that
shipped from it was drawn again on 2026-12-26: see [Pages](#pages-2026-12-26).

| Direction | Screens |
|---|---|
| Today — the 32 px toolbar riding the keyboard, for comparison | [0-Today](html/0-Today.html) |
| **A** — Groups: the panel replaces the keyboard; one scrolling sheet of labelled sections, each a grid of tiles | [A-1-Panel](html/A-1-Panel.html) |
| **B** — Tabs: the panel replaces the keyboard; the toolbar row turns into three tabs that mirror the context menu's Format › / Paragraph › / Insert › | [B-1-Format](html/B-1-Format.html) |
| **C** — Grow: the keyboard stays; the toolbar grows upward into a grid above it | [C-1-Grown](html/C-1-Grown.html) |
| **D** — Desktop: B's tabs as a popover under the panel button, or docked under the note | [D-1-Popover](html/D-1-Popover.html) |

## Today

| Screen | Mockup |
|---|---|
| Keyboard up, the toolbar on it: Undo, Redo, then bold, italic, strikethrough, highlight, superscript, underline, link, code, image… cut off at the screen's edge; the rest is a sideways swipe away | [0-Today](html/0-Today.html) |

## Direction A — Groups

| Screen | Mockup |
|---|---|
| Phone: the panel in the keyboard's place, sections **Heading**, **Text**, **Paragraph**, **Insert**, five tiles a row (icon over a short label, 52 dp tall); headings Body, 1–3 and a **H4–6** tile that opens a second row; the sheet scrolls, a thumb and a fade say so | [A-1-Panel](html/A-1-Panel.html) |
| Desktop: the same model as a popover under a button at the end of the dense toolbar row; Heading is a single strip of Body and 1–6 | [A-2-Desktop](html/A-2-Desktop.html) |
| A-1 in the Night palette | [A-3-Dark](html/A-3-Dark.html) |
| A-1 at 1.6× text: three tiles a row, full labels (Strikethrough, Headings 4–6), the sheet scrolled so the headings row is half out of sight — it scrolls, it does not clip | [A-4-LargeText](html/A-4-LargeText.html) |

## Direction B — Tabs

| Screen | Mockup |
|---|---|
| Keyboard up: the toolbar row as today (48 dp), Undo, Redo and the quick actions, the panel button (¶) at its end | [B-0-Keyboard](html/B-0-Keyboard.html) |
| Panel open, **Format** tab: the toolbar row keeps Undo and Redo, its buttons give way to the three tabs (the filled pill is the current one), and it ends with the keyboard-glyph button; the panel takes the keyboard's 300 dp. Bold, italic, strikethrough, underline, highlight, code, superscript, subscript, inline math, a 3 × 3 grid, nothing to scroll | [B-1-Format](html/B-1-Format.html) |
| **Paragraph** tab: the whole heading row (Body, 1–6) in one tap each, then bulleted, numbered, task, quote, outdent, indent | [B-2-Paragraph](html/B-2-Paragraph.html) |
| **Insert** tab: link, image, embed a note, table, code block, math block, footnote, horizontal rule — big 4 × 2 buttons | [B-3-Insert](html/B-3-Insert.html) |
| Large text (1.6×), Paragraph tab, scrolled partway: Body takes a row, H1–H6 wrap into two rows of three, the other tiles go to two columns with full labels; the tab labels scale to 17 px; a thumb and a fade say the panel scrolls | [B-4-LargeText](html/B-4-LargeText.html) |

## Direction C — Grow

| Screen | Mockup |
|---|---|
| The toolbar grown into three rows of eight icon cells (48 dp) above the keyboard: headings and quote, text formats, lists/indent/link/image/table; the toolbar row keeps Undo, Redo, the inserts that did not fit, and the toggle | [C-1-Grown](html/C-1-Grown.html) |

## Desktop

There is no soft keyboard, so the panel button (¶) sits at the end of the dense toolbar row and keeps its glyph; the filled pill says the panel is open. The note column is flush left so the popover rests over empty page, clear of the caret line.

| Screen | Mockup |
|---|---|
| **Popover** under the ¶ button, 380 px wide: B's three tabs as a small segmented control, the **Paragraph** tab below in dense form — the heading strip Body/H1–H6, then 32 px items with icon and label in two columns; Body and Bulleted list lit | [D-1-Popover](html/D-1-Popover.html) |
| **Docked**: the panel takes the foot of the note pane, 150 px tall and as wide as the pane, with the tabs as a strip down its left edge; the **Format** tab's nine controls in five columns; the note's text area shrinks above it | [D-2-Docked](html/D-2-Docked.html) |
| D-1 in the Night palette | [D-3-Dark](html/D-3-Dark.html) |


## The toggle, in every screen

- **Place:** pinned at the toolbar row's trailing edge, outside the part that
  scrolls, behind a divider. It is where a right thumb rests and it never
  scrolls out of sight; Undo and Redo keep the lead.
- **Glyph:** a pilcrow (¶) says "format"; while the panel is open the same
  button shows a **keyboard**, so it shows what a tap brings back. Direction
  C keeps the pilcrow, since the keyboard never leaves.
- **State:** outline icon on a bare button when closed; the filled pill
  (`#D2D9F0` / `#23347A`, as in the tablet mockups) while the panel is open,
  with `aria-pressed`.
- On the phone screens the toolbar row is 48 dp (Flutter's
  `kMinInteractiveDimension`), up from today's 32 px, so every button is a
  real target; the icons stay 20 px.

Mockup conventions: the small **NEW** tag on *Inline math* and *Embed a
note* marks the two controls that do not exist as commands yet — it is an
annotation, not part of the UI. Active tiles are filled and carry
`aria-pressed`; every button carries an `aria-label`.

## Open questions

None left; the next step is the spike on devices (#1413).

## Decided with them

- **Direction B, tabs.** Three short pages that follow the context menu's
  own groups (Format, Paragraph, Insert) and do not scroll at the default
  text size.
- **The toolbar row changes role, it does not repeat.** With the keyboard
  up it is today's toolbar: Undo, Redo and the quick actions the user
  picks, with the panel button at its end. With the panel open it keeps
  Undo and Redo, turns its buttons into the three tabs, and ends with the
  button back to the keyboard; the panel gets the whole keyboard height.
- **One catalogue.** Quick actions and the panel draw on one list of
  commands: anything in the panel can be a quick action, ordered and
  hidden in Settings like today's items. `ToolbarItem` grows to hold each
  heading level, subscript, code block, math block, footnote, rule, inline
  math and embed a note.
- **The panel button keeps the pilcrow (¶)**, pinned at the row's end; a
  keyboard glyph on the filled pill while the panel is open. Its label
  ("Format panel" / "Back to the keyboard") is in the tooltip and the
  semantics.
- **The phone toolbar row is 48 dp**, Flutter's `kMinInteractiveDimension`
  and the size of the note chrome's own touch buttons
  (`note_view_chrome.dart`), in every state: today's 32 px row grows, it
  does not change height when the panel opens.
- **A hardware keyboard keeps the toolbar.** On a tablet with a keyboard
  case or on DeX the row shows whenever the note has focus, as it does
  today, and the panel opens at a default height since there is no soft
  keyboard to measure.
- **The desktop gets the popover (D-1).** The ¶ button ends the dense
  toolbar row and opens B's three tabs in a popover anchored under it,
  about 380 px wide, with dense 32 px items; a click away or Esc closes
  it, and it never covers the caret line. D-2, the docked panel, was
  drawn and set aside.
- **The panel's key is `Ctrl+.`** (`⌃.` on a Mac, where `⌘.` is the
  system's cancel): it opens and closes the panel, it is rebindable in
  Settings → Keyboard shortcuts, and *Format panel* is in the command
  palette.
- **Columns, the diagram picker and the Eisenhower matrix go in the Insert
  tab**, which then holds every insert the context menu has: eleven tiles,
  still without scrolling at the default text size. B-3 was drawn with the
  first eight.

## Pages (2026-12-26)

B was hard to read on a phone: the lit state was a fill 1.16 : 1 off its
ground, the tabs were squeezed by empty room between redo and them, and on a
phone on its side a page scrolled in two. Decided:

- **The sections are pages** a finger turns, the tabs staying as they are. The
  neighbour's edge is in sight (24 dp at the ends, 14 on both sides of the
  middle one). One swipe is one section; it does not go round. The tabs' pill
  is where the pages are, not where they are going.
- **The system's gesture strips are left to it**: a drag from the screen's edge
  is Back. A tap on the edge of the next page turns to it and runs nothing.
- **On** is an accent tint and a 2 dp accent line, on the panel, the toolbar
  and the popover. The text keeps its colour, so it reads in every palette.
- **A command the note cannot run keeps its place**, greyed, and says why:
  Image outside a library. The toolbar and the context menu still leave it out.
- **A tab has a dot** while something of its section is on and another one
  shows. Body does not count: a line is always at some level.
- **A panel 720 dp wide and 260 tall** or more has the three sections side by
  side, without tabs — but not at a large text size, which keeps the pages.
- **The code block has an icon of its own**: it was inline code's.
