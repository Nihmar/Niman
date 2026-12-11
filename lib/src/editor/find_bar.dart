/// The find & replace bar over a surface's own find state (T-WYS-08, #245).
///
/// Over the [FindBarModel] the surface keeps over its buffer: the query
/// row, the replace row, the match counter and the navigation buttons.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/editor/note_column.dart';
import 'package:niman/src/ui/strings.dart';

/// What a find bar shows and drives: the state and the actions of one
/// surface's find.
abstract interface class FindBarModel implements Listenable {
  /// Whether the bar is open.
  bool get visible;

  /// Whether the bar shows its replace row.
  bool get replaceMode;

  /// Whether the query is matched case-sensitively.
  bool get caseSensitive;

  /// Whether the query is a regular expression (#1394).
  bool get regex;

  /// Whether a match has to be a whole word.
  bool get wholeWord;

  /// Whether a replacement takes the case of the match it replaces.
  bool get preserveCase;

  /// Whether the search is held to a range of the note.
  bool get inSelection;

  /// Why the query is not a valid pattern, or null when it is one.
  String? get queryError;

  /// How many matches the query has.
  int get matchCount;

  /// The 0-based index of the current match, or -1.
  int get matchIndex;

  /// The query the bar edits.
  TextEditingController get findInput;

  /// The query field's focus, when the model moves it itself; null lets the
  /// field take the focus as it appears.
  FocusNode? get findFocus;

  /// The replacement the bar edits.
  TextEditingController get replaceInput;

  /// The replacement field's focus, when the model keeps one: with both
  /// fields' nodes, Tab goes from one to the other and never out of the bar.
  FocusNode? get replaceFocus;

  /// Runs the search again: the query changed.
  void search();

  /// Flips the replace row.
  void toggleMode();

  /// Flips case sensitivity.
  void toggleCaseSensitive();

  /// Flips the regular expression.
  void toggleRegex();

  /// Flips whole words.
  void toggleWholeWord();

  /// Flips holding the search to the selection.
  void toggleInSelection();

  /// Flips the case a replacement keeps.
  void togglePreserveCase();

  /// Goes to the next match, wrapping around.
  void nextMatch();

  /// Goes to the previous match, wrapping around.
  void previousMatch();

  /// Replaces the current match.
  void replaceMatch();

  /// Replaces every match.
  void replaceAllMatches();

  /// Closes the bar.
  void close();
}

/// The bar over [controller].
final class FindBar extends StatelessWidget implements PreferredSizeWidget {
  /// Creates the bar over [controller]; [keyPrefix] names its fields and
  /// buttons (`wysiwyg-find-input`, …).
  const new({
    required this.controller,
    this.column = NoteColumn.off,
    this.keyPrefix = 'wysiwyg',
    super.key,
  });

  /// The find state and actions.
  final FindBarModel controller;

  /// What the bar's keys start with.
  final String keyPrefix;

  /// The note's column: the bar's rows keep to it (issue #171).
  final NoteColumn column;

  /// Height of one row of the bar, which grows with the lines its field holds.
  static const double _rowHeight = 44;

  /// How many lines a field of the bar shows before it scrolls (#1468).
  static const int _fieldLines = 4;

  /// How wide the bar has to be for its option toggles to share the query's
  /// row; on a narrower one (a phone) they have a row of their own.
  static const double _wideBar = 560;

  @override
  Size get preferredSize => Size(
    double.infinity,
    controller.visible && controller.replaceMode ? _rowHeight * 2 : _rowHeight,
  );

  /// The key of an option toggle, as the tooltip names it: `Alt+R`, and
  /// `⌥⌘R` where the modifier is the Mac's.
  static String keyLabel(String letter, {TargetPlatform? platform}) =>
      _isApple(platform) ? '⌥⌘$letter' : 'Alt+$letter';

  static bool _isApple(TargetPlatform? platform) =>
      switch (platform ?? defaultTargetPlatform) {
        TargetPlatform.macOS || TargetPlatform.iOS => true,
        _ => false,
      };

  /// The option keys: `Alt+C` case, `Alt+W` whole word, `Alt+R` regular
  /// expression, `Alt+L` in selection and `Alt+P` preserve case — `⌥⌘` on a
  /// Mac, where `⌥` alone types a letter.
  Map<ShortcutActivator, VoidCallback> _optionKeys() {
    final apple = _isApple(null);
    SingleActivator key(LogicalKeyboardKey letter) =>
        SingleActivator(letter, alt: true, meta: apple);
    return <ShortcutActivator, VoidCallback>{
      key(LogicalKeyboardKey.keyC): controller.toggleCaseSensitive,
      key(LogicalKeyboardKey.keyW): controller.toggleWholeWord,
      key(LogicalKeyboardKey.keyR): controller.toggleRegex,
      key(LogicalKeyboardKey.keyL): controller.toggleInSelection,
      key(LogicalKeyboardKey.keyP): controller.togglePreserveCase,
    };
  }

  @override
  Widget build(BuildContext context) {
    if (!controller.visible) return const SizedBox.shrink();
    final theme = Theme.of(context);
    // The keys every find bar answers from its fields: Escape closes it,
    // Shift+Enter, F3 and the page keys walk the matches.
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): controller.close,
        const SingleActivator(LogicalKeyboardKey.enter, shift: true):
            controller.previousMatch,
        const SingleActivator(LogicalKeyboardKey.f3): controller.nextMatch,
        const SingleActivator(LogicalKeyboardKey.f3, shift: true):
            controller.previousMatch,
        ..._optionKeys(),
        // The page keys walk the results.
        const SingleActivator(LogicalKeyboardKey.pageDown):
            controller.nextMatch,
        const SingleActivator(LogicalKeyboardKey.pageUp):
            controller.previousMatch,
        if (controller.findFocus != null && controller.replaceFocus != null)
          for (final shift in <bool>[false, true])
            SingleActivator(LogicalKeyboardKey.tab, shift: shift): _cycle,
      },
      child: _bar(theme),
    );
  }

  /// Tab: from the query to the replacement and back, while the replace row
  /// is open; the query keeps it otherwise.
  void _cycle() {
    final find = controller.findFocus!;
    final replace = controller.replaceFocus!;
    if (!controller.replaceMode) {
      find.requestFocus();
      return;
    }
    (find.hasFocus ? replace : find).requestFocus();
  }

  Widget _bar(ThemeData theme) {
    return Material(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NoteColumnPadding(
            column: column,
            child: LayoutBuilder(
              builder: (context, constraints) {
                // The toggles share the query's row where there is room for
                // them, and are a row of their own where there is not.
                final wide = constraints.maxWidth >= _wideBar;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _findRow(theme, wide: wide),
                    if (!wide) _optionsRow(theme),
                    if (controller.replaceMode) _replaceRow(theme),
                  ],
                );
              },
            ),
          ),
          const Divider(height: 1, thickness: 1),
        ],
      ),
    );
  }

  Widget _findRow(ThemeData theme, {required bool wide}) {
    final count = controller.matchCount;
    final invalid = controller.queryError != null;
    final label = invalid
        ? AppStrings.editorFindInvalidPattern
        : count == 0
        ? '0'
        : '${controller.matchIndex + 1}/$count';
    final error = theme.colorScheme.error;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _rowHeight),
      child: Row(
        children: [
          const SizedBox(width: 4),
          _unfocusable(
            IconButton(
              key: Key('$keyPrefix-find-mode'),
              tooltip: controller.replaceMode
                  ? AppStrings.editorFindCloseTooltip
                  : AppStrings.editorFindReplaceModeTooltip,
              icon: Icon(
                controller.replaceMode
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                size: 20,
              ),
              visualDensity: VisualDensity.compact,
              onPressed: controller.toggleMode,
            ),
          ),
          Expanded(
            child: _lines(
              text: controller.findInput,
              onEnter: controller.nextMatch,
              onBreak: controller.search,
              field: TextField(
                key: Key('$keyPrefix-find-input'),
                controller: controller.findInput,
                focusNode: controller.findFocus,
                autofocus: true,
                // A query that is not a pattern is written in the error
                // colour, and the bar says it where the count would be.
                style: invalid
                    ? theme.textTheme.bodyMedium?.copyWith(color: error)
                    : theme.textTheme.bodyMedium,
                decoration: InputDecoration(
                  hintText: AppStrings.editorFindHint,
                  border: InputBorder.none,
                  isDense: true,
                ),
                keyboardType: TextInputType.multiline,
                minLines: 1,
                maxLines: _fieldLines,
                textInputAction: TextInputAction.search,
                onChanged: (_) => controller.search(),
                onSubmitted: (_) => controller.nextMatch(),
              ),
            ),
          ),
          Tooltip(
            message: controller.queryError ?? '',
            child: Text(
              label,
              key: Key('$keyPrefix-find-count'),
              style: invalid
                  ? theme.textTheme.bodySmall?.copyWith(color: error)
                  : theme.textTheme.bodySmall,
            ),
          ),
          const SizedBox(width: 8),
          if (wide) ..._toggles(theme),
          _iconButton(
            key: Key('$keyPrefix-find-prev'),
            tooltip: AppStrings.editorFindPreviousTooltip,
            icon: Icons.keyboard_arrow_up,
            theme: theme,
            onPressed: count == 0 ? null : controller.previousMatch,
          ),
          _iconButton(
            key: Key('$keyPrefix-find-next'),
            tooltip: AppStrings.editorFindNextTooltip,
            icon: Icons.keyboard_arrow_down,
            theme: theme,
            onPressed: count == 0 ? null : controller.nextMatch,
          ),
          _iconButton(
            key: Key('$keyPrefix-find-close'),
            tooltip: AppStrings.editorFindCloseTooltip,
            icon: Icons.close,
            theme: theme,
            onPressed: controller.close,
          ),
        ],
      ),
    );
  }

  /// The toggles of what a query means: the case, whole words, a regular
  /// expression and the selection.
  List<Widget> _toggles(ThemeData theme) => <Widget>[
    _toggle(
      key: Key('$keyPrefix-find-case'),
      tooltip: AppStrings.editorFindCaseTooltip,
      letter: 'C',
      icon: Icons.text_fields,
      active: controller.caseSensitive,
      theme: theme,
      onPressed: controller.toggleCaseSensitive,
    ),
    _toggle(
      key: Key('$keyPrefix-find-word'),
      tooltip: AppStrings.editorFindWholeWordTooltip,
      letter: 'W',
      icon: Icons.abc,
      active: controller.wholeWord,
      theme: theme,
      onPressed: controller.toggleWholeWord,
    ),
    _toggle(
      key: Key('$keyPrefix-find-regex'),
      tooltip: AppStrings.editorFindRegexTooltip,
      letter: 'R',
      glyph: '.*',
      active: controller.regex,
      theme: theme,
      onPressed: controller.toggleRegex,
    ),
    _toggle(
      key: Key('$keyPrefix-find-selection'),
      tooltip: AppStrings.editorFindInSelectionTooltip,
      letter: 'L',
      icon: Icons.select_all,
      active: controller.inSelection,
      theme: theme,
      onPressed: controller.toggleInSelection,
    ),
  ];

  /// The toggles on a row of their own, under a narrow bar's query: where the
  /// replace row has its own, so that nothing moves as the bar changes.
  Widget _optionsRow(ThemeData theme) => SizedBox(
    height: _rowHeight - 8,
    child: Row(children: [const SizedBox(width: 48), ..._toggles(theme)]),
  );

  Widget _replaceRow(ThemeData theme) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: _rowHeight),
    child: Row(
      children: [
        const SizedBox(width: 48),
        Expanded(
          child: _lines(
            text: controller.replaceInput,
            onEnter: controller.replaceMatch,
            field: TextField(
              key: Key('$keyPrefix-replace-input'),
              controller: controller.replaceInput,
              focusNode: controller.replaceFocus,
              style: theme.textTheme.bodyMedium,
              decoration: InputDecoration(
                hintText: AppStrings.editorReplaceHint,
                border: InputBorder.none,
                isDense: true,
              ),
              keyboardType: TextInputType.multiline,
              minLines: 1,
              maxLines: _fieldLines,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => controller.replaceMatch(),
            ),
          ),
        ),
        _toggle(
          key: Key('$keyPrefix-replace-case'),
          tooltip: AppStrings.editorFindPreserveCaseTooltip,
          letter: 'P',
          glyph: 'Ab',
          active: controller.preserveCase,
          theme: theme,
          onPressed: controller.togglePreserveCase,
        ),
        _iconButton(
          key: Key('$keyPrefix-replace-one'),
          tooltip: AppStrings.editorReplaceOneTooltip,
          icon: Icons.find_replace,
          theme: theme,
          onPressed: controller.matchCount == 0
              ? null
              : controller.replaceMatch,
        ),
        _iconButton(
          key: Key('$keyPrefix-replace-all'),
          tooltip: AppStrings.editorReplaceAllTooltip,
          icon: Icons.done_all,
          theme: theme,
          onPressed: controller.matchCount == 0
              ? null
              : controller.replaceAllMatches,
        ),
        const SizedBox(width: 4),
      ],
    ),
  );

  /// [field], a text field that takes line breaks (#1468): a query or a
  /// replacement pasted over several lines shows as them. Enter keeps its job,
  /// [onEnter], and Ctrl+Enter (⌘↩ on a Mac) writes the line break, which
  /// [onBreak] hears of as it hears of any other edit.
  Widget _lines({
    required TextEditingController text,
    required VoidCallback onEnter,
    required Widget field,
    VoidCallback? onBreak,
  }) {
    final apple = _isApple(null);
    void write() {
      final at = text.selection;
      if (!at.isValid) return;
      text.value = text.value.copyWith(
        text: text.text.replaceRange(at.start, at.end, '\n'),
        selection: TextSelection.collapsed(offset: at.start + 1),
      );
      onBreak?.call();
    }

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        for (final key in <LogicalKeyboardKey>[
          LogicalKeyboardKey.enter,
          LogicalKeyboardKey.numpadEnter,
        ]) ...<ShortcutActivator, VoidCallback>{
          SingleActivator(key): onEnter,
          SingleActivator(key, control: !apple, meta: apple): write,
        },
      },
      child: field,
    );
  }

  Widget _iconButton({
    required Key key,
    required String tooltip,
    required IconData icon,
    required ThemeData theme,
    VoidCallback? onPressed,
  }) => _unfocusable(
    IconButton(
      key: key,
      tooltip: tooltip,
      icon: Icon(icon, size: 18),
      visualDensity: VisualDensity.compact,
      onPressed: onPressed,
    ),
  );

  /// A toggle: an [icon] or a [glyph] written out, in the primary colour on a
  /// tint while it is on, with its key (`Alt+[letter]`) in the tooltip.
  Widget _toggle({
    required Key key,
    required String tooltip,
    required String letter,
    required bool active,
    required ThemeData theme,
    required VoidCallback onPressed,
    IconData? icon,
    String? glyph,
  }) {
    final colour = active ? theme.colorScheme.primary : null;
    return _unfocusable(
      Semantics(
        toggled: active,
        child: IconButton(
          key: key,
          tooltip: '$tooltip (${keyLabel(letter)})',
          isSelected: active,
          icon: icon != null
              ? Icon(icon, size: 18, color: colour)
              : Text(
                  glyph!,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'monospace',
                    color: colour,
                  ),
                ),
          style: IconButton.styleFrom(
            backgroundColor: active
                ? theme.colorScheme.primary.withAlpha(36)
                : null,
          ),
          visualDensity: VisualDensity.compact,
          onPressed: onPressed,
        ),
      ),
    );
  }

  /// [button], left out of the Tab order: Tab goes from the query to the
  /// replacement and back, the fields a keyboard types in, and the buttons
  /// have their keys (Enter, F3, Escape) already.
  static Widget _unfocusable(Widget button) => ExcludeFocus(child: button);
}
