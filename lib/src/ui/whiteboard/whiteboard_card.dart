/// One card of a whiteboard surface (#1609): a text, note, picture, link or
/// group drawn at its place, by how near the view is.
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:niman/src/links/note_preview_text.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_colors.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:path/path.dart' as p;

/// How much of a card the zoom shows.
enum WhiteboardCardDetail {
  /// The whole content: text, a note's first lines, a picture.
  full,

  /// Its title alone, while the view is far or text is still to be laid out.
  title,

  /// A patch of colour only, when the surface is far away.
  patch,
}

/// A card of the surface, laid out at its own size and scaled by the surface.
final class WhiteboardCardView extends StatelessWidget {
  /// The card of [node], shown at [detail].
  const new({
    required this.node,
    required this.detail,
    required this.onOpen,
    this.root,
    this.services = const NoteServices(),
    this.preview,
    this.selected = false,
    this.onLookFor,
    super.key,
  });

  /// The node this card draws.
  final WhiteboardNode node;

  /// How much of it to draw.
  final WhiteboardCardDetail detail;

  /// Tapped: opens a note's card, or selects a card.
  final VoidCallback onOpen;

  /// The library's absolute root, for a picture card.
  final String? root;

  /// What the library lends: links, previews, opening a note.
  final NoteServices services;

  /// The note's first lines, for a file card that is a Markdown note.
  final Future<NotePreviewText?>? preview;

  /// Whether the card is selected.
  final bool selected;

  /// Asked to find a missing note's card again; falls back to [onOpen].
  final VoidCallback? onLookFor;

  Color? get _tint => whiteboardColor(node.color);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tint = _tint;
    if (node.isGroup) {
      return _group(context, scheme, tint);
    }
    final border = selected ? scheme.primary : scheme.outlineVariant;
    return Material(
      key: Key('whiteboard-card-${node.id}'),
      color: tint == null
          ? scheme.surfaceContainerHighest
          : Color.alphaBlend(tint.withValues(alpha: 0.22), scheme.surface),
      elevation: selected ? 3 : 1,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: border, width: selected ? 2 : 1),
      ),
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: switch (detail) {
            WhiteboardCardDetail.patch => const SizedBox.expand(),
            WhiteboardCardDetail.title => _title(theme),
            WhiteboardCardDetail.full => _full(context, theme, scheme),
          },
        ),
      ),
    );
  }

  Widget _group(BuildContext context, ColorScheme scheme, Color? tint) {
    final label = node.label ?? '';
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onOpen,
      child: Container(
        key: Key('whiteboard-group-${node.id}'),
        decoration: BoxDecoration(
          color: tint == null
              ? scheme.surfaceContainerLow.withValues(alpha: 0.55)
              : tint.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? scheme.primary
                : tint?.withValues(alpha: 0.65) ?? scheme.outlineVariant,
            width: selected ? 2 : 1.2,
          ),
        ),
        padding: const EdgeInsets.all(10),
        child: detail == WhiteboardCardDetail.patch || label.isEmpty
            ? const SizedBox.shrink()
            : Align(
                alignment: AlignmentDirectional.topStart,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
      ),
    );
  }

  Widget _title(ThemeData theme) {
    final title = switch (node.type) {
      'text' => _firstLine(node.text ?? ''),
      'file' => _fileName(node.file ?? ''),
      'link' => node.url ?? '',
      _ => '',
    };
    if (title.isEmpty) return const SizedBox.shrink();
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: Text(
        title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _full(BuildContext context, ThemeData theme, ColorScheme scheme) =>
      switch (node.type) {
        'text' => _textCard(theme, scheme),
        'file' => _fileCard(context, theme, scheme),
        'link' => _linkCard(theme, scheme),
        _ => const SizedBox.shrink(),
      };

  Widget _textCard(ThemeData theme, ColorScheme scheme) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Text(
          node.text ?? '',
          maxLines: 8,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(height: 1.3),
        ),
      ),
    ],
  );

  Widget _fileCard(BuildContext context, ThemeData theme, ColorScheme scheme) {
    final file = node.file ?? '';
    final lower = file.toLowerCase();
    final title = _fileName(file);
    if (root != null && _isPicture(lower)) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.file(
          File(p.join(root!, file)),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) => _fileMissing(theme, scheme),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              _isNote(lower)
                  ? Icons.description_outlined
                  : Icons.insert_drive_file_outlined,
              size: 16,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        if (_isNote(lower)) ...[
          const SizedBox(height: 6),
          Expanded(child: _notePreview(theme, scheme)),
        ],
      ],
    );
  }

  Widget _notePreview(ThemeData theme, ColorScheme scheme) {
    final future = preview;
    if (future == null) return const SizedBox.shrink();
    return FutureBuilder<NotePreviewText?>(
      future: future,
      builder: (context, snapshot) {
        final value = snapshot.data;
        if (value == null) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppStrings.whiteboardNoteMissing,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.error,
                  ),
                ),
                TextButton(
                  key: Key('whiteboard-look-for-${node.id}'),
                  onPressed: onLookFor ?? onOpen,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 24),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(AppStrings.whiteboardLookFor),
                ),
              ],
            );
          }
          return const SizedBox.shrink();
        }
        return Text(
          value.text.trim(),
          maxLines: 6,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.3,
          ),
        );
      },
    );
  }

  Widget _linkCard(ThemeData theme, ColorScheme scheme) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Icon(Icons.link, size: 16, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              node.url ?? '',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    ],
  );

  Widget _fileMissing(ThemeData theme, ColorScheme scheme) =>
      Center(child: Icon(Icons.broken_image_outlined, color: scheme.error));

  static bool _isPicture(String path) => const [
    '.png',
    '.jpg',
    '.jpeg',
    '.gif',
    '.webp',
    '.bmp',
  ].any(path.endsWith);

  static bool _isNote(String path) =>
      path.endsWith('.md') || path.endsWith('.markdown');

  static String _fileName(String file) =>
      p.posix.basenameWithoutExtension(file);

  static String _firstLine(String text) {
    for (final line in text.split('\n')) {
      final clean = line.trim();
      if (clean.isNotEmpty) return clean;
    }
    return '';
  }
}
