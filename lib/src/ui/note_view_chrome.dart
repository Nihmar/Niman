/// The note view's chrome (#51): the frontmatter warning banner, the
/// status row and the formatting toolbar bar. Purely presentational —
/// everything they read arrives as constructor params, and every tap
/// leaves through a callback — so the state file keeps the behaviour
/// while these keep the pixels.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/editor/toolbar.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/editor/toolbar_layout.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/dock/dock_handle_reach.dart';
import 'package:niman/src/ui/format_panel_button.dart';
import 'package:niman/src/ui/format_panel_layout.dart';
import 'package:niman/src/ui/format_panel_popover.dart';
import 'package:niman/src/ui/format_panel_tab_row.dart';
import 'package:niman/src/ui/format_popover_state.dart';
import 'package:niman/src/ui/key_map.dart';
import 'package:niman/src/ui/note_format_panel_state.dart';
import 'package:niman/src/ui/note_word_count.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tour/tour_steps.dart';
import 'package:niman/src/ui/tour/tour_targets.dart';

/// The frontmatter parse-error banner.
final class FrontmatterWarningBanner extends StatelessWidget {
  /// Creates the banner for [message].
  const new({required this.message, super.key});

  /// The parse error to report.
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      key: const Key('frontmatter-error'),
      width: double.infinity,
      color: theme.colorScheme.errorContainer,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          Icon(
            Icons.warning_amber_outlined,
            size: 16,
            color: theme.colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              AppStrings.frontmatterInvalid(message),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The status row (T-UI-07): the controls on the left, what the note
/// reads as — its word count and whether it is saved — on the right.
///
/// The phone's row used to keep a tight hand (34×26 touch targets,
/// below the 48 dp guideline, left alone on purpose: a tight phone
/// row was asked for on 2026-09-11, and the space to loosen it
/// honestly only existed while the tab bar sat under the note).
/// The tab bar is gone from the note page (issue #73, item 1), so
/// the freed height funds the guideline-sized targets.
final class NoteStatusRow extends StatelessWidget {
  /// Creates the row; every tap leaves through a callback.
  const new({
    required this.loading,
    required this.showPreview,
    required this.showWysiwyg,
    required this.showSpellCheck,
    required this.canSwitchEditorKind,
    required this.wordCount,
    required this.statusText,
    required this.statusActions,
    required this.onOutline,
    required this.onFind,
    required this.onSpellCheck,
    required this.onToggleEditorKind,
    this.editorKindLocked = false,
    this.showOutline = true,
    this.typewriter = false,
    this.templateProblems = 0,
    this.wordGoal,
    this.related,
    this.onToggleTypewriter,
    this.onStatusTap,
    super.key,
  });

  /// Whether a note is still loading (hides the buttons).
  final bool loading;

  /// Whether the preview is the visible pane.
  final bool showPreview;

  /// Whether the WYSIWYG surface is the visible editor.
  final bool showWysiwyg;

  /// Whether the spelling button shows: the panel has the review wherever
  /// it can show, and the row leaves the button out there (#1002).
  final bool showSpellCheck;

  /// Whether the editor-kind toggle shows.
  final bool canSwitchEditorKind;

  /// Whether the toggle is there but off: a file with one pane (a task
  /// list) keeps it in its place rather than moving the row.
  final bool editorKindLocked;

  /// The note's word count, left of the status.
  final int wordCount;

  /// The words the note's `goal:` asks for (#1471), or null: the count then
  /// shows as progress towards it.
  final int? wordGoal;

  /// How many template-placeholder problems the note has (T-TPL-09), or zero
  /// when it is not a template or is clean. A quiet count, drawn only when
  /// there is something to count; it points at nothing the note's own marks
  /// do not already point at.
  final int templateProblems;

  /// The counters of the notes and tasks that link the note (#1296), just
  /// before the word count, or null where the layout has none (the phone).
  final Widget? related;

  /// The saved/unsaved text right of the count.
  final String statusText;

  /// Extra actions after the status text.
  final List<Widget> statusActions;

  /// What a tap on the status text does, or null for none: when a save has
  /// failed (#1054) it tries again.
  final VoidCallback? onStatusTap;

  /// Opens the outline sheet; a pointer's menu grows from the button's
  /// place, handed over.
  final Future<void> Function(Rect? anchor) onOutline;

  /// Whether the outline button shows: the panel has the outline wherever
  /// it can show, and the row leaves it out there. Fixed for a window's
  /// width, so nothing moves under a pointer on it.
  final bool showOutline;

  /// Opens find (source bar or WYSIWYG panel, chosen by the owner).
  final VoidCallback onFind;

  /// Opens the spell checker.
  final Future<void> Function() onSpellCheck;

  /// Flips between the source editor and the WYSIWYG surface.
  final VoidCallback onToggleEditorKind;

  /// Whether typewriter mode is on (#70).
  final bool typewriter;

  /// Switches typewriter mode; null leaves the switch out.
  final VoidCallback? onToggleTypewriter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: const Key('status-row'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      // The row stands as tall as the editor switch whenever there is a
      // switch to show, so going to the preview and back does not change
      // its height (user, 2026-09-18). The switch is 48 and the icon
      // buttons beside it are 40 — `VisualDensity.compact` takes 8 off
      // their 48 constraint — so the row used to shrink with it.
      //
      // A floor rather than a fixed height, and only where the button
      // can appear at all: a library with one editor enabled never sees
      // it, and has no reason to pay 8 dp of note for it.
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: canSwitchEditorKind ? 48 : 0),
        // As wide as the pane, with the readings pushed right, whenever it
        // fits; in a pane too narrow for it (a split window, say) it
        // scrolls within its own width instead of painting over the pane
        // beside it (0.0.8 test round).
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: box.maxWidth),
              child: IntrinsicWidth(child: _row(context)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.labelSmall;
    // Desktop breathing room (user, 2026-09-11): the phone keeps the row
    // tight; on desktop each icon stands off its neighbours.
    final desktop = !(Platform.isAndroid || Platform.isIOS);
    final iconPadding = EdgeInsets.symmetric(horizontal: desktop ? 3 : 0);
    return Row(
      children: [
        if (!loading && showOutline)
          Padding(
            padding: iconPadding,
            child: Builder(
              builder: (button) => IconButton(
                key: const Key('outline-toggle'),
                tooltip: AppStrings.outlineTooltip,
                icon: const Icon(Icons.toc),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: () => unawaited(onOutline(menuAnchorOf(button))),
              ),
            ),
          ),
        // Find & replace lives in the editor pane, so preview-only mode
        // has nothing to search — but the button keeps its slot and
        // goes grey rather than dropping out of the row. This row is
        // laid out from the left, so a button that comes and goes
        // drags every icon after it sideways, and the eye is tapped
        // often enough that the icons would move under a thumb already
        // on them (the app bar had the same fault, #122).
        if (!loading)
          Padding(
            padding: iconPadding,
            child: IconButton(
              key: const Key('editor-find-open'),
              tooltip: AppStrings.findInNoteTooltip,
              icon: const Icon(Icons.search),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: !showPreview ? onFind : null,
            ),
          ),
        if (!loading && showSpellCheck)
          Padding(
            padding: iconPadding,
            child: IconButton(
              key: const Key('spell-check-open'),
              tooltip: AppStrings.spellCheckTooltip,
              icon: const Icon(Icons.spellcheck),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: () => unawaited(onSpellCheck()),
            ),
          ),
        // Typewriter mode (#70), on or off at a glance: the one control
        // in the note that says so. Greyed rather than dropped in
        // preview-only mode, like find, so nothing after it moves.
        if (!loading && onToggleTypewriter != null)
          Padding(
            padding: iconPadding,
            child: IconButton(
              key: const Key('typewriter-toggle'),
              tooltip: typewriter
                  ? AppStrings.typewriterOff
                  : AppStrings.typewriterOn,
              isSelected: typewriter,
              icon: const Icon(Icons.vertical_align_center),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: !showPreview ? onToggleTypewriter : null,
            ),
          ),
        // The quick way between the two editors (T-WYS-12): the setting
        // stays per library, the button just flips it. Icon and word
        // together — the tooltip that named the surface only appears
        // after a long press on Android, and a bare noun does not say
        // whether it is where you are or where you would land, which
        // the icon answers.
        //
        // Written in the muted colour the rest of the row wears: a
        // button in the accent was the only coloured thing here and
        // read as a link.
        //
        // Preview-only mode has no editor on screen, so there are not
        // two of them to be between: the button goes (device report,
        // 2026-09-18). It is dropped rather than disabled — the
        // keep-its-place rule is about controls sliding under a thumb
        // that is already on them, and this one is the last thing
        // before the Spacer, so nothing to its left moves and what is
        // to its right is anchored to the other edge.
        if (!loading && canSwitchEditorKind && !showPreview)
          TourTarget(
            id: TourTargets.modeSwitch,
            child: Padding(
              padding: iconPadding,
              child: Tooltip(
                message: showWysiwyg
                    ? AppStrings.switchToSourceTooltip
                    : AppStrings.switchToWysiwygTooltip,
                child: TextButton.icon(
                  key: const Key('editor-kind-toggle'),
                  onPressed: editorKindLocked ? null : onToggleEditorKind,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    textStyle: labelStyle,
                    foregroundColor: theme.colorScheme.onSurfaceVariant,
                  ),
                  icon: Icon(
                    showWysiwyg ? Icons.code : Icons.edit_note,
                    size: 18,
                  ),
                  label: Text(
                    showWysiwyg
                        ? AppStrings.switchToSourceLabel
                        : AppStrings.switchToWysiwygLabel,
                  ),
                ),
              ),
            ),
          ),
        const Spacer(),
        // Both readings of the note sit together on the right, after
        // the controls: the switch is the only control whose width
        // changes with its label, and nothing follows it now, so
        // flipping the editor no longer slides the count sideways.
        if (!loading) ...[
          // The template checker's count (T-TPL-09): quiet, and only while a
          // template has problems, so a note with a broken placeholder says
          // so without the writer hunting for the squiggle. A count, not a
          // button: the mark on the span is where the fix is.
          if (templateProblems > 0) ...[
            Tooltip(
              message: AppStrings.templateProblems(templateProblems),
              child: Row(
                key: const Key('template-problems'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 14,
                    color: theme.colorScheme.error,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$templateProblems',
                    style: labelStyle?.copyWith(color: theme.colorScheme.error),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
          ],
          ?related,
          NoteWordCount(
            count: wordCount,
            goal: wordGoal,
            style: labelStyle?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 10),
        ],
        if (onStatusTap case final tap?)
          InkWell(
            key: const Key('note-status-retry'),
            onTap: tap,
            child: Text(statusText, style: labelStyle),
          )
        else
          Text(statusText, style: labelStyle),
        for (final action in statusActions) ...[
          const SizedBox(width: 6),
          action,
        ],
      ],
    );
  }
}

/// The formatting toolbar's button bar: one button per visible layout
/// item, pressed while its format is on at the caret.
final class NoteToolbarBar extends StatelessWidget {
  /// Creates the bar over [layout], pressing through [actions].
  const new({
    required this.actions,
    required this.active,
    required this.layout,
    this.menus = const {},
    this.history,
    this.panel,
    this.popover,
    this.dense = false,
    super.key,
  });

  /// The format panel the row opens (#1413): its button ends the row, and
  /// while the panel is open the row keeps undo and redo and gives its
  /// buttons way to the panel's tabs. Null on the desktop's dense bar, which
  /// has no soft keyboard to take the place of.
  final NoteFormatPanelState? panel;

  /// The desktop's panel (#1413): a popover under the button that ends the
  /// dense bar. Null on the phone's row.
  final FormatPopoverState? popover;

  /// Undo and redo, the bar's first two buttons (#1336): what each does, or
  /// null when there is nothing to undo or redo — the button is greyed and
  /// stays in its place. No record leaves them out.
  final ({VoidCallback? undo, VoidCallback? redo})? history;

  /// The desktop's dense bar, divided by kind (#173).
  final bool dense;

  /// What each toolbar button does.
  final Map<ToolbarItem, VoidCallback> actions;

  /// The buttons that open a menu, handed the button's place (#780).
  final Map<ToolbarItem, ValueChanged<Rect?>> menus;

  /// The formats on at the caret.
  final Set<ToolbarItem> active;

  /// Which buttons show, in order.
  final ToolbarLayout layout;

  @override
  Widget build(BuildContext context) {
    final panel = this.panel;
    if (panel == null) return _bar(context);
    // The row is as wide as the panel under it, and holds the tabs exactly
    // when the panel has pages: side by side, its sections have their names.
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = FormatPanelLayout.of(
          context,
          width: constraints.maxWidth,
          height: panel.contentHeight,
        );
        return _bar(
          context,
          fill: !panel.isOpen
              ? null
              : layout == FormatPanelLayout.columns
              ? const SizedBox.shrink()
              : FormatPanelTabRow(
                  current: panel.tab,
                  position: panel.position,
                  active: active,
                  onSelected: panel.select,
                ),
        );
      },
    );
  }

  Widget _bar(BuildContext context, {Widget? fill}) {
    final panel = this.panel;
    final popover = this.popover;
    return TourTarget(
      id: TourTargets.toolbar,
      // The dock's handle reaches over the row's end: the pinned button
      // stands clear of it.
      child: Padding(
        padding: EdgeInsets.only(right: DockHandleReach.of(context)),
        child: EditorToolbar(
          dense: dense,
          fill: fill,
          pinned: popover != null
              ? FormatPanelPopover(
                  state: popover,
                  actions: actions,
                  menus: menus,
                  active: active,
                )
              : panel == null
              ? null
              : FormatPanelButton(open: panel.isOpen, onPressed: panel.toggle),
          buttons: _buttons(),
        ),
      ),
    );
  }

  List<EditorToolbarButton> _buttons() {
    return [
      if (history case final history?) ...[
        EditorToolbarButton(
          key: const Key('toolbar-undo'),
          icon: Icons.undo,
          tooltip: tooltipWithKeys(AppStrings.shortcutUndo, _undoKeys()),
          label: AppStrings.shortcutUndo,
          group: _historyGroup,
          enabled: history.undo != null,
          onPressed: history.undo ?? () {},
        ),
        EditorToolbarButton(
          key: const Key('toolbar-redo'),
          icon: Icons.redo,
          tooltip: tooltipWithKeys(
            AppStrings.shortcutRedo,
            _undoKeys(shift: true),
          ),
          label: AppStrings.shortcutRedo,
          group: _historyGroup,
          enabled: history.redo != null,
          onPressed: history.redo ?? () {},
        ),
      ],
      // The panel has them all: the row gives way to its tabs.
      if (panel?.isOpen != true)
        for (final item in layout.visible)
          // A command the note cannot run is not a button.
          if (actions[item] case final action?)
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
              onPressed: action,
              onPressedAt: menus[item],
            ),
    ];
  }
}

/// The group of the undo and redo buttons: the dense toolbar divides them
/// from the formats (#173).
const Object _historyGroup = 'history';

/// The keys that undo, or with [shift] redo, as this host presses them.
SingleActivator _undoKeys({bool shift = false}) => SingleActivator(
  LogicalKeyboardKey.keyZ,
  control: !platformModifierIsMeta,
  meta: platformModifierIsMeta,
  shift: shift,
);
