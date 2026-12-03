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

Three directions were drawn; **B** was chosen (2026-12-03).

| Direction | Screens |
|---|---|
| Today — the 32 px toolbar riding the keyboard, for comparison | [0-Today](html/0-Today.html) |
| **A** — Groups: the panel replaces the keyboard; one scrolling sheet of labelled sections, each a grid of tiles | [A-1-Panel](html/A-1-Panel.html) |
| **B** — Tabs: the panel replaces the keyboard; the toolbar row turns into three tabs that mirror the context menu's Format › / Paragraph › / Insert › | [B-1-Format](html/B-1-Format.html) |
| **C** — Grow: the keyboard stays; the toolbar grows upward into a grid above it | [C-1-Grown](html/C-1-Grown.html) |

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
| Keyboard up: the toolbar row as today, Undo, Redo and the user's quick actions, the panel button at its end | [B-0-Keyboard](html/B-0-Keyboard.html) |
| Panel open, **Format** tab: the toolbar row keeps Undo and Redo, its buttons give way to the three tabs, and it ends with the way back to the keyboard; the panel below takes the whole keyboard height. Bold, italic, strikethrough, underline, highlight, code, superscript, subscript, inline math, a 3 × 3 grid, nothing to scroll | [B-1-Format](html/B-1-Format.html) |
| **Paragraph** tab: the whole heading row (Body, 1–6) in one tap each, then bulleted, numbered, task, quote, outdent, indent | [B-2-Paragraph](html/B-2-Paragraph.html) |
| **Insert** tab: link, image, embed a note, table, code block, math block, footnote, horizontal rule — big 4 × 2 buttons | [B-3-Insert](html/B-3-Insert.html) |

## Direction C — Grow

| Screen | Mockup |
|---|---|
| The toolbar grown into three rows of eight icon cells (48 dp) above the keyboard: headings and quote, text formats, lists/indent/link/image/table; the toolbar row keeps Undo, Redo, the inserts that did not fit, and the toggle | [C-1-Grown](html/C-1-Grown.html) |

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
- On the phone screens the toolbar row is 44 px, up from today's 32 px, so
  the toggle is a real target; the other buttons keep their 20 px icons.

Mockup conventions: the small **NEW** tag on *Inline math* and *Embed a
note* marks the two controls that do not exist as commands yet — it is an
annotation, not part of the UI. Active tiles are filled and carry
`aria-pressed`; every button carries an `aria-label`.

## Open questions

- **Toolbar height:** 32 px today, 44 px here. Does the row grow for every
  state, or only when the panel button shows?
- **Where do Columns and the Eisenhower matrix go?** They are toolbar items
  and Insert › entries today but are not in this issue's list.
- **Tablet:** the phone panel at the keyboard's height, or the desktop
  popover on a DeX or hardware keyboard? Not drawn.
- **Desktop:** B is drawn for the phone only. The desktop's toolbar row
  already shows most commands; is its shape the popover of A-2 with B's
  tabs, a fuller toolbar, or both? Does the panel get a keyboard shortcut?
- **Large text in B:** A-4 shows A scrolling at 1.6×; B's pages would
  scroll too. Not drawn.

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
