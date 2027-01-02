/// The status row where a pointer is: a window's status bar.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/note_mode_switch.dart';
import 'package:niman/src/ui/note_view_chrome.dart';
import 'package:niman/src/ui/note_word_count.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/template_problem_count.dart';
import 'package:niman/src/ui/tour/tour_steps.dart';
import 'package:niman/src/ui/tour/tour_targets.dart';

/// What the note is at the left, what can be done to its view at the right,
/// in one thin line under the pane.
///
/// Each end keeps its own edge, so nothing moves under a pointer: the words
/// that change length, the note's state, close the left one, and the controls
/// that do not apply are greyed in their place.
final class NoteStatusBar extends StatelessWidget {
  /// The bar showing what [row] says.
  const new({required this.row, super.key});

  /// The bar's height at the text's own size.
  static const double height = 28;

  /// The row this is the pointer's look of: what it shows and calls.
  final NoteStatusRow row;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // A Material, for the ink of its buttons to show on.
    return Material(
      key: const Key('status-row'),
      color: scheme.surfaceContainer,
      shape: Border(top: BorderSide(color: scheme.outlineVariant)),
      // In a pane too narrow for it the bar scrolls within its own width.
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: box.maxWidth,
              minHeight: height,
            ),
            child: IntrinsicWidth(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    ..._readings(context),
                    const SizedBox(width: 16),
                    const Spacer(),
                    if (!row.loading) ..._controls(context),
                    // Loading or not: how a note is shown is the tab's.
                    ?_modes(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _readings(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final status = Text(row.statusText, style: style);
    return [
      if (!row.loading) ...[
        NoteWordCount(count: row.wordCount, goal: row.wordGoal, style: style),
        const SizedBox(width: 10),
        ?row.related,
        if (row.templateProblems > 0) ...[
          TemplateProblemCount(row.templateProblems),
          const SizedBox(width: 10),
        ],
      ],
      if (row.onStatusTap case final tap?)
        InkWell(key: const Key('note-status-retry'), onTap: tap, child: status)
      else
        status,
    ];
  }

  List<Widget> _controls(BuildContext context) => [
    if (row.showOutline)
      Builder(
        builder: (button) => _icon(
          const Key('outline-toggle'),
          AppStrings.outlineTooltip,
          Icons.toc,
          () => unawaited(row.onOutline(menuAnchorOf(button))),
        ),
      ),
    _icon(
      const Key('editor-find-open'),
      AppStrings.findInNoteTooltip,
      Icons.search,
      row.showPreview ? null : row.onFind,
    ),
    if (row.showSpellCheck)
      _icon(
        const Key('spell-check-open'),
        AppStrings.spellCheckTooltip,
        Icons.spellcheck,
        () => unawaited(row.onSpellCheck()),
      ),
    if (row.onToggleTypewriter case final toggle?)
      _icon(
        const Key('typewriter-toggle'),
        row.typewriter ? AppStrings.typewriterOff : AppStrings.typewriterOn,
        Icons.vertical_align_center,
        row.showPreview ? null : toggle,
        selected: row.typewriter,
      ),
  ];

  Widget? _modes() => !row.canSwitchEditorKind && row.previewToggle == null
      ? null
      : Padding(
          padding: const EdgeInsetsDirectional.only(start: 8),
          child: TourTarget(
            id: TourTargets.modeSwitch,
            child: NoteModeSwitch(
              showPreview: row.showPreview,
              showWysiwyg: row.showWysiwyg,
              readable: row.previewToggle != null,
              onTogglePreview: row.previewToggle?.onToggle,
              onToggleEditorKind: row.canSwitchEditorKind
                  ? row.onToggleEditorKind
                  : null,
              locked: row.editorKindLocked,
            ),
          ),
        );

  Widget _icon(
    Key key,
    String tooltip,
    IconData icon,
    VoidCallback? onPressed, {
    bool? selected,
  }) => IconButton(
    key: key,
    tooltip: tooltip,
    isSelected: selected,
    icon: Icon(icon),
    iconSize: 16,
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints.tightFor(width: 28, height: 24),
    style: IconButton.styleFrom(
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.standard,
    ),
    onPressed: onPressed,
  );
}
