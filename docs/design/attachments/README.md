# The attachment manager — the screens, and the decisions

The mockups #1571 was agreed against (2026-12-23), before any code, in
`html/`. They are drawn to look like Niman, in the Night
palette of `lib/src/ui/theme/niman.dart`, with invented content; where a mockup
and the app disagree, the app is what ships.
How it works is
[docs/records/attachments.md](../../records/attachments.md).

| Screen | Desktop | Phone |
|---|---|---|
| The list: filters, order, and the notes that use a file | [Desktop-1-List](html/Desktop-1-List.html) | [Phone-1-List](html/Phone-1-List.html) |
| The grid: the pictures, with name, size and uses | [Desktop-2-Grid](html/Desktop-2-Grid.html) | [Phone-2-Grid](html/Phone-2-Grid.html) |
| Unused files, two selected, and the ones to **Check first** | [Desktop-3-Unused](html/Desktop-3-Unused.html) | [Phone-3-Select](html/Phone-3-Select.html) (in the grid) |
| Duplicates: which one to keep | [Desktop-4-Duplicates](html/Desktop-4-Duplicates.html) | — (the same groups, one column) |

## Decided with the owner

- **A list and a grid.** The grid was asked for when the plan was approved: a
  picture is recognised by looking at it, not by its name. The two share
  filters, order and selection. *Duplicates* is always a list, being groups:
  the pair is disabled there and keeps its place.
- **A window on a desktop, a page on a phone**, as the trash.
- **Books, PDFs and comics are listed, never as unused.**
- **Duplicates are merged**, links included, not only pointed out.
- **Unused is exact, or it is not offered**: the index learns the missing uses
  first, and a file whose name turns up in a note goes to *Check first*.
