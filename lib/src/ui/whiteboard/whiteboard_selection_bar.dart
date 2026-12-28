/// The commands of what is selected on a whiteboard (#1610, #1611): beside the
/// card on a desktop, along the bottom on a phone, floating there on a tablet.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/menu_row.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_bar_button.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_kind.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_colors.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_workings.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// How a bar shows its commands.
enum WhiteboardBarShape {
  /// Icons, beside the card.
  icons,

  /// Icons with their names, floating at the foot.
  floating,

  /// Icons with their names, from edge to edge.
  edge,
}

/// The bar of the selected cards, or of the selected arrow.
final class WhiteboardSelectionBar extends StatelessWidget {
  /// The commands on what [open] has selected among the cards of [scene].
  const new({
    required this.open,
    required this.scene,
    required this.shape,
    required this.menuKey,
    super.key,
  });

  /// The open whiteboard.
  final WhiteboardWorkings open;

  /// Its cards.
  final WhiteboardScene scene;

  /// How the commands are shown.
  final WhiteboardBarShape shape;

  /// The menu of the other commands, which a key opens too.
  final GlobalKey<PopupMenuButtonState<VoidCallback>> menuKey;

  bool get _named => shape != WhiteboardBarShape.icons;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final arrow = open.controller.selection.arrow;
    final buttons = arrow == null ? _cards(context) : _arrow(context, arrow);
    final edge = shape == WhiteboardBarShape.edge;
    return Semantics(
      container: true,
      label: AppStrings.whiteboardSelectionLabel,
      child: Material(
        key: const Key('whiteboard-selection-bar'),
        elevation: edge ? 0 : 4,
        color: scheme.surfaceContainerHigh,
        borderRadius: edge ? null : BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          left: edge,
          right: edge,
          bottom: edge,
          child: _named
              // Six names side by side: larger letters would leave none whole.
              ? MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.3,
                  child: Row(
                    children: [
                      for (final button in buttons) Expanded(child: button),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(2),
                  child: Row(mainAxisSize: MainAxisSize.min, children: buttons),
                ),
        ),
      ),
    );
  }

  List<Widget> _cards(BuildContext context) {
    final selection = open.controller.selection;
    final node = scene.nodes[selection.single];
    final opens = node != null && (node.isFile || node.isLink);
    return [
      _button(
        name: 'edit',
        icon: opens ? Icons.open_in_new : Icons.edit_outlined,
        label: opens ? AppStrings.actionOpen : AppStrings.todoEditAction,
        onPressed: node == null ? null : () => open.flows.open(node),
      ),
      _colours(context, {
        for (final id in selection.nodes)
          if (scene.nodes[id] case final node?) node.color ?? '',
      }),
      _button(
        name: 'connect',
        icon: Icons.arrow_outward,
        label: AppStrings.whiteboardConnect,
        onPressed: node == null ? null : open.controller.toggleConnecting,
      ),
      _fourth(node),
      _button(
        name: 'delete',
        icon: Icons.delete_outline,
        label: AppStrings.actionDelete,
        onPressed: open.controller.commands.deleteSelected,
      ),
      _more(context, node),
    ];
  }

  /// *Group*, or what the project has for the card, which leaves *Group* in the
  /// menu (#1618).
  Widget _fourth(WhiteboardNode? node) {
    Widget button() => node != null && whiteboardCardHasKind(open, node)
        ? WhiteboardCardKind(open: open, node: node, named: _named)
        : _button(
            name: 'group',
            icon: Icons.select_all_outlined,
            label: AppStrings.whiteboardKindGroup,
            onPressed: open.adding.addGroup,
          );
    final project = open.sources.project;
    if (project == null) return button();
    return ListenableBuilder(
      listenable: project,
      builder: (context, _) => button(),
    );
  }

  List<Widget> _arrow(BuildContext context, String id) {
    final arrow = scene.arrow(id);
    final commands = open.controller.commands;
    return [
      _button(
        name: 'arrow-label',
        icon: Icons.edit_outlined,
        label: AppStrings.whiteboardArrowLabel,
        onPressed: () => open.flows.labelArrow(id),
      ),
      _colours(context, {arrow?.edge.color ?? ''}),
      _button(
        name: 'arrow-start',
        icon: Icons.west,
        label: AppStrings.whiteboardArrowHeadStart,
        selected: arrow?.shape.fromHead ?? false,
        onPressed: () => commands.toggleHead(id, start: true),
      ),
      _button(
        name: 'arrow-end',
        icon: Icons.east,
        label: AppStrings.whiteboardArrowHeadEnd,
        selected: arrow?.shape.toHead ?? false,
        onPressed: () => commands.toggleHead(id, start: false),
      ),
      _button(
        name: 'delete',
        icon: Icons.delete_outline,
        label: AppStrings.actionDelete,
        onPressed: commands.deleteSelected,
      ),
    ];
  }

  Widget _button({
    required String name,
    required IconData icon,
    required String label,
    required FutureOr<void> Function()? onPressed,
    bool? selected,
  }) => WhiteboardBarButton(
    key: Key('whiteboard-$name'),
    icon: icon,
    label: label,
    named: _named,
    selected: selected,
    onPressed: onPressed,
  );

  /// The colours, the one of what is selected ticked: [current] is each one
  /// there is, empty for none, and of several no one is ticked.
  Widget _colours(BuildContext context, Set<String> current) =>
      WhiteboardBarMenu<String>(
        key: const Key('whiteboard-color'),
        icon: Icons.palette_outlined,
        label: AppStrings.diagramBuilderColour,
        named: _named,
        // The empty value takes the colour away: null would be a menu closed.
        onSelected: (value) =>
            open.controller.commands.setColor(value.isEmpty ? null : value),
        items: (context) => [
          for (final MapEntry(key: value, value: name) in {
            ...whiteboardColorNames,
            '': AppStrings.diagramBuilderColourNone,
          }.entries)
            menuItem(
              context,
              key: Key('whiteboard-color-${value.isEmpty ? 'none' : value}'),
              value: value,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Swatch(whiteboardColor(value)),
                  const SizedBox(width: 10),
                  Flexible(child: Text(name, overflow: TextOverflow.ellipsis)),
                  if (current.length == 1 && current.first == value) ...[
                    const SizedBox(width: 10),
                    const Icon(Icons.check, size: 18),
                  ],
                ],
              ),
            ),
        ],
      );

  /// Whether the library has no file for [node].
  bool _missing(WhiteboardNode node) =>
      node.isFile &&
      open.sources.fileOf(node.file ?? '', subpath: node.subpath).value.missing;

  Widget _more(BuildContext context, WhiteboardNode? node) {
    final commands = open.controller.commands;
    PopupMenuItem<VoidCallback> item(
      BuildContext context,
      String name,
      IconData icon,
      String label,
      VoidCallback? run, {
      Color? color,
    }) => menuItem(
      context,
      key: Key('whiteboard-$name'),
      value: run,
      enabled: run != null,
      child: MenuRow(icon: icon, label: label, color: color),
    );
    return KeyedSubtree(
      key: const Key('whiteboard-more'),
      child: WhiteboardBarMenu<VoidCallback>(
        menuKey: menuKey,
        icon: Icons.more_horiz,
        label: AppStrings.tabMore,
        named: _named,
        onSelected: (run) => run(),
        items: (context) => [
          item(
            context,
            'bring-front',
            Icons.flip_to_front_outlined,
            AppStrings.whiteboardBringToFront,
            () => commands.stackSelected(top: true),
          ),
          item(
            context,
            'send-back',
            Icons.flip_to_back_outlined,
            AppStrings.whiteboardSendToBack,
            () => commands.stackSelected(top: false),
          ),
          menuDivider(context),
          item(
            context,
            'menu-connect',
            Icons.arrow_outward,
            AppStrings.whiteboardConnect,
            node == null ? null : open.controller.toggleConnecting,
          ),
          if (whiteboardCardHasKind(open, node))
            item(
              context,
              'menu-group',
              Icons.select_all_outlined,
              AppStrings.whiteboardKindGroup,
              open.adding.addGroup,
            )
          else
            item(
              context,
              'turn-note',
              Icons.note_add_outlined,
              AppStrings.whiteboardTurnIntoNote,
              node == null || !node.isText
                  ? null
                  : () => unawaited(open.flows.turnIntoNote(node)),
            ),
          item(
            context,
            'menu-look-for',
            Icons.search,
            AppStrings.whiteboardLookFor,
            node == null || !_missing(node)
                ? null
                : () => unawaited(open.flows.lookFor(node)),
          ),
          item(
            context,
            'copy',
            Icons.copy_outlined,
            AppStrings.whiteboardCopyCards,
            open.adding.copy,
          ),
          if (open.saving.offered) ...[
            item(
              context,
              'save-image',
              Icons.image_outlined,
              AppStrings.diagramSaveImage,
              () => unawaited(open.saving.picture(selection: true)),
            ),
            item(
              context,
              'save-pdf',
              Icons.picture_as_pdf_outlined,
              AppStrings.whiteboardExportPdf,
              () => unawaited(open.saving.pdf(selection: true)),
            ),
          ],
          menuDivider(context),
          item(
            context,
            'menu-delete',
            Icons.delete_outline,
            AppStrings.actionDelete,
            commands.deleteSelected,
            color: Theme.of(context).colorScheme.error,
          ),
        ],
      ),
    );
  }
}

/// A colour as a menu shows it; an outline for none.
final class _Swatch extends StatelessWidget {
  const new(this.color);

  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    width: 18,
    height: 18,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: Theme.of(context).colorScheme.outline),
    ),
  );
}
