import 'package:flutter/foundation.dart' show VoidCallback;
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
  format(3, [
    ToolbarItem.bold,
    ToolbarItem.italic,
    ToolbarItem.strikethrough,
    ToolbarItem.underline,
    ToolbarItem.highlight,
    ToolbarItem.inlineCode,
    ToolbarItem.superscript,
    ToolbarItem.subscript,
    ToolbarItem.inlineMath,
  ]),

  /// What shapes a whole line: the heading strip, then six tiles.
  paragraph(
    3,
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
  insert(4, [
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
  ]);

  new(this.columns, this.items, {this.strip = const <ToolbarItem>[]});

  /// How many tiles a row of the tab holds.
  final int columns;

  /// The tab's tiles, in order.
  final List<ToolbarItem> items;

  /// The controls laid out in one row above the tiles, in order: the
  /// paragraph's body text and its six heading levels.
  final List<ToolbarItem> strip;

  /// Every control of the tab, the strip first.
  Iterable<ToolbarItem> get controls => [...strip, ...items];

  /// The tiles the note can run: those with an action in [actions]. The one
  /// place a command the note cannot run — Image, in a file open on its own —
  /// is left out of the panel and the popover.
  List<ToolbarItem> itemsIn(Map<ToolbarItem, VoidCallback> actions) => [
    for (final item in items)
      if (actions.containsKey(item)) item,
  ];

  /// The strip's controls the note can run, as [itemsIn].
  List<ToolbarItem> stripIn(Map<ToolbarItem, VoidCallback> actions) => [
    for (final item in strip)
      if (actions.containsKey(item)) item,
  ];

  /// The tab's name: the context menu's own.
  String get label => switch (this) {
    FormatPanelTab.format => AppStrings.menuFormat,
    FormatPanelTab.paragraph => AppStrings.menuParagraph,
    FormatPanelTab.insert => AppStrings.menuInsert,
  };
}
