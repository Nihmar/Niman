import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/ui/strings.dart';

/// One page of the format panel (#1413): the groups of the context menu's
/// Format ›, Paragraph › and Insert ›.
///
/// The tabs hold every [ToolbarItem] but two: the heading-level dialog, which
/// the panel's heading strip replaces, and the Tools button, which opens a
/// sheet of its own. The rest are there whether the user hid them from the
/// toolbar row or not: the row is the quick actions the user picked, the
/// panel is the catalogue.
enum FormatPanelTab {
  /// Marks on a run of text: nine tiles, three by three.
  format(
    (page: 3, short: 5, side: 3),
    [
      ToolbarItem.bold,
      ToolbarItem.italic,
      ToolbarItem.strikethrough,
      ToolbarItem.underline,
      ToolbarItem.highlight,
      ToolbarItem.inlineCode,
      ToolbarItem.superscript,
      ToolbarItem.subscript,
      ToolbarItem.inlineMath,
    ],
  ),

  /// What shapes a whole line: the heading strip, then six tiles.
  paragraph(
    (page: 3, short: 6, side: 2),
    [
      ToolbarItem.list,
      ToolbarItem.orderedList,
      ToolbarItem.checklist,
      ToolbarItem.quote,
      ToolbarItem.outdent,
      ToolbarItem.indent,
    ],
    strip: [
      ToolbarItem.body,
      ToolbarItem.heading1,
      ToolbarItem.heading2,
      ToolbarItem.heading3,
      ToolbarItem.heading4,
      ToolbarItem.heading5,
      ToolbarItem.heading6,
    ],
  ),

  /// What is put in the note: twelve tiles, four to a row.
  insert(
    (page: 4, short: 6, side: 3),
    [
      ToolbarItem.link,
      ToolbarItem.image,
      ToolbarItem.embedNote,
      ToolbarItem.table,
      ToolbarItem.columns,
      ToolbarItem.diagram,
      ToolbarItem.view,
      ToolbarItem.eisenhower,
      ToolbarItem.code,
      ToolbarItem.mathBlock,
      ToolbarItem.footnote,
      ToolbarItem.rule,
    ],
  );

  new(this.columns, this.items, {this.strip = const <ToolbarItem>[]});

  /// How many tiles a row of the tab holds: on a page of its own, on one
  /// that is wide and not tall (a phone on its side), and beside the other two
  /// tabs (a tablet).
  final ({int page, int short, int side}) columns;

  /// The tab's tiles, in order.
  final List<ToolbarItem> items;

  /// The controls laid out in one row above the tiles, in order: the
  /// paragraph's body text and its six heading levels.
  final List<ToolbarItem> strip;

  /// Every control of the tab, the strip first.
  Iterable<ToolbarItem> get controls => [...strip, ...items];

  /// Whether one of the tab's formats is in [active], which the tab says with
  /// a dot. Body text does not count: a line is always at some level, and that
  /// one is no format.
  bool litBy(Set<ToolbarItem> active) =>
      controls.any((item) => item != ToolbarItem.body && active.contains(item));

  /// The tab's name: the context menu's own.
  String get label => switch (this) {
    FormatPanelTab.format => AppStrings.menuFormat,
    FormatPanelTab.paragraph => AppStrings.menuParagraph,
    FormatPanelTab.insert => AppStrings.menuInsert,
  };
}
