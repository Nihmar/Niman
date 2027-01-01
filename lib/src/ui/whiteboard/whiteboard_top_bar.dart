/// The head of a whiteboard (#1611): the surface or its List, and what a
/// thumb needs of the bars a desktop has at the foot.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/menu_row.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_bars.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_viewport.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_workings.dart';

/// The head of a whiteboard: the surface or the List, and, for a thumb, undo
/// and what the bars at the foot of a desktop's have.
final class WhiteboardTopBar extends StatelessWidget {
  /// The head of [open].
  const new({
    required this.open,
    required this.list,
    required this.onList,
    required this.touch,
    required this.narrow,
    required this.onFit,
    this.actions = const [],
    super.key,
  });

  /// The open whiteboard.
  final WhiteboardWorkings open;

  /// Whether the List is shown.
  final bool list;

  /// Shows the List, or the surface.
  final ValueChanged<bool> onList;

  /// Whether it is for a thumb.
  final bool touch;

  /// Whether there is no room for names.
  final bool narrow;

  /// Shows everything.
  final VoidCallback onFit;

  /// The shell's own buttons: the file's menu, the side panel.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _ViewSwitch(list: list, onList: onList, narrow: narrow),
        if (touch) ...[
          const SizedBox(width: 8),
          WhiteboardUndoButton(open: open),
        ],
        if (touch || open.saving.offered) _menu(context),
        ...actions,
      ],
    ),
  );

  Widget _menu(BuildContext context) => PopupMenuButton<VoidCallback>(
    key: const Key('whiteboard-view-menu'),
    tooltip: AppStrings.diagramBuilderMore,
    icon: const Icon(Icons.more_horiz),
    onSelected: (run) => run(),
    itemBuilder: (context) {
      final viewport = open.viewport;
      PopupMenuItem<VoidCallback> item(
        String name,
        IconData icon,
        String label,
        VoidCallback? run,
      ) => menuItem(
        context,
        key: Key('whiteboard-view-$name'),
        value: run,
        enabled: run != null,
        child: MenuRow(icon: icon, label: label),
      );
      final offered = open.saving.offered;
      final saving = [
        item(
          'save-image',
          Icons.image_outlined,
          AppStrings.diagramSaveImage,
          offered ? () => unawaited(open.saving.picture()) : null,
        ),
        item(
          'save-pdf',
          Icons.picture_as_pdf_outlined,
          AppStrings.whiteboardExportPdf,
          offered ? () => unawaited(open.saving.pdf()) : null,
        ),
      ];
      // The bars at the foot of a desktop have the rest.
      if (!touch) return saving;
      return [
        item(
          'redo',
          Icons.redo,
          AppStrings.shortcutRedo,
          open.session.canRedo ? open.controller.commands.redo : null,
        ),
        item(
          'paste',
          Icons.paste_outlined,
          AppStrings.whiteboardPaste,
          () => unawaited(open.adding.paste()),
        ),
        menuDivider(context),
        item(
          'fit',
          Icons.fit_screen_outlined,
          AppStrings.whiteboardFit,
          list ? null : onFit,
        ),
        item(
          'zoom-in',
          Icons.zoom_in,
          AppStrings.zoomIn,
          list
              ? null
              : () => viewport.zoomTo(viewport.zoom * whiteboardZoomStep),
        ),
        item(
          'zoom-out',
          Icons.zoom_out,
          AppStrings.zoomOut,
          list
              ? null
              : () => viewport.zoomTo(viewport.zoom / whiteboardZoomStep),
        ),
        menuDivider(context),
        ...saving,
      ];
    },
  );
}

/// The two ways of looking at a whiteboard, by name where there is room.
final class _ViewSwitch extends StatelessWidget {
  const new({required this.list, required this.onList, required this.narrow});

  final bool list;
  final ValueChanged<bool> onList;
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(999);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outline),
        borderRadius: radius,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _half(
              context,
              name: 'surface',
              icon: Icons.dashboard_outlined,
              label: AppStrings.whiteboardKindWhiteboard,
              value: false,
            ),
            _half(
              context,
              name: 'list-toggle',
              icon: Icons.view_list_outlined,
              label: AppStrings.viewList,
              value: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _half(
    BuildContext context, {
    required String name,
    required IconData icon,
    required String label,
    required bool value,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selected = list == value;
    final color = selected ? scheme.onSurface : scheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: () => onList(value),
      child: Tooltip(
        message: label,
        child: InkWell(
          key: Key('whiteboard-$name'),
          onTap: () => onList(value),
          child: Container(
            height: 40,
            constraints: const BoxConstraints(minWidth: 48),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            color: selected ? scheme.surfaceContainerHigh : null,
            alignment: Alignment.center,
            child: narrow
                ? Icon(icon, size: 20, color: color)
                : Text(
                    label,
                    maxLines: 1,
                    style: theme.textTheme.labelLarge?.copyWith(color: color),
                  ),
          ),
        ),
      ),
    );
  }
}
