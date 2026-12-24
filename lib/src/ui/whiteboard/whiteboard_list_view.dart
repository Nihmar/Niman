/// The whiteboard as a List (#1611): the same cards by group, with the arrows
/// written out, on every device and readable by a screen reader.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_sources.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_list_command.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_list_row_view.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_list_rows.dart';

/// The List of the whiteboard: its cards under the group that holds them, in
/// the order they are read, each with its arrows, tapped to open and with a
/// menu of what else can be done.
///
/// Only the rows on screen are built, and the rows are worked out again only
/// for another document. A command whose callback is null is not offered.
final class WhiteboardListView extends StatefulWidget {
  /// The list of the document.
  const new({
    required this.doc,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
    required this.onConnect,
    this.onMove,
    this.onRenameGroup,
    this.onDeleteGroup,
    this.onAdd,
    this.connectFrom,
    this.sources,
    super.key,
  });

  /// The document drawn as a list.
  final WhiteboardDocument doc;

  /// Opens a card (a text card is edited by [onEdit]).
  final ValueChanged<WhiteboardNode> onOpen;

  /// Edits a text card.
  final ValueChanged<WhiteboardNode> onEdit;

  /// Removes a card.
  final ValueChanged<WhiteboardNode> onDelete;

  /// Starts connecting a card or a group to another, and ends it at the one
  /// tapped while [connectFrom] is set.
  final ValueChanged<WhiteboardNode> onConnect;

  /// Moves a card into another group or out of all of them.
  final ValueChanged<WhiteboardNode>? onMove;

  /// Renames a group.
  final ValueChanged<WhiteboardNode>? onRenameGroup;

  /// Deletes a group.
  final ValueChanged<WhiteboardNode>? onDeleteGroup;

  /// Adds a card in a group.
  final ValueChanged<WhiteboardNode>? onAdd;

  /// The card waiting for the second end of an arrow, if any.
  final String? connectFrom;

  /// Where the cards find their files: a note's first line, a missing file.
  final WhiteboardCardSources? sources;

  @override
  State<WhiteboardListView> createState() => _WhiteboardListViewState();
}

final class _WhiteboardListViewState extends State<WhiteboardListView> {
  late List<WhiteboardListRow> _rows = whiteboardListRows(widget.doc);

  @override
  void didUpdateWidget(WhiteboardListView old) {
    super.didUpdateWidget(old);
    if (!identical(old.doc, widget.doc)) _rows = whiteboardListRows(widget.doc);
  }

  List<WhiteboardListCommand> _cardCommands(WhiteboardNode node) => [
    if (!node.isText)
      WhiteboardListCommand(
        id: 'open',
        icon: Icons.open_in_new,
        label: AppStrings.actionOpen,
        run: () => widget.onOpen(node),
      )
    else
      WhiteboardListCommand(
        id: 'edit',
        icon: Icons.edit_outlined,
        label: AppStrings.todoEditAction,
        run: () => widget.onEdit(node),
      ),
    _connect(node),
    if (widget.onMove case final move?)
      WhiteboardListCommand(
        id: 'move',
        icon: Icons.drive_file_move_outlined,
        label: AppStrings.whiteboardMoveToGroup,
        run: () => move(node),
      ),
    _delete(node, widget.onDelete),
  ];

  List<WhiteboardListCommand> _groupCommands(WhiteboardNode group) => [
    if (widget.onAdd case final add?)
      WhiteboardListCommand(
        id: 'add',
        icon: Icons.add,
        label: AppStrings.whiteboardAddToGroup,
        run: () => add(group),
      ),
    if (widget.onRenameGroup case final rename?)
      WhiteboardListCommand(
        id: 'rename',
        icon: Icons.drive_file_rename_outline,
        label: AppStrings.actionRename,
        run: () => rename(group),
      ),
    _connect(group),
    if (widget.onDeleteGroup case final delete?) _delete(group, delete),
  ];

  WhiteboardListCommand _connect(WhiteboardNode node) => WhiteboardListCommand(
    id: 'connect',
    icon: Icons.arrow_outward,
    label: AppStrings.whiteboardConnectCard,
    run: () => widget.onConnect(node),
  );

  WhiteboardListCommand _delete(
    WhiteboardNode node,
    ValueChanged<WhiteboardNode> delete,
  ) => WhiteboardListCommand(
    id: 'delete',
    icon: Icons.delete_outline,
    label: AppStrings.actionDelete,
    deletes: true,
    run: () => delete(node),
  );

  @override
  Widget build(BuildContext context) => ListView.builder(
    key: const Key('whiteboard-list'),
    padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
    itemCount: _rows.length,
    itemBuilder: (context, index) => switch (_rows[index]) {
      final WhiteboardListSection section => _section(section),
      final WhiteboardListCard card => WhiteboardListCardRow(
        key: Key('whiteboard-list-card-${card.node.id}'),
        card: card,
        commands: _cardCommands(card.node),
        connecting: widget.connectFrom == card.node.id,
        sources: widget.sources,
        onTap: () => widget.connectFrom != null
            ? widget.onConnect(card.node)
            : widget.onOpen(card.node),
      ),
    },
  );

  Widget _section(WhiteboardListSection section) {
    final group = section.group;
    return WhiteboardListSectionRow(
      key: Key(
        group == null
            ? 'whiteboard-list-outside'
            : 'whiteboard-list-group-${group.id}',
      ),
      section: section,
      commands: group == null ? const [] : _groupCommands(group),
      connecting: group != null && widget.connectFrom == group.id,
      onTap: group == null || widget.connectFrom == null
          ? null
          : () => widget.onConnect(group),
    );
  }
}
