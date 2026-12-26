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

  /// `<sub>subscript</sub>`.
  subscript('subscript', 'toolbar-sub', Icons.subscript),

  /// `<u>underline</u>`.
  underline('underline', 'toolbar-underline', Icons.format_underline),

  /// `` `inline code` ``.
  inlineCode('inline_code', 'toolbar-inline-code', Icons.code),

  /// `$inline math$`.
  inlineMath('inline_math', 'toolbar-inline-math', Icons.calculate_outlined),

  /// A link in the configured format.
  link('link', 'toolbar-link', Icons.link),

  /// `![[note]]`, another note shown in this one.
  embedNote('embed_note', 'toolbar-embed-note', Icons.sticky_note_2_outlined),

  /// A fenced code block (the inline code is [inlineCode]).
  code('code', 'toolbar-code', Icons.data_object_outlined),

  /// Pick an image, copy it into the library, link it.
  image('image', 'insert-image', Icons.add_photo_alternate_outlined),

  /// An empty table at the caret, on lines of its own (#262).
  table('table', 'toolbar-table', Icons.table_chart_outlined),

  /// Two columns at the caret, on lines of their own (#729).
  columns('columns', 'toolbar-columns', Icons.view_column_outlined),

  /// The diagram picker: a starter fence at the caret (#1415).
  diagram('diagram', 'toolbar-diagram', Icons.schema_outlined),

  /// The view editor: a `view` block of the notes there are (#1599).
  view('view', 'toolbar-view', Icons.dataset_outlined),

  /// An Eisenhower matrix at the caret (#1139).
  eisenhower('eisenhower', 'toolbar-eisenhower', Icons.grid_view_outlined),

  /// A `$$` math block.
  mathBlock('math_block', 'toolbar-math-block', Icons.functions),

  /// A footnote cited at the caret.
  footnote('footnote', 'toolbar-footnote', Icons.short_text),

  /// A horizontal rule.
  rule('rule', 'toolbar-rule', Icons.horizontal_rule),

  /// The heading-level dialog.
  heading('heading', 'toolbar-heading', Icons.title),

  /// The line as body text: its heading level taken off.
  body('body', 'toolbar-body', Icons.notes),

  /// The line as a level 1 heading, in one tap.
  heading1('heading_1', 'toolbar-heading-1', Icons.looks_one_outlined),

  /// The line as a level 2 heading.
  heading2('heading_2', 'toolbar-heading-2', Icons.looks_two_outlined),

  /// The line as a level 3 heading.
  heading3('heading_3', 'toolbar-heading-3', Icons.looks_3_outlined),

  /// The line as a level 4 heading.
  heading4('heading_4', 'toolbar-heading-4', Icons.looks_4_outlined),

  /// The line as a level 5 heading.
  heading5('heading_5', 'toolbar-heading-5', Icons.looks_5_outlined),

  /// The line as a level 6 heading.
  heading6('heading_6', 'toolbar-heading-6', Icons.looks_6_outlined),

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

  /// The buttons added for the format panel (#1413): in the catalogue — in
  /// Settings, and in the panel — but hidden from the toolbar until the user
  /// shows them, so a toolbar row looks as it did.
  static const Set<ToolbarItem> startHidden = {
    ToolbarItem.subscript,
    ToolbarItem.inlineCode,
    ToolbarItem.inlineMath,
    ToolbarItem.embedNote,
    ToolbarItem.view,
    ToolbarItem.eisenhower,
    ToolbarItem.mathBlock,
    ToolbarItem.footnote,
    ToolbarItem.rule,
    ToolbarItem.body,
    ToolbarItem.heading1,
    ToolbarItem.heading2,
    ToolbarItem.heading3,
    ToolbarItem.heading4,
    ToolbarItem.heading5,
    ToolbarItem.heading6,
  };

  /// Whether the button is on the toolbar before the user chooses.
  bool get shownByDefault => !startHidden.contains(this);

  /// Whether the button is an on/off one, and says so to a screen reader
  /// (#1413). The others run and leave nothing lit: an indent, an insert.
  bool get toggles => !_plain.contains(this);

  static const Set<ToolbarItem> _plain = {
    ToolbarItem.outdent,
    ToolbarItem.indent,
    ToolbarItem.image,
    ToolbarItem.embedNote,
    ToolbarItem.table,
    ToolbarItem.columns,
    ToolbarItem.diagram,
    ToolbarItem.view,
    ToolbarItem.eisenhower,
    ToolbarItem.mathBlock,
    ToolbarItem.footnote,
    ToolbarItem.rule,
  };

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
    ToolbarItem.subscript => AppStrings.formatSubscript,
    ToolbarItem.underline => AppStrings.toolbarUnderline,
    ToolbarItem.inlineCode => AppStrings.formatInlineCode,
    ToolbarItem.inlineMath => AppStrings.toolbarInlineMath,
    ToolbarItem.link => AppStrings.toolbarLink,
    ToolbarItem.embedNote => AppStrings.toolbarEmbedNote,
    ToolbarItem.code => AppStrings.toolbarCode,
    ToolbarItem.image => AppStrings.toolbarImage,
    ToolbarItem.table => AppStrings.toolbarTable,
    ToolbarItem.columns => AppStrings.toolbarColumns,
    ToolbarItem.diagram => AppStrings.toolbarDiagram,
    ToolbarItem.view => AppStrings.viewInsert,
    ToolbarItem.eisenhower => AppStrings.eisenhowerMatrix,
    ToolbarItem.mathBlock => AppStrings.insertMathBlock,
    ToolbarItem.footnote => AppStrings.insertFootnote,
    ToolbarItem.rule => AppStrings.insertRule,
    ToolbarItem.heading => AppStrings.toolbarHeading,
    ToolbarItem.body => AppStrings.menuBody,
    ToolbarItem.heading1 => '${AppStrings.menuHeadingWord} 1',
    ToolbarItem.heading2 => '${AppStrings.menuHeadingWord} 2',
    ToolbarItem.heading3 => '${AppStrings.menuHeadingWord} 3',
    ToolbarItem.heading4 => '${AppStrings.menuHeadingWord} 4',
    ToolbarItem.heading5 => '${AppStrings.menuHeadingWord} 5',
    ToolbarItem.heading6 => '${AppStrings.menuHeadingWord} 6',
    ToolbarItem.list => AppStrings.toolbarList,
    ToolbarItem.orderedList => AppStrings.toolbarOrderedList,
    ToolbarItem.checklist => AppStrings.toolbarChecklist,
    ToolbarItem.quote => AppStrings.toolbarQuote,
    ToolbarItem.outdent => AppStrings.toolbarOutdent,
    ToolbarItem.indent => AppStrings.toolbarIndent,
    ToolbarItem.tools => AppStrings.toolbarTools,
  };

  /// The button's name on the format panel, where the tab it stands on or the
  /// row it is in says the rest: short enough for a tile. A screen reader is
  /// told the whole [label].
  String get panelLabel => switch (this) {
    ToolbarItem.body => AppStrings.formatPanelBody,
    ToolbarItem.image => AppStrings.formatPanelImage,
    _ => headingLevel == null ? label : 'H$headingLevel',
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
    ToolbarItem.subscript ||
    ToolbarItem.underline ||
    ToolbarItem.inlineCode ||
    ToolbarItem.inlineMath => ToolbarGroup.text,
    ToolbarItem.heading ||
    ToolbarItem.body ||
    ToolbarItem.heading1 ||
    ToolbarItem.heading2 ||
    ToolbarItem.heading3 ||
    ToolbarItem.heading4 ||
    ToolbarItem.heading5 ||
    ToolbarItem.heading6 ||
    ToolbarItem.list ||
    ToolbarItem.orderedList ||
    ToolbarItem.checklist ||
    ToolbarItem.quote ||
    ToolbarItem.outdent ||
    ToolbarItem.indent => ToolbarGroup.block,
    ToolbarItem.link ||
    ToolbarItem.embedNote ||
    ToolbarItem.code ||
    ToolbarItem.image ||
    ToolbarItem.table ||
    ToolbarItem.columns ||
    ToolbarItem.diagram ||
    ToolbarItem.view ||
    ToolbarItem.eisenhower ||
    ToolbarItem.mathBlock ||
    ToolbarItem.footnote ||
    ToolbarItem.rule ||
    ToolbarItem.tools => ToolbarGroup.insert,
  };

  /// The heading button of [level] (1 to 6), or null.
  static ToolbarItem? headingOf(int level) => switch (level) {
    1 => ToolbarItem.heading1,
    2 => ToolbarItem.heading2,
    3 => ToolbarItem.heading3,
    4 => ToolbarItem.heading4,
    5 => ToolbarItem.heading5,
    6 => ToolbarItem.heading6,
    _ => null,
  };

  /// The heading level the button sets (1 to 6), or null for any other.
  int? get headingLevel => switch (this) {
    ToolbarItem.heading1 => 1,
    ToolbarItem.heading2 => 2,
    ToolbarItem.heading3 => 3,
    ToolbarItem.heading4 => 4,
    ToolbarItem.heading5 => 5,
    ToolbarItem.heading6 => 6,
    _ => null,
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
