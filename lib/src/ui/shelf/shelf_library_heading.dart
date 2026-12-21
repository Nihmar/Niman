import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// The heading of the library's own books: an outline folder, the library's
/// name and, muted at the end, that this is the library. It stands over the
/// read states in the Books column and over the state chips of a phone, where
/// the catalogs have a heading of their own.
final class ShelfLibraryHeading extends StatelessWidget {
  /// The heading of the library called [name], set in [padding].
  const new({
    required this.name,
    this.padding = const EdgeInsets.fromLTRB(16, 10, 16, 4),
    super.key,
  });

  /// The library's name: its folder's.
  final String name;

  /// The room around the heading.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      header: true,
      label: '$name, ${AppStrings.shelfYourLibrary}',
      excludeSemantics: true,
      child: Padding(
        padding: padding,
        child: Row(
          key: const Key('shelf-library-heading'),
          children: [
            Icon(Icons.folder_outlined, size: 18, color: scheme.onSurface),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                AppStrings.shelfYourLibrary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
