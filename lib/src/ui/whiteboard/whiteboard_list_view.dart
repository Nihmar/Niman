/// The whiteboard as a List (#1611): the same cards by group, with the arrows
/// written out, on every device and readable by a screen reader.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:path/path.dart' as p;

/// The List of the whiteboard: cards grouped by the group that holds them,
/// arrows written out, each row tapping to open and with a menu to edit,
/// connect or delete.
final class WhiteboardListView extends StatelessWidget {
  /// The list of the document.
  const new({
    required this.doc,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
    required this.onConnect,
    this.onMove,
    this.connectFrom,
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

  /// Starts connecting a card to another card.
  final ValueChanged<WhiteboardNode> onConnect;

  /// Moves a card into another group or out of all of them; null hides the
  /// command.
  final ValueChanged<WhiteboardNode>? onMove;

  /// The card waiting for the second end of an arrow, if any.
  final String? connectFrom;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final groups = [
      for (final node in doc.nodes)
        if (node.isGroup) node,
    ];
    final sections = <(String, List<WhiteboardNode>)>[];
    final grouped = <String>{};
    for (final group in groups) {
      final inside = [
        for (final node in doc.nodes)
          if (!node.isGroup && _inGroup(group, node)) node,
      ];
      if (inside.isEmpty) continue;
      grouped.addAll(inside.map((n) => n.id));
      sections.add((group.label ?? '', inside));
    }
    final rest = [
      for (final node in doc.nodes)
        if (!node.isGroup && !grouped.contains(node.id)) node,
    ];
    if (rest.isNotEmpty) {
      sections.add((AppStrings.whiteboardOutsideGroups, rest));
    }

    final names = {for (final node in doc.nodes) node.id: _nameOf(node)};
    return ListView(
      key: const Key('whiteboard-list'),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
      children: [
        for (final (title, nodes) in sections) ...[
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          for (final node in nodes)
            _CardRow(
              key: Key('whiteboard-list-card-${node.id}'),
              node: node,
              connecting: connectFrom == node.id,
              onTap: () => connectFrom != null ? onConnect(node) : onOpen(node),
              onEdit: node.isText ? () => onEdit(node) : null,
              onDelete: () => onDelete(node),
              onConnect: () => onConnect(node),
              onMove: onMove == null ? null : () => onMove!(node),
              links: [
                for (final edge in doc.edges)
                  if (edge.fromNode == node.id)
                    _arrowText(edge, names, outgoing: true)
                  else if (edge.toNode == node.id)
                    _arrowText(edge, names, outgoing: false),
              ],
              theme: theme,
            ),
        ],
      ],
    );
  }

  static bool _inGroup(WhiteboardNode group, WhiteboardNode node) {
    final cx = node.x + node.width / 2;
    final cy = node.y + node.height / 2;
    return cx >= group.x &&
        cy >= group.y &&
        cx <= group.x + group.width &&
        cy <= group.y + group.height;
  }

  static String _nameOf(WhiteboardNode node) {
    if (node.isText) {
      final line = (node.text ?? '').split('\n').first.trim();
      if (line.isNotEmpty) return line;
    }
    if (node.isFile) {
      final file = node.file ?? '';
      if (file.isNotEmpty) return p.posix.basenameWithoutExtension(file);
    }
    if (node.isLink) return node.url ?? '';
    if (node.isGroup) return node.label ?? '';
    return node.id;
  }

  static String _arrowText(
    WhiteboardEdge edge,
    Map<String, String> names, {
    required bool outgoing,
  }) {
    final other = outgoing
        ? (names[edge.toNode] ?? edge.toNode)
        : (names[edge.fromNode] ?? edge.fromNode);
    final label = edge.label;
    return label == null || label.isEmpty ? other : '$label: $other';
  }
}

final class _CardRow extends StatelessWidget {
  const new({
    required this.node,
    required this.connecting,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onConnect,
    required this.onMove,
    required this.links,
    required this.theme,
    super.key,
  });

  final WhiteboardNode node;
  final bool connecting;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback onDelete;
  final VoidCallback onConnect;
  final VoidCallback? onMove;
  final List<String> links;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final label = _label(node);
    return Semantics(
      button: true,
      selected: connecting,
      label: label,
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 3),
        color: connecting
            ? theme.colorScheme.secondaryContainer
            : theme.colorScheme.surfaceContainerLow,
        child: ListTile(
          dense: true,
          leading: Icon(_icon(node)),
          title: Text(label),
          subtitle: _subtitle(node) == null && links.isEmpty
              ? null
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_subtitle(node) case final subtitle?) Text(subtitle),
                    for (final link in links)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.subdirectory_arrow_right,
                            size: 13,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              link,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
          onTap: onTap,
          trailing: PopupMenuButton<String>(
            key: Key('whiteboard-list-menu-${node.id}'),
            tooltip: AppStrings.todoEditAction,
            onSelected: (choice) {
              switch (choice) {
                case 'edit':
                  onEdit?.call();
                case 'connect':
                  onConnect();
                case 'move':
                  onMove?.call();
                case 'delete':
                  onDelete();
              }
            },
            itemBuilder: (context) => [
              if (onEdit != null)
                menuItem<String>(
                  context,
                  key: Key('whiteboard-list-edit-${node.id}'),
                  value: 'edit',
                  child: Text(AppStrings.todoEditAction),
                ),
              if (onMove != null)
                menuItem<String>(
                  context,
                  key: Key('whiteboard-list-move-${node.id}'),
                  value: 'move',
                  child: Text(AppStrings.actionMove),
                ),
              menuItem<String>(
                context,
                key: Key('whiteboard-list-connect-${node.id}'),
                value: 'connect',
                child: Text(AppStrings.diagramBuilderDragToConnect),
              ),
              menuItem<String>(
                context,
                key: Key('whiteboard-list-delete-${node.id}'),
                value: 'delete',
                child: Text(
                  AppStrings.actionDelete,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static IconData _icon(WhiteboardNode node) => switch (node.type) {
    'text' => Icons.notes_outlined,
    'file' => Icons.description_outlined,
    'link' => Icons.link,
    'group' => Icons.dashboard_outlined,
    _ => Icons.insert_drive_file_outlined,
  };

  static String _label(WhiteboardNode node) {
    if (node.isText) {
      final line = (node.text ?? '').split('\n').first.trim();
      return line.isEmpty ? node.id : line;
    }
    if (node.isFile) {
      final file = node.file ?? '';
      return file.isEmpty ? node.id : p.posix.basenameWithoutExtension(file);
    }
    if (node.isLink) return node.url ?? node.id;
    if (node.isGroup) return node.label ?? node.id;
    return node.id;
  }

  static String? _subtitle(WhiteboardNode node) {
    if (node.isText) {
      final lines = (node.text ?? '').split('\n');
      return lines.length > 1 ? lines.skip(1).join(' ').trim() : null;
    }
    if (node.isFile) return node.file;
    return null;
  }
}
