import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// A button the editor's formatting toolbar can show (T-TB-01).
///
/// The enum is the whole catalogue: what a button *does* stays with the
/// editor that owns the command, and what it *looks like* and is *called*
/// lives here, so the settings screen can list the buttons without
/// knowing a thing about markdown.
///
/// [id] is persisted (see `ToolbarLayout`), so it is part of the stored
/// format: renaming one is a migration. [widgetKey] is what tests and the
/// running app identify a button by, and keeps the names the toolbar has
/// always used.
enum ToolbarItem {
  /// `**bold**`.
  bold('bold', 'toolbar-bold', Icons.format_bold),

  /// `*italic*`.
  italic('italic', 'toolbar-italic', Icons.format_italic),

  /// `~~strikethrough~~`.
  strikethrough('strikethrough', 'toolbar-strike', Icons.strikethrough_s),

  /// `==highlight==` (#279).
  highlight('highlight', 'toolbar-highlight', Icons.border_color_outlined),

  /// `<sup>superscript</sup>`.
  superscript('superscript', 'toolbar-sup', Icons.superscript),

  /// `<u>underline</u>`.
  underline('underline', 'toolbar-underline', Icons.format_underline),

  /// A link in the configured format.
  link('link', 'toolbar-link', Icons.link),

  /// A fenced code block.
  code('code', 'toolbar-code', Icons.code),

  /// Pick an image, copy it into the library, link it.
  image('image', 'insert-image', Icons.add_photo_alternate_outlined),

  /// An empty table at the caret, on lines of its own (#262).
  table('table', 'toolbar-table', Icons.table_chart_outlined),

  /// Two columns at the caret, on lines of their own (#729).
  columns('columns', 'toolbar-columns', Icons.view_column_outlined),

  /// The diagram picker: a starter fence at the caret (#1415).
  diagram('diagram', 'toolbar-diagram', Icons.schema_outlined),

  /// The heading-level dialog.
  heading('heading', 'toolbar-heading', Icons.title),

  /// A bulleted list.
  list('list', 'toolbar-list', Icons.format_list_bulleted),

  /// A numbered list.
  orderedList(
    'ordered_list',
    'toolbar-ordered-list',
    Icons.format_list_numbered,
  ),

  /// A checkbox (task) list: `- [ ] ` toggled on the lines (#263).
  checklist('checklist', 'toolbar-checklist', Icons.checklist),

  /// A block quote.
  quote('quote', 'toolbar-quote', Icons.format_quote),

  /// Outdent the selected lines.
  outdent('outdent', 'toolbar-outdent', Icons.format_indent_decrease),

  /// Indent the selected lines.
  indent('indent', 'toolbar-indent', Icons.format_indent_increase),

  /// The editor's extra tools (#136): one button for a list that grows,
  /// rather than a button per feature. The rest of the catalogue is
  /// formats; this one opens `EditorTool`'s sheet.
  tools('tools', 'toolbar-tools', Icons.build_outlined);

  new(this.id, this._key, this.icon);

  /// The persisted id.
  final String id;

  final String _key;

  /// The button's icon, in the toolbar and in the settings list.
  final IconData icon;

  /// The widget key the button carries.
  Key get widgetKey => Key(_key);

  /// The button's name: its tooltip in the editor, its row title in the
  /// settings.
  ///
  /// A getter rather than a constructor field so the label can follow the
  /// app language without the enum having to be rebuilt.
  String get label => switch (this) {
    ToolbarItem.bold => AppStrings.toolbarBold,
    ToolbarItem.italic => AppStrings.toolbarItalic,
    ToolbarItem.strikethrough => AppStrings.toolbarStrikethrough,
    ToolbarItem.highlight => AppStrings.toolbarHighlight,
    ToolbarItem.superscript => AppStrings.toolbarSuperscript,
    ToolbarItem.underline => AppStrings.toolbarUnderline,
    ToolbarItem.link => AppStrings.toolbarLink,
    ToolbarItem.code => AppStrings.toolbarCode,
    ToolbarItem.image => AppStrings.toolbarImage,
    ToolbarItem.table => AppStrings.toolbarTable,
    ToolbarItem.columns => AppStrings.toolbarColumns,
    ToolbarItem.diagram => AppStrings.toolbarDiagram,
    ToolbarItem.heading => AppStrings.toolbarHeading,
    ToolbarItem.list => AppStrings.toolbarList,
    ToolbarItem.orderedList => AppStrings.toolbarOrderedList,
    ToolbarItem.checklist => AppStrings.toolbarChecklist,
    ToolbarItem.quote => AppStrings.toolbarQuote,
    ToolbarItem.outdent => AppStrings.toolbarOutdent,
    ToolbarItem.indent => AppStrings.toolbarIndent,
    ToolbarItem.tools => AppStrings.toolbarTools,
  };

  /// What kind of button it is, for the dividers the desktop's dense
  /// toolbar draws between kinds (#173): the user arranges the order, and
  /// a divider falls wherever two neighbours differ.
  ToolbarGroup get group => switch (this) {
    ToolbarItem.bold ||
    ToolbarItem.italic ||
    ToolbarItem.strikethrough ||
    ToolbarItem.highlight ||
    ToolbarItem.superscript ||
    ToolbarItem.underline => ToolbarGroup.text,
    ToolbarItem.heading ||
    ToolbarItem.list ||
    ToolbarItem.orderedList ||
    ToolbarItem.checklist ||
    ToolbarItem.quote ||
    ToolbarItem.outdent ||
    ToolbarItem.indent => ToolbarGroup.block,
    ToolbarItem.link ||
    ToolbarItem.code ||
    ToolbarItem.image ||
    ToolbarItem.table ||
    ToolbarItem.columns ||
    ToolbarItem.diagram ||
    ToolbarItem.tools => ToolbarGroup.insert,
  };

  /// The item with this [id], or null when the build does not know it.
  static ToolbarItem? fromId(String id) {
    for (final item in ToolbarItem.values) {
      if (item.id == id) return item;
    }
    return null;
  }
}

/// The kinds of toolbar button (#173).
enum ToolbarGroup {
  /// Formats a run of text: bold, italic, strikethrough.
  text,

  /// Shapes a whole line: heading, lists, quote, indent.
  block,

  /// Puts something in: a link, a code block, an image, a tool.
  insert,
}
