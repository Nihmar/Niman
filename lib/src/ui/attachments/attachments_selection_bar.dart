import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/attachments/attachment_menu.dart';
import 'package:niman/src/ui/attachments/attachment_words.dart';
import 'package:niman/src/ui/attachments/attachments_actions.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tree_selection_header.dart';

/// What can be done to the files selected in the attachment manager, over the
/// foot of the list: the close button, how many and how much they take,
/// **Select all**, **Move** and **Delete**.
final class AttachmentsSelectionBar extends StatelessWidget {
  /// The bar over the selection of [actions].
  const new({required this.actions, super.key});

  /// What the buttons do.
  final AttachmentsActions actions;

  static double _line(ThemeData theme) => thumbDense(theme) ? 56 : 46;

  /// The room the bar takes at the foot.
  static double heightFor(BuildContext context) =>
      _line(Theme.of(context)) + MediaQuery.paddingOf(context).bottom;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selection = actions.selection;
    final ink = scheme.onSecondaryContainer;
    return Material(
      key: const Key('attachments-selection'),
      color: scheme.secondaryContainer,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: SizedBox(
          height: _line(theme),
          child: ListenableBuilder(
            listenable: Listenable.merge([selection.marks, actions.busy]),
            builder: (context, _) {
              final busy = actions.busy.value;
              return Row(
                children: [
                  const SizedBox(width: 4),
                  TreeSelectionClose(marks: selection.marks),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        '${AppStrings.treeMarkedCount(selection.marks.length)}'
                        ' · ${attachmentSize(selection.bytes)}',
                        key: const Key('selection-count'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(color: ink),
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('attachments-select-all'),
                    tooltip: MaterialLocalizations.of(context)
                        .selectAllButtonLabel,
                    icon: const Icon(Icons.select_all),
                    color: ink,
                    onPressed: busy
                        ? null
                        : () => unawaited(selection.selectAll()),
                  ),
                  IconButton(
                    key: const Key('attachments-selected-move'),
                    tooltip: AppStrings.actionMove,
                    icon: const Icon(Icons.drive_file_move_outline),
                    color: ink,
                    onPressed: busy
                        ? null
                        : () => unawaited(
                            actions.runSelected(AttachmentAction.move),
                          ),
                  ),
                  IconButton(
                    key: const Key('attachments-selected-delete'),
                    tooltip: AppStrings.actionDelete,
                    icon: const Icon(Icons.delete_outline),
                    color: scheme.error,
                    onPressed: busy
                        ? null
                        : () => unawaited(
                            actions.runSelected(AttachmentAction.delete),
                          ),
                  ),
                  const SizedBox(width: 4),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
