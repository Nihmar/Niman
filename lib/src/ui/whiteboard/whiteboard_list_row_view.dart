import 'package:flutter/material.dart';
import 'package:niman/src/ui/file_family.dart';
import 'package:niman/src/ui/file_icon.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_file.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_sources.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_list_command.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_node_words.dart';
import 'package:niman/src/whiteboard/whiteboard_list_rows.dart';
import 'package:niman/src/whiteboard/whiteboard_outline.dart';

/// The row of a card in the whiteboard's List: its kind, its name, a line of
/// what is in it, its arrows, and the menu of its commands.
///
/// A screen reader hears one thing for it — kind, name, group, arrows — with
/// the commands as actions; the menu is the same commands for everyone.
final class WhiteboardListCardRow extends StatelessWidget {
  /// The row of [card].
  const new({
    required this.card,
    required this.commands,
    required this.onTap,
    this.connecting = false,
    this.sources,
    super.key,
  });

  /// The card, its group and its arrows.
  final WhiteboardListCard card;

  /// Its commands.
  final List<WhiteboardListCommand> commands;

  /// Tapped.
  final VoidCallback onTap;

  /// Whether it is the card an arrow is being drawn from.
  final bool connecting;

  /// Where the file of the card is found.
  final WhiteboardCardSources? sources;

  @override
  Widget build(BuildContext context) {
    final node = card.node;
    final files = sources;
    if (files == null || !node.isFile) return _row(context, null);
    return ValueListenableBuilder<WhiteboardCardFile>(
      valueListenable: files.fileOf(
        node.file ?? '',
        subpath: node.subpath,
        content: true,
      ),
      builder: (context, file, _) => _row(context, file),
    );
  }

  /// The line under the name: what is in it, else what it is.
  String _about(WhiteboardCardFile? file) {
    final node = card.node;
    if (node.isLink) {
      final host = whiteboardHostOf(node.url ?? '');
      if (host != whiteboardNodeName(node)) return host;
    }
    if (file == null) return whiteboardNodeKind(node);
    if (file.missing) {
      return fileFamilyOf(node.file ?? '') == FileFamily.note
          ? AppStrings.whiteboardNoteMissing
          : AppStrings.whiteboardFileMissing;
    }
    return whiteboardTextLines(file.note?.body ?? '').firstOrNull ??
        whiteboardNodeKind(node);
  }

  Widget _row(BuildContext context, WhiteboardCardFile? file) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final node = card.node;
    final missing = file?.missing ?? false;
    final kind = whiteboardNodeKind(node);
    final name = whiteboardNodeTitle(node);
    final about = _about(file);
    final group = card.group;
    final small = theme.textTheme.bodySmall?.copyWith(
      color: missing ? scheme.error : scheme.onSurfaceVariant,
    );
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 3),
      clipBehavior: Clip.antiAlias,
      color: connecting
          ? scheme.secondaryContainer
          : scheme.surfaceContainerLow,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Semantics(
              container: true,
              button: true,
              selected: connecting,
              label: [
                kind,
                if (name != kind) name,
                if (missing) about,
                if (group != null)
                  AppStrings.whiteboardInGroup(whiteboardNodeTitle(group)),
                ...card.arrows.map(whiteboardArrowsWords),
              ].join('. '),
              onTap: onTap,
              customSemanticsActions: whiteboardListActions(commands),
              child: ExcludeSemantics(
                child: InkWell(
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      12,
                      10,
                      4,
                      10,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          missing
                              ? Icons.warning_amber_outlined
                              : whiteboardNodeIcon(node),
                          size: 20,
                          color: missing
                              ? scheme.error
                              : scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (about != name)
                                Text(
                                  about,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: small,
                                ),
                              for (final arrows in card.arrows)
                                WhiteboardListArrowLine(arrows: arrows),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          WhiteboardListMenu(id: node.id, commands: commands),
        ],
      ),
    );
  }
}

/// The heading of a group in the List, with its count, its arrows and its
/// commands; of the cards in no group, just their count.
final class WhiteboardListSectionRow extends StatelessWidget {
  /// The heading of [section].
  const new({
    required this.section,
    this.commands = const [],
    this.onTap,
    this.connecting = false,
    super.key,
  });

  /// The group and its count.
  final WhiteboardListSection section;

  /// The group's commands.
  final List<WhiteboardListCommand> commands;

  /// Tapped, while an arrow is being drawn to it; null does nothing.
  final VoidCallback? onTap;

  /// Whether it is the group an arrow is being drawn from.
  final bool connecting;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final group = section.group;
    final name = group == null
        ? AppStrings.whiteboardOutsideGroups
        : [...section.around, group].map(whiteboardNodeTitle).join(' \u203A ');
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              container: true,
              header: true,
              button: onTap != null,
              selected: connecting,
              label: [
                '$name, ${section.count}',
                ...section.arrows.map(whiteboardArrowsWords),
              ].join('. '),
              onTap: onTap,
              customSemanticsActions: whiteboardListActions(commands),
              child: ExcludeSemantics(
                child: InkWell(
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                          TextSpan(
                            text: name,
                            children: [
                              TextSpan(
                                text: '  ${section.count}',
                                style: TextStyle(
                                  color: scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: connecting ? scheme.primary : null,
                          ),
                        ),
                        for (final arrows in section.arrows)
                          WhiteboardListArrowLine(arrows: arrows),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (commands.isNotEmpty && group != null)
            WhiteboardListMenu(id: group.id, commands: commands),
        ],
      ),
    );
  }
}

/// Arrows written out: which way, and to what.
final class WhiteboardListArrowLine extends StatelessWidget {
  /// The line of [arrows].
  const new({required this.arrows, super.key});

  /// The arrows.
  final WhiteboardListArrows arrows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              whiteboardArrowIcon(arrows.way),
              size: 14,
              color: color,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              whiteboardArrowsText(arrows),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
