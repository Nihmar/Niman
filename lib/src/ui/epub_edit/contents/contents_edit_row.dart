import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:niman/src/epub/contents/contents_entry.dart';
import 'package:niman/src/ui/epub_edit/contents/contents_command.dart';
import 'package:niman/src/ui/epub_edit/contents/contents_draft.dart';
import 'package:niman/src/ui/epub_edit/contents/contents_title_field.dart';
import 'package:niman/src/ui/strings.dart';

/// How the rows of a contents list being edited are laid out: all alike,
/// for a list to be scrolled to any of them.
final class ContentsRowShape {
  /// The rows of a list [across] wide, their text scaled by [text].
  factory of(double across, TextScaler text, {required bool dense}) {
    final line = text.scale(20);
    final handle = dense ? 40.0 : _button;
    // Its buttons in a menu where they would leave the title no room.
    final menu = across - handle - 3 * _button < text.scale(_leastTitle);
    return ContentsRowShape._(
      handle: handle,
      menu: menu,
      lines: menu ? 2 : 1,
      height: math.max(dense ? 40 : _button, line * (menu ? 2 : 1) + 12),
      deepest: across * 0.3,
    );
  }

  const new _({
    required this.handle,
    required this.menu,
    required this.lines,
    required this.height,
    required this.deepest,
  });

  static const double _button = 48;
  static const double _leastTitle = 240;
  static const double _step = 20;

  /// The width of what an entry is dragged by.
  final double handle;

  /// Whether what can be done to an entry is in a menu.
  final bool menu;

  /// The lines a title may take.
  final int lines;

  /// The height of a row.
  final double height;

  /// The most a title is moved in, however deep it is nested.
  final double deepest;

  /// How far in the title of an entry [level] deep starts.
  double inset(int level) => math.min(level * _step, deepest);
}

/// A row of a contents list being edited: the entry at [index] of [draft].
final class ContentsEditRow extends StatelessWidget {
  /// The row; [shown] says whether readers list the entry, and [focused]
  /// whether the keys are on it.
  const new({
    required this.draft,
    required this.index,
    required this.shape,
    required this.shown,
    required this.focused,
    super.key,
  });

  /// The list.
  final ContentsDraft draft;

  /// The entry's place in it.
  final int index;

  /// How the rows are laid out.
  final ContentsRowShape shape;

  /// Whether readers list it.
  final bool shown;

  /// Whether the list has the keyboard, and this row the keys.
  final bool focused;

  ContentsEntry get _entry => draft.entries[index];

  void _run(ContentsCommand command) => draft.run(command, index);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final selected = draft.selected == index;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: selected ? colors.secondaryContainer.withAlpha(140) : null,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color:
              focused &&
                  FocusManager.instance.highlightMode ==
                      FocusHighlightMode.traditional
              ? colors.primary
              : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          _handle(context),
          SizedBox(width: shape.inset(_entry.level)),
          Expanded(
            child: draft.renaming == _entry.id
                ? ContentsTitleField(
                    key: const Key('contents-title-field'),
                    draft: draft,
                    title: _entry.title,
                  )
                : _title(context, selected: selected),
          ),
          if (shape.menu) _menu(context) else ..._buttons(),
        ],
      ),
    );
  }

  /// The keys, a menu and a screen reader's own actions move an entry too.
  Widget _handle(BuildContext context) => ExcludeSemantics(
    child: ReorderableDragStartListener(
      index: index,
      child: Tooltip(
        message: AppStrings.diagramBuilderDragHandle,
        child: MouseRegion(
          cursor: SystemMouseCursors.grab,
          child: SizedBox(
            key: Key('contents-handle-${_entry.id}'),
            width: shape.handle,
            height: double.infinity,
            child: Icon(
              Icons.drag_indicator,
              size: 20,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    ),
  );

  Widget _title(BuildContext context, {required bool selected}) {
    final theme = Theme.of(context);
    final faint = theme.colorScheme.onSurfaceVariant;
    final untitled = _entry.title.isEmpty;
    return Semantics(
      button: true,
      selected: selected,
      focusable: true,
      focused: focused,
      value: AppStrings.epubContentsLevel(_entry.level + 1),
      // All but the one a tap does; the list's own to move a row are not on
      // the node that is read.
      customSemanticsActions: {
        for (final command in ContentsCommand.values)
          if (command != ContentsCommand.rename && draft.can(command, index))
            CustomSemanticsAction(label: command.label): () => _run(command),
      },
      child: InkWell(
        key: Key('contents-title-${_entry.id}'),
        canRequestFocus: false,
        onTap: () => _run(ContentsCommand.rename),
        child: SizedBox(
          height: double.infinity,
          child: Row(
            children: [
              Flexible(
                child: Text(
                  untitled ? AppStrings.outlineNoTitle : _entry.title,
                  maxLines: shape.lines,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: shown && !untitled ? null : faint,
                    fontStyle: untitled ? FontStyle.italic : null,
                  ),
                ),
              ),
              if (_entry.fromText && shape.menu)
                _mark(
                  context,
                  Icons.auto_stories_outlined,
                  AppStrings.epubContentsFromText,
                )
              else if (_entry.fromText)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 12),
                  child: Text(
                    AppStrings.epubContentsFromText,
                    maxLines: 1,
                    style: theme.textTheme.bodySmall?.copyWith(color: faint),
                  ),
                ),
              if (!shown)
                _mark(
                  context,
                  Icons.visibility_off_outlined,
                  AppStrings.epubContentsNotShown,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mark(BuildContext context, IconData icon, String words) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 8),
    child: Tooltip(
      message: words,
      child: Icon(
        icon,
        size: 16,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );

  List<Widget> _buttons() => [
    for (final command in const [
      ContentsCommand.outdent,
      ContentsCommand.indent,
      ContentsCommand.remove,
    ])
      // Tab goes past the list, however long: its keys do what these do.
      ExcludeFocus(
        child: IconButton(
          key: Key('contents-${command.name}-${_entry.id}'),
          tooltip: command.label,
          icon: Icon(command.icon, size: 20),
          onPressed: draft.can(command, index) ? () => _run(command) : null,
        ),
      ),
  ];

  Widget _menu(BuildContext context) => ExcludeFocus(
    child: PopupMenuButton<ContentsCommand>(
      key: Key('contents-menu-${_entry.id}'),
      tooltip: AppStrings.diagramBuilderMore,
      icon: const Icon(Icons.more_vert),
      onOpened: () => draft.select(index),
      onSelected: _run,
      itemBuilder: (context) => [
        for (final command in ContentsCommand.values)
          PopupMenuItem(
            key: Key('contents-menu-${command.name}'),
            value: command,
            enabled: draft.can(command, index),
            child: Row(
              children: [
                Icon(command.icon, size: 20),
                const SizedBox(width: 12),
                Flexible(child: Text(command.label)),
              ],
            ),
          ),
      ],
    ),
  );
}
