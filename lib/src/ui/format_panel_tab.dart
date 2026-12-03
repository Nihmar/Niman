import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/ui/strings.dart';

/// One page of the format panel (#1413): the groups of the context menu's
/// Format ›, Paragraph › and Insert ›.
///
/// Together the tabs hold every [ToolbarItem], whether the user hid it from
/// the toolbar row or not: the row is the quick actions the user picked, the
/// panel is the whole catalogue.
enum FormatPanelTab {
  /// Marks on a run of text.
  format([
    ToolbarItem.bold,
    ToolbarItem.italic,
    ToolbarItem.strikethrough,
    ToolbarItem.underline,
    ToolbarItem.highlight,
    ToolbarItem.superscript,
  ]),

  /// What shapes a whole line.
  paragraph([
    ToolbarItem.list,
    ToolbarItem.orderedList,
    ToolbarItem.checklist,
    ToolbarItem.quote,
    ToolbarItem.outdent,
    ToolbarItem.indent,
    ToolbarItem.heading,
  ]),

  /// What is put in the note.
  insert([
    ToolbarItem.link,
    ToolbarItem.image,
    ToolbarItem.table,
    ToolbarItem.columns,
    ToolbarItem.code,
    ToolbarItem.tools,
  ]);

  new(this.items);

  /// The tab's controls, in order.
  final List<ToolbarItem> items;

  /// The tab's name: the context menu's own.
  String get label => switch (this) {
    FormatPanelTab.format => AppStrings.menuFormat,
    FormatPanelTab.paragraph => AppStrings.menuParagraph,
    FormatPanelTab.insert => AppStrings.menuInsert,
  };
}
