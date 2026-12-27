import 'package:flutter/material.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/ui/strings.dart';

/// One highlight or annotation of a library book (#1524): a highlight's quote
/// on its colour, an annotation's quote or title and what was said of it; or
/// one of its bookmarks (#1575), its name and the words it is on. A tap opens
/// the place.
final class LocalBookMarkTile extends StatelessWidget {
  /// The tile of [mark], opening its place through [onOpen].
  const new({required this.mark, required this.onOpen, super.key});

  /// The mark.
  final AnnotationMark mark;

  /// Opens the book at the mark's place.
  final VoidCallback onOpen;

  // What the mark is about: its quote, else its title, else where it is; a
  // bookmark is known by its name.
  String get _primary {
    final label = mark.label ?? '';
    final title = mark.title ?? '';
    final candidates = mark.isBookmark
        ? [label, mark.quote, AppStrings.bookmark]
        : mark.isHighlight
        ? [mark.quote, mark.passage, label]
        : [mark.quote, title, mark.passage, label];
    return candidates.firstWhere((text) => text.isNotEmpty, orElse: () => '');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final highlight = mark.highlight;
    final fill = highlight == null
        ? scheme.surfaceContainerHighest
        : Color.alphaBlend(highlight.tint(dark: dark), scheme.surface);
    final primary = _primary;
    final second = mark.isBookmark ? mark.quote : mark.label ?? '';
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return Semantics(
      button: true,
      enabled: true,
      hint: AppStrings.shelfOpenPlace,
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: highlight == null && !mark.isBookmark
              ? BorderSide(color: annotationUnderlineFor(dark: dark))
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (primary.isNotEmpty)
                  Text(
                    primary,
                    maxLines: 8,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurface,
                      fontStyle:
                          highlight == null &&
                              !mark.isBookmark &&
                              mark.quote.isNotEmpty
                          ? FontStyle.italic
                          : null,
                    ),
                  ),
                if (mark.comment.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      mark.comment,
                      maxLines: 8,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                if (second.isNotEmpty && second != primary)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      second,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
