/// The chapter editor's bars (#1535): Read | Edit and Save, the changes
/// counted, and the toolbar — at the top on a desktop, in one row with them;
/// on a phone the toolbar rides over the keyboard, below the text.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/editor/toolbar.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/markdown/edit/edit_history.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_actions.dart';
import 'package:niman/src/ui/key_map.dart';
import 'package:niman/src/ui/strings.dart';

/// The two buttons that go to the previous and the next change.
typedef EpubChangeButtons = ({
  VoidCallback onPrevious,
  VoidCallback onNext,
  bool enabled,
});

/// The changes' buttons as the bar draws them, greyed when there is none.
List<Widget> _changeButtons(EpubChangeButtons changes) => [
  IconButton(
    key: const Key('epub-edit-previous-change'),
    tooltip: AppStrings.epubEditPreviousChange,
    icon: const Icon(Icons.keyboard_arrow_up),
    visualDensity: VisualDensity.compact,
    onPressed: changes.enabled ? changes.onPrevious : null,
  ),
  IconButton(
    key: const Key('epub-edit-next-change'),
    tooltip: AppStrings.epubEditNextChange,
    icon: const Icon(Icons.keyboard_arrow_down),
    visualDensity: VisualDensity.compact,
    onPressed: changes.enabled ? changes.onNext : null,
  ),
];

/// The toolbar's buttons: undo and redo, the formats, the changes' buttons
/// when [changes] is given (the bar has them otherwise), find, and the rest
/// in a menu.
List<EditorToolbarButton> epubEditButtons({
  required EpubEditActions actions,
  required EditHistory? history,
  required Set<ToolbarItem> active,
  required VoidCallback onFind,
  required ValueChanged<Rect?> onMore,
  EpubChangeButtons? changes,
}) {
  final run = actions.actions;
  return [
    EditorToolbarButton(
      key: const Key('toolbar-undo'),
      icon: Icons.undo,
      tooltip: tooltipWithKeys(AppStrings.shortcutUndo, _undoKeys()),
      label: AppStrings.shortcutUndo,
      group: 'history',
      enabled: history?.canUndo ?? false,
      onPressed: () {
        actions.surface()?.undo();
        actions.refocus();
      },
    ),
    EditorToolbarButton(
      key: const Key('toolbar-redo'),
      icon: Icons.redo,
      tooltip: tooltipWithKeys(AppStrings.shortcutRedo, _undoKeys(shift: true)),
      label: AppStrings.shortcutRedo,
      group: 'history',
      enabled: history?.canRedo ?? false,
      onPressed: () {
        actions.surface()?.redo();
        actions.refocus();
      },
    ),
    for (final item in EpubEditActions.formats)
      EditorToolbarButton(
        key: item.widgetKey,
        icon: item.icon,
        tooltip: tooltipWithKeys(
          item.label,
          AppKeyMap.current.value.editorBindingOf(item),
        ),
        label: item.label,
        toggles: item.toggles,
        active: active.contains(item),
        group: item.group,
        onPressed: run[item]!,
        onPressedAt: item == ToolbarItem.heading
            ? (anchor) => actions.headingAt(anchor)
            : null,
      ),
    if (changes != null) ...[
      EditorToolbarButton(
        key: const Key('epub-edit-previous-change'),
        icon: Icons.keyboard_arrow_up,
        tooltip: AppStrings.epubEditPreviousChange,
        group: 'changes',
        enabled: changes.enabled,
        onPressed: changes.onPrevious,
      ),
      EditorToolbarButton(
        key: const Key('epub-edit-next-change'),
        icon: Icons.keyboard_arrow_down,
        tooltip: AppStrings.epubEditNextChange,
        group: 'changes',
        enabled: changes.enabled,
        onPressed: changes.onNext,
      ),
    ],
    EditorToolbarButton(
      key: const Key('epub-edit-find'),
      icon: Icons.search,
      tooltip: AppStrings.editorFindHint,
      group: 'find',
      onPressed: onFind,
    ),
    EditorToolbarButton(
      key: const Key('epub-edit-more'),
      icon: Icons.more_vert,
      tooltip: AppStrings.epubMoreTooltip,
      group: 'more',
      onPressed: () {},
      onPressedAt: onMore,
    ),
  ];
}

SingleActivator _undoKeys({bool shift = false}) => SingleActivator(
  LogicalKeyboardKey.keyZ,
  control: !platformModifierIsMeta,
  meta: platformModifierIsMeta,
  shift: shift,
);

/// The chapter editor's top: Read | Edit, Cancel and Save.
final class EpubEditBar extends StatelessWidget {
  /// The bar of a chapter with [changed] paragraphs changed; Read goes back
  /// to the book. With [toolbar] — a desktop's — the buttons stand in the
  /// same row.
  const new({
    required this.changed,
    required this.onRead,
    required this.onCancel,
    required this.changes,
    this.onSave,
    this.toolbar,
    this.compact = false,
    super.key,
  });

  /// How many paragraphs are changed in the book.
  final int changed;

  /// Goes back to reading.
  final VoidCallback onRead;

  /// Leaves the editor: at once when nothing is changed, else after asking
  /// what becomes of the changes. A phone's close button does it, a
  /// desktop's Cancel.
  final VoidCallback onCancel;

  /// The buttons that go to the previous and the next change; they stand
  /// beside what is said of the changes where there is room for it, and
  /// elsewhere the toolbar has them.
  final EpubChangeButtons changes;

  /// Opens the review before saving; null leaves Save greyed.
  final VoidCallback? onSave;

  /// The toolbar's buttons, for a row of its own.
  final Widget? toolbar;

  /// Whether the bar is a phone's: a close button, the pill and Save; the
  /// close button is its Cancel, which leaves no room for a button of its own.
  final bool compact;

  /// The width from which the bar says how much is changed, beside Save.
  static const double roomyWidth = 860;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => _bar(context, box.maxWidth >= roomyWidth),
  );

  Widget _bar(BuildContext context, bool roomy) {
    final theme = Theme.of(context);
    final pill = SegmentedButton<bool>(
      key: const Key('epub-edit-mode'),
      showSelectedIcon: false,
      style: const ButtonStyle(visualDensity: VisualDensity.compact),
      segments: [
        ButtonSegment<bool>(value: false, label: Text(AppStrings.noteModeRead)),
        ButtonSegment<bool>(value: true, label: Text(AppStrings.noteModeEdit)),
      ],
      selected: const {true},
      onSelectionChanged: (_) => onRead(),
    );
    final save = FilledButton(
      key: const Key('epub-edit-save'),
      onPressed: onSave,
      child: Text(AppStrings.actionSave),
    );
    final status = Text(
      changed == 0
          ? AppStrings.epubEditChanged(0)
          : '${AppStrings.epubEditChanged(changed)} · '
                '${AppStrings.epubEditDraftKept}',
      key: const Key('epub-edit-status'),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.end,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
    return Material(
      color: theme.colorScheme.surface,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              if (compact)
                IconButton(
                  key: const Key('epub-edit-close'),
                  tooltip: AppStrings.actionCancel,
                  icon: const Icon(Icons.close),
                  onPressed: onCancel,
                ),
              pill,
              if (toolbar != null) ...[
                const SizedBox(width: 12),
                Expanded(child: toolbar!),
              ] else
                const Spacer(),
              if (!compact && roomy) ...[
                const SizedBox(width: 12),
                SizedBox(width: 200, child: status),
                ..._changeButtons(changes),
              ],
              if (!compact) ...[
                const SizedBox(width: 12),
                TextButton(
                  key: const Key('epub-edit-cancel'),
                  onPressed: onCancel,
                  child: Text(AppStrings.actionCancel),
                ),
              ],
              const SizedBox(width: 12),
              Tooltip(
                message: AppStrings.epubEditChanged(changed),
                child: save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
